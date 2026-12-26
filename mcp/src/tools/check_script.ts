import { z } from 'zod';
import { findFunction, loadManifest } from '../manifest.js';
import type { Manifest } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_check_script';
export const description = 'Static-check a Lua source string against the cached Avalanche API manifest. No Lua stdlib assumptions: flags unknown "namespace.fn" calls, arity mismatches, use of deprecated functions and legacy-renamed symbols.';
export const readOnly = true;

export const inputShape = {
    source: z.string().min(1).max(512 * 1024).describe('Raw Lua source text to analyse. Max 512 KiB.'),
    limit: z.number().int().min(1).max(500).optional().describe('Max diagnostics to return (default 100).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

interface Diagnostic {
    line: number;
    col: number;
    severity: 'error' | 'warning' | 'info';
    code: string;
    message: string;
}

const CALL_RE = /\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(([^()\n]*)\)/g;

function lineColAt(source: string, index: number): { line: number; col: number } {
    let line = 1;
    let col = 1;
    for (let i = 0; i < index; i++) {
        if (source.charCodeAt(i) === 0x0a) { line++; col = 1; } else { col++; }
    }
    return { line, col };
}

function countArgs(argString: string): number {
    const trimmed = argString.trim();
    if (!trimmed) return 0;
    // crude split that tolerates balanced {} and []
    let depth = 0;
    let count = 1;
    let inStr: string | null = null;
    for (let i = 0; i < trimmed.length; i++) {
        const ch = trimmed[i];
        if (inStr) {
            if (ch === '\\') { i++; continue; }
            if (ch === inStr) inStr = null;
            continue;
        }
        if (ch === '"' || ch === "'") { inStr = ch; continue; }
        if (ch === '{' || ch === '[') depth++;
        else if (ch === '}' || ch === ']') depth--;
        else if (ch === ',' && depth === 0) count++;
    }
    return count;
}

function stripCommentsAndStrings(source: string): string {
    // Replace content so regex passes don't see call-like text inside strings/comments.
    let out = '';
    let i = 0;
    while (i < source.length) {
        const two = source.slice(i, i + 2);
        if (two === '--') {
            // long bracket comment "--[[ ... ]]"
            if (source.slice(i + 2, i + 4) === '[[') {
                const end = source.indexOf(']]', i + 4);
                if (end < 0) { out += ' '.repeat(source.length - i); break; }
                out += ' '.repeat(end + 2 - i);
                i = end + 2;
                continue;
            }
            const nl = source.indexOf('\n', i);
            if (nl < 0) { out += ' '.repeat(source.length - i); break; }
            out += ' '.repeat(nl - i);
            i = nl;
            continue;
        }
        if (two === '[[') {
            const end = source.indexOf(']]', i + 2);
            if (end < 0) { out += ' '.repeat(source.length - i); break; }
            out += ' '.repeat(end + 2 - i);
            i = end + 2;
            continue;
        }
        const ch = source[i];
        if (ch === '"' || ch === "'") {
            out += ' ';
            i++;
            while (i < source.length && source[i] !== ch) {
                if (source[i] === '\\' && i + 1 < source.length) { out += '  '; i += 2; continue; }
                if (source[i] === '\n') { out += '\n'; i++; continue; }
                out += ' '; i++;
            }
            if (i < source.length) { out += ' '; i++; }
            continue;
        }
        out += ch;
        i++;
    }
    return out;
}

function arityBounds(fn: NonNullable<ReturnType<typeof findFunction>>['fn']): { min: number; max: number } {
    const params = fn.params ?? [];
    let min = 0;
    for (const p of params) if (!p.optional && p.default === undefined) min++;
    return { min, max: params.length };
}

function buildLegacyMap(manifest: Manifest): Map<string, string> {
    const map = new Map<string, string>();
    for (const l of manifest.legacy ?? []) {
        if (l.old && l.new) map.set(l.old, l.new);
    }
    return map;
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const manifest = await loadManifest();
    const limit = args.limit ?? 100;
    const stripped = stripCommentsAndStrings(args.source);
    const diagnostics: Diagnostic[] = [];
    const legacy = buildLegacyMap(manifest);

    CALL_RE.lastIndex = 0;
    let match: RegExpExecArray | null;
    while ((match = CALL_RE.exec(stripped)) !== null) {
        if (diagnostics.length >= limit) break;
        const [whole, ns, fnName] = match;
        const qualified = `${ns}.${fnName}`;
        // Use the ORIGINAL source for arg text so strings and table literals count correctly.
        const openIdx = match.index + whole.indexOf('(');
        const closeIdx = match.index + whole.length - 1;
        const argStr = args.source.slice(openIdx + 1, closeIdx);
        const { line, col } = lineColAt(args.source, match.index);
        const hit = findFunction(manifest, qualified);
        if (!hit) {
            if (manifest.namespaces.some(n => n.name === ns)) {
                diagnostics.push({ line, col, severity: 'error', code: 'unknown-function', message: `${qualified}: function not found in namespace "${ns}".` });
            } else if (legacy.has(qualified)) {
                diagnostics.push({ line, col, severity: 'warning', code: 'legacy-name', message: `${qualified} is a legacy name; use ${legacy.get(qualified)} (run avl_migrate_script).` });
            }
            continue;
        }
        if (hit.fn.deprecated) {
            diagnostics.push({ line, col, severity: 'warning', code: 'deprecated', message: `${qualified} is deprecated: ${hit.fn.deprecated}` });
        }
        const { min, max } = arityBounds(hit.fn);
        const given = countArgs(argStr);
        if (given < min || given > max) {
            diagnostics.push({ line, col, severity: 'error', code: 'arity', message: `${qualified} expects ${min === max ? min : `${min}..${max}`} arg(s); got ${given}.` });
        }
    }

    return {
        api_version: manifest.api_version,
        diagnostic_count: diagnostics.length,
        limit,
        diagnostics,
    };
}
