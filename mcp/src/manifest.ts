import { promises as fsp } from 'node:fs';
import { existsSync } from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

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

/** Top-level API manifest schema. */
export interface Manifest {
    api_version: string | number;
    build?: string;
    generated_at?: string;
    namespaces: ManifestNamespace[];
    guides?: ManifestGuide[];
    legacy?: ManifestLegacy[];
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
