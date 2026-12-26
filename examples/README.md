# examples

Reference scripts for the v2 API. Each file is self-contained and ready to drop into the custom scripts folder.

| File | Shows |
|---|---|
| `01-hello.lua` | Minimal script: manifest header, `events.present` subscription, overlay text, clean unload |
| `02-esp-box.lua` | Per-player loop, screen-space rect from the world anchor, color helpers |
| `03-hero-gated.lua` | `--@hero` gate: script only loads when playing Bebop. `create_move` priority. User command write |
| `04-menu-tab.lua` | Creating a menu tab, binding sliders/bools/colors, immediate-mode window in `events.present` |

All scripts assume the SDK's LuaLS definitions are configured in the editor; see `../definitions/README.md`.
