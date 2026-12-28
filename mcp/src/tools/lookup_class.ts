import { z } from 'zod';
import { classChain, closestNames, fieldKind, loadSchemaData, SchemaLookupError } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_lookup_class';
export const description = 'Look up a game schema class: its full inheritance chain and every field, own and inherited, with a kind (value, nested, pointer, enum, array, bitfield). Offline: reads the manifest schema section, else data/dump.json.';
export const readOnly = true;

export const inputShape = {
    class: z.string().min(1).max(256).describe('Class name, e.g. "C_CitadelPlayerPawn". Case-sensitive.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const data = await loadSchemaData();
    const wanted = args.class.trim();
    const { chain, names, complete } = classChain(data, wanted);
    if (chain.length === 0) {
        const near = closestNames(data.classes.map(c => c.name), wanted);
        throw new SchemaLookupError(`class "${wanted}" is not in the schema data` + (near.length ? `; closest: ${near.join(', ')}` : ''));
    }
    const fields = chain.flatMap(cls => cls.fields.map(field => ({
        name: field.name,
        type: field.type,
        kind: fieldKind(data, field),
        declared_in: cls.name,
    })));
    return { class: chain[0].name, chain: names, chain_complete: complete, source: data.source, fields };
}
