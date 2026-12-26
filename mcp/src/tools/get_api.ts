import { z } from 'zod';
import { findFunction, loadManifest } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_api';
export const description = 'Return the full API entry for a function ("namespace.fn") or a whole namespace. Includes signature, params, returns, since/deprecated, capability, example and cost.';
export const readOnly = true;

export const inputShape = {
    name: z.string().min(1).describe('Qualified function name, "namespace.function", or bare namespace to dump all its functions.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const manifest = await loadManifest();
    const trimmed = args.name.trim();
    const dot = trimmed.indexOf('.');
    if (dot < 0) {
        const ns = manifest.namespaces.find(n => n.name === trimmed);
        if (!ns) return { api_version: manifest.api_version, found: false, kind: 'namespace', name: trimmed };
        return {
            api_version: manifest.api_version,
            found: true,
            kind: 'namespace',
            name: ns.name,
            description: ns.description,
            function_count: ns.functions.length,
            functions: ns.functions,
        };
    }
    const hit = findFunction(manifest, trimmed);
    if (!hit) return { api_version: manifest.api_version, found: false, kind: 'function', name: trimmed };
    return {
        api_version: manifest.api_version,
        found: true,
        kind: 'function',
        namespace: hit.namespace,
        ...hit.fn,
    };
}
