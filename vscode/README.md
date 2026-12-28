# Avalanche Lua SDK

Authoring tools for Avalanche Lua v2 scripts in VS Code.

## What this does for you

- **Pins `Lua.runtime.version` to `Lua 5.4`** on workspace activation and disables the sandboxed
  builtins the Avalanche runtime strips (`io`, `os`, `package`, `debug`), so sumneko.lua stops
  surfacing false positives against stdlib symbols that are not reachable in-game.
- **Wires the generated `---@meta` stubs** by adding the sibling `definitions/library` folder to
  `Lua.workspace.library`. Open a Lua file and completions + hover docs light up for the Avalanche
  API, with the exact signatures the current `api.json` manifest declares.
- **Snippets** for the most common patterns (hero engine entries, feature toggles, bus listeners,
  `---@meta` headers).
- **Script scaffold**: `Avalanche: New Script` seeds a new `.lua` from `templates/new-script.lua`
  and parks the cursor on the `--@name` line so the stub header is written first.

## Live bridge (preview)

The DLL exposes a per-session named-pipe bridge for script reload, remote execution and event
streaming. The extension registers three commands against it:

- `Avalanche: Run Current File in Game`
- `Avalanche: Reload Script in Game`
- `Avalanche: Toggle Live Diagnostics`

These depend on a running game with Developer Mode → **Enable live bridge** turned on, and they
authenticate against the session token written to `%LOCALAPPDATA%\Avalanche\livebridge.json`.

**v0.0.1 note.** The pipe client in this version pre-dates the final DLL wire protocol. Until
the next release, use the sibling [`@avalancc/lua-sdk-mcp`](https://www.npmjs.com/package/@avalancc/lua-sdk-mcp)
MCP server for live interaction — it speaks the current protocol and exposes 34 tools for API
lookup, script management, menu read/write and run-Lua. The scaffold, settings pin and snippets
in this extension work standalone and need no bridge.

## Requirements

- **[sumneko.lua](https://marketplace.visualstudio.com/items?itemName=sumneko.lua)** — declared as
  an extension dependency, so VS Code installs it for you.
- Windows (bridge commands only; everything else is cross-platform).

## Settings

| Key | Default | Purpose |
| --- | --- | --- |
| `avalancheLua.manifestUrl` | `""` | URL of `api.json` shipped by the running DLL. Blank disables runtime manifest fetch; the extension still uses the bundled stubs. |
| `avalancheLua.pipeDiscoveryPath` | `%LOCALAPPDATA%\Avalanche\livebridge.json` | Path to the DLL's discovery file. Supports `%VAR%` expansion. |
| `avalancheLua.rateLimitPerSecond` | `10` | Max bridge requests per second from this editor. |

## Scripts root

Scripts live under `%LOCALAPPDATA%\Avalanche\scripts\` by default. The MCP server's file tools
(`avl_list_scripts`, `avl_read_script`, `avl_write_script`, `avl_new_script`, `avl_delete_script`)
all point at the same root, so edits made in VS Code and edits driven through MCP agree on file
layout.

## Build from source

```
npm install
npm run build
```

Produces `out/extension.js`. Package as a VSIX with `vsce package --no-dependencies` (the
extension has no runtime npm dependencies).

## See also

- [`@avalancc/lua-sdk-mcp`](https://www.npmjs.com/package/@avalancc/lua-sdk-mcp) — MCP server with
  34 tools for API lookup, type-check, migration and live-game interaction.
- [Avalanche Lua SDK on GitHub](https://github.com/avalan-cc/avalanche-lua-sdk) — manifest,
  stubs, migrator, mcp server + this extension.
