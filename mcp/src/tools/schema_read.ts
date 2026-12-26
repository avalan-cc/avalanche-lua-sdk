import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_schema_read';
export const description = 'Live: read a schema field descriptor (offset, type, flags, parent) for "class.field", resolved via the schema binding system — never from hard-coded offsets.';
export const readOnly = true;

export const inputShape = {
    class: z.string().min(1).max(256).describe('Fully-qualified class name.'),
    field: z.string().min(1).max(256).describe('Field name.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'schema.read',
        args: { class: args.class, field: args.field },
    });
}
