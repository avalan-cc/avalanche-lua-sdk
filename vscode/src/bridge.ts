// Named-pipe client for the Avalanche live bridge. Windows only.
//
// Discovery:
//   The running DLL writes a JSON discovery file to `avalancheLua.pipeDiscoveryPath`.
//   It contains at minimum:
//     {
//       "name":  "av-lb-<16 hex>",
//       "token": "<per-session auth token>",
//       "api_version": 2,
//       "created": "<ISO-8601>"
//     }
//   A legacy `pipe` field holding the full `\\.\pipe\<name>` path is accepted
//   for compatibility, but only its trailing segment is used and it is subject
//   to the same strict validation as `name`. The connect target is always built
//   locally as `\\.\pipe\<validated-name>` — a full path from the discovery
//   file is never trusted.
//
// Wire protocol:
//   Line-delimited JSON (each message ends with LF). The first line we send is the
//   token verbatim. After the token is accepted the server streams events and
//   responses, each a single JSON object on its own line.

import * as net from 'net';
import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';
import { EventEmitter } from 'events';

export const BUNDLED_API_VERSION = 2;

const PIPE_NAME_RE = /^av-lb-[0-9a-f]{16}$/;

export interface DiscoveryRecord {
    name: string;
    token: string;
    api_version: number;
    created?: string;
}

export interface BridgeRequest {
    id: number;
    method: string;
    params?: unknown;
}

export interface BridgeResponse {
    id?: number;
    event?: string;
    result?: unknown;
    error?: { code: number; message: string };
    payload?: unknown;
}

export interface ScriptErrorPayload {
    script?: string;
    file?: string;
    line?: number;
    column?: number;
    message: string;
    stack?: string;
}

export function expandEnvVars(input: string): string {
    return input.replace(/%([^%]+)%/g, (whole, name: string) => {
        const v = process.env[name];
        return v === undefined ? whole : v;
    });
}

export function readDiscovery(discoveryPath: string): DiscoveryRecord {
    const abs = path.normalize(expandEnvVars(discoveryPath));
    const raw = fs.readFileSync(abs, 'utf8');
    const parsed = JSON.parse(raw) as Record<string, unknown>;

    // Accept either a `name` field (pipe name only) or extract the trailing
    // segment from a legacy `pipe: "\\.\pipe\<x>"` path. Either way, the result
    // is passed through the same strict validator before use.
    let candidateName: string | undefined;
    if (typeof parsed.name === 'string') {
        candidateName = parsed.name;
    } else if (typeof parsed.pipe === 'string') {
        const m = /[\\/]([^\\/]+)$/.exec(parsed.pipe);
        if (m) candidateName = m[1];
    }
    if (typeof candidateName !== 'string' || !PIPE_NAME_RE.test(candidateName)) {
        throw new Error(`discovery file ${abs}: invalid pipe name`);
    }

    if (typeof parsed.token !== 'string' || parsed.token.length === 0) {
        throw new Error(`discovery file ${abs}: missing "token"`);
    }

    if (
        typeof parsed.api_version !== 'number' ||
        !Number.isInteger(parsed.api_version) ||
        parsed.api_version <= 0
    ) {
        throw new Error(`discovery file ${abs}: missing or invalid "api_version"`);
    }

    const created = typeof parsed.created === 'string' ? parsed.created : undefined;

    return {
        name: candidateName,
        token: parsed.token,
        api_version: parsed.api_version,
        created,
    };
}

// Best-effort ACL sniff. NTFS ACLs are not exposed through `fs.statSync`, so this
// only checks that the discovery file lives under the current user's profile. We
// surface a warning string instead of refusing to connect — the DLL is the
// authoritative gatekeeper via the token.
export function auditDiscoveryAcl(discoveryPath: string): string | null {
    const abs = path.normalize(expandEnvVars(discoveryPath));
    try {
        const st = fs.statSync(abs);
        if (!st.isFile()) return `discovery path ${abs} is not a regular file`;
    } catch (err) {
        return `cannot stat discovery file ${abs}: ${(err as Error).message}`;
    }
    const home = os.homedir();
    const rel = path.relative(home, abs);
    if (rel.startsWith('..') || path.isAbsolute(rel)) {
        return `discovery file ${abs} is not under the current user's profile (${home})`;
    }
    return null;
}

interface PendingRequest {
    resolve: (value: BridgeResponse) => void;
    reject: (err: Error) => void;
    timer: NodeJS.Timeout;
}

export interface BridgeOptions {
    discoveryPath: string;
    rateLimitPerSecond: number;
    requestTimeoutMs?: number;
}

export class LiveBridgeClient extends EventEmitter {
    private socket: net.Socket | null = null;
    private readonly pending = new Map<number, PendingRequest>();
    private readonly buffer: string[] = [];
    private carry = '';
    private nextId = 1;
    private readonly tokens: { tokens: number; last: number };
    private readonly capacity: number;
    private readonly refillPerMs: number;
    private connected = false;

