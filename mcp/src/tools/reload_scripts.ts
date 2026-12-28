import { z } from 'zod';
import { bridgeQueueStatus, queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_reload_scripts';
export const description = 'Live: reload every loaded script in the running game and report the bridge status. Raises a "not connected" error when no game is polling the queue bridge.';
export const readOnly = false;

export const inputShape = {};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    reloaded: z.array(z.string()),
    failed: z.array(z.object({ script: z.string(), error: z.string() })),
});

export async function run(input: Input) {
    strictValidate(inputShape, input);
    const data = await queueCallParsed({ op: 'scripts.reload_all' }, reply);
    return { reloaded: data.reloaded, failed: data.failed, bridge: bridgeQueueStatus() };
}
