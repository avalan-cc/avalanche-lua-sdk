import { basename } from 'node:path';
import type { LegacyMap } from './legacyMap.js';
import { scanSpans } from './transform.js';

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
    const re = new RegExp(`^\\s*--@${tag}\\b`);
    return lines.some((line) => re.test(line));
}

// The engine reads only `--@key`; `-- @key` and `--@Key` are plain comments to it.
export function normalizeHeaderTags(src: string): string {
    const lines = src.split('\n');
    const end = Math.min(lines.length, HEADER_SCAN_LINES);
    for (let i = 0; i < end; i++) {
        lines[i] = lines[i]!.replace(
            /^(\s*)--\s*@(name|version|api|permission|hero|author|description)\b/i,
            (_m, indent: string, key: string) => `${indent}--@${key.toLowerCase()}`,
        );
    }
    return lines.join('\n');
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
    const spans = scanSpans(src);
    for (const rule of map.cap_rules) {
        const re = new RegExp(rule.pattern);
        for (const sp of spans) {
            if (sp.kind !== 'code') continue;
            const chunk = src.slice(sp.start, sp.end);
            if (re.test(chunk)) {
                caps.add(rule.capability);
                break;
            }
        }
    }
    return [...caps].sort();
}

export function ensureHeader(original: string, filePath: string | undefined, map: LegacyMap): HeaderInjection {
    const src = normalizeHeaderTags(original);
    const alreadyHasName = hasHeaderTag(src, 'name');
    const alreadyHasApi = hasHeaderTag(src, 'api');
    const alreadyHasPermission = hasHeaderTag(src, 'permission');
    const header: ManifestHeader = {
        name: deriveName(src, filePath),
        api: 2,
        permissions: inferCapabilities(src, map),
    };

    let out = src;
    let changed = src !== original;

    if (alreadyHasApi) {
        const apiV1Re = /^\s*--@api\s+1\b[^\n]*/m;
        if (apiV1Re.test(out)) {
            out = out.replace(apiV1Re, '--@api 2');
            changed = true;
        }
    }

    const lines: string[] = [];
    if (!alreadyHasName) lines.push(`--@name ${header.name}`);
    if (!alreadyHasApi) lines.push(`--@api 2`);
    if (!alreadyHasPermission && header.permissions.length > 0) {
        lines.push(`--@permission ${header.permissions.join(', ')}`);
    }

    if (lines.length > 0) {
        const prefix = lines.join('\n') + '\n';
        out = prefix + out;
        changed = true;
    }

    return { inserted: changed, header, newSource: out, alreadyHasName, alreadyHasApi };
}
