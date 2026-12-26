import { basename } from 'node:path';
import type { LegacyMap } from './legacyMap.js';

export interface ManifestHeader {
    name: string;
    api: number;
    permissions: string[];
}

export interface HeaderInjection {
    inserted: boolean;
    header: ManifestHeader;
    newSource: string;
    alreadyHasName: boolean;
    alreadyHasApi: boolean;
}

const HEADER_SCAN_LINES = 20;

export function hasHeaderTag(src: string, tag: string): boolean {
    const lines = src.split(/\r?\n/, HEADER_SCAN_LINES);
    const re = new RegExp(`^\\s*--\\s*@?${tag}\\b`, 'i');
    return lines.some((line) => re.test(line));
}

export function deriveName(src: string, filePath: string | undefined): string {
    if (filePath) {
        const base = basename(filePath).replace(/\.[^.]+$/, '');
        if (base) return base;
    }
    const m = src.match(/^\s*local\s+([A-Za-z_][A-Za-z0-9_]*)\b/m);
    if (m && m[1]) return m[1];
    return 'untitled';
}

export function inferCapabilities(src: string, map: LegacyMap): string[] {
    const caps = new Set<string>();
    for (const rule of map.cap_rules) {
        const re = new RegExp(rule.pattern);
        if (re.test(src)) caps.add(rule.capability);
    }
    return [...caps].sort();
}

export function ensureHeader(src: string, filePath: string | undefined, map: LegacyMap): HeaderInjection {
    const alreadyHasName = hasHeaderTag(src, 'name');
    const alreadyHasApi = hasHeaderTag(src, 'api');
    const header: ManifestHeader = {
        name: deriveName(src, filePath),
        api: 2,
        permissions: inferCapabilities(src, map),
    };
    if (alreadyHasName && alreadyHasApi) {
        return { inserted: false, header, newSource: src, alreadyHasName, alreadyHasApi };
    }
    const lines: string[] = [];
    if (!alreadyHasName) lines.push(`-- @name ${header.name}`);
    if (!alreadyHasApi) lines.push(`-- @api 2`);
    if (header.permissions.length > 0) lines.push(`-- @permission ${header.permissions.join(', ')}`);
    const prefix = lines.join('\n') + '\n';
    return { inserted: true, header, newSource: prefix + src, alreadyHasName, alreadyHasApi };
}
