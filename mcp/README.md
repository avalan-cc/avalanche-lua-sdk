# @avalancc/lua-sdk-mcp

MCP stdio server for the Avalanche Lua SDK. Exposes 34 `avl_*` tools for writing scripts against
the game:

- 12 work with no game running: API lookup, type-check, migration, schema class and enum lookup,
  and script files on disk.
- 22 talk to the running game over a Windows named pipe, once Developer Mode is on in the game;
  see [Live bridge](#live-bridge).

## Install / build

```powershell
npm install
npm run build
node dist/index.js --help
```

Or publish-and-run (when the package is published):

```powershell
npx -y @avalancc/lua-sdk-mcp
```

## CLI

- `avl-mcp` — attach to stdio and serve MCP messages.
- `avl-mcp --help` — print tool list with descriptions.
- `avl-mcp --list-tools` — JSON tool list for scripting.
- `avl-mcp --version`

## Environment

| Var | Purpose |
| --- | --- |
| `AVL_MANIFEST_URL` | Override the CDN URL for the API manifest. When unset the server logs one `console.error` naming the placeholder. |
| `AVL_MANIFEST` | Local `api.json` path (dev); overrides CDN for the session. |
| `AVL_MANIFEST_FALLBACK` | Last-ditch local manifest tried after the bundled snapshot. |
| `AVL_SCRIPTS_DIR` | User scripts root for the script file tools. One or more absolute directories separated by `;`; the first is the default. Unset: `%LOCALAPPDATA%\Avalanche\scripts`. The root must already exist. |
| `AVL_SCHEMA_DUMP` | Schema dump file for `avl_lookup_class` / `avl_lookup_enum` (dev); same path rule as `AVL_MANIFEST`. Unset: `data/dump.json` in the package. |
| `AVL_BRIDGE_COMMAND_TIMEOUT_MS` | How long a live tool waits for the game's reply. Default `10000`. |
| `LOCALAPPDATA` | Standard Windows path; bridge discovery read from `%LOCALAPPDATA%\Avalanche\livebridge.json`. |

The on-disk manifest cache lives at `%LOCALAPPDATA%\Avalanche\mcp-cache\api-manifest.json`
with a 24h TTL. A snapshot ships inside the package under `snapshot/manifest.json` so offline
tools work even with no network and a cold cache.

## Tools

"Read-only" tools carry the MCP `readOnlyHint` annotation so clients can auto-approve them.
A tool either returns its result or fails with a named error (`BridgeNotConnectedError`,
`ScriptPathError`, ...); the error name leads the message.

### Inspect

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_search_api` | no | yes | Fuzzy search function names + descriptions. |
| `avl_get_api` | no | yes | Full entry for one function or whole namespace. |
| `avl_get_doc` | no | yes | Guide/example corpus lookup by id or topic. |
| `avl_get_diagnostics` | yes | yes | Recent error lines from the script console. |
| `avl_get_version` | no | yes | SDK, manifest and (when connected) DLL build info. Never raises for a missing game. |

### Scripts

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_list_scripts` | no | yes | List `.lua` files under the scripts root. |
| `avl_read_script` | no | yes | Read one script file. |
| `avl_write_script` | no | no | Create a script file; replaces one only with `overwrite: true`. |
| `avl_delete_script` | no | no | Delete one script file. |
| `avl_new_script` | no | no | Scaffold from a template: `basic`, `aimbot`, `visual`, `menu-heavy`, `library`. |
| `avl_reload_scripts` | yes | no | Reload every loaded custom script. |
| `avl_script_manage` | yes | no | list / load / reload / unload / push_custom for one script. |

The file tools only touch `.lua` files inside the scripts root. A path with a `..` segment, an
absolute path outside the root, or a path that leaves the root through a link or junction is
refused. Files are capped at 1 MiB.

### Schema and abilities

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_lookup_class` | no | yes | Class, full inheritance chain, every field with its kind. |
| `avl_lookup_enum` | no | yes | Enum with every name and value. |
| `avl_schema_read` | yes | yes | Resolve `class.field` through schema binding. |
| `avl_search_abilities` | snapshot | yes | Fuzzy search abilities by name, hero or class. |
| `avl_get_ability_info` | snapshot | yes | One ability: properties and upgrades. |

`avl_lookup_class` and `avl_lookup_enum` read the manifest's `schema` section and fall back to
`data/dump.json`. Both use one shape:

```json
{
  "classes": [{ "name": "C_BaseEntity", "parent": "CEntityInstance", "fields": [{ "name": "m_iHealth", "type": "int32" }] }],
  "enums": [{ "name": "LifeState_t", "values": [{ "name": "LIFE_ALIVE", "value": 0 }] }]
}
```

A field may carry an explicit `kind`; without one the kind is derived from the type text. The
ability tools fall back to `snapshot/abilities.json`
(`{ "abilities": [{ "name", "hero", "class", "properties"?, "upgrades"? }] }`): current game builds
do not serve the abilities database live. Without the snapshot they raise `AbilityDataError`.

### Game

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_game_status` | yes | yes | Connection, API version, whether a match is running, local hero. |
| `avl_game_query` | yes | yes | Enumerate live entities of a class. |
| `avl_get_entities` | yes | yes | Entities filtered by kind and distance. |
| `avl_get_hero_abilities` | yes | yes | A hero's abilities: slot, level, cooldown, can_cast. |
| `avl_get_modifiers` | yes | yes | Modifiers on an entity. |
| `avl_get_local_player` | yes | yes | Local player slot, hero, team, health, position. |
| `avl_get_logs` | yes | yes | Recent script console output. |
| `avl_get_event_log` | not served yet | yes | Recent captured events. |

### Menu

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_menu_query` | yes | yes | Read a setting by path, or list every setting with its type and value. |
| `avl_menu_set` | yes | no | Write a setting by path. |
| `avl_get_config` | yes | yes | Read a config value by path segments, with type and existence. |
| `avl_set_config` | yes | no | Write a config value; the game validates it against the menu schema. |

### Run

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_run_lua` | yes | no | Run Lua once in a sandbox and get its return values, output and error; or load it as a running script. |
| `avl_check_script` | no | yes | Stdlib-less static type-check against the manifest. |
| `avl_migrate_script` | no | yes | Codemod driven by the manifest's legacy table. |

There is no formatter tool: running `stylua` would need a child process, which this server does
not start.

### Misc

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_screenshot` | not served yet | yes | Grab a PNG/JPG frame. |
| `avl_trace_event` | not served yet | no | Capture hook params for a bounded window. |

## Live bridge

Live tools talk to the running game over a named pipe on the same PC. Turn it on in the game:
**Settings > Developer Mode**. The game then writes `%LOCALAPPDATA%\Avalanche\livebridge.json`
(pipe name and a session token readable only by your Windows user) and answers requests once per
rendered frame. Turning Developer Mode off, or closing the game, removes the file.

Each call opens the pipe, sends the token and one request, and reads one reply:

```
-> 32 raw token bytes
-> [u32 len][u32 op_len][op][args JSON]
<- [u32 len][{"ok":true,"data":...} | {"ok":false,"error":"...","data":...} | {"err":"..."}]
```

| Outcome | Error |
| --- | --- |
| Game not running, or Developer Mode off | `BridgeNotConnectedError` |
| The game build does not serve the operation | `BridgeUnavailableError` |
| No reply within the timeout (the game answers only while it renders frames) | `BridgeTimeoutError` |
| Game answered `ok: false` | `BridgeCommandError` with the game's error text |
| Game answered `ok: true` with the wrong payload shape | `BridgeProtocolError` |

`avl_run_lua`, `avl_script_manage`, `avl_menu_query`, `avl_menu_set`, `avl_game_query`,
`avl_schema_read` and `avl_get_diagnostics` return the game's reply as is (`ok`, `data`, `error`)
instead of raising on `ok: false`.

Operations the game serves:

| Op | Args | `data` |
| --- | --- | --- |
| `game.status` | none | `{ in_match, lua_ready, api_version, hero?, team?, alive?, match_time? }` |
| `game.version` | none | `{ dll, built_at, api_version, bridge_version }` |
| `game.local_player` | none | `{ player_slot, hero, hero_id, team, alive, health, max_health, handle, position, eye_position, view_angles }` |
| `game.entities` | `{ limit, kind?, within?, origin? }` | `{ total, entities: [{ handle, index, kind, class, designer, team, alive, health, max_health, position }] }` |
| `game.query` | `{ class, limit, offset }` | same as `game.entities` |
| `schema.read` | `{ class, field }` | `{ class, field, offset, type }` |
| `lua.run` | `{ source, scope: "scratch", timeout_ms }` | `{ results: [...], logs: [...] }`; on failure `error` holds the message and traceback, `data.stage` is `compile` or `runtime` |
| `lua.run` | `{ source, scope: "persist", name? }` | the script's state, as `script.manage` |
| `script.manage` | `{ action, script?, source? }` | `list`: `{ scripts: [{ script, name, kind, loaded, enabled, error? }] }`; otherwise that one script's entry. A script that fails to load answers `ok: false` with its error. |
| `scripts.reload_all` | none | `{ reloaded: string[], failed: [{ script, error }] }` |
| `run.logs` | `{ tail, after_tick? }` | `{ entries: [{ tick, scope, level, text, time }] }` |
| `diagnostics.get` | `{ limit, script? }` | `{ diagnostics: [...] }`, error lines only |
| `menu.query`, `menu.get_config` | `{ path?, limit? }` | one setting: `{ path, exists, type, value, choices? }`; no path: `{ total, leaves: [{ path, type, value }] }` |
| `menu.set`, `menu.set_config` | `{ path, value }` | `{ path, old_value, new_value }` |

A scratch snippet runs on the game thread with a budget of at most 500 ms and is aborted past it.
`push_custom` writes `<script>.lua` to the game's custom script folder, so the script also shows
in the in-game script list. Settings are keyed `tab/name`; a dotted path is read the same way.
Hidden and safety-gated settings cannot be read or written. `avl_get_hero_abilities` and
`avl_get_modifiers` are built on `lua.run`.

## Security

- No child_process, no shell, no eval, no `Function(...)`. Every arg crosses as JSON only.
- The pipe bridge is Windows-only: `net.createConnection({ path: \\\\.\\pipe\\<name> })`.
- Discovery file is read via `fs.promises.readFile` (no shell globs, no path traversal) and
  its pipe name is regex-validated before use.
- The session token from the discovery file is written verbatim as the first bridge message
  and never logged.
- Each live op is rate-limited at 20 req/s (token bucket).
- No HTTP listener and no TCP socket: the named pipe is the only channel to the game.
- The game refuses uninject, account, license and operator operations over the bridge whatever
  the caller sends.
- Script file tools are confined to the scripts root: `.lua` only, no `..`, no link escapes,
  1 MiB cap, and no overwrite without `overwrite: true`.
