# @avalancc/lua-sdk-mcp

MCP stdio server for the Avalanche Lua SDK. Exposes 34 `avl_*` tools for writing scripts against
the game:

- 12 work with no game running: API lookup, type-check, migration, schema class and enum lookup,
  and script files on disk.
- 10 talk to the running game over a Windows named pipe.
- 12 talk to the running game through the queue bridge, which the game polls. The queue bridge is
  off by default; see [Queue bridge](#queue-bridge).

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
| `AVL_BRIDGE_HTTP` | `1` turns the queue bridge on. Anything else leaves it off and no port is opened. |
| `AVL_BRIDGE_PORT` | Queue bridge loopback port. Default `9477`. |
| `AVL_BRIDGE_COMMAND_TIMEOUT_MS` | How long a queued command waits for the game's result. Default `10000`. |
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
| `avl_get_diagnostics` | pipe | yes | Recent structured Lua errors. |
| `avl_get_version` | no | yes | SDK, manifest and (when connected) DLL build info. Never raises for a missing game. |

### Scripts

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_list_scripts` | no | yes | List `.lua` files under the scripts root. |
| `avl_read_script` | no | yes | Read one script file. |
| `avl_write_script` | no | no | Create a script file; replaces one only with `overwrite: true`. |
| `avl_delete_script` | no | no | Delete one script file. |
| `avl_new_script` | no | no | Scaffold from a template: `basic`, `aimbot`, `visual`, `menu-heavy`, `library`. |
| `avl_reload_scripts` | queue | no | Reload every loaded script. |
| `avl_script_manage` | pipe | no | list / load / reload / unload / push_custom for one script. |

The file tools only touch `.lua` files inside the scripts root. A path with a `..` segment, an
absolute path outside the root, or a path that leaves the root through a link or junction is
refused. Files are capped at 1 MiB.

### Schema and abilities

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_lookup_class` | no | yes | Class, full inheritance chain, every field with its kind. |
| `avl_lookup_enum` | no | yes | Enum with every name and value. |
| `avl_schema_read` | pipe | yes | Resolve `class.field` through schema binding. |
| `avl_search_abilities` | queue, else snapshot | yes | Fuzzy search abilities by name, hero or class. |
| `avl_get_ability_info` | queue, else snapshot | yes | One ability: properties and upgrades. |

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
(`{ "abilities": [{ "name", "hero", "class", "properties"?, "upgrades"? }] }`) only when the queue
bridge is off or no game is polling. With neither source they raise `AbilityDataError`.

### Game

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_game_status` | pipe | yes | Connection + api_version/build/map/local hero. |
| `avl_game_query` | pipe | yes | Enumerate live entities of a class. |
| `avl_get_entities` | queue | yes | Entities filtered by kind and distance. |
| `avl_get_hero_abilities` | queue | yes | A hero's abilities: slot, level, cooldown, can_cast. |
| `avl_get_modifiers` | queue | yes | Modifiers on an entity. |
| `avl_get_local_player` | queue | yes | Local player slot, hero, team, health, position. |
| `avl_get_logs` | queue | yes | Recent script console output. |
| `avl_get_event_log` | queue | yes | Recent captured events. |

### Menu

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_menu_query` | pipe | yes | Read menu value by dot-path. |
| `avl_menu_set` | pipe | no | Write menu value by dot-path. |
| `avl_get_config` | queue | yes | Read a config value by path segments, with type and existence. |
| `avl_set_config` | queue | no | Write a config value; the game validates it against the menu schema. |

### Run

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_run_lua` | pipe | no | Run a Lua snippet in scratch or persist scope. |
| `avl_check_script` | no | yes | Stdlib-less static type-check against the manifest. |
| `avl_migrate_script` | no | yes | Codemod driven by the manifest's legacy table. |

There is no formatter tool: running `stylua` would need a child process, which this server does
not start.

### Misc

| Tool | Needs game | Read-only | What it does |
| --- | --- | --- | --- |
| `avl_screenshot` | pipe | yes | Grab a PNG/JPG frame. |
| `avl_trace_event` | pipe | no | Capture hook params for a bounded window. |

## Queue bridge

Queue-backed tools put a command in a queue inside this process and wait for the game to fetch
it and post a result. The game side of this is not in a game build yet, so the bridge ships
switched off: without `AVL_BRIDGE_HTTP=1` no port is opened and every queue-backed tool raises
`BridgeUnavailableError`.

With `AVL_BRIDGE_HTTP=1` the server listens on `127.0.0.1:<AVL_BRIDGE_PORT>` and expects the game
to call, from its frame callback:

| Request | Body | Reply |
| --- | --- | --- |
| `GET /v1/poll` | none | `200 { "commands": [{ "id", "op", "args", "timeout_ms" }] }`, up to 16 per poll, empty when idle |
| `POST /v1/result` | `{ "id", "ok", "data"?, "error"? }` | `200 { "ok": true }`, or `404` when the id is unknown or already timed out |

Every request needs `Authorization: Bearer <token>`, where the token is the one the game wrote to
`livebridge.json`. Each command id is a UUID.

| Outcome | Error |
| --- | --- |
| Bridge off, bad port, or port in use | `BridgeUnavailableError` |
| No authenticated poll in the last 3 s | `BridgeNotConnectedError`, raised at once |
| No result within the timeout | `BridgeTimeoutError`; says whether the game picked the command up |
| Game answered `ok: false` | `BridgeCommandError` with the game's error text |
| Game answered `ok: true` with the wrong payload shape | `BridgeProtocolError` |

Ops and the `data` each must return:

| Tool | Op | Args | `data` |
| --- | --- | --- | --- |
| `avl_reload_scripts` | `scripts.reload_all` | none | `{ reloaded: string[], failed: [{ script, error }] }` |
| `avl_search_abilities` | `game.abilities` | none | `{ abilities: [{ name, hero, class }] }` |
| `avl_get_ability_info` | `game.ability_info` | `{ name }` | `{ name, properties, upgrades }` |
| `avl_get_hero_abilities` | `game.hero_abilities` | `{ hero }` (`"local"` or codename) | `{ hero, abilities: [{ slot, name, level, cooldown, can_cast }] }` |
| `avl_get_entities` | `game.entities` | `{ limit, kind?, within?, origin? }` | `{ total, entities: [{ handle, kind, class, position }] }` |
| `avl_get_modifiers` | `game.modifiers` | `{ entity }` (`"local"` or handle) | `{ entity, modifiers: [{ name, duration_remaining, stacks, source }] }` |
| `avl_get_local_player` | `game.local_player` | none | `{ player_slot, hero, team, health, position }` |
| `avl_get_logs` | `run.logs` | `{ tail, after_tick? }` | `{ entries: [{ tick, scope, level, text }] }` |
| `avl_get_event_log` | `trace.event_log` | `{ tail, event? }` | `{ events: [{ tick, name, payload }] }` |
| `avl_get_version` | `game.version` | none | `{ dll, built_at }` |
| `avl_get_config` | `menu.get_config` | `{ path }` | `{ path, value, type, exists }` |
| `avl_set_config` | `menu.set_config` | `{ path, value }` | `{ path, old_value, new_value }` |

## Security

- No child_process, no shell, no eval, no `Function(...)`. Every arg crosses as JSON only.
- The pipe bridge is Windows-only: `net.createConnection({ path: \\\\.\\pipe\\<name> })`.
- Discovery file is read via `fs.promises.readFile` (no shell globs, no path traversal) and
  its pipe name is regex-validated before use.
- The session token from the discovery file is written verbatim as the first bridge message
  and never logged.
- Each live op is rate-limited at 20 req/s (token bucket).
- No HTTP listener and no TCP socket unless `AVL_BRIDGE_HTTP=1`. When on, the queue bridge binds
  `127.0.0.1` only, never `0.0.0.0`, and refuses any request without the session token, with a
  non-loopback `Host`, or with an `Origin` header (so a web page cannot reach it).
- Script file tools are confined to the scripts root: `.lua` only, no `..`, no link escapes,
  1 MiB cap, and no overwrite without `overwrite: true`.
