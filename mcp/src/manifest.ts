import { promises as fsp } from 'node:fs';
import { existsSync } from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';

/** One function entry in the API manifest. */
export interface ManifestFunction {
    name: string;
    description?: string;
    signature?: string;
    params?: { name: string; type: string; default?: unknown; optional?: boolean; description?: string }[];
    returns?: { name?: string; type: string; description?: string }[];
    since?: string | number;
    deprecated?: string | null;
    capability?: string;
    example?: string;
    cost?: string;
    legacy_names?: string[];
}

/** One namespace of functions. */
export interface ManifestNamespace {
    name: string;
    description?: string;
    functions: ManifestFunction[];
}

/** One guide/doc entry. */
export interface ManifestGuide {
    id: string;
    title: string;
    markdown: string;
    tags?: string[];
}

/** Legacy-name migration entry. */
export interface ManifestLegacy {
    old: string;
    new: string;
    note?: string;
}

export type SchemaFieldKind = 'value' | 'nested' | 'pointer' | 'enum' | 'array' | 'bitfield';

/** One field of a game schema class. */
export interface ManifestSchemaField {
    name: string;
    type: string;
    kind?: SchemaFieldKind;
}

/** One game schema class with its direct parent. */
export interface ManifestSchemaClass {
    name: string;
    parent?: string | null;
    fields: ManifestSchemaField[];
}

/** One game schema enum. */
export interface ManifestSchemaEnum {
    name: string;
    values: { name: string; value: number }[];
}

/** Game schema section: the same shape in the manifest and in `data/dump.json`. */
export interface ManifestSchema {
    classes?: ManifestSchemaClass[];
    enums?: ManifestSchemaEnum[];
}

/** Top-level API manifest schema. */
export interface Manifest {
    api_version: string | number;
    build?: string;
    generated_at?: string;
    namespaces: ManifestNamespace[];
    guides?: ManifestGuide[];
    legacy?: ManifestLegacy[];
    schema?: ManifestSchema;
}

const DEFAULT_CDN = 'https://cdn.avalanche-cc.example/api/latest/manifest.json';
const CACHE_TTL_MS = 24 * 60 * 60 * 1000;

let inMemory: { manifest: Manifest; fetchedAt: number } | null = null;
let warnedPlaceholder = false;

function cacheDir(): string {
    const base = process.env.LOCALAPPDATA ?? path.join(os.homedir(), 'AppData', 'Local');
    return path.join(base, 'Avalanche', 'mcp-cache');
}

/**
 * Accept an `AVL_MANIFEST*` env-var path only when it resolves under
 * `%LOCALAPPDATA%` or when `AVL_MCP_DEV=1` is explicitly set. Otherwise the
 * env var is ignored so a hostile launcher env cannot turn this into an
 * arbitrary-file-read primitive on the published package.
 */
function isAllowedManifestPath(p: string): boolean {
    if (process.env.AVL_MCP_DEV === '1') return true;
    const localAppData = process.env.LOCALAPPDATA;
    if (!localAppData) return false;
    const resolved = path.resolve(p);
    const base = path.resolve(localAppData);
    const rel = path.relative(base, resolved);
    if (!rel) return true;
    return !rel.startsWith('..') && !path.isAbsolute(rel);
}

function cachePath(): string {
    return path.join(cacheDir(), 'api-manifest.json');
}

function snapshotPath(): string {
    const here = path.dirname(fileURLToPath(import.meta.url));
    return path.join(here, '..', 'snapshot', 'manifest.json');
}

async function readJson(filePath: string): Promise<Manifest | null> {
    try {
        const text = await fsp.readFile(filePath, 'utf8');
        return JSON.parse(text) as Manifest;
    } catch {
        return null;
    }
}

async function writeCache(manifest: Manifest): Promise<void> {
    try {
        await fsp.mkdir(cacheDir(), { recursive: true });
        await fsp.writeFile(cachePath(), JSON.stringify(manifest), 'utf8');
    } catch {
        // cache is best-effort
    }
}

async function fetchFromCdn(url: string, timeoutMs = 5000): Promise<Manifest | null> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
        const res = await fetch(url, { signal: controller.signal });
        if (!res.ok) return null;
        const body = await res.json();
        if (body && typeof body === 'object' && 'namespaces' in body) return body as Manifest;
        return null;
    } catch {
        return null;
    } finally {
        clearTimeout(timer);
    }
}

function emptyManifest(): Manifest {
    return { api_version: 'unknown', namespaces: [], guides: [], legacy: [] };
}

