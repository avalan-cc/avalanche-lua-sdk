import { promises as fsp } from 'node:fs';
import { z } from 'zod';
import { resolveInRoots, ScriptFileError, writeFileScoped } from '../scripts_fs.js';
import { renderExtensionManifest, renderTemplate, TEMPLATE_NAMES } from '../templates.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_new_script';
export const description = 'Scaffold a new script in the user scripts directory from a template: basic, aimbot, visual, menu-heavy or library. Writes the --@name header and a body that matches the template; with extension=true the script gets its own folder plus an extension.json. Local disk only: no game needed. Never overwrites.';
export const readOnly = false;

export const inputShape = {
    name: z.string().regex(/^[A-Za-z][A-Za-z0-9_-]{0,63}$/, 'letters, digits, "_" and "-", starting with a letter, max 64').describe('Script name; becomes the file name and the --@name header.'),
    template: z.enum(TEMPLATE_NAMES).describe('basic: draw + tick stubs. aimbot: menu group, aim type combo, closed fire gate. visual: ESP boxes. menu-heavy: multi-section menu. library: exported functions only.'),
    author: z.string().regex(/^[^\x00-\x1f\x7f]{1,64}$/, 'printable, single line, max 64').optional().describe('Author for the --@author header. Default "unknown".'),
    extension: z.boolean().optional().describe('Create <name>/<name>.lua and <name>/extension.json instead of a single <name>.lua. Default false.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

async function exists(file: string): Promise<boolean> {
    try {
        await fsp.lstat(file);
        return true;
    } catch {
        return false;
    }
}

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const ctx = { name: args.name, author: args.author ?? 'unknown' };
    const files = args.extension
        ? [
            { path: `${ctx.name}/${ctx.name}.lua`, text: renderTemplate(args.template, ctx) },
            { path: `${ctx.name}/extension.json`, text: renderExtensionManifest(ctx) },
        ]
        : [{ path: `${ctx.name}.lua`, text: renderTemplate(args.template, ctx) }];

    const targets = [];
    for (const file of files) {
        const target = await resolveInRoots(file.path);
        if (await exists(target.absolute)) throw new ScriptFileError(`"${target.relative}" already exists; nothing was written`);
        targets.push({ target, text: file.text });
    }
    const created: { path: string; bytes_written: number }[] = [];
    for (const { target, text } of targets) {
        const written = await writeFileScoped(target, text, false);
        created.push({ path: target.relative, bytes_written: written.bytes });
    }
    return { created };
}
