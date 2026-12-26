# AGENTS.md

Instruction file for coding agents (Claude Code, Claude Agent SDK, Cursor, etc.) working on or with this SDK.

## Project orientation

This repo is the public SDK for the Avalanche Lua scripting API. The scripting engine itself lives in the (private) `avalan-cc/Avalanche-lua` + `Avalanche-Deadlock` repos; this SDK is purely authorship + tooling.

Three consumers:
- **IDE** — LuaLS definitions (`definitions/`) + VS Code extension (`vscode/`).
- **AI assistants** — MCP server (`mcp/`) with offline docs and live bridge tools.
- **CLI** — Migrator (`migrator/`) for the v1→v2 shim window.

Nothing in `definitions/generated/` or `mcp/src/generated/` is hand-edited: CI regenerates them from the running DLL's shipped `api.json` manifest.

## Rules

1. **Never commit generated files**, including LuaLS defs under `definitions/generated/` and manifest snapshots. CI re-produces them.
2. **No shell execution** anywhere in the MCP server or VS Code extension. Named-pipe client only, JSON payloads only.
3. **No outbound HTTP** except manifest fetch from the configured CDN URL.
4. **Rate-limit live tools** (default 20 req/s per client). The live bridge enforces its own budget game-side; this is a courtesy bound on our side.
5. **Script sandbox**: pin Lua 5.4; disable `io`, `os`, `package`, `debug` builtins for user scripts in LuaLS runtime config. All project scripts start with `-- @api 2`.
6. **Writing a tool**: schema with zod; description includes the capability it requires and whether it needs the live bridge; read-only tools carry the auto-approve metadata.

## v2 API shape

Namespaces (lowercase, snake_case fns):
`events`, `ui`, `render`, `entities`, `players`, `abilities`, `modifiers`, `world`, `usercmd`, `net`, `particles`, `panorama`, `schema`, `hero`, `sound`, `game`, `color`, `vec2`, `vec3`, `angle`, `timer`, `sys`, `fs`, `json`, `storage`, `http`, `hooks`, `log`, `anim`, `config`, `input`, `menu`, `script`.

Legacy names (`ImGui.*`, `HERO_LIB.*`, `ChannelFire.*`, `Render.*`, `cm_create_move = ...`) are shimmed for 2 weeks after public announcement and removed on a dated commit after that. The migrator in this repo rewrites every legacy call it recognizes.

## When to update this file

Any time the SDK adds or removes a package, a rule above changes, or a cross-cutting constraint lands.