/**
 * Load the manifest. Order:
 *   1. In-memory cache if within TTL.
 *   2. `AVL_MANIFEST` env pointing at a local file (dev override).
 *   3. On-disk 24h cache under %LOCALAPPDATA%\Avalanche\mcp-cache.
 *   4. CDN fetch (URL from `AVL_MANIFEST_URL`, else the placeholder with a single warning).
 *   5. Snapshot bundled at `snapshot/manifest.json`.
 *   6. Empty manifest, so offline tools degrade without crashing.
 */
export async function loadManifest(): Promise<Manifest> {
    const now = Date.now();
    if (inMemory && now - inMemory.fetchedAt < CACHE_TTL_MS) return inMemory.manifest;

    const envLocal = process.env.AVL_MANIFEST;
    if (envLocal && isAllowedManifestPath(envLocal)) {
        const m = await readJson(path.resolve(envLocal));
        if (m) {
            inMemory = { manifest: m, fetchedAt: now };
            return m;
        }
    }

    const cached = await readJson(cachePath());
    if (cached) {
        try {
            const stat = await fsp.stat(cachePath());
            if (now - stat.mtimeMs < CACHE_TTL_MS) {
                inMemory = { manifest: cached, fetchedAt: stat.mtimeMs };
                return cached;
            }
        } catch {
            // stat failed; treat cache as stale
        }
    }

    const url = process.env.AVL_MANIFEST_URL ?? DEFAULT_CDN;
    if (!process.env.AVL_MANIFEST_URL && !warnedPlaceholder) {
        warnedPlaceholder = true;
        console.error(`[avl-mcp] AVL_MANIFEST_URL not set; using placeholder CDN ${DEFAULT_CDN} — update it.`);
    }
    const remote = await fetchFromCdn(url);
    if (remote) {
        await writeCache(remote);
        inMemory = { manifest: remote, fetchedAt: now };
        return remote;
    }

    if (cached) {
        inMemory = { manifest: cached, fetchedAt: now };
        return cached;
    }

    const snap = await readJson(snapshotPath());
    if (snap) {
        inMemory = { manifest: snap, fetchedAt: now };
        return snap;
    }

    // Also tolerate a definitions file in the sibling definitions/ workspace during dev.
    const envFallback = process.env.AVL_MANIFEST_FALLBACK;
    if (envFallback && isAllowedManifestPath(envFallback)) {
        const fb = await readJson(path.resolve(envFallback));
        if (fb) {
            inMemory = { manifest: fb, fetchedAt: now };
            return fb;
        }
    }

    const empty = emptyManifest();
    inMemory = { manifest: empty, fetchedAt: now };
    return empty;
}

/** Testing hook — drops the in-memory cache. */
export function _resetManifestCacheForTest(): void {
    inMemory = null;
    warnedPlaceholder = false;
}

/** Thin helper so callers always stamp `api_version` on their result. */
export async function withApiVersion<T extends object>(result: T): Promise<T & { api_version: string | number }> {
    const m = await loadManifest();
    return { ...result, api_version: m.api_version };
}

/** Enumerates every function with its namespace, for the search tool. */
export function* iterFunctions(manifest: Manifest): IterableIterator<{ namespace: string; fn: ManifestFunction }> {
    for (const ns of manifest.namespaces) {
        for (const fn of ns.functions) yield { namespace: ns.name, fn };
    }
}

/** Find a `namespace.function` entry. */
export function findFunction(manifest: Manifest, qualified: string): { namespace: string; fn: ManifestFunction } | null {
    const dot = qualified.indexOf('.');
    if (dot < 0) return null;
    const nsName = qualified.slice(0, dot);
    const fnName = qualified.slice(dot + 1);
    const ns = manifest.namespaces.find(n => n.name === nsName);
    if (!ns) return null;
    const fn = ns.functions.find(f => f.name === fnName);
    return fn ? { namespace: nsName, fn } : null;
}

/** No game schema data in the manifest and no usable dump file. */
export class SchemaDataError extends Error {
    constructor(message: string) {
        super(message);
        this.name = 'SchemaDataError';
    }
}

/** The requested class or enum is not in the loaded schema data. */
export class SchemaLookupError extends Error {
    constructor(message: string) {
        super(message);
        this.name = 'SchemaLookupError';
    }
}

export interface SchemaData {
    source: 'manifest' | 'dump';
    classes: ManifestSchemaClass[];
    enums: ManifestSchemaEnum[];
}

const FIELD_KINDS = ['value', 'nested', 'pointer', 'enum', 'array', 'bitfield'] as const;

const schemaShape = z.object({
    classes: z.array(z.object({
        name: z.string().min(1),
        parent: z.string().min(1).nullable().optional(),
        fields: z.array(z.object({
            name: z.string().min(1),
            type: z.string().min(1),
            kind: z.enum(FIELD_KINDS).optional(),
        })),
    })).optional(),
    enums: z.array(z.object({
        name: z.string().min(1),
        values: z.array(z.object({ name: z.string().min(1), value: z.number() })),
    })).optional(),
});

