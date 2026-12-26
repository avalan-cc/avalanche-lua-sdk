# @scoped/lua-definitions

LuaLS (lua-language-server) addon. `config.json` is the addon-manager manifest; `library/` holds one generated `---@meta` stub file per API namespace. Regenerate the stubs from the workspace root with `pnpm sync <manifest.json>` — the contents of `library/` are overwritten on every run.
