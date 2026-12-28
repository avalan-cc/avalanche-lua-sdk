import { createHash, randomUUID, timingSafeEqual } from 'node:crypto';
import { promises as fsp } from 'node:fs';
import http from 'node:http';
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

/** The queue bridge is switched off, misconfigured, or its listener could not bind. */
export class BridgeUnavailableError extends BridgeError {
    constructor(message: string, cause?: unknown) {
        super(message, cause);
        this.name = 'BridgeUnavailableError';
    }
}

/** The queue bridge is listening but no game is polling it. */
export class BridgeNotConnectedError extends BridgeError {
    constructor(message: string) {
        super(message);
        this.name = 'BridgeNotConnectedError';
    }
}

/** A queued command got no result from the game within its timeout. */
export class BridgeTimeoutError extends BridgeError {
    constructor(public readonly op: string, public readonly timeoutMs: number, public readonly delivered: boolean) {
        super(
            `bridge command "${op}" timed out after ${timeoutMs}ms `
            + (delivered ? '(the game picked it up but posted no result)' : '(the game never picked it up)'),
        );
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
                    // 1) Cookie: 32 raw bytes, no delimiter (Pipe.hpp wire format).
                    socket.write(discovery.token, () => { discovery.token.fill(0); });

                    // 2) Request frame: [u32_le len][u32_le op_len][op][args]
                    //    len counts everything after itself (= 4 + op_len + args_len).
                    const opBuf = Buffer.from(request.op, 'utf8');
                    const argsBuf = Buffer.from(JSON.stringify(request.args ?? {}), 'utf8');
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

// ---------------------------------------------------------------------------
// Queue + poll bridge
//
// Commands wait in a queue inside this process. The game polls for them over
// loopback HTTP from its frame callback and posts each result back:
//
//   GET  /v1/poll    -> 200 { "commands": [ { "id", "op", "args", "timeout_ms" } ] }
//   POST /v1/result  <- { "id", "ok", "data"?, "error"? }
//
// Every request must carry `Authorization: Bearer <token>` with the session
// token the game wrote to the discovery file, a loopback Host header, and no
// Origin header, so a web page or another local user cannot drain the queue
// or forge a result.
// ---------------------------------------------------------------------------

export const DEFAULT_BRIDGE_PORT = 9477;
const DEFAULT_COMMAND_TIMEOUT_MS = 10_000;
const MIN_COMMAND_TIMEOUT_MS = 100;
const MAX_COMMAND_TIMEOUT_MS = 120_000;
const POLL_STALE_MS = 3_000;
const MAX_QUEUED_COMMANDS = 256;
const MAX_COMMANDS_PER_POLL = 16;
const TOKEN_DIGEST_TTL_MS = 2_000;

/**
 * The game build does not ship the HTTP poller yet, so the queue bridge is
 * off unless `AVL_BRIDGE_HTTP=1` opts in. While it is false every queue-backed
 * tool raises `BridgeUnavailableError` and no port is opened.
 */
export const BRIDGE_AVAILABLE = process.env.AVL_BRIDGE_HTTP === '1';

function envInt(name: string, fallback: number, min: number, max: number): number {
    const raw = process.env[name];
    if (raw === undefined || raw === '') return fallback;
    const value = Number(raw);
    if (!Number.isInteger(value) || value < min || value > max) {
        throw new BridgeUnavailableError(`${name}="${raw}" is not an integer in ${min}..${max}`);
    }
    return value;
}

/** Default per-command timeout in ms (`AVL_BRIDGE_COMMAND_TIMEOUT_MS`, else 10 000). */
export const COMMAND_TIMEOUT = ((): number => {
    try {
        return envInt('AVL_BRIDGE_COMMAND_TIMEOUT_MS', DEFAULT_COMMAND_TIMEOUT_MS, MIN_COMMAND_TIMEOUT_MS, MAX_COMMAND_TIMEOUT_MS);
    } catch {
        return DEFAULT_COMMAND_TIMEOUT_MS;
    }
})();

interface QueuedCommand {
    id: string;
    op: string;
    args: Record<string, unknown>;
    timeoutMs: number;
    delivered: boolean;
    settle(response: BridgeResponse): void;
}

const queued = new Map<string, QueuedCommand>();
let listener: http.Server | null = null;
let listenerPort = 0;
let listenerUp = false;
let listenerError: string | null = null;
let lastPollAt = 0;
let tokenDigest: { digest: Buffer; readAt: number } | null = null;

function sha256(data: Buffer | string): Buffer {
    return createHash('sha256').update(data).digest();
}

async function currentTokenDigest(): Promise<Buffer | null> {
    const now = Date.now();
    if (tokenDigest && now - tokenDigest.readAt < TOKEN_DIGEST_TTL_MS) return tokenDigest.digest;
    let discovery: DiscoveryInternal;
    try {
        discovery = await readDiscovery();
    } catch {
        tokenDigest = null;
        return null;
    }
    const digest = sha256(discovery.token);
    discovery.token.fill(0);
    tokenDigest = { digest, readAt: now };
    return digest;
}

async function isAuthorized(req: http.IncomingMessage): Promise<boolean> {
    const header = req.headers.authorization;
    if (typeof header !== 'string' || !header.startsWith('Bearer ')) return false;
    const expected = await currentTokenDigest();
    if (!expected) return false;
    return timingSafeEqual(sha256(header.slice('Bearer '.length)), expected);
}

function isLoopbackHost(req: http.IncomingMessage): boolean {
    const host = req.headers.host;
    return host === `127.0.0.1:${listenerPort}` || host === `localhost:${listenerPort}`;
}

function sendJson(res: http.ServerResponse, status: number, body: unknown): void {
    const text = JSON.stringify(body);
    res.writeHead(status, { 'content-type': 'application/json', 'content-length': Buffer.byteLength(text) });
    res.end(text);
}

function readBody(req: http.IncomingMessage): Promise<string> {
    return new Promise((resolve, reject) => {
        const chunks: Buffer[] = [];
        let total = 0;
        req.on('data', (chunk: Buffer) => {
            total += chunk.length;
            if (total > MAX_PIPE_RESPONSE_BYTES) {
                reject(new BridgeError('result body exceeds size cap (8 MiB)'));
                req.destroy();
                return;
            }
            chunks.push(chunk);
        });
        req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
        req.on('error', reject);
    });
}

function handlePoll(res: http.ServerResponse): void {
    lastPollAt = Date.now();
    const commands: { id: string; op: string; args: Record<string, unknown>; timeout_ms: number }[] = [];
    for (const command of queued.values()) {
        if (command.delivered) continue;
        command.delivered = true;
        commands.push({ id: command.id, op: command.op, args: command.args, timeout_ms: command.timeoutMs });
        if (commands.length >= MAX_COMMANDS_PER_POLL) break;
    }
    sendJson(res, 200, { commands });
}

async function handleResult(req: http.IncomingMessage, res: http.ServerResponse): Promise<void> {
    let parsed: unknown;
    try {
        parsed = JSON.parse(await readBody(req));
    } catch {
        sendJson(res, 400, { error: 'body is not valid JSON or is too large' });
        return;
    }
    const body = parsed as { id?: unknown; ok?: unknown; data?: unknown; error?: unknown } | null;
    if (!body || typeof body !== 'object' || typeof body.id !== 'string' || typeof body.ok !== 'boolean') {
        sendJson(res, 400, { error: 'result needs a string "id" and a boolean "ok"' });
        return;
    }
    const command = queued.get(body.id);
    if (!command) {
        sendJson(res, 404, { error: 'unknown or expired command id' });
        return;
    }
    command.settle({
        ok: body.ok,
        data: body.data,
        error: typeof body.error === 'string' ? body.error : undefined,
    });
    sendJson(res, 200, { ok: true });
}

async function handleRequest(req: http.IncomingMessage, res: http.ServerResponse): Promise<void> {
    if (!isLoopbackHost(req) || req.headers.origin !== undefined) {
        sendJson(res, 403, { error: 'forbidden' });
        return;
    }
    if (!(await isAuthorized(req))) {
        sendJson(res, 401, { error: 'unauthorized' });
        return;
    }
    if (req.method === 'GET' && req.url === '/v1/poll') {
        handlePoll(res);
        return;
    }
    if (req.method === 'POST' && req.url === '/v1/result') {
        await handleResult(req, res);
        return;
    }
    sendJson(res, 404, { error: 'not found' });
}

/**
 * Bind the loopback poll endpoint. Does nothing while `BRIDGE_AVAILABLE` is
 * false. Safe to call more than once; a bind failure is kept and reported by
 * the next `queueCall` instead of crashing the server.
 */
export function startBridgeListener(): void {
    if (!BRIDGE_AVAILABLE || listener) return;
    try {
        listenerPort = envInt('AVL_BRIDGE_PORT', DEFAULT_BRIDGE_PORT, 1024, 65535);
    } catch (err) {
        listenerError = (err as Error).message;
        return;
    }
    const server = http.createServer((req, res) => {
        handleRequest(req, res).catch(() => {
            if (!res.headersSent) sendJson(res, 500, { error: 'internal error' });
            else res.end();
        });
    });
    server.on('error', err => {
        listenerUp = false;
        listenerError = `cannot listen on 127.0.0.1:${listenerPort}: ${err.message}`;
    });
    server.on('listening', () => {
        listenerUp = true;
        listenerError = null;
    });
    server.listen(listenerPort, '127.0.0.1');
    server.unref();
    listener = server;
}

/** Testing hook: close the listener and fail everything still queued. */
export async function _stopBridgeListenerForTest(): Promise<void> {
    for (const command of [...queued.values()]) {
        command.settle({ ok: false, error: 'bridge listener stopped' });
    }
    const server = listener;
    listener = null;
    listenerUp = false;
    listenerError = null;
    lastPollAt = 0;
    tokenDigest = null;
    if (server) await new Promise<void>(resolve => server.close(() => resolve()));
}

export interface BridgeQueueStatus {
    available: boolean;
    listening: boolean;
    port: number | null;
    connected: boolean;
    queued: number;
    last_poll_ms_ago: number | null;
    error: string | null;
}

export function bridgeQueueStatus(): BridgeQueueStatus {
    const now = Date.now();
    return {
        available: BRIDGE_AVAILABLE,
        listening: listenerUp,
        port: listener ? listenerPort : null,
        connected: listenerUp && lastPollAt > 0 && now - lastPollAt <= POLL_STALE_MS,
        queued: queued.size,
        last_poll_ms_ago: lastPollAt > 0 ? now - lastPollAt : null,
        error: listenerError,
    };
}

/**
 * Queue one command for the game and wait for its result.
 *
 * Resolves with the result's `data` only when the game answers ok=true. Every
 * other outcome rejects with a typed `BridgeError` subclass: bridge switched
 * off or not bound, no game polling, queue full, rate limit, timeout, or the
 * game answering ok=false.
 */
export async function queueCall(request: BridgeRequest, timeoutMs: number = COMMAND_TIMEOUT): Promise<unknown> {
    if (!BRIDGE_AVAILABLE) {
        throw new BridgeUnavailableError(
            `bridge unavailable: "${request.op}" needs the queue bridge, which is off because the game build does not poll it yet. `
            + `Set AVL_BRIDGE_HTTP=1 once the game polls http://127.0.0.1:${DEFAULT_BRIDGE_PORT}/v1/poll.`,
        );
    }
    startBridgeListener();
    if (listenerError) throw new BridgeUnavailableError(`bridge unavailable: ${listenerError}`);
    if (!limiterFor(request.op).tryTake()) {
        throw new BridgeError(`rate limit exceeded for op "${request.op}" (20 req/s)`);
    }
    if (!bridgeQueueStatus().connected) {
        throw new BridgeNotConnectedError(
            `not connected: no game has polled 127.0.0.1:${listenerPort} in the last ${POLL_STALE_MS}ms `
            + '(game not running, Developer Mode off, or live bridge disabled)',
        );
    }
    if (queued.size >= MAX_QUEUED_COMMANDS) {
        throw new BridgeError(`bridge queue is full (${MAX_QUEUED_COMMANDS} commands waiting)`);
    }

    const id = randomUUID();
    const response = await new Promise<BridgeResponse>((resolve, reject) => {
        const command: QueuedCommand = {
            id,
            op: request.op,
            args: request.args ?? {},
            timeoutMs,
            delivered: false,
            settle(value) {
                clearTimeout(timer);
                queued.delete(id);
                resolve(value);
            },
        };
        const timer = setTimeout(() => {
            queued.delete(id);
            reject(new BridgeTimeoutError(request.op, timeoutMs, command.delivered));
        }, timeoutMs);
        queued.set(id, command);
    });
    if (!response.ok) {
        throw new BridgeCommandError(request.op, response.error ?? 'the game answered ok=false with no error text');
    }
    return response.data;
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
