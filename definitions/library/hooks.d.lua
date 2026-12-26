---@meta

---Read access to the DLL's hook registry, and function hooks owned by scripts.
---A registry row is `{name, kind, module, symbol, installed, latent}`. Kinds are "vmt", "detour", "iat", "eat", "callback" and "overlay".
---@class hookslib
hooks = {}

---Version tag of the hook registry.
hooks.VERSION = "avalanche.hooks.v3"

---A hook installed by the script with `hooks.detour` or `hooks.vmt`. It is removed when the script unloads.
---@class HookHandle
local HookHandle = {}

---Calls the original function with up to 6 integer arguments and returns its result as an integer. Missing arguments are 0. Returns nil when there is no original.
---@param ... integer
---@return integer?
function HookHandle:call_original(...) end

---Whether the hook is still installed.
---@return boolean
---@nodiscard
function HookHandle:is_active() end

---Removes the hook. Does nothing when it was already removed.
function HookHandle:remove() end

---Hooks the function at `address`. `callback` receives one table with the 6 integer arguments.
---
---A number or boolean returned by `callback` becomes the function's result and the original is not called. Returning nothing calls the original.
---
---Requires capability `hooks`.
---@param address integer
---@param callback function
---@return HookHandle?
---@return string? error
function hooks.detour(address, callback) end

---Hooks virtual function number `slot` (from 0) of the object at address `instance`, for that object only. `callback` works as in `hooks.detour`.
---
---Requires capability `hooks`.
---@param instance integer
---@param slot integer
---@param callback function
---@return HookHandle?
---@return string? error
function hooks.vmt(instance, slot, callback) end

---Names of all hooks in the registry.
---@return string[]
function hooks.names() end

---All registry rows.
---@return table[]
function hooks.list() end

---The registry row of the hook `name`, or nil when it is unknown.
---@param name string
---@return table?
function hooks.info(name) end

---The kind of the hook `name`, or nil when it is unknown.
---@param name string
---@return string?
function hooks.kind(name) end

---The position of the hook `name` in the registry, from 0, or nil when it is unknown.
---@param name string
---@return integer?
function hooks.index(name) end

---The address of the function the hook `name` is installed on, or nil when it is unknown or not installed.
---@param name string
---@return integer?
function hooks.address(name) end

---Whether the hook `name` is installed and not latent.
---@param name string
---@return boolean
---@nodiscard
function hooks.is_installed(name) end

---Whether the hook `name` is marked latent in the registry. A latent hook does not count as installed.
---@param name string
---@return boolean
---@nodiscard
function hooks.is_latent(name) end

---How many hooks the registry has.
---@return integer
function hooks.count() end

---How many hooks are installed and not latent.
---@return integer
function hooks.installed_count() end

---Names of the hooks that are installed and not latent.
---@return string[]
function hooks.installed_names() end

---Names of the latent hooks.
---@return string[]
function hooks.latent_names() end

---Names of the hooks of `kind`. Empty when there are none.
---@param kind string
---@return string[]
function hooks.names_by_kind(kind) end

---Names of the hooks whose target is in `module`. The module name must match exactly.
---@param module string
---@return string[]
function hooks.names_by_module(module) end

---Hook counts as `{total, installed, latent, by_kind}`. `by_kind` maps each kind to its count.
---@return table
function hooks.summary() end

---Call statistics of the hook `name` as `{count, total_ns, avg_ns, max_ns, rejections, available}`, or nil when it is unknown. Times are nanoseconds.
---@param name string
---@return table?
function hooks.stats(name) end

---The hooks that fire a Lua event, as rows `{hook, channel}`. `channel` is the event name.
---@return table[]
function hooks.events() end

---Whether the hook `name` fires a Lua event.
---@param name string
---@return boolean
---@nodiscard
function hooks.has_event(name) end

---The name of the event that the hook `name` fires, for use as `events[name]`, or nil when it fires none.
---@param name string
---@return string?
function hooks.event_for(name) end

---How often the hook behind `event` ran since the last `hooks.reset_fire_counts`. Returns 0 when no hook fires `event`.
---@param event string
---@return integer
function hooks.fire_count(event) end

---The value of `hooks.fire_count` for every hook event, keyed by event name.
---@return table
function hooks.fire_counts() end

---Restarts the counts of `hooks.fire_count` at 0 for all scripts.
function hooks.reset_fire_counts() end
