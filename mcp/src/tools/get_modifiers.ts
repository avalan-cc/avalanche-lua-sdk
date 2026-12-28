import { z } from 'zod';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_modifiers';
export const description = 'Live: the modifiers (buffs, debuffs, item effects) on one entity, with remaining duration, stack count and source. Defaults to the local hero.';
export const readOnly = true;

const entityRef = z.union([z.literal('local'), z.number().int().min(0).max(0xffffffff)]);

export const inputShape = {
    entity: entityRef.optional().describe('"local" (default) or an entity handle as avl_get_entities returns it.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    entity: z.number().int(),
    modifiers: z.array(z.object({
        name: z.string().min(1),
        duration_remaining: z.number(),
        stacks: z.number().int(),
        source: z.union([z.string(), z.number().int(), z.null()]),
    })),
});

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await queueCallParsed({ op: 'game.modifiers', args: { entity: args.entity ?? 'local' } }, reply);
}
