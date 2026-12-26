# @avalan-cc/lua-sdk-migrator

Codemod CLI that rewrites Avalanche Lua v1 scripts into v2.

## Install (pending publish)

```sh
pnpm -C migrator install
pnpm -C migrator build
node migrator/dist/cli.js --help
```

Or, once published:

```sh
npx @avalan-cc/lua-sdk-migrator <path>
```

## Usage

```
avl-migrate <path...> [options]

Options:
  --dry-run         Print the diff, do not write (default when neither
                    --write nor --stdin is given).
  --write           Write changes in place, back up each file as <file>.bak.
  --stdin           Read a single script from stdin, write migrated source
                    to stdout.
  --report <path>   Write a JSON change report to <path>.
  --map <path>      Override the legacy-map JSON path
                    (defaults to data/legacy_map.json inside the package,
                    or $AVL_LEGACY_MAP).
  --no-manifest     Skip header injection.
  --no-requires     Skip `local events = require('events')` injection.
```

Examples:

```sh
# print the plan for one file
avl-migrate scripts/old.lua

# write in place with .bak backups, save a JSON report
avl-migrate scripts/ --write --report migrator-report.json

# as a filter
cat scripts/old.lua | avl-migrate --stdin > scripts/new.lua
```

## Transform rules

Applied in this order:

1. **UI renames** (`ImGui.Begin` -> `ui.begin_window`, etc., from `data/legacy_map.json`'s
   `ui_renames`).
2. **Channel setters** (`cm_create_move = fn` -> `local _cm = events.create_move:on(fn)`;
   `callback.unset_pre_render()` -> `_pre:off()`, using the stable per-event handle name
   from the map).
3. **Namespace renames** (`Render.*` -> `render.*`, `HERO_LIB.*` -> `players.*`,
   `ChannelFire.*` -> `net.*`, etc.). Only matches a legacy prefix when followed by
   `.`, `[`, `(`, or `:` so bare locals named like a legacy namespace are left alone.
4. **Manifest header** (`manifest.ts`) — if the top of the file lacks both `-- @name`
   and `-- @api`, prepend:

   ```
   -- @name <derived-from-filename-or-first-local>
   -- @api 2
   -- @permission <inferred-caps>
   ```

   Capabilities are inferred by regex: any call to `net.*`, `usercmd.*`, `schema.*`,
   `hooks.*`, `fs.*`, `http.*`, `storage.*` adds the matching capability.

5. **`require` additions** — if a channel-setter rewrite introduced `events.*`, ensure
   `local events = require('events')` sits just below the header (idempotent: skipped
   if a matching `require` or `local events` already exists).

Each file produces a JSON change log:
`{ file, changes: [{ line, kind, before, after }], warnings: [...] }`.

## Parser choice

**Regex, not `luaparse`.** Justification:

- First-party scripts are small (a few hundred lines) and follow a narrow idiomatic
  subset (no metatables-on-channels, no dynamic `_G[...]` dispatch to legacy namespaces).
- Rules 1-3 are purely lexical name substitutions with simple boundary conditions, which
  regex handles fine and `luaparse` would only make heavier.
- Zero runtime dependencies keeps the CLI trivially installable and the published
  package small (two source files + one JSON map).
- The only non-trivial parsing is "find the end of the right-hand-side value in a
  `cm_* = <value>` assignment", for which `transform.ts` carries a small hand-written
  expression scanner that tracks strings, long brackets, comments, and bracket depth.
- If the migrator ever hits a case regex cannot express (cross-line setter chains,
  `_G.cm_create_move = ...` indirection, etc.), swapping in `luaparse` is isolated to
  `transform.ts` — the CLI, manifest, and legacy-map modules are parser-agnostic.

## Data

`data/legacy_map.json` is a generated snapshot of the v1->v2 rename table (sourced from
`map_merged.tsv`). Regenerate it from the manifest rather than editing by hand once
`scripts/sync-definitions.mjs` learns to emit it; for now it is tracked in the repo.

## License

TBD (matches the parent repo).
