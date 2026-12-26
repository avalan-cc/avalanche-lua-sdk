import { z } from 'zod';
import { bridgeCall, bridgeDiscovery, BridgeError } from '../bridge.js';
import { strictValidate } from '../validate.js';

export const name = 'avl_game_status';
export const description = 'Live: ask the game bridge whether we are connected, which api_version/build it is on, the current map, and the local hero.';
export const readOnly = true;

export const inputShape = {};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

export async function run(input: Input) {
    strictValidate(inputShape, input);
    try {
        const d = await bridgeDiscovery();
        const res = await bridgeCall({ op: 'game.status' });
        return {
            connected: res.ok === true,
            api_version: d.api_version,
            build: d.build,
            ...(res.ok ? { data: res.data } : { error: res.error ?? 'bridge returned ok=false' }),
        };
    } catch (e) {
        const err = e instanceof BridgeError ? e : new BridgeError(String(e));
        return { connected: false, error: err.message };
    }
}
