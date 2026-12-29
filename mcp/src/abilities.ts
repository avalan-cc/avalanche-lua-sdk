import { promises as fsp } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import { BridgeNotConnectedError, BridgeUnavailableError } from './bridge.js';

/** Neither the live game nor a static abilities snapshot could answer. */
export class AbilityDataError extends Error {
    constructor(message: string) {
        super(message);
        this.name = 'AbilityDataError';
    }
}

export const abilityRow = z.object({
    name: z.string().min(1),
    hero: z.string().nullable(),
    class: z.string().min(1),
});

export const abilityInfo = z.object({
    name: z.string().min(1),
    properties: z.record(z.string(), z.unknown()),
    upgrades: z.array(z.unknown()),
});

const snapshotShape = z.object({
    abilities: z.array(abilityRow.extend({
        properties: z.record(z.string(), z.unknown()).optional(),
        upgrades: z.array(z.unknown()).optional(),
    })),
});

export type AbilitySnapshot = z.infer<typeof snapshotShape>;

function snapshotPath(): string {
    const here = path.dirname(fileURLToPath(import.meta.url));
    return path.join(here, '..', 'snapshot', 'abilities.json');
}

/** The static abilities index at `snapshot/abilities.json`, or null when the package ships none. */
export async function readAbilitySnapshot(): Promise<AbilitySnapshot | null> {
    let text: string;
    try {
        text = await fsp.readFile(snapshotPath(), 'utf8');
    } catch {
        return null;
    }
    let raw: unknown;
    try {
        raw = JSON.parse(text);
    } catch (err) {
        throw new AbilityDataError(`abilities snapshot is not valid JSON: ${(err as Error).message}`);
    }
    const parsed = snapshotShape.safeParse(raw);
    if (!parsed.success) {
        const issue = parsed.error.issues[0];
        throw new AbilityDataError(`abilities snapshot has the wrong shape at ${issue.path.join('.') || '<root>'}: ${issue.message}`);
    }
    return parsed.data;
}

/**
 * Run `live`; when no game is connected or it does not serve abilities, answer from the
 * static snapshot instead. Any other live failure (timeout, game error, bad
 * payload) propagates: a connected game is the authority.
 */
export async function liveOrSnapshot<T>(
    live: () => Promise<T>,
    fromSnapshot: (snapshot: AbilitySnapshot) => T,
): Promise<{ source: 'live' | 'snapshot'; value: T }> {
    try {
        return { source: 'live', value: await live() };
    } catch (err) {
        if (!(err instanceof BridgeUnavailableError) && !(err instanceof BridgeNotConnectedError)) throw err;
        const snapshot = await readAbilitySnapshot();
        if (!snapshot) {
            throw new AbilityDataError(`no ability data: ${err.message}; and the package ships no snapshot/abilities.json`);
        }
        return { source: 'snapshot', value: fromSnapshot(snapshot) };
    }
}