    constructor(private readonly options: BridgeOptions) {
        super();
        this.capacity = Math.max(1, options.rateLimitPerSecond);
        this.refillPerMs = this.capacity / 1000;
        this.tokens = { tokens: this.capacity, last: Date.now() };
    }

    async connect(): Promise<void> {
        if (this.connected) return;
        const discovery = readDiscovery(this.options.discoveryPath);
        const pipeTarget = '\\\\.\\pipe\\' + discovery.name;
        await new Promise<void>((resolve, reject) => {
            const sock = net.createConnection({ path: pipeTarget });
            const onError = (err: Error) => {
                sock.removeAllListeners();
                reject(err);
            };
            sock.once('error', onError);
            sock.once('connect', () => {
                sock.removeListener('error', onError);
                sock.write(discovery.token + '\n', (writeErr) => {
                    if (writeErr) {
                        reject(writeErr);
                        return;
                    }
                    this.attach(sock);
                    this.connected = true;
                    resolve();
                });
            });
        });
    }

    private attach(sock: net.Socket): void {
        this.socket = sock;
        sock.setEncoding('utf8');
        sock.on('data', (chunk) => this.onData(typeof chunk === 'string' ? chunk : chunk.toString('utf8')));
        sock.on('close', () => this.onClose());
        sock.on('error', (err) => this.emit('error', err));
    }

    private onData(chunk: string): void {
        this.carry += chunk;
        let idx: number;
        while ((idx = this.carry.indexOf('\n')) >= 0) {
            const line = this.carry.slice(0, idx).trim();
            this.carry = this.carry.slice(idx + 1);
            if (line.length === 0) continue;
            this.dispatch(line);
        }
    }

    private dispatch(line: string): void {
        let msg: BridgeResponse;
        try {
            msg = JSON.parse(line) as BridgeResponse;
        } catch (err) {
            this.emit('error', new Error(`bridge sent non-JSON line: ${(err as Error).message}`));
            return;
        }
        if (typeof msg.id === 'number' && this.pending.has(msg.id)) {
            const pending = this.pending.get(msg.id);
            if (pending) {
                clearTimeout(pending.timer);
                this.pending.delete(msg.id);
                pending.resolve(msg);
            }
            return;
        }
        if (typeof msg.event === 'string') {
            this.emit('event', msg.event, msg.payload);
            this.emit(`event:${msg.event}`, msg.payload);
        }
    }

    private onClose(): void {
        this.connected = false;
        this.socket = null;
        for (const [, p] of this.pending) {
            clearTimeout(p.timer);
            p.reject(new Error('bridge connection closed'));
        }
        this.pending.clear();
        this.emit('close');
    }

    private acquireToken(): boolean {
        const now = Date.now();
        const elapsed = now - this.tokens.last;
        this.tokens.tokens = Math.min(this.capacity, this.tokens.tokens + elapsed * this.refillPerMs);
        this.tokens.last = now;
        if (this.tokens.tokens < 1) return false;
        this.tokens.tokens -= 1;
        return true;
    }

    async request(method: string, params?: unknown): Promise<BridgeResponse> {
        if (!this.connected || !this.socket) throw new Error('bridge not connected');
        if (!this.acquireToken()) throw new Error('bridge rate limit exceeded');
        const id = this.nextId++;
        const payload: BridgeRequest = { id, method, params };
        const line = JSON.stringify(payload) + '\n';
        const socket = this.socket;
        return new Promise<BridgeResponse>((resolve, reject) => {
            const timer = setTimeout(() => {
                if (this.pending.delete(id)) {
                    reject(new Error(`bridge request ${method} timed out`));
                }
            }, this.options.requestTimeoutMs ?? 10_000);
            this.pending.set(id, { resolve, reject, timer });
            socket.write(line, (err) => {
                if (err) {
                    clearTimeout(timer);
                    this.pending.delete(id);
                    reject(err);
                }
            });
        });
    }

    async runLua(source: string, scriptName?: string): Promise<BridgeResponse> {
        return this.request('run_lua', { source, name: scriptName });
    }

    async reloadByName(name: string): Promise<BridgeResponse> {
        return this.request('script_manage', { action: 'reload', name });
    }

    async subscribe(event: string): Promise<BridgeResponse> {
        return this.request('trace.subscribe', { event });
    }

    async unsubscribe(event: string): Promise<BridgeResponse> {
        return this.request('trace.unsubscribe', { event });
    }

    isConnected(): boolean {
        return this.connected;
    }

    dispose(): void {
        if (this.socket) {
            try {
                this.socket.destroy();
            } catch {
                // nothing further to do during teardown
            }
        }
        this.buffer.length = 0;
    }
}
