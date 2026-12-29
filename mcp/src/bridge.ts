import { promises as fsp } from 'node:fs';
import net from 'node:net';
import os from 'node:os';
import path from 'node:path';
import type { z } from 'zod';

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

/** The connected game build does not serve this operation. */
export class BridgeUnavailableError extends BridgeError {
    constructor(message: string, cause?: unknown) {
        super(message, cause);
        this.name = 'BridgeUnavailableError';
    }
}

/** No game is serving the bridge: not running, or Developer Mode is off. */
export class BridgeNotConnectedError extends BridgeError {
    constructor(message: string) {
        super(message);
        this.name = 'BridgeNotConnectedError';
    }
}

/** The game accepted the connection but sent no reply within the timeout. */
export class BridgeTimeoutError extends BridgeError {
    constructor(public readonly op: string, public readonly timeoutMs: number) {
        super(`bridge command "${op}" got no reply within ${timeoutMs}ms (the game only answers while it is rendering frames)`);
        this.name = 'BridgeTimeoutError';
    }
}

/** The game ran the command and answered ok=false. */
export class BridgeCommandError extends BridgeError {
    constructor(public readonly op: string, reason: string) {
        super(`bridge command "${op}" failed: ${reason}`);
        this.name = 'BridgeCommandError';
    }
}

/** The game answered ok=true with a payload that does not match the op's contract. */
export class BridgeProtocolError extends BridgeError {
    constructor(public readonly op: string, detail: string) {
        super(`bridge command "${op}" returned an unexpected payload: ${detail}`);
        this.name = 'BridgeProtocolError';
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
        throw new BridgeNotConnectedError('not connected: the game is not running or Developer Mode is off (Settings > Developer Mode)');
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
    // Token is RFC 4648 base64 in the discovery file; the DLL's pipe server
    // expects the 32 raw bytes it decodes to (see Pipe.hpp wire format).
    const token = Buffer.from(d.token, 'base64');
    if (token.length !== 32) {
        throw new BridgeError(`bridge discovery: token must decode to 32 bytes, got ${token.length}`);
    }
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

/** The name the game shows for this client in its Developer Mode panel. */
let clientName = 'MCP';

/** The game keeps letters, digits, space, '.', '-' and '_', and at most 31 characters. */
export function setClientName(name: string | undefined): void {
    const kept = (name ?? '').replace(/[^A-Za-z0-9 ._-]/g, '').slice(0, 31).trim();
    if (kept) clientName = kept;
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

/** One request per connection: the session token, one request frame, one reply frame. */
export async function bridgeCall(request: BridgeRequest, perCallTimeoutMs?: number): Promise<BridgeResponse> {
    if (process.platform !== 'win32') {
        throw new BridgeNotConnectedError('not connected: the live bridge only exists on Windows (platform=' + process.platform + ')');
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
                reject(new BridgeTimeoutError(request.op, socketTimeoutMs));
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
            socket.on('error', e => {
                const code = (e as NodeJS.ErrnoException).code;
                if (code === 'ENOENT') {
                    done(new BridgeNotConnectedError('not connected: the game that wrote the discovery file is gone (restart it and turn Developer Mode on)'));
                    return;
                }
                done(new BridgeError(`bridge socket error: ${(e as Error).message}`, e));
            });
            socket.on('connect', () => {
                try {
                    // 1) Cookie: 32 raw bytes, no delimiter (Pipe.hpp wire format).
                    socket.write(discovery.token, () => { discovery.token.fill(0); });

                    // 2) Request frame: [u32_le len][u32_le op_len][op][args]
                    //    len counts everything after itself (= 4 + op_len + args_len).
                    const opBuf = Buffer.from(request.op, 'utf8');
                    const argsBuf = Buffer.from(JSON.stringify({ ...(request.args ?? {}), _client: clientName }), 'utf8');
                    const len = 4 + opBuf.length + argsBuf.length;
                    const header = Buffer.alloc(8);
                    header.writeUInt32LE(len, 0);
                    header.writeUInt32LE(opBuf.length, 4);
                    socket.write(Buffer.concat([header, opBuf, argsBuf]));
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
                // Reply frame: [u32_le len][body bytes].
                const joined = Buffer.concat(chunks);
                if (joined.length < 4) return;
                const bodyLen = joined.readUInt32LE(0);
                if (joined.length < 4 + bodyLen) return;
                const body = joined.subarray(4, 4 + bodyLen).toString('utf8');
                try {
                    const parsed = JSON.parse(body) as BridgeResponse & { err?: string };
                    // DLL emits {"err":"..."} on failure, {"ok":true,...} on success.
                    if (typeof parsed.err === 'string') {
                        done(null, { ok: false, error: parsed.err } as BridgeResponse);
                        return;
                    }
                    if (typeof parsed.ok !== 'boolean') parsed.ok = true;
                    done(null, parsed);
                } catch (e) {
                    done(new BridgeError('bridge response is not valid JSON', e));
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

/** Default wait for one command's reply in ms (`AVL_BRIDGE_COMMAND_TIMEOUT_MS`, else 10 000). */
export const COMMAND_TIMEOUT = ((): number => {
    const raw = Number(process.env.AVL_BRIDGE_COMMAND_TIMEOUT_MS);
    return Number.isInteger(raw) && raw >= 100 && raw <= 120_000 ? raw : 10_000;
})();

const UNSERVED = new Set(['unknown_op', 'unimplemented']);

/**
 * Send one command to the game and return its `data`.
 *
 * Resolves only when the game answers ok=true. Every other outcome rejects with
 * a typed `BridgeError` subclass: no game, an operation this game build does not
 * serve, rate limit, timeout, or the game answering ok=false.
 */
export async function queueCall(request: BridgeRequest, timeoutMs: number = COMMAND_TIMEOUT): Promise<unknown> {
    const response = await bridgeCall(request, timeoutMs);
    if (response.ok) return response.data;
    const reason = response.error ?? 'the game answered ok=false with no error text';
    if (UNSERVED.has(reason)) {
        throw new BridgeUnavailableError(`"${request.op}" is not served by the connected game build`);
    }
    throw new BridgeCommandError(request.op, reason);
}

/** `queueCall`, then check the payload against the op's contract. */
export async function queueCallParsed<S extends z.ZodTypeAny>(
    request: BridgeRequest,
    schema: S,
    timeoutMs?: number,
): Promise<z.infer<S>> {
    const data = await queueCall(request, timeoutMs);
    const parsed = schema.safeParse(data);
    if (!parsed.success) {
        const detail = parsed.error.issues.map(i => `${i.path.join('.') || '<root>'}: ${i.message}`).join('; ');
        throw new BridgeProtocolError(request.op, detail);
    }
    return parsed.data;
}

/** Run a Lua snippet in the game's scratch sandbox and return the values it returned. */
export async function luaCall(source: string, op: string): Promise<unknown[]> {
    const response = await bridgeCall({ op: 'lua.run', args: { source, scope: 'scratch', timeout_ms: 250 } }, COMMAND_TIMEOUT);
    if (!response.ok) throw new BridgeCommandError(op, response.error ?? 'the snippet failed');
    const results = (response.data as { results?: unknown } | undefined)?.results;
    if (!Array.isArray(results)) throw new BridgeProtocolError(op, 'lua.run returned no results array');
    return results;
}
