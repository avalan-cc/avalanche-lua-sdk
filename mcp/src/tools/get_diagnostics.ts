import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_diagnostics';
export const description = 'Live: fetch recent structured Lua errors from the game. Filter by script id and cap the number of entries.';
export const readOnly = true;

export const inputShape = {
    script: z.string().max(256).optional().describe('If set, filter to one script id.'),
    limit: z.number().int().min(1).max(500).optional().describe('Max diagnostics (default 50).'),
    since_ms: z.number().int().min(0).optional().describe('Only entries newer than this many ms ago.'),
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
            since_ms: args.since_ms,
        },
    });
}
