import { z } from 'zod';
import { BridgeProtocolError, luaCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_hero_abilities';
export const description = 'Live: the abilities of a hero in the current match, with slot, level, remaining cooldown and whether each can be cast now. Defaults to the local hero.';
export const readOnly = true;

export const inputShape = {
    hero: z.string().regex(/^[A-Za-z0-9_]{1,64}$/).optional().describe('Hero codename as avl_get_local_player reports it, e.g. "bebop". Omit for the local hero.'),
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

const SNIPPET = `
local want = %HERO%
local player
if want == "local" then
    player = players.local_player()
else
    for _, candidate in ipairs(players.all()) do
        if candidate:hero_codename() == want then player = candidate break end
    end
end
if not player then error("no such hero in this match: " .. want, 0) end
local rows = {}
for _, ability in ipairs(player:abilities()) do
    rows[#rows + 1] = {
        slot = ability:slot() or -1,
        name = ability:designer_name(),
        level = ability:upgrade_level(),
        cooldown = ability:cooldown_remaining(),
        can_cast = ability:can_cast(),
    }
end
return { hero = player:hero_codename() or want, count = #rows, abilities = rows }
`;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const op = 'game.hero_abilities';
    const [data] = await luaCall(SNIPPET.replace('%HERO%', JSON.stringify(args.hero ?? 'local')), op);
    const row = data as { count?: unknown; abilities?: unknown } | undefined;
    // An empty Lua table has no array shape of its own.
    if (row && row.count === 0) row.abilities = [];
    const parsed = reply.safeParse(row);
    if (!parsed.success) {
        throw new BridgeProtocolError(op, parsed.error.issues.map(i => `${i.path.join('.') || '<root>'}: ${i.message}`).join('; '));
    }
    return parsed.data;
}
