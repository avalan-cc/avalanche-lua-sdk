#!/usr/bin/env node
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { createServer, TOOLS } from './server.js';
import { PKG_NAME, PKG_VERSION } from './version.js';

function printHelp(): void {
    const lines: string[] = [];
    lines.push(`${PKG_NAME} ${PKG_VERSION}`);
    lines.push('');
    lines.push('Usage: avl-mcp [--help | --list-tools | --version]');
    lines.push('');
    lines.push('Starts an MCP stdio server exposing the Avalanche Lua SDK tools.');
    lines.push('With no arguments it attaches to stdio and waits for client messages.');
    lines.push('');
    lines.push('Environment:');
    lines.push('  AVL_MANIFEST_URL         CDN URL for api.json (24h cached locally)');
    lines.push('  AVL_MANIFEST             Local manifest override (dev)');
    lines.push('  AVL_MANIFEST_FALLBACK    Local manifest to try after snapshot (dev)');
    lines.push('  AVL_SCRIPTS_DIR          User scripts root(s) for the script file tools');
    lines.push('  AVL_SCHEMA_DUMP          Schema dump for lookup_class/lookup_enum (dev)');
    lines.push('  AVL_BRIDGE_HTTP          1 opens the queue bridge the game polls (default off)');
    lines.push('  AVL_BRIDGE_PORT          Queue bridge loopback port (default 9477)');
    lines.push('  AVL_BRIDGE_COMMAND_TIMEOUT_MS  Queue command timeout (default 10000)');
    lines.push('  LOCALAPPDATA             Windows local-app-data; bridge discovery lives at');
    lines.push('                           %LOCALAPPDATA%\\Avalanche\\livebridge.json');
    lines.push('');
    lines.push('Tools:');
    for (const t of TOOLS) {
        const tag = t.readOnly ? 'read ' : 'write';
        lines.push(`  [${tag}] ${t.name.padEnd(24)} ${t.description}`);
    }
    process.stdout.write(lines.join('\n') + '\n');
}

function printList(): void {
    const payload = {
        name: PKG_NAME,
        version: PKG_VERSION,
        tool_count: TOOLS.length,
        tools: TOOLS.map(t => ({ name: t.name, read_only: t.readOnly, description: t.description })),
    };
    process.stdout.write(JSON.stringify(payload, null, 2) + '\n');
}

async function main(): Promise<void> {
    const argv = process.argv.slice(2);
    if (argv.includes('--help') || argv.includes('-h')) { printHelp(); return; }
    if (argv.includes('--version') || argv.includes('-v')) { process.stdout.write(`${PKG_NAME} ${PKG_VERSION}\n`); return; }
    if (argv.includes('--list-tools')) { printList(); return; }

    const server = createServer();
    const transport = new StdioServerTransport();
    await server.connect(transport);
}

main().catch(err => {
    process.stderr.write(`avl-mcp: fatal: ${err instanceof Error ? err.message : String(err)}\n`);
    process.exit(1);
});
