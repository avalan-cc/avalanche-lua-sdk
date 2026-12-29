import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_trace_event';
export const description = 'Not served by current game builds (raises until a build adds event tracing). Live: install a one-shot trace on a named event (CreateMove, PaintTraverse, etc.). The bridge records params for up to duration_ms (default 500) and returns the captured frames.';
export const readOnly = false;

export const inputShape = {
    event: z.string().min(1).max(128).describe('Event name as the engine knows it.'),
    duration_ms: z.number().int().min(10).max(10_000).optional().describe('Capture window in ms (default 500).'),
    limit: z.number().int().min(1).max(2000).optional().describe('Max frames to return (default 100).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const durationMs = args.duration_ms ?? 500;
    return await bridgeCall(
        {
            op: 'trace.event',
            args: {
                event: args.event,
                duration_ms: durationMs,
                limit: args.limit ?? 100,
            },
        },
        durationMs,
    );
}
