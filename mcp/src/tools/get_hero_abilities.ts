import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_hero_abilities';
export const description = 'Live: the abilities of a hero in the current match, with slot, level, remaining cooldown and whether each can be cast now. Defaults to the local hero.';
export const readOnly = true;

export const inputShape = {
    hero: z.string().min(1).max(128).optional().describe('Hero codename, e.g. "hero_bebop". Omit for the local hero.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    hero: z.string().min(1),
    abilities: z.array(z.object({
        slot: z.number().int(),
        name: z.string().min(1),
        level: z.number().int(),
        cooldown: z.number(),
        can_cast: z.boolean(),
    })),
});

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await queueCallParsed({ op: 'game.hero_abilities', args: { hero: args.hero ?? 'local' } }, reply);
}
