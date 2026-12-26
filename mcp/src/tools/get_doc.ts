import { z } from 'zod';
import { loadManifest } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_doc';
export const description = 'Fetch a guide or example from the manifest corpus. Pass a topic id ("hooks.intro") or a search string; closest title+tag match wins.';
export const readOnly = true;

export const inputShape = {
    topic: z.string().min(1).describe('Guide id, title, or topic keyword.'),
    limit: z.number().int().min(1).max(50).optional().describe('If no exact id match, how many close candidates to return (default 5).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

function score(g: { id: string; title: string; tags?: string[] }, q: string): number {
    const n = q.toLowerCase();
    if (g.id.toLowerCase() === n) return 1000;
    if (g.id.toLowerCase().startsWith(n)) return 500;
    if (g.title.toLowerCase().includes(n)) return 200;
    for (const t of g.tags ?? []) if (t.toLowerCase().includes(n)) return 100;
    return 0;
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const manifest = await loadManifest();
    const limit = args.limit ?? 5;
    const topic = args.topic.trim();
    const guides = manifest.guides ?? [];
    const exact = guides.find(g => g.id === topic);
    if (exact) {
        return { api_version: manifest.api_version, found: true, guide: exact };
    }
    const ranked = guides
        .map(g => ({ g, s: score(g, topic) }))
        .filter(x => x.s > 0)
        .sort((a, b) => b.s - a.s)
        .slice(0, limit)
        .map(x => ({ id: x.g.id, title: x.g.title, tags: x.g.tags }));
    return { api_version: manifest.api_version, found: false, topic, candidates: ranked };
}
