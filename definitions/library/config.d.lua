---@meta

---The host's menu options: find them by slug, read and write them by slug or id, list their choices, and watch values for changes.
---@class configlib
config = {}

---The integer id of the option named `slug`, or nil when no option has that slug. The id is accepted wherever an option is.
---@param slug string
---@return integer?
function config.find(slug) end

---The value of an option given by slug string or integer id: boolean, integer, number, string, a Key for keybinds, or a Color for colors. Nil for an unknown option.
---@param option any
---@return any
function config.get(option) end

---Writes an option given by slug string or integer id, clamped to its range; colors take a ColorValue and keybinds a Key. A slug that names no option is written to the script key store (booleans, numbers and colors; strings are refused). Returns false when the write is refused.
---@param option any
---@param value any
---@return boolean
function config.set(option, value) end

---The choice labels of an enum or combo option given by slug, in order. Empty for other options.
---@param option string
---@return string[]
function config.choices(option) end

---Every registered option as rows {slug, label, type}; `type` is "bool", "int", "float", "enum", "color", "keybind", "string" or "unknown".
---@return table[]
function config.list() end

---Polls `getter()` every game tick and calls `on_change(current, previous)` when its result changes (raw equality). Returns the watcher id, or 0 when it could not be created.
---@param getter function
---@param on_change function
---@return integer
function config.watch(getter, on_change) end

---Stops the watcher `id`. Returns false when no such watcher exists.
---@param id integer
---@return boolean
function config.unwatch(id) end

---The number of active watchers across all scripts.
---@return integer
function config.watch_count() end
