import { z } from 'zod';
import { iterFunctions, loadManifest } from '../manifest.js';
import { scoreMatch } from '../fuzzy.js';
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
