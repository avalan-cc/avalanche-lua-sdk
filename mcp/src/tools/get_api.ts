import { z } from 'zod';
import { loadManifest } from '../manifest.js';
export const inputSchema = z.object({ name: z.string().min(1) });
export async function run(input: z.infer<typeof inputSchema>) {
    const m = loadManifest();
    const dot = input.name.indexOf('.');
    if (dot === -1) {
        return m.namespaces.find(ns => ns.name === input.name) ?? null;
    }
    const nsName = input.name.slice(0, dot);
    const fnName = input.name.slice(dot + 1);
    const ns = m.namespaces.find(n => n.name === nsName);
    return ns?.functions.find(fn => fn.name === fnName) ?? null;
}
