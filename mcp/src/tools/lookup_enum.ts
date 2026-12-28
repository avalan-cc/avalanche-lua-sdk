import { z } from 'zod';
import { closestNames, loadSchemaData, SchemaLookupError } from '../manifest.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_lookup_enum';
export const description = 'Look up a game schema enum with every name and value. Offline: reads the manifest schema section, else data/dump.json.';
export const readOnly = true;

export const inputShape = {
    enum: z.string().min(1).max(256).describe('Enum name, e.g. "EAbilitySlots_t". Case-sensitive.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const data = await loadSchemaData();
    const wanted = args.enum.trim();
    const hit = data.enums.find(e => e.name === wanted);
    if (!hit) {
        const near = closestNames(data.enums.map(e => e.name), wanted);
        throw new SchemaLookupError(`enum "${wanted}" is not in the schema data` + (near.length ? `; closest: ${near.join(', ')}` : ''));
    }
    return { enum: hit.name, source: data.source, values: hit.values };
}
