import { promises as fsp } from 'node:fs';
import net from 'node:net';
import os from 'node:os';
import path from 'node:path';

/** Discovery file published by the game-side bridge. */
export interface BridgeDiscovery {
    pipe: string;       // e.g. "AvalancheLua_1a2b3c"
    token: string;      // opaque session secret
    api_version: string | number;
    build?: string;
    pid?: number;
}

export interface BridgeRequest {
    op: string;
    args?: Record<string, unknown>;
}

export interface BridgeResponse {
    ok: boolean;
    data?: unknown;
    error?: string;
}

export class BridgeError extends Error {
    constructor(message: string, public readonly cause?: unknown) {
        super(message);
        this.name = 'BridgeError';
    }
}

const DISCOVERY_REL = path.join('Avalanche', 'livebridge.json');
const REQUEST_TIMEOUT_MS = 10_000;
const MAX_PIPE_RESPONSE_BYTES = 8 * 1024 * 1024;

function discoveryPath(): string {
    const base = process.env.LOCALAPPDATA ?? path.join(os.homedir(), 'AppData', 'Local');
    return path.join(base, DISCOVERY_REL);
}

async function readDiscovery(): Promise<BridgeDiscovery> {
    let text: string;
    try {
        text = await fsp.readFile(discoveryPath(), 'utf8');
    } catch (err) {
        throw new BridgeError(`bridge discovery file missing at ${discoveryPath()}; is the game running with the Avalanche live bridge?`, err);
    }
    let parsed: unknown;
    try {
        parsed = JSON.parse(text);
    } catch (err) {
        throw new BridgeError('bridge discovery file is not valid JSON', err);
    }
    if (!parsed || typeof parsed !== 'object') throw new BridgeError('bridge discovery file has wrong shape');
    const d = parsed as Partial<BridgeDiscovery>;
    if (typeof d.pipe !== 'string' || !d.pipe) throw new BridgeError('bridge discovery: missing "pipe"');
    if (typeof d.token !== 'string' || !d.token) throw new BridgeError('bridge discovery: missing "token"');
    if (d.api_version === undefined) throw new BridgeError('bridge discovery: missing "api_version"');
    if (!/^[A-Za-z0-9_\-]+$/.test(d.pipe)) throw new BridgeError('bridge discovery: pipe name has invalid characters');
    return d as BridgeDiscovery;
}

function pipeTarget(name: string): string {
    // Node named-pipe path on Windows.
    return `\\\\.\\pipe\\${name}`;
}

/** Token-bucket rate limiter per op, default 20 req/s. */
class RateLimiter {
    private readonly tokensPerSec: number;
    private readonly capacity: number;
    private tokens: number;
    private last = Date.now();

    constructor(tokensPerSec = 20, capacity = 20) {
        this.tokensPerSec = tokensPerSec;
        this.capacity = capacity;
        this.tokens = capacity;
    }

    tryTake(): boolean {
        const now = Date.now();
        const elapsed = (now - this.last) / 1000;
        this.last = now;
        this.tokens = Math.min(this.capacity, this.tokens + elapsed * this.tokensPerSec);
        if (this.tokens >= 1) {
            this.tokens -= 1;
            return true;
        }
        return false;
    }
}

const limiters = new Map<string, RateLimiter>();

function limiterFor(op: string): RateLimiter {
    let l = limiters.get(op);
    if (!l) {
        l = new RateLimiter();
        limiters.set(op, l);
    }
    return l;
}

/** One request per connection. Discovery read, token sent verbatim, newline-delimited JSON. */
export async function bridgeCall(request: BridgeRequest): Promise<BridgeResponse> {
    if (process.platform !== 'win32') {
        throw new BridgeError('live bridge is only available on Windows (platform=' + process.platform + ')');
    }
    const limiter = limiterFor(request.op);
    if (!limiter.tryTake()) {
        throw new BridgeError(`rate limit exceeded for op "${request.op}" (20 req/s)`);
    }

    const discovery = await readDiscovery();
    const target = pipeTarget(discovery.pipe);

    return await new Promise<BridgeResponse>((resolve, reject) => {
        const chunks: Buffer[] = [];
        let totalBytes = 0;
        let settled = false;

        const socket = net.createConnection({ path: target });
        const timeout = setTimeout(() => {
            if (settled) return;
            settled = true;
            socket.destroy();
            reject(new BridgeError(`bridge request "${request.op}" timed out after ${REQUEST_TIMEOUT_MS}ms`));
        }, REQUEST_TIMEOUT_MS);

        function done(err: unknown, value?: BridgeResponse): void {
            if (settled) return;
            settled = true;
            clearTimeout(timeout);
            try { socket.destroy(); } catch { /* ignore */ }
            if (err) reject(err instanceof BridgeError ? err : new BridgeError(String(err), err));
            else resolve(value!);
        }

        socket.setNoDelay(true);
        socket.on('error', e => done(new BridgeError(`bridge socket error: ${(e as Error).message}`, e)));
        socket.on('connect', () => {
            try {
                // First line: token verbatim. Never logged.
                socket.write(discovery.token + '\n');
                // Second line: request JSON.
                socket.write(JSON.stringify({ op: request.op, args: request.args ?? {} }) + '\n');
            } catch (e) {
                done(new BridgeError('failed to send request', e));
            }
        });
        socket.on('data', (buf: Buffer) => {
            totalBytes += buf.length;
            if (totalBytes > MAX_PIPE_RESPONSE_BYTES) {
                done(new BridgeError('bridge response exceeds size cap (8 MiB)'));
                return;
            }
            chunks.push(buf);
            // Newline-delimited single response frame.
            const joined = Buffer.concat(chunks).toString('utf8');
            const nl = joined.indexOf('\n');
            if (nl >= 0) {
                const payload = joined.slice(0, nl);
                try {
                    const parsed = JSON.parse(payload) as BridgeResponse;
                    if (typeof parsed.ok !== 'boolean') {
                        done(new BridgeError('bridge response missing "ok" field'));
                        return;
                    }
                    done(null, parsed);
                } catch (e) {
                    done(new BridgeError('bridge response is not valid JSON', e));
                }
            }
        });
        socket.on('end', () => {
            if (!settled) done(new BridgeError('bridge closed connection with no response'));
        });
    });
}

/** Quick connected/version probe. */
export async function bridgeDiscovery(): Promise<BridgeDiscovery> {
    return readDiscovery();
}
