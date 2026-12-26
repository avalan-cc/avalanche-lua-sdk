# AGENTS.md

How an AI coding agent uses this SDK.

## Layout

- `definitions/` — LuaLS addon. `library/<namespace>.lua` files are generated; do not edit them by hand.
- `scripts/sync-definitions.mjs` — regenerates `definitions/library/` from a JSON manifest.
- `vscode/` — VS Code extension that registers the definitions library with the Lua language server.
- `mcp/` — MCP stdio server exposing the manifest as tools.

## Typical workflow

1. Regenerate stubs when the API manifest changes: `pnpm sync path/to/lua_api.json`.
   The script wipes and rewrites `definitions/library/`.
2. Build the packages you touched: `pnpm --filter lua-sdk-vscode build`, `pnpm --filter @scoped/mcp-lua build`.
3. Start the MCP server with `LUA_MANIFEST=path/to/lua_api.json node mcp/dist/index.js` (defaults to `./lua_api.json`).

## MCP tools

| Tool | Input | Use it to |
| --- | --- | --- |
| `search_api` | `{ query, limit? }` | Find functions by name or description substring. |
| `get_api` | `{ name }` | Fetch `namespace.function`, or a whole namespace. |
| `get_doc` | `{ id }` | Fetch a guide by id. |
| `check_script` | `{ path }` | Placeholder; currently always returns `ok: false`. |
| `migrate_script` | `{ source }` | Rewrite legacy API names using `manifest.legacy`. |

## Guidelines

- Look up an API with `search_api` / `get_api` before writing Lua that calls it; do not guess signatures.
- Run `migrate_script` on older scripts before editing them.
- The manifest is the single source of truth: change it, then re-run the sync, rather than editing generated output.
- Nothing here makes network calls or spawns processes; keep it that way.
