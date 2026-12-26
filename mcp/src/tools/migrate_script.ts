import { z } from 'zod';
import { loadManifest } from '../manifest.js';
export const inputSchema = z.object({ source: z.string() });
export async function run(input: z.infer<typeof inputSchema>) {
    const manifest = loadManifest();
    let migrated = input.source;
    const replacements: Array<{ old: string; new: string; count: number }> = [];
    for (const entry of manifest.legacy ?? []) {
        if (!entry.old) continue;
        const parts = migrated.split(entry.old);
        const count = parts.length - 1;
        if (count === 0) continue;
        migrated = parts.join(entry.new);
        replacements.push({ old: entry.old, new: entry.new, count });
    }
    return { migrated, replacements };
}
