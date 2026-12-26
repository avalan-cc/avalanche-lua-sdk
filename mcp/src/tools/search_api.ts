import { z } from 'zod';
import { iterFunctions, loadManifest } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_search_api';
export const description = 'Fuzzy-search Avalanche Lua API functions by name or description. Returns a ranked, paginated list stamped with the manifest api_version.';
export const readOnly = true;

export const inputShape = {
    query: z.string().min(1).describe('Search text, matched against namespace.function names and descriptions.'),
    limit: z.number().int().min(1).max(200).optional().describe('Max hits to return. Default 20.'),
    offset: z.number().int().min(0).optional().describe('Zero-based offset for pagination.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

function scoreMatch(hayName: string, hayDesc: string, needle: string): number {
    const n = needle.toLowerCase();
    const nm = hayName.toLowerCase();
    const dd = hayDesc.toLowerCase();
    let s = 0;
    if (nm === n) s += 1000;
    if (nm.startsWith(n)) s += 200;
    const idxName = nm.indexOf(n);
    if (idxName >= 0) s += 100 - Math.min(idxName, 99);
    const idxDesc = dd.indexOf(n);
    if (idxDesc >= 0) s += 20 - Math.min(Math.floor(idxDesc / 10), 19);
    // Subsequence fallback for truly fuzzy hits.
    if (s === 0) {
        let i = 0;
        for (const ch of nm) { if (ch === n[i]) i++; if (i === n.length) break; }
        if (i === n.length) s = 5;
    }
    return s;
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const manifest = await loadManifest();
    const limit = args.limit ?? 20;
    const offset = args.offset ?? 0;
    const q = args.query.trim();
    const scored: { score: number; namespace: string; name: string; description?: string; signature?: string; deprecated?: string | null }[] = [];
    for (const { namespace, fn } of iterFunctions(manifest)) {
        const full = `${namespace}.${fn.name}`;
        const score = scoreMatch(full, fn.description ?? '', q);
        if (score > 0) {
            scored.push({ score, namespace, name: fn.name, description: fn.description, signature: fn.signature, deprecated: fn.deprecated ?? null });
        }
    }
    scored.sort((a, b) => b.score - a.score);
    const page = scored.slice(offset, offset + limit).map(({ score: _s, ...rest }) => rest);
    return {
        api_version: manifest.api_version,
        query: q,
        total: scored.length,
        offset,
        limit,
        results: page,
    };
}
