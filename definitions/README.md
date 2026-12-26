# definitions

LuaLS `---@meta` type definitions generated from the DLL build's `api.json` manifest.

## Generated files

Everything under `generated/` is produced by CI from the manifest at build time. **Do not edit by hand.** `config.json` points LuaLS at the generated files:

```json
{
  "runtime": { "version": "Lua 5.4", "plugin": "", "builtin": { "io": "disable", "os": "disable", "package": "disable" } },
  "workspace": { "library": ["generated"] },
  "diagnostics": { "globals": ["events", "ui", "render", "entities", "players", "abilities", "modifiers", "world", "usercmd", "net", "particles", "panorama", "schema", "hero", "sound", "game", "color", "vec2", "vec3", "angle", "timer", "sys", "fs", "json", "storage", "http", "hooks", "log"] }
}
```

## Script header

Every v2 script starts with:

```lua
-- @name my_script
-- @api 2
-- @permission default
-- @hero hero_bebop   -- optional: load only when that hero is played
```

Then `require` works for any other v2 module:

```lua
local events = require('events')
local render = require('render')

local on_present = events.present:on(function()
    render.text('hello', vec2(10, 10), color.white())
end)
```
