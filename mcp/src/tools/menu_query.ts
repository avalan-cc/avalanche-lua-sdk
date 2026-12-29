import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_menu_query';
export const description = 'Live: read a config value by dot-path (e.g. "aim.fov"), with its type and, for a choice setting, its choices. Omit path to list every setting with its type and value.';
export const readOnly = true;

export const inputShape = {
    path: z.string().max(512).optional().describe('Dot-path into the menu tree. Omit for a full dump.'),
    limit: z.number().int().min(1).max(5000).optional().describe('When dumping, cap the number of leaves returned (default 500).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'menu.query',
        args: { path: args.path, limit: args.limit ?? 500 },
    });
}
