# Lua SDK (VS Code)

On activation for Lua files, this extension adds the sibling `definitions/library` folder (or the path set in `luaSdk.definitionsPath`) to `Lua.workspace.library` and sets `Lua.runtime.version` to `Lua 5.4` at workspace scope. It also contributes a few basic Lua snippets. Requires the `sumneko.lua` extension. Build with `pnpm build`.
