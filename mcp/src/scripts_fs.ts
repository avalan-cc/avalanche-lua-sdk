import { promises as fsp } from 'node:fs';
import os from 'node:os';
import path from 'node:path';

/** A script path that is malformed, outside the allowed roots, or not a `.lua` file. */
export class ScriptPathError extends Error {
    constructor(message: string) {
        super(message);
        this.name = 'ScriptPathError';
    }
}

/** A script file operation that the file system refused or that would clobber a file. */
export class ScriptFileError extends Error {
    constructor(message: string, public readonly cause?: unknown) {
        super(message);
        this.name = 'ScriptFileError';
    }
}

export const MAX_SCRIPT_BYTES = 1024 * 1024;
export const SCRIPT_EXT = '.lua';

/**
 * Allowed script roots. `AVL_SCRIPTS_DIR` holds one or more absolute
 * directories separated by the platform path delimiter; the first is the
 * default root. Unset, the root is `%LOCALAPPDATA%\Avalanche\scripts`.
 */
export function scriptRoots(): string[] {
    const env = process.env.AVL_SCRIPTS_DIR;
    if (env && env.trim()) {
        const roots = env.split(path.delimiter).map(r => r.trim()).filter(Boolean);
        for (const root of roots) {
            if (!path.isAbsolute(root)) throw new ScriptPathError(`AVL_SCRIPTS_DIR entry "${root}" is not an absolute path`);
        }
        return roots.map(r => path.resolve(r));
    }
    const base = process.env.LOCALAPPDATA ?? path.join(os.homedir(), 'AppData', 'Local');
    return [path.resolve(base, 'Avalanche', 'scripts')];
}

function isInside(root: string, target: string): boolean {
    const rel = path.relative(root, target);
    return rel === '' || (!rel.startsWith('..') && !path.isAbsolute(rel));
}

async function deepestExisting(target: string): Promise<string> {
    let cursor = target;
    for (;;) {
        try {
            return await fsp.realpath(cursor);
        } catch {
            const parent = path.dirname(cursor);
            if (parent === cursor) throw new ScriptPathError(`no existing ancestor for "${target}"`);
            cursor = parent;
        }
    }
}

export interface ResolvedScriptPath {
    root: string;
    absolute: string;
    /** Path relative to `root`, forward slashes. Accepted back by every script tool. */
    relative: string;
}

/**
 * Resolve a caller-supplied path to a location inside an allowed root.
 *
 * Rejects NUL bytes, any `..` segment, absolute paths outside every root,
 * and paths whose existing part resolves (through a link or junction) to
 * somewhere outside the root. The root itself must already exist.
 */
export async function resolveInRoots(input: string): Promise<ResolvedScriptPath> {
    if (input.includes('\0')) throw new ScriptPathError('path contains a NUL byte');
    if (input.split(/[\\/]/).includes('..')) throw new ScriptPathError(`path "${input}" contains a ".." segment`);

    const roots = scriptRoots();
    let root: string | undefined;
    let absolute: string;
    if (path.isAbsolute(input)) {
        absolute = path.resolve(input);
        root = roots.find(r => isInside(r, absolute));
        if (!root) throw new ScriptPathError(`path "${input}" is outside the allowed script roots (${roots.join(', ')})`);
    } else {
        root = roots[0];
        absolute = path.resolve(root, input);
        if (!isInside(root, absolute)) throw new ScriptPathError(`path "${input}" escapes the script root`);
    }

    let realRoot: string;
    try {
        realRoot = await fsp.realpath(root);
    } catch {
        throw new ScriptPathError(`script root "${root}" does not exist; create it or point AVL_SCRIPTS_DIR at the game's scripts folder`);
    }
    if (!isInside(realRoot, await deepestExisting(absolute))) {
        throw new ScriptPathError(`path "${input}" resolves outside the script root through a link`);
    }
    return { root, absolute, relative: path.relative(root, absolute).split(path.sep).join('/') };
}

/** `resolveInRoots`, restricted to `.lua` files. */
export async function resolveScriptFile(input: string): Promise<ResolvedScriptPath> {
    const resolved = await resolveInRoots(input);
    if (path.extname(resolved.absolute).toLowerCase() !== SCRIPT_EXT) {
        throw new ScriptPathError(`path "${input}" is not a ${SCRIPT_EXT} file`);
    }
    return resolved;
}

function errnoCode(err: unknown): string | undefined {
    return (err as NodeJS.ErrnoException | undefined)?.code;
}

/** Write a new file; fails if it exists unless `overwrite`. Returns whether the file was created. */
export async function writeFileScoped(target: ResolvedScriptPath, text: string, overwrite: boolean): Promise<{ bytes: number; created: boolean }> {
    const bytes = Buffer.byteLength(text, 'utf8');
    if (bytes > MAX_SCRIPT_BYTES) throw new ScriptFileError(`source is ${bytes} bytes; the cap is ${MAX_SCRIPT_BYTES}`);
    await fsp.mkdir(path.dirname(target.absolute), { recursive: true });
    try {
        await fsp.writeFile(target.absolute, text, { encoding: 'utf8', flag: 'wx' });
        return { bytes, created: true };
    } catch (err) {
        if (errnoCode(err) !== 'EEXIST') throw new ScriptFileError(`cannot write "${target.relative}": ${(err as Error).message}`, err);
    }
    if (!overwrite) throw new ScriptFileError(`"${target.relative}" already exists; pass overwrite=true to replace it`);
    try {
        await fsp.writeFile(target.absolute, text, { encoding: 'utf8', flag: 'w' });
    } catch (err) {
        throw new ScriptFileError(`cannot overwrite "${target.relative}": ${(err as Error).message}`, err);
    }
    return { bytes, created: false };
}
