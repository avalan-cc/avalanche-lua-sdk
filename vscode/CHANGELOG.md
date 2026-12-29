# Changelog

## 0.0.4 — 2026-12-28

The bridge commands now work against a game build with Developer Mode on.

- `Avalanche: Run Current File in Game` sends the file to the game's custom script folder and loads or reloads it there. A script that fails to load shows its error in the Avalanche output.
- `Avalanche: Reload Script in Game` reloads a custom script by its file name.
- The discovery file's `pipe` field is read as the pipe name.
- Live diagnostics still wait on event streaming, which the game does not send yet.

## 0.0.3 — 2026-12-27

Live-bridge wire-protocol fix. The previous release spoke a line-delimited JSON
dialect that the DLL does not implement; every live-bridge command therefore
failed at the token step. `src/bridge.ts` now speaks the real binary framing
used by the DLL and already shipped by `@avalancc/lua-sdk-mcp`:

- Cookie on connect: 32 raw bytes of the base64-decoded discovery token (no
  delimiter). A token that does not decode to exactly 32 bytes is rejected with
  a clear error before any bytes are sent.
- Request frame: `[uint32_le len][uint32_le op_len][op][args]` where `args` is
  UTF-8 JSON.
- Reply frame: `[uint32_le len][body]` where `body` is UTF-8 JSON — either
  `{"err":"..."}` or `{"ok":true, ...}`. Replies arrive in request order; the
  client now uses a FIFO queue instead of the bogus id-correlation map.
- `BridgeResponse` is now `{ ok, error?, [extra]? }`; `run_lua`/`script_manage`
  error callers updated accordingly.
- `subscribe()`/`unsubscribe()` kept on the public API but throw immediately
  with "live event streaming requires DLL >= 0.3.0; not available yet" — the
  DLL does not push events. "Toggle Live Diagnostics" therefore surfaces that
  message until the DLL ships the event channel.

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
