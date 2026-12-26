import { z } from 'zod';
import { loadManifest } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_migrate_script';
export const description = 'Rewrite legacy API names in a Lua source string using the manifest legacy table. Returns the migrated source and a change log; word-boundary aware so it never rewrites substrings inside identifiers.';
export const readOnly = true;

export const inputShape = {
    source: z.string().min(1).max(1 * 1024 * 1024).describe('Raw Lua source text. Max 1 MiB.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

function escapeRe(s: string): string {
    return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const manifest = await loadManifest();
    let migrated = args.source;
    const replacements: { old: string; new: string; count: number; note?: string }[] = [];
    for (const entry of manifest.legacy ?? []) {
        if (!entry.old || !entry.new) continue;
        // Match the full dotted path as a token; don't rewrite inside longer identifiers.
        const re = new RegExp(`(?<![A-Za-z0-9_])${escapeRe(entry.old)}(?![A-Za-z0-9_])`, 'g');
        let count = 0;
        migrated = migrated.replace(re, () => { count++; return entry.new; });
        if (count > 0) replacements.push({ old: entry.old, new: entry.new, count, note: entry.note });
    }
    return {
        api_version: manifest.api_version,
        changed: replacements.length > 0,
        migrated,
        replacements,
    };
}
