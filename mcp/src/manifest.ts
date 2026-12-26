import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

export interface ManifestFunction { name: string; params: { name: string; type: string; optional?: boolean }[]; returns: { name?: string; type: string }[]; description?: string; deprecated?: string | null; since?: string | number }
export interface ManifestNamespace { name: string; description?: string; functions: ManifestFunction[] }
export interface Manifest { api_version: number | string; namespaces: ManifestNamespace[]; guides?: { id: string; title: string; markdown: string }[]; legacy?: { old: string; new: string; note?: string }[] }

let cached: { path: string; manifest: Manifest } | null = null;

export function loadManifest(pathHint?: string): Manifest {
    const path = resolve(pathHint ?? process.env.LUA_MANIFEST ?? './lua_api.json');
    if (cached && cached.path === path) return cached.manifest;
    const manifest = JSON.parse(readFileSync(path, 'utf8')) as Manifest;
    cached = { path, manifest };
    return manifest;
}
