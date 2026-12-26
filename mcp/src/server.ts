import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import type { ZodRawShape } from 'zod';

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
] as unknown as ToolModule<unknown>[];

function toTextResult(value: unknown): { content: { type: 'text'; text: string }[]; isError?: boolean } {
    return { content: [{ type: 'text', text: JSON.stringify(value, null, 2) }] };
}

function toErrorResult(err: unknown): { content: { type: 'text'; text: string }[]; isError: boolean } {
    const message = err instanceof Error ? err.message : String(err);
    return { content: [{ type: 'text', text: message }], isError: true };
}

export function createServer(): McpServer {
    const server = new McpServer({
        name: '@avalan-cc/lua-sdk-mcp',
        version: '0.1.0',
    });

    for (const tool of TOOLS) {
        server.registerTool(
            tool.name,
            {
                description: tool.description,
                inputSchema: tool.inputShape as ZodRawShape,
                annotations: {
                    readOnlyHint: tool.readOnly,
                    // Live tools reach outside this process; offline tools do not.
                    openWorldHint: tool.name !== 'avl_search_api'
                        && tool.name !== 'avl_get_api'
                        && tool.name !== 'avl_get_doc'
                        && tool.name !== 'avl_check_script'
                        && tool.name !== 'avl_migrate_script',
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
