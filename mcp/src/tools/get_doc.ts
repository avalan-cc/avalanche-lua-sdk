import { z } from 'zod';
import { loadManifest } from '../manifest.js';
export const inputSchema = z.object({ id: z.string().min(1) });
export async function run(input: z.infer<typeof inputSchema>) {
    const manifest = loadManifest();
    return manifest.guides?.find(g => g.id === input.id) ?? null;
}
