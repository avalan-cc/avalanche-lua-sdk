import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';
import { configPath } from './get_config.js';

export const name = 'avl_set_config';
export const description = 'Live: write one menu config value by path segments. The game validates the value against the live menu schema (type, range, choices) and the call raises when it is rejected or the path does not exist. Returns the old and new values.';
export const readOnly = false;

export const inputShape = {
    path: configPath.describe('Path segments from the tab down, e.g. ["aim", "fov"].'),
    value: z.union([z.string(), z.number(), z.boolean(), z.null(), z.array(z.unknown()), z.record(z.string(), z.unknown())]).describe('New value.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    path: z.array(z.string()),
    old_value: z.unknown(),
    new_value: z.unknown(),
}).refine(r => 'old_value' in r && 'new_value' in r, { message: 'reply is missing "old_value" or "new_value"' });

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await queueCallParsed({ op: 'menu.set_config', args: { path: args.path, value: args.value } }, reply);
}
