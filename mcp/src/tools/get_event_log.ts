import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_event_log';
export const description = 'Not served by current game builds (raises until a build adds the event log). Live: recent events the game has already captured from the events v2 bus, oldest first. Passive: unlike avl_trace_event it installs nothing and returns at once.';
export const readOnly = true;

export const inputShape = {
    event: z.string().min(1).max(128).optional().describe('Only this event name. Omit for every captured event.'),
    tail: z.number().int().min(1).max(1000).optional().describe('How many of the newest captures to return (default 100).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const capture = z.object({
    tick: z.number().int(),
    name: z.string().min(1),
    payload: z.unknown(),
}).refine(c => 'payload' in c, { message: 'capture is missing "payload"' });

const reply = z.object({ events: z.array(capture) });

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const bridgeArgs: Record<string, unknown> = { tail: args.tail ?? 100 };
    if (args.event !== undefined) bridgeArgs.event = args.event;
    return await queueCallParsed({ op: 'trace.event_log', args: bridgeArgs }, reply);
}
