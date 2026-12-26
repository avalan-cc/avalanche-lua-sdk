# avalanche-lua-sdk

Tooling for authors of Avalanche Lua scripts.

- `definitions/` — LuaLS `---@meta` type definitions, generated from the running DLL's shipped `api.json` manifest. Addon-manager compatible; works in VS Code (via `sumneko.lua`), Neovim, JetBrains IDEs, and `lua-language-server` standalone.
- `vscode/` — VS Code extension that installs the definitions, pins the sandboxed builtins, sets Lua 5.4 as the runtime, and (with Developer Mode on in-game) runs scripts against the live bridge.
- `mcp/` — Model Context Protocol server (stdio, TypeScript, `npx`). ~14 tools across docs and live bridge: `search_api`, `get_api`, `get_doc`, `check_script`, `migrate_script`, `game_status`, `run_lua`, `script_manage`, `get_diagnostics`, `menu_query`, `menu_set`, `game_query`, `trace_event`, `screenshot`.
- `migrator/` — codemod CLI driven by `map_merged.tsv`'s legacy fields; renames v1 globals to v2 under the thin shim's deprecation window.
- `examples/` — reference scripts covering each v2 namespace.

## Zero-touch chain

The DLL build publishes `api.json` (`Avalanche-lua/api/VERSION`-stamped) as a CDN artifact. Every piece in this repo consumes that manifest at runtime or at CI build time — so a new API version becomes available to authors without a release here.

- `definitions/` regenerate from the CDN manifest on CI
- VS Code extension and MCP server fetch the manifest at startup and cache it
- Only when the extension or MCP's own code changes do we cut an npm / Marketplace release

## Install

(Pending the first release — this is scaffold only.)

## License

TBD.
