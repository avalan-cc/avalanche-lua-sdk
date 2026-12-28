import { z } from 'zod';
import { AbilityDataError, abilityInfo, liveOrSnapshot } from '../abilities.js';
import { queueCallParsed } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_ability_info';
export const description = 'One ability in full: its properties and upgrade tiers. Live: reads the running game through the queue bridge; with no game connected it answers from the static abilities snapshot when the package ships one, else raises.';
export const readOnly = true;

export const inputShape = {
    name: z.string().min(1).max(256).describe('Ability name as avl_search_abilities returns it.'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const wanted = args.name.trim();
    const { source, value } = await liveOrSnapshot(
        () => queueCallParsed({ op: 'game.ability_info', args: { name: wanted } }, abilityInfo),
        snapshot => {
            const hit = snapshot.abilities.find(a => a.name.toLowerCase() === wanted.toLowerCase());
            if (!hit) throw new AbilityDataError(`ability "${wanted}" is not in the abilities snapshot`);
            if (!hit.properties || !hit.upgrades) {
                throw new AbilityDataError(`the abilities snapshot has no properties/upgrades for "${hit.name}"; connect the game for full detail`);
            }
            return { name: hit.name, properties: hit.properties, upgrades: hit.upgrades };
        },
    );
    return { name: value.name, source, properties: value.properties, upgrades: value.upgrades };
}
