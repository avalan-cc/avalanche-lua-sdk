# Avalanche Lua SDK (VS Code)

VS Code extension for authoring Avalanche Lua v2 scripts.

- Pins `Lua.runtime.version` to `Lua 5.4` and disables the sandboxed builtins (`io`, `os`, `package`, `debug`) at workspace scope on activation.
- Adds the sibling `definitions/library` folder to `Lua.workspace.library` so sumneko.lua picks up the generated `---@meta` stubs.
- Commands:
  - `Avalanche: New Script` — scaffold a new script from `templates/new-script.lua` with the cursor on `--@name`.
  - `Avalanche: Run Current File in Game` — send the active editor's buffer to the live bridge for a scratch-run.
  - `Avalanche: Reload Script in Game` — reload a script by its `--@name` header.
  - `Avalanche: Toggle Live Diagnostics` — stream `script_error` events from the bridge into the Problems panel.
- Bridge connection details are discovered from the file at `avalancheLua.pipeDiscoveryPath` (default `%LOCALAPPDATA%\Avalanche\livebridge.json`).

Requires the `sumneko.lua` extension.

## Build

```
npm install
npm run build
```

This is scaffold only; the Marketplace release lands in a later wave.
