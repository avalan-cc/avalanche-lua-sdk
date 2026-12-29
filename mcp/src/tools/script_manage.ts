import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_script_manage';
export const description = 'Live: list, load, reload, unload, or push a custom Lua script to the running game. push_custom writes the source to the game\'s custom script folder as <script>.lua and loads (or reloads) it; the reply carries the script\'s loaded state and its error when it failed. Script bytes are passed inline as a UTF-8 string; nothing is ever shelled out.';
export const readOnly = false;

export const inputShape = {
    action: z.enum(['list', 'load', 'reload', 'unload', 'push_custom']).describe('What to do.'),
    script: z.string().regex(/^(?![. ])[^\\/:*?"<>|\x00-\x1f\x7f-\uffff]{1,64}(?<![. ])$/).optional().describe('Script file name without .lua, as the list action returns it (no path separators); required for load/reload/unload/push_custom.'),
    source: z.string().max(1 * 1024 * 1024).optional().describe('Lua source for push_custom. Max 1 MiB.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    if (args.action !== 'list' && !args.script) {
        throw new Error('script is required for non-list actions');
    }
    if (args.action === 'push_custom' && !args.source) {
        throw new Error('push_custom requires source');
    }
    const bridgeArgs: Record<string, unknown> = { action: args.action };
    if (args.script !== undefined) bridgeArgs.script = args.script;
    if (args.source !== undefined) bridgeArgs.source = args.source;
    return await bridgeCall({ op: 'script.manage', args: bridgeArgs });
}
