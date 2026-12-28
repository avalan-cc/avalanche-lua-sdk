import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_local_player';
export const description = 'Live: the local player in the current match: player slot, hero, team, health and world position. Raises when not in a match.';
export const readOnly = true;

export const inputShape = {};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    player_slot: z.number().int(),
    hero: z.string().min(1),
    team: z.union([z.string().min(1), z.number().int()]),
    health: z.number(),
    position: z.tuple([z.number(), z.number(), z.number()]),
}).passthrough();

export async function run(input: Input) {
    strictValidate(inputShape, input);
    return await queueCallParsed({ op: 'game.local_player' }, reply);
}
