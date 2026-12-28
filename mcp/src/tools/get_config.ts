import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_config';
export const description = 'Live: read one menu config value by path segments, with its type and whether the path exists. Segment form of avl_menu_query, for paths whose names contain dots.';
export const readOnly = true;

export const configPath = z.array(z.string().min(1).max(128)).min(1).max(16);

export const inputShape = {
    path: configPath.describe('Path segments from the tab down, e.g. ["aim", "fov"].'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    path: z.array(z.string()),
    value: z.unknown(),
    type: z.string().min(1),
    exists: z.boolean(),
}).refine(r => 'value' in r, { message: 'reply is missing "value"' });

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await queueCallParsed({ op: 'menu.get_config', args: { path: args.path } }, reply);
}
