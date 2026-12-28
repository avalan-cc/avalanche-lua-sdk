import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_entities';
export const description = 'Live: a filtered list of entities in the current match, by kind and by distance from the local player or a world position. For a raw per-class dump use avl_game_query.';
export const readOnly = true;

const vec3 = z.tuple([z.number(), z.number(), z.number()]);

export const inputShape = {
    kind: z.enum(['hero', 'creep', 'neutral', 'item', 'boss', 'structure', 'projectile']).optional().describe('Only entities of this kind. Omit for every kind.'),
    within: z.number().positive().max(1_000_000).optional().describe('Only entities within this many units of origin.'),
    origin: z.union([z.literal('local'), vec3]).optional().describe('"local" (default) or a world position [x, y, z]. Used with within.'),
    limit: z.number().int().min(1).max(2000).optional().describe('Max entities (default 200).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    total: z.number().int().nonnegative(),
    entities: z.array(z.object({
        handle: z.number().int(),
        kind: z.string().min(1),
        class: z.string().min(1),
        position: vec3,
    }).passthrough()),
});

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    if (args.origin !== undefined && args.within === undefined) {
        throw new Error('origin only applies together with within');
    }
    const bridgeArgs: Record<string, unknown> = { limit: args.limit ?? 200 };
    if (args.kind !== undefined) bridgeArgs.kind = args.kind;
    if (args.within !== undefined) {
        bridgeArgs.within = args.within;
        bridgeArgs.origin = args.origin ?? 'local';
    }
    return await queueCallParsed({ op: 'game.entities', args: bridgeArgs }, reply);
}
