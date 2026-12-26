# lua-language-sdk

A pnpm workspace that bundles three pieces of Lua 5.4 tooling: `definitions/`, a LuaLS addon whose `library/` folder holds `---@meta` stubs generated from a JSON API manifest by `scripts/sync-definitions.mjs` (`pnpm sync <manifest.json>`); `vscode/`, a small VS Code extension that points the Lua language server at those stubs and ships a few basic snippets; and `mcp/`, a Model Context Protocol stdio server that exposes the same manifest to AI agents through search, lookup, documentation, and migration tools.
