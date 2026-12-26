import { z } from 'zod';
import { loadManifest } from '../manifest.js';
export const inputSchema = z.object({ query: z.string().min(1), limit: z.number().int().min(1).max(100).default(20) });
export async function run(input: z.infer<typeof inputSchema>) {
    const m = loadManifest();
    const q = input.query.toLowerCase();
    const hits: { namespace: string; name: string; description?: string }[] = [];
    for (const ns of m.namespaces) for (const fn of ns.functions) {
        if (`${ns.name}.${fn.name}`.toLowerCase().includes(q) || (fn.description ?? '').toLowerCase().includes(q)) {
            hits.push({ namespace: ns.name, name: fn.name, description: fn.description });
            if (hits.length >= input.limit) return { results: hits };
        }
    }
    return { results: hits };
}
