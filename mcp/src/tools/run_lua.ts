import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_run_lua';
export const description = 'Live: execute a Lua snippet inside the game. Default scope "scratch" uses an isolated env that is discarded after the call; "persist" shares the user scripts env.';
export const readOnly = false;

export const inputShape = {
    source: z.string().min(1).max(256 * 1024).describe('Lua source to execute. Max 256 KiB.'),
    scope: z.enum(['scratch', 'persist']).optional().describe('scratch (default) or persist.'),
    timeout_ms: z.number().int().min(10).max(30_000).optional().describe('Per-call wall-clock timeout in ms (default 2000).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const timeoutMs = args.timeout_ms ?? 2000;
    const res = await bridgeCall(
        { op: 'lua.run', args: { source: args.source, scope: args.scope ?? 'scratch', timeout_ms: timeoutMs } },
        timeoutMs,
    );
    return res;
}
