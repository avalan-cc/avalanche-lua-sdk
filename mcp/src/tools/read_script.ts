import { promises as fsp } from 'node:fs';
import { z } from 'zod';
import { MAX_SCRIPT_BYTES, resolveScriptFile, ScriptFileError } from '../scripts_fs.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_read_script';
export const description = 'Read one .lua script from the user scripts directory. Local disk only: no game needed. Rejects ".." segments, absolute paths outside the allowed roots and links that leave them.';
export const readOnly = true;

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
        stat = await fsp.stat(target.absolute);
    } catch (err) {
        throw new ScriptFileError(`script "${target.relative}" does not exist`, err);
    }
    if (!stat.isFile()) throw new ScriptFileError(`"${target.relative}" is not a file`);
    if (stat.size > MAX_SCRIPT_BYTES) {
        throw new ScriptFileError(`script "${target.relative}" is ${stat.size} bytes; the cap is ${MAX_SCRIPT_BYTES}`);
    }
    const source = await fsp.readFile(target.absolute, 'utf8');
    return { path: target.relative, bytes: Buffer.byteLength(source, 'utf8'), source };
}
