import { z } from 'zod';
import { bridgeCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_game_query';
export const description = 'Live: enumerate live entities of a given class in the running game. Returns a paginated list of handles + a small summary per entity.';
export const readOnly = true;

export const inputShape = {
    class: z.string().min(1).max(256).describe('Entity class name, e.g. "C_CitadelPlayerPawn".'),
    limit: z.number().int().min(1).max(2000).optional().describe('Max entities (default 100).'),
    offset: z.number().int().min(0).optional().describe('Zero-based offset for pagination.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    return await bridgeCall({
        op: 'game.query',
        args: {
            class: args.class,
            limit: args.limit ?? 100,
            offset: args.offset ?? 0,
        },
    });
}
