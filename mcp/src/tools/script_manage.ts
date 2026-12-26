import { z } from 'zod';
import { bridgeCall } from '../bridge.js';

export const name = 'avl_script_manage';
export const description = 'Live: list, load, reload, unload, or push a custom Lua script to the running game. Script bytes are passed inline as a UTF-8 string; nothing is ever shelled out.';
export const readOnly = false;

export const inputShape = {
    action: z.enum(['list', 'load', 'reload', 'unload', 'push_custom']).describe('What to do.'),
    script: z.string().min(1).max(256).optional().describe('Script id; required for load/reload/unload/push_custom.'),
    source: z.string().max(1 * 1024 * 1024).optional().describe('Lua source for push_custom. Max 1 MiB.'),
};

const inputSchema = z.object(inputShape).refine(
    v => v.action === 'list' || (v.action === 'push_custom' ? !!v.script && !!v.source : !!v.script),
    { message: '"script" is required for non-list actions; push_custom also requires "source".' },
);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args: Record<string, unknown> = { action: input.action };
    if (input.script !== undefined) args.script = input.script;
    if (input.source !== undefined) args.source = input.source;
    return await bridgeCall({ op: 'script.manage', args });
}
