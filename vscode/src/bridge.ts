// Named-pipe client for the Avalanche live bridge. Windows only.
//
// Discovery:
//   The running DLL writes a JSON discovery file to `avalancheLua.pipeDiscoveryPath`.
//   It contains at minimum:
//     {
//       "pipe":  "av-lb-<16 hex>",
//       "token": "<RFC 4648 base64; decodes to exactly 32 raw bytes>",
//       "api_version": 2,
//       "created": "<ISO-8601>"
//     }
//   `pipe` holds the pipe's name. A `name` field, or a `pipe` holding a full
//   `\\.\pipe\<name>` path, is read the same way: only the trailing segment is
//   used and it must pass the strict name check. The connect target is always built
//   locally as `\\.\pipe\<validated-name>` — a full path from the discovery
//   file is never trusted.
//
// Wire protocol (matches dll/.../Pipe.hpp and mcp/src/bridge.ts):
//   1) Cookie: on connect, write the 32 raw bytes of the base64-decoded token,
//      no delimiter.
//   2) Request frame: [uint32_le len][uint32_le op_len][op_bytes][args_bytes]
//      where `len = 4 + op_len + args_len` (len counts everything after itself).
//      `op` is a UTF-8 string, `args` is UTF-8 JSON.
//   3) Reply frame: [uint32_le len][body_bytes]. `body` is UTF-8 JSON — either
//      `{"err":"..."}` on failure or `{"ok":true, ...}` on success. Replies
//      arrive in request order; there is no id correlation on the wire.
//
// Server-pushed events are NOT supported by the current DLL. `subscribe` and
// `unsubscribe` therefore reject with a clear error until the DLL side ships
// them (expected DLL >= 0.3.0).

import * as net from 'net';
import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';
import { EventEmitter } from 'events';

export const BUNDLED_API_VERSION = 2;

const PIPE_NAME_RE = /^av-lb-[0-9a-f]{16}$/;
const MAX_REPLY_BYTES = 8 * 1024 * 1024;
export const EVENTS_UNSUPPORTED_MSG =
    'live event streaming requires DLL >= 0.3.0; not available yet';

export interface DiscoveryRecord {
    name: string;
    token: string;
    api_version: number;
    created?: string;
}

// Shape returned by `request()`. The DLL emits either `{"err":"..."}` (mapped
// to `{ok:false, error:"..."}`) or `{"ok":true, ...}` (any further fields are
// preserved on the returned object).
export interface BridgeResponse {
    ok: boolean;
    error?: string;
    [key: string]: unknown;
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
        candidateName = parsed.pipe.split(/[\\/]/).pop();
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
    op: string;
    resolve: (value: BridgeResponse) => void;
    reject: (err: Error) => void;
    timer: NodeJS.Timeout;
    timedOut: boolean;
}

export interface BridgeOptions {
    discoveryPath: string;
    rateLimitPerSecond: number;
    requestTimeoutMs?: number;
}

