import { promises as fsp } from 'node:fs';
import path from 'node:path';
import { z } from 'zod';
import { resolveInRoots, ScriptFileError, SCRIPT_EXT } from '../scripts_fs.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_list_scripts';
export const description = 'List every .lua script under the user scripts directory (recursive). Local disk only: no game needed. Paths come back relative to the script root and are accepted by avl_read_script, avl_write_script and avl_delete_script.';
export const readOnly = true;

export const inputShape = {
    dir: z.string().min(1).max(1024).optional().describe('Directory to list, relative to the script root or absolute inside an allowed root. Defaults to the script root.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const MAX_DEPTH = 8;
const MAX_SCRIPTS = 5000;

interface ScriptEntry {
    name: string;
    path: string;
    bytes: number;
    mtime: string;
}

async function walk(root: string, dir: string, depth: number, out: ScriptEntry[]): Promise<void> {
    let entries;
    try {
        entries = await fsp.readdir(dir, { withFileTypes: true });
    } catch (err) {
        throw new ScriptFileError(`cannot list "${dir}": ${(err as Error).message}`, err);
    }
    for (const entry of entries) {
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) {
            if (depth < MAX_DEPTH) await walk(root, full, depth + 1, out);
            continue;
        }
        if (!entry.isFile() || path.extname(entry.name).toLowerCase() !== SCRIPT_EXT) continue;
        if (out.length >= MAX_SCRIPTS) {
            throw new ScriptFileError(`more than ${MAX_SCRIPTS} scripts under "${root}"; pass dir to list a subfolder`);
        }
        const stat = await fsp.stat(full);
        out.push({
            name: path.basename(entry.name, path.extname(entry.name)),
            path: path.relative(root, full).split(path.sep).join('/'),
            bytes: stat.size,
            mtime: stat.mtime.toISOString(),
        });
    }
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const target = await resolveInRoots(args.dir ?? '.');
    const scripts: ScriptEntry[] = [];
    await walk(target.root, target.absolute, 0, scripts);
    scripts.sort((a, b) => a.path.localeCompare(b.path));
    return { root: target.root, scripts };
}
