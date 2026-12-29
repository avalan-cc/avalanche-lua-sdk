import { z } from 'zod';
import { BridgeProtocolError, luaCall, queueCall } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_get_modifiers';
export const description = 'Live: the modifiers (buffs, debuffs, item effects) on one entity, with remaining duration, stack count and source (the entity index of the caster, or null). Defaults to the local hero.';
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

const SNIPPET = `
local want = %ENTITY%
local entity = entities.by_handle(want)
if not entity then error("no such entity: " .. tostring(want), 0) end
local rows = {}
for _, modifier in ipairs(entity:modifiers()) do
    local caster = modifier:caster()
    rows[#rows + 1] = {
        name = modifier:name(),
        duration_remaining = modifier:remaining(),
        stacks = modifier:stacks(),
        source = caster and caster:index() or false,
    }
end
return { entity = want, count = #rows, modifiers = rows }
`;

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const op = 'game.modifiers';
    let handle = args.entity ?? 'local';
    if (handle === 'local') {
        const local = await queueCall({ op: 'game.local_player' }) as { handle?: unknown } | undefined;
        if (typeof local?.handle !== 'number') throw new BridgeProtocolError(op, 'game.local_player returned no handle');
        handle = local.handle;
    }
    const [data] = await luaCall(SNIPPET.replace('%ENTITY%', String(handle)), op);
    const row = data as { count?: unknown; modifiers?: unknown } | undefined;
    // An empty Lua table has no array shape of its own, and Lua has no null to put in a table.
    if (row && row.count === 0) row.modifiers = [];
    if (row && Array.isArray(row.modifiers)) {
        for (const m of row.modifiers as { source?: unknown }[]) if (m.source === false) m.source = null;
    }
    const parsed = reply.safeParse(row);
    if (!parsed.success) {
        throw new BridgeProtocolError(op, parsed.error.issues.map(i => `${i.path.join('.') || '<root>'}: ${i.message}`).join('; '));
    }
    return parsed.data;
}
