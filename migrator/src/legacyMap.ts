import { readFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

export interface NamespaceRename { old: string; new: string }
export interface ChannelSetter { old: string; event: string; handle: string; unset?: string }
export interface UiRename { old: string; new: string }
export interface CapRule { pattern: string; capability: string }

export interface LegacyMap {
    version: number;
    generated_from?: string;
    namespaces: NamespaceRename[];
    channel_setters: ChannelSetter[];
    ui_renames: UiRename[];
    cap_rules: CapRule[];
}

let cached: { path: string; map: LegacyMap } | null = null;

function defaultPath(): string {
    const here = dirname(fileURLToPath(import.meta.url));
    return resolve(here, '..', 'data', 'legacy_map.json');
}

export function loadLegacyMap(pathHint?: string): LegacyMap {
    const path = resolve(pathHint ?? process.env.AVL_LEGACY_MAP ?? defaultPath());
    if (cached && cached.path === path) return cached.map;
    const map = JSON.parse(readFileSync(path, 'utf8')) as LegacyMap;
    cached = { path, map };
    return map;
}

export function escapeRegex(s: string): string {
    return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}
