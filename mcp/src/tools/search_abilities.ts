import { z } from 'zod';
import { abilityRow, liveOrSnapshot } from '../abilities.js';
import { queueCallParsed } from '../bridge.js';
import { scoreMatch } from '../fuzzy.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_search_abilities';
export const description = 'Fuzzy-search the abilities database by ability name, hero or class. Live: reads the running game through the queue bridge; with no game connected it answers from the static abilities snapshot when the package ships one, else raises.';
export const readOnly = true;

export const inputShape = {
    q: z.string().min(1).max(128).describe('Search text, matched against ability name, hero and class.'),
    limit: z.number().int().min(1).max(200).optional().describe('Max hits (default 20).'),
};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({ abilities: z.array(abilityRow) });

export async function run(input: Input) {
    const args = strictValidate(inputShape, input);
    const q = args.q.trim();
    const { source, value: rows } = await liveOrSnapshot(
        async () => (await queueCallParsed({ op: 'game.abilities' }, reply)).abilities,
        snapshot => snapshot.abilities.map(a => ({ name: a.name, hero: a.hero, class: a.class })),
    );
    const hits = rows
        .map(row => ({ ...row, score: scoreMatch(row.name, `${row.hero ?? ''} ${row.class}`, q) }))
        .filter(hit => hit.score > 0)
        .sort((a, b) => b.score - a.score)
        .slice(0, args.limit ?? 20);
    return { q, source, total: rows.length, hits };
}
