import { promises as fsp } from 'node:fs';
import { z } from 'zod';
import { resolveScriptFile, ScriptFileError } from '../scripts_fs.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_delete_script';
export const description = 'Delete one .lua script from the user scripts directory. Local disk only: no game needed, and a loaded copy keeps running until it is unloaded. Raises if the file does not exist.';
export const readOnly = false;

export const inputShape = {
    path: z.string().min(1).max(1024).describe('Script path, relative to the script root or absolute inside an allowed root. Must end in .lua.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const target = await resolveScriptFile(args.path);
    let stat;
    try {
        stat = await fsp.lstat(target.absolute);
    } catch (err) {
        throw new ScriptFileError(`script "${target.relative}" does not exist`, err);
    }
    if (!stat.isFile()) throw new ScriptFileError(`"${target.relative}" is not a regular file`);
    try {
        await fsp.unlink(target.absolute);
    } catch (err) {
        throw new ScriptFileError(`cannot delete "${target.relative}": ${(err as Error).message}`, err);
    }
    return { path: target.relative, deleted: true };
}
