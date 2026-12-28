import { z } from 'zod';
import { MAX_SCRIPT_BYTES, resolveScriptFile, writeFileScoped } from '../scripts_fs.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_write_script';
export const description = 'Create or overwrite one .lua script in the user scripts directory. Local disk only: no game needed, and the game is not told to reload. Refuses to replace an existing file unless overwrite is true.';
export const readOnly = false;

export const inputShape = {
    path: z.string().min(1).max(1024).describe('Script path, relative to the script root or absolute inside an allowed root. Must end in .lua.'),
    source: z.string().max(MAX_SCRIPT_BYTES).describe('Lua source to write, UTF-8. Max 1 MiB.'),
    overwrite: z.boolean().optional().describe('Replace the file if it exists. Default false.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const target = await resolveScriptFile(args.path);
    const written = await writeFileScoped(target, args.source, args.overwrite ?? false);
    return { path: target.relative, bytes_written: written.bytes, created: written.created };
}
