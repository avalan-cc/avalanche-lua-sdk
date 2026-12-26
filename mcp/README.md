# @scoped/mcp-lua

Model Context Protocol stdio server over the Lua API manifest. It reads the manifest from `LUA_MANIFEST` (default `./lua_api.json`) and exposes five tools: `search_api`, `get_api`, `get_doc`, `check_script` (a stub to be wired to a language server), and `migrate_script`. Build with `pnpm build`, run with `pnpm start`.