export class LiveBridgeClient extends EventEmitter {
    private socket: net.Socket | null = null;
    // FIFO queue — replies come back in request order with no id on the wire.
    private readonly pending: PendingRequest[] = [];
    private carry: Buffer = Buffer.alloc(0);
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
        const tokenBytes = Buffer.from(discovery.token, 'base64');
        if (tokenBytes.length !== 32) {
            throw new Error(
                `bridge discovery: token must decode to 32 bytes, got ${tokenBytes.length}`,
            );
        }
        const pipeTarget = '\\\\.\\pipe\\' + discovery.name;
        await new Promise<void>((resolve, reject) => {
            const sock = net.createConnection({ path: pipeTarget });
            const onError = (err: Error) => {
                sock.removeAllListeners();
                try { tokenBytes.fill(0); } catch { /* ignore */ }
                reject(err);
            };
            sock.once('error', onError);
            sock.once('connect', () => {
                sock.removeListener('error', onError);
                // Cookie: 32 raw bytes, no delimiter.
                sock.write(tokenBytes, (writeErr) => {
                    try { tokenBytes.fill(0); } catch { /* ignore */ }
                    if (writeErr) {
                        try { sock.destroy(); } catch { /* ignore */ }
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
        sock.setNoDelay(true);
        sock.on('data', (chunk: Buffer) => this.onData(chunk));
        sock.on('close', () => this.onClose());
        sock.on('error', (err) => this.emit('error', err));
    }

    private onData(chunk: Buffer): void {
        this.carry = this.carry.length === 0 ? chunk : Buffer.concat([this.carry, chunk]);
        while (this.carry.length >= 4) {
            const bodyLen = this.carry.readUInt32LE(0);
            if (bodyLen > MAX_REPLY_BYTES) {
                this.emit(
                    'error',
                    new Error(`bridge reply exceeds size cap (${bodyLen} > ${MAX_REPLY_BYTES})`),
                );
                this.carry = Buffer.alloc(0);
                if (this.socket) {
                    try { this.socket.destroy(); } catch { /* ignore */ }
                }
                return;
            }
            if (this.carry.length < 4 + bodyLen) return;
            const body = this.carry.subarray(4, 4 + bodyLen).toString('utf8');
            this.carry = this.carry.subarray(4 + bodyLen);
            this.dispatch(body);
        }
    }

    private dispatch(body: string): void {
        const pending = this.pending.shift();
        if (!pending) {
            this.emit('error', new Error('bridge sent a reply with no pending request'));
            return;
        }
        clearTimeout(pending.timer);
        if (pending.timedOut) {
            // The caller has already been told the request timed out; swallow
            // the late reply to keep the FIFO aligned with the server's view.
            return;
        }
        let parsed: Record<string, unknown>;
        try {
            parsed = JSON.parse(body) as Record<string, unknown>;
        } catch (err) {
            pending.reject(
                new Error(`bridge reply is not valid JSON: ${(err as Error).message}`),
            );
            return;
        }
        if (typeof parsed.err === 'string') {
            pending.resolve({ ok: false, error: parsed.err });
            return;
        }
        const response: BridgeResponse = {
            ...parsed,
            ok: typeof parsed.ok === 'boolean' ? parsed.ok : true,
        };
        pending.resolve(response);
    }

    private onClose(): void {
        this.connected = false;
        this.socket = null;
        while (this.pending.length > 0) {
            const p = this.pending.shift();
            if (!p) break;
            clearTimeout(p.timer);
            if (!p.timedOut) p.reject(new Error('bridge connection closed'));
        }
        this.carry = Buffer.alloc(0);
        this.emit('close');
    }

    private acquireToken(): boolean {
        const now = Date.now();
        const elapsed = now - this.tokens.last;
        this.tokens.tokens = Math.min(
            this.capacity,
            this.tokens.tokens + elapsed * this.refillPerMs,
        );
        this.tokens.last = now;
        if (this.tokens.tokens < 1) return false;
        this.tokens.tokens -= 1;
        return true;
    }

    async request(op: string, args?: Record<string, unknown>): Promise<BridgeResponse> {
        if (!this.connected || !this.socket) throw new Error('bridge not connected');
        if (!this.acquireToken()) throw new Error('bridge rate limit exceeded');

        const opBuf = Buffer.from(op, 'utf8');
        const argsBuf = Buffer.from(JSON.stringify({ ...(args ?? {}), _client: 'VS Code' }), 'utf8');
        const len = 4 + opBuf.length + argsBuf.length;
        const header = Buffer.alloc(8);
        header.writeUInt32LE(len, 0);
        header.writeUInt32LE(opBuf.length, 4);
        const frame = Buffer.concat([header, opBuf, argsBuf]);
        const socket = this.socket;

        return new Promise<BridgeResponse>((resolve, reject) => {
            let entry: PendingRequest | null = null;
            const timer = setTimeout(() => {
                // Leave the entry in the FIFO so the eventual reply gets
                // paired with it and discarded, keeping us aligned with the
                // server's reply order.
                if (entry) entry.timedOut = true;
                reject(new Error(`bridge request "${op}" timed out`));
            }, this.options.requestTimeoutMs ?? 10_000);
            entry = { op, resolve, reject, timer, timedOut: false };
            this.pending.push(entry);
            socket.write(frame, (err) => {
                if (err) {
                    clearTimeout(timer);
                    const idx = entry ? this.pending.indexOf(entry) : -1;
                    if (idx >= 0) this.pending.splice(idx, 1);
                    reject(err);
                }
            });
        });
    }

    /** Write `source` to the game's custom script folder as `<script>.lua` and load or reload it. */
    async pushScript(script: string, source: string): Promise<BridgeResponse> {
        return this.request('script.manage', { action: 'push_custom', script, source });
    }

    async reloadByName(script: string): Promise<BridgeResponse> {
        return this.request('script.manage', { action: 'reload', script });
    }

    // The DLL does not emit server-pushed events yet. These are preserved on
    // the public API so callers (e.g. diagnostics.ts) compile, but they reject
    // with a clear error rather than sending a request that the DLL would
    // simply treat as an unknown op.
    async subscribe(_event: string): Promise<BridgeResponse> {
        throw new Error(EVENTS_UNSUPPORTED_MSG);
    }

    async unsubscribe(_event: string): Promise<BridgeResponse> {
        throw new Error(EVENTS_UNSUPPORTED_MSG);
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
    }
}
