import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_run_lua';
export const description = 'Live: execute Lua inside the game. Default scope "scratch" runs the snippet once in a sandboxed environment that is discarded after the call and returns its return values (as JSON), its print/log lines, and the error with a traceback when it fails. "persist" loads the source as a running script under name, replacing an earlier one with that name, so its callbacks stay registered; unload it with avl_script_manage.';
export const readOnly = false;

export const inputShape = {
    source: z.string().min(1).max(256 * 1024).describe('Lua source to execute. Max 256 KiB.'),
    scope: z.enum(['scratch', 'persist']).optional().describe('scratch (default) or persist.'),
    name: z.string().regex(/^(?![. ])[^\\/:*?"<>|\x00-\x1f\x7f-\uffff]{1,64}(?<![. ])$/).optional().describe('Script name for scope "persist" (default "livebridge_persist").'),
    timeout_ms: z.number().int().min(10).max(500).optional().describe('Scratch only: budget in ms before the snippet is aborted (default 250, max 500; it runs on the game thread).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const bridgeArgs: Record<string, unknown> = {
        source: args.source,
        scope: args.scope ?? 'scratch',
        timeout_ms: args.timeout_ms ?? 250,
    };
    if (args.name !== undefined) bridgeArgs.name = args.name;
    return await bridgeCall({ op: 'lua.run', args: bridgeArgs });
}
