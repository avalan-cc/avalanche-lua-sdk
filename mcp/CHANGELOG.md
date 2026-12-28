# Changelog

## 0.2.2 — 2026-12-27

Docs + packaging only. No code change vs 0.2.1.

- Explicit `files` whitelist now includes `README.md`, `CHANGELOG.md`, `LICENSE` so npm's version-level metadata picks them up (the 0.2.1 publish ended with an empty version-level readme on registry.npmjs.org even though the tarball contained it).
- Added `publishConfig.access: public`, `license: MIT`, `homepage`, `repository`, `bugs`, `keywords` fields so npmjs.com renders the sidebar correctly.

## 0.2.1 — 2026-12-27

Wire-protocol fix for the live pipe bridge.

- `bridge.ts` now speaks the DLL's documented binary wire format: 32 raw bytes cookie (base64-decoded from the discovery file, no delimiter), request as `[u32_le len][u32_le op_len][op][args]`, reply as `[u32_le len][body]`. The 0.2.0 newline-JSON path never authenticated against the real pipe server.
- Reply shape normalized: DLL `{"err":"..."}` surfaces as `{ ok: false, error: "..." }`; `{"ok":true,...}` passes through.
- Paired with Avalanche-Deadlock `4b7c2ca`, which wires `DrainAndDispatch()` into `FrameStageNotify(FrameStart)` so authenticated requests actually get answered on the game thread.

## 0.2.0 — 2026-12-27

- Expanded tool surface from 15 to 34 `avl_*` tools: 12 offline, 10 pipe-backed, 12 queue-bridge backed.
- Queue bridge: optional `127.0.0.1:<port>` listener gated by `AVL_BRIDGE_HTTP=1`; scoped to loopback with session-token auth.
- Snapshot abilities data (`snapshot/abilities.json`) + `schema/dump.json` for offline fallbacks.
- Script file tools confined to `AVL_SCRIPTS_DIR` with `.lua`-only, no `..`, no link escapes, 1 MiB cap.

## 0.1.0 — initial release

- MCP stdio server with 15 tools: API lookup, type-check, migration, script scaffold, pipe-backed game queries.
- Manifest cache under `%LOCALAPPDATA%\Avalanche\mcp-cache\api-manifest.json`, 24h TTL, bundled snapshot fallback.
