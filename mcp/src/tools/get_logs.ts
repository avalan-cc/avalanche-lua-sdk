import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_logs';
export const description = 'Live: recent script console output from the running game: print() and log.* lines plus engine notices, oldest first. For structured Lua errors use avl_get_diagnostics.';
export const readOnly = true;

export const inputShape = {
    tail: z.number().int().min(1).max(1000).optional().describe('How many of the newest entries to return (default 100).'),
    after_tick: z.number().int().min(0).optional().describe('Only entries logged after this game tick. Pass the last tick you saw to page forward.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    entries: z.array(z.object({
        tick: z.number().int(),
        scope: z.string(),
        level: z.string().min(1),
        text: z.string(),
    })),
});

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const bridgeArgs: Record<string, unknown> = { tail: args.tail ?? 100 };
    if (args.after_tick !== undefined) bridgeArgs.after_tick = args.after_tick;
    return await queueCallParsed({ op: 'run.logs', args: bridgeArgs }, reply);
}
