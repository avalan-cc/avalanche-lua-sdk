import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import type { ZodRawShape } from 'zod';

import { setClientName } from './bridge.js';
import * as searchApi from './tools/search_api.js';
import * as getApi from './tools/get_api.js';
import * as getDoc from './tools/get_doc.js';
import * as checkScript from './tools/check_script.js';
import * as migrateScript from './tools/migrate_script.js';
import * as gameStatus from './tools/game_status.js';
import * as runLua from './tools/run_lua.js';
import * as scriptManage from './tools/script_manage.js';
import * as getDiagnostics from './tools/get_diagnostics.js';
import * as menuQuery from './tools/menu_query.js';
import * as menuSet from './tools/menu_set.js';
import * as gameQuery from './tools/game_query.js';
import * as schemaRead from './tools/schema_read.js';
import * as traceEvent from './tools/trace_event.js';
import * as screenshot from './tools/screenshot.js';
import * as listScripts from './tools/list_scripts.js';
import * as readScript from './tools/read_script.js';
import * as writeScript from './tools/write_script.js';
import * as deleteScript from './tools/delete_script.js';
import * as reloadScripts from './tools/reload_scripts.js';
import * as newScript from './tools/new_script.js';
import * as lookupClass from './tools/lookup_class.js';
import * as lookupEnum from './tools/lookup_enum.js';
import * as searchAbilities from './tools/search_abilities.js';
import * as getAbilityInfo from './tools/get_ability_info.js';
import * as getHeroAbilities from './tools/get_hero_abilities.js';
import * as getEntities from './tools/get_entities.js';
import * as getModifiers from './tools/get_modifiers.js';
import * as getLocalPlayer from './tools/get_local_player.js';
import * as getLogs from './tools/get_logs.js';
import * as getEventLog from './tools/get_event_log.js';
import * as getVersion from './tools/get_version.js';
import * as getConfig from './tools/get_config.js';
import * as setConfig from './tools/set_config.js';
import { PKG_NAME, PKG_VERSION } from './version.js';

interface ToolModule<I> {
    name: string;
    description: string;
    readOnly: boolean;
    inputShape: ZodRawShape;
    run(input: I): Promise<unknown>;
}

/** Registered-tool descriptors used by `--help` and the server bootstrap. */
export const TOOLS: ToolModule<unknown>[] = [
    searchApi, getApi, getDoc, checkScript, migrateScript,
    gameStatus, runLua, scriptManage, getDiagnostics,
    menuQuery, menuSet, gameQuery, schemaRead, traceEvent, screenshot,
    listScripts, readScript, writeScript, deleteScript, reloadScripts, newScript,
    lookupClass, lookupEnum, searchAbilities, getAbilityInfo,
    getHeroAbilities, getEntities, getModifiers, getLocalPlayer, getLogs, getEventLog,
    getVersion, getConfig, setConfig,
] as unknown as ToolModule<unknown>[];

/** Tools that never reach outside this process and the local disk. */
const CLOSED_WORLD_TOOLS = new Set<string>([
    searchApi.name, getApi.name, getDoc.name, checkScript.name, migrateScript.name,
    listScripts.name, readScript.name, writeScript.name, deleteScript.name, newScript.name,
    lookupClass.name, lookupEnum.name,
]);

function toTextResult(value: unknown): { content: { type: 'text'; text: string }[]; isError?: boolean } {
    return { content: [{ type: 'text', text: JSON.stringify(value, null, 2) }] };
}

function toErrorResult(err: unknown): { content: { type: 'text'; text: string }[]; isError: boolean } {
    const message = err instanceof Error
        ? (err.name && err.name !== 'Error' ? `${err.name}: ${err.message}` : err.message)
        : String(err);
    return { content: [{ type: 'text', text: message }], isError: true };
}

export function createServer(): McpServer {
    const server = new McpServer({
        name: PKG_NAME,
        version: PKG_VERSION,
    });
    server.server.oninitialized = () => setClientName(server.server.getClientVersion()?.name);

    for (const tool of TOOLS) {
        server.registerTool(
            tool.name,
            {
                description: tool.description,
                inputSchema: tool.inputShape as ZodRawShape,
                annotations: {
                    readOnlyHint: tool.readOnly,
                    // Live tools reach outside this process; offline tools do not.
                    openWorldHint: !CLOSED_WORLD_TOOLS.has(tool.name),
                },
            },
            async (input: unknown) => {
                try {
                    const result = await tool.run(input as never);
                    return toTextResult(result);
                } catch (err) {
                    return toErrorResult(err);
                }
            },
        );
    }

    return server;
}
