#!/usr/bin/env node
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import * as searchApi from './tools/search_api.js';
import * as getApi from './tools/get_api.js';
import * as getDoc from './tools/get_doc.js';
import * as checkScript from './tools/check_script.js';
import * as migrateScript from './tools/migrate_script.js';

const server = new McpServer({ name: 'mcp-lua', version: '0.0.1' });

function reply(result: unknown) {
    return { content: [{ type: 'text' as const, text: JSON.stringify(result, null, 2) }] };
}

function failure(err: unknown) {
    const message = err instanceof Error ? err.message : String(err);
    return { content: [{ type: 'text' as const, text: message }], isError: true };
}

server.tool(
    'search_api',
    'Search API functions by name or description substring.',
    searchApi.inputSchema.shape,
    async (input) => { try { return reply(await searchApi.run(input)); } catch (err) { return failure(err); } },
);

server.tool(
    'get_api',
    'Get one function ("namespace.function") or a whole namespace with all its functions.',
    getApi.inputSchema.shape,
    async (input) => { try { return reply(await getApi.run(input)); } catch (err) { return failure(err); } },
);

server.tool(
    'get_doc',
    'Get a guide from the manifest by id.',
    getDoc.inputSchema.shape,
    async (input) => { try { return reply(await getDoc.run(input)); } catch (err) { return failure(err); } },
);

server.tool(
    'check_script',
    'Check a Lua script at the given path (placeholder: not wired to a language server yet).',
    checkScript.inputSchema.shape,
    async (input) => { try { return reply(await checkScript.run(input)); } catch (err) { return failure(err); } },
);

server.tool(
    'migrate_script',
    'Rewrite legacy API names in Lua source using the manifest legacy table.',
    migrateScript.inputSchema.shape,
    async (input) => { try { return reply(await migrateScript.run(input)); } catch (err) { return failure(err); } },
);

const transport = new StdioServerTransport();
await server.connect(transport);
