import { z } from 'zod';
import { BridgeNotConnectedError, BridgeUnavailableError, queueCallParsed } from '../bridge.js';
import { loadManifest } from '../manifest.js';
import { strictValidate } from '../validate.js';
import { PKG_VERSION } from '../version.js';

export const name = 'avl_get_version';
export const description = 'Build info: this SDK server, the Lua API manifest it answers from, and the game DLL when one is connected through the queue bridge. Does not raise when no game is connected: bridge_connected is false and bridge_error says why.';
export const readOnly = true;

export const inputShape = {};

const inputSchema = z.object(inputShape);
export type Input = z.infer<typeof inputSchema>;

const reply = z.object({
    dll: z.string().min(1),
    built_at: z.string().min(1),
});

export async function run(input: Input) {
    strictValidate(inputShape, input);
    const manifest = await loadManifest();
    const base = {
        sdk: PKG_VERSION,
        api_version: manifest.api_version,
        manifest_generated_at: manifest.generated_at ?? null,
    };
    try {
        const game = await queueCallParsed({ op: 'game.version' }, reply);
        return { dll: game.dll, ...base, built_at: game.built_at, bridge_connected: true };
    } catch (err) {
        if (!(err instanceof BridgeUnavailableError) && !(err instanceof BridgeNotConnectedError)) throw err;
        return { dll: null, ...base, built_at: null, bridge_connected: false, bridge_error: err.message };
    }
}
