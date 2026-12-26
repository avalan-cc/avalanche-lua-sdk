import { promises as fsp } from 'node:fs';
import net from 'node:net';
import os from 'node:os';
import path from 'node:path';

/**
 * Public discovery shape returned to callers.
 *
 * The session token is intentionally NOT exposed here: it lives inside the
 * bridge module as a `Buffer` that gets zeroed after it is written to the
 * socket. Callers that need version/connectivity info never see the token.
 */
export interface BridgeDiscovery {
    pipe: string;
    api_version: string | number;
    build?: string;
}

interface DiscoveryInternal {
    pipe: string;
    token: Buffer;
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
const DEFAULT_SOCKET_TIMEOUT_MS = 35_000;
const MIN_SOCKET_TIMEOUT_MS = 15_000;
const SOCKET_TIMEOUT_HEADROOM_MS = 5_000;
const MAX_PIPE_RESPONSE_BYTES = 8 * 1024 * 1024;
const PIPE_NAME_MAX_LEN = 32;
const PIPE_NAME_RE = /^av-lb-[0-9a-f]{16}$/;

function discoveryPath(): string {
    const base = process.env.LOCALAPPDATA ?? path.join(os.homedir(), 'AppData', 'Local');
    return path.join(base, DISCOVERY_REL);
}

async function readDiscovery(): Promise<DiscoveryInternal> {
    let text: string;
    try {
        text = await fsp.readFile(discoveryPath(), 'utf8');
    } catch (err) {
        throw new BridgeError('bridge discovery file missing (game not running or Developer Mode off)', err);
    }
    let parsed: unknown;
    try {
        parsed = JSON.parse(text);
    } catch (err) {
        throw new BridgeError('bridge discovery file is not valid JSON', err);
    }
    if (!parsed || typeof parsed !== 'object') throw new BridgeError('bridge discovery file has wrong shape');
    const d = parsed as { pipe?: unknown; token?: unknown; api_version?: unknown; build?: unknown; pid?: unknown };
    if (typeof d.pipe !== 'string' || !d.pipe) throw new BridgeError('bridge discovery: missing "pipe"');
    if (typeof d.token !== 'string' || !d.token) throw new BridgeError('bridge discovery: missing "token"');
    if (d.api_version === undefined || (typeof d.api_version !== 'string' && typeof d.api_version !== 'number')) {
        throw new BridgeError('bridge discovery: missing "api_version"');
    }
    if (d.pipe.length > PIPE_NAME_MAX_LEN) throw new BridgeError('bridge discovery: pipe name too long');
    if (!PIPE_NAME_RE.test(d.pipe)) throw new BridgeError('bridge discovery: pipe name has invalid format');
    const token = Buffer.from(d.token, 'utf8');
    return {
        pipe: d.pipe,
        token,
        api_version: d.api_version,
        build: typeof d.build === 'string' ? d.build : undefined,
        pid: typeof d.pid === 'number' ? d.pid : undefined,
    };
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

function socketTimeoutFor(perCallTimeoutMs: number | undefined): number {
    if (perCallTimeoutMs === undefined) return DEFAULT_SOCKET_TIMEOUT_MS;
    return Math.max(perCallTimeoutMs + SOCKET_TIMEOUT_HEADROOM_MS, MIN_SOCKET_TIMEOUT_MS);
}

/** One request per connection. Discovery read, token sent verbatim, newline-delimited JSON. */
export async function bridgeCall(request: BridgeRequest, perCallTimeoutMs?: number): Promise<BridgeResponse> {
    if (process.platform !== 'win32') {
        throw new BridgeError('live bridge is only available on Windows (platform=' + process.platform + ')');
    }
    const limiter = limiterFor(request.op);
    if (!limiter.tryTake()) {
        throw new BridgeError(`rate limit exceeded for op "${request.op}" (20 req/s)`);
    }

    const discovery = await readDiscovery();
    const socketTimeoutMs = socketTimeoutFor(perCallTimeoutMs);
    const target = pipeTarget(discovery.pipe);

    try {
        return await new Promise<BridgeResponse>((resolve, reject) => {
            const chunks: Buffer[] = [];
            let totalBytes = 0;
            let settled = false;

            const socket = net.createConnection({ path: target });
            const timeout = setTimeout(() => {
                if (settled) return;
                settled = true;
                socket.destroy();
                reject(new BridgeError(`bridge request "${request.op}" timed out after ${socketTimeoutMs}ms`));
            }, socketTimeoutMs);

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
                    // First line: token verbatim, as a Buffer so we can wipe it after send.
                    // Concat with newline so both bytes leave in one write, and the source
                    // buffer can be zeroed immediately once the copy is enqueued.
                    const nlBuf = Buffer.from('\n', 'utf8');
                    const payload = Buffer.concat([discovery.token, nlBuf]);
                    discovery.token.fill(0);
                    socket.write(payload, () => {
                        payload.fill(0);
                    });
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
    } finally {
        // Defense-in-depth: whatever happened above, the token must not linger.
        try { discovery.token.fill(0); } catch { /* ignore */ }
    }
}

/** Quick connected/version probe. Token is zeroed before this returns. */
export async function bridgeDiscovery(): Promise<BridgeDiscovery> {
    const d = await readDiscovery();
    try {
        return { pipe: d.pipe, api_version: d.api_version, build: d.build };
    } finally {
        try { d.token.fill(0); } catch { /* ignore */ }
    }
}