let dumpCache: { file: string; mtimeMs: number; schema: ManifestSchema } | null = null;

function schemaDumpPath(): string {
    const envDump = process.env.AVL_SCHEMA_DUMP;
    if (envDump && isAllowedManifestPath(envDump)) return path.resolve(envDump);
    const here = path.dirname(fileURLToPath(import.meta.url));
    return path.join(here, '..', 'data', 'dump.json');
}

function parseSchema(raw: unknown, origin: string): ManifestSchema {
    const parsed = schemaShape.safeParse(raw);
    if (!parsed.success) {
        const issue = parsed.error.issues[0];
        throw new SchemaDataError(`${origin} has the wrong shape at ${issue.path.join('.') || '<root>'}: ${issue.message}`);
    }
    return parsed.data;
}

async function readSchemaDump(): Promise<ManifestSchema | null> {
    const file = schemaDumpPath();
    let mtimeMs: number;
    try {
        mtimeMs = (await fsp.stat(file)).mtimeMs;
    } catch {
        return null;
    }
    if (dumpCache && dumpCache.file === file && dumpCache.mtimeMs === mtimeMs) return dumpCache.schema;
    let raw: unknown;
    try {
        raw = JSON.parse(await fsp.readFile(file, 'utf8'));
    } catch (err) {
        throw new SchemaDataError(`schema dump ${file} is not readable JSON: ${(err as Error).message}`);
    }
    const schema = parseSchema(raw, `schema dump ${file}`);
    dumpCache = { file, mtimeMs, schema };
    return schema;
}

function hasSchemaRows(schema: ManifestSchema | null | undefined): schema is ManifestSchema {
    return !!schema && ((schema.classes?.length ?? 0) > 0 || (schema.enums?.length ?? 0) > 0);
}

/**
 * Game schema classes and enums. The manifest's `schema` section wins; when
 * it is absent or empty, `data/dump.json` next to the package (or
 * `AVL_SCHEMA_DUMP`) is used. Throws `SchemaDataError` when neither has rows.
 */
export async function loadSchemaData(): Promise<SchemaData> {
    const manifest = await loadManifest();
    if (hasSchemaRows(manifest.schema)) {
        const schema = parseSchema(manifest.schema, 'manifest "schema" section');
        return { source: 'manifest', classes: schema.classes ?? [], enums: schema.enums ?? [] };
    }
    const dump = await readSchemaDump();
    if (hasSchemaRows(dump)) {
        return { source: 'dump', classes: dump.classes ?? [], enums: dump.enums ?? [] };
    }
    throw new SchemaDataError(
        `no game schema data: manifest ${manifest.api_version} has no "schema" section and ${schemaDumpPath()} is missing or empty`,
    );
}

/** `name`, then each ancestor up to the root. `complete` is false when a named parent is not in the data. */
export function classChain(data: SchemaData, name: string): { chain: ManifestSchemaClass[]; names: string[]; complete: boolean } {
    const byName = new Map(data.classes.map(c => [c.name, c]));
    const chain: ManifestSchemaClass[] = [];
    const names: string[] = [];
    let cursor: string | null | undefined = name;
    while (cursor) {
        if (names.includes(cursor)) throw new SchemaDataError(`schema data has an inheritance cycle at "${cursor}"`);
        names.push(cursor);
        const cls = byName.get(cursor);
        if (!cls) return { chain, names, complete: false };
        chain.push(cls);
        cursor = cls.parent;
    }
    return { chain, names, complete: true };
}

/** A field's kind: the explicit one when the data carries it, else derived from the type text. */
export function fieldKind(data: SchemaData, field: ManifestSchemaField): SchemaFieldKind {
    if (field.kind) return field.kind;
    const type = field.type.trim();
    if (/:\s*\d+$/.test(type)) return 'bitfield';
    if (/\[\d*\]$/.test(type) || /^C(Network)?UtlVector\w*\s*</.test(type)) return 'array';
    if (type.endsWith('*') || /^CHandle\s*</.test(type)) return 'pointer';
    if (data.enums.some(e => e.name === type)) return 'enum';
    if (data.classes.some(c => c.name === type)) return 'nested';
    return 'value';
}

/** Up to `limit` names closest to `wanted`, for "did you mean" text in lookup errors. */
export function closestNames(names: string[], wanted: string, limit = 5): string[] {
    const w = wanted.toLowerCase();
    return names
        .filter(n => n.toLowerCase().includes(w) || w.includes(n.toLowerCase()))
        .sort((a, b) => a.length - b.length)
        .slice(0, limit);
}
