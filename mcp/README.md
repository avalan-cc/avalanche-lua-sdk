# @avalan-cc/lua-sdk-mcp

MCP stdio server for the Avalanche Lua SDK. Exposes 15 `avl_*` tools: five offline
(manifest-backed API lookup, type-check, migration), ten live (bridged to the running game over
a Windows named pipe).

## Install / build

```powershell
npm install
npm run build
node dist/index.js --help
```

Or publish-and-run (when the package is published):

```powershell
npx -y @avalan-cc/lua-sdk-mcp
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
| `LOCALAPPDATA` | Standard Windows path; bridge discovery read from `%LOCALAPPDATA%\Avalanche\livebridge.json`. |

The on-disk manifest cache lives at `%LOCALAPPDATA%\Avalanche\mcp-cache\api-manifest.json`
with a 24h TTL. A snapshot ships inside the package under `snapshot/manifest.json` so offline
tools work even with no network and a cold cache.

## Tools

### Offline (no live game needed)

| Tool | Read-only | What it does |
| --- | --- | --- |
| `avl_search_api` | yes | Fuzzy search function names + descriptions. |
| `avl_get_api` | yes | Full entry for one function or whole namespace. |
| `avl_get_doc` | yes | Guide/example corpus lookup by id or topic. |
| `avl_check_script` | yes | Stdlib-less static type-check against the manifest. |
| `avl_migrate_script` | yes | Codemod driven by the manifest's legacy table. |

### Live (require `%LOCALAPPDATA%\Avalanche\livebridge.json`)

| Tool | Read-only | What it does |
| --- | --- | --- |
| `avl_game_status` | yes | Connection + api_version/build/map/local hero. |
| `avl_run_lua` | no | Run a Lua snippet in scratch or persist scope. |
| `avl_script_manage` | no | list / load / reload / unload / push_custom. |
| `avl_get_diagnostics` | yes | Recent structured Lua errors. |
| `avl_menu_query` | yes | Read menu value by dot-path. |
| `avl_menu_set` | no | Write menu value by dot-path. |
| `avl_game_query` | yes | Enumerate live entities of a class. |
| `avl_schema_read` | yes | Resolve `class.field` through schema binding. |
| `avl_trace_event` | no | Capture hook params for a bounded window. |
| `avl_screenshot` | yes | Grab a PNG/JPG frame. |

All read-only tools are flagged with the MCP `readOnlyHint` annotation so clients can
auto-approve them.

## Security

- No child_process, no shell, no eval, no `Function(...)`. Every arg crosses as JSON only.
- Live bridge is Windows-only: `net.createConnection({ path: \\\\.\\pipe\\<name> })`.
- Discovery file is read via `fs.promises.readFile` (no shell globs, no path traversal) and
  its pipe name is regex-validated before use.
- The session token from the discovery file is written verbatim as the first bridge message
  and never logged.
- Each live op is rate-limited at 20 req/s (token bucket).
- No HTTP listener, no 0.0.0.0 bind, no raw TCP.
