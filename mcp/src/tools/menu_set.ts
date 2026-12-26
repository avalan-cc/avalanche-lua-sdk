import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_menu_set';
export const description = 'Live: write a menu value by dot-path. Values are typed JSON; strings pass through unchanged.';
export const readOnly = false;

export const inputShape = {
    path: z.string().min(1).max(512).describe('Dot-path into the menu tree.'),
    value: z.union([z.string(), z.number(), z.boolean(), z.null(), z.array(z.unknown()), z.record(z.string(), z.unknown())]).describe('New value.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'menu.set',
        args: { path: args.path, value: args.value },
    });
}
