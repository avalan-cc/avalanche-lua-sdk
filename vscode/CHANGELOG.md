# Changelog

## 0.0.2 — 2026-12-27

Docs + packaging only.

- Fleshed-out README with feature list, settings table, and honest scope for the live-bridge commands in this version.
- Added CHANGELOG, LICENSE (MIT), repository/homepage/bugs metadata, and dropped `private:true` so Marketplace tooling accepts the package.
- No runtime behaviour change from 0.0.1.

## 0.0.1 — 2026-12-27

Initial scaffold release.

- Workspace pin: `Lua.runtime.version = Lua 5.4`, sandboxed builtins (`io`, `os`, `package`, `debug`) disabled.
- Adds sibling `definitions/library/` to `Lua.workspace.library` so sumneko.lua picks up the Avalanche `---@meta` stubs.
- Snippets for common patterns (`--@name` headers, hero engine entries, bus listeners).
- Command: `Avalanche: New Script` (scaffolds from `templates/new-script.lua`).
- Commands wired but preview-only (require the next release's bridge protocol update): `Avalanche: Run Current File in Game`, `Avalanche: Reload Script in Game`, `Avalanche: Toggle Live Diagnostics`. Use [`@avalancc/lua-sdk-mcp`](https://www.npmjs.com/package/@avalancc/lua-sdk-mcp) for live game interaction in the meantime.
