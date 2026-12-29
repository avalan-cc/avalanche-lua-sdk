import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_diagnostics';
export const description = 'Live: recent error lines from the game\'s script console, oldest first. Filter by script name and cap the number of entries.';
export const readOnly = true;

export const inputShape = {
    script: z.string().max(256).optional().describe('If set, filter to one script id.'),
    limit: z.number().int().min(1).max(500).optional().describe('Max diagnostics (default 50).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'diagnostics.get',
        args: {
            script: args.script,
            limit: args.limit ?? 50,
        },
    });
}
