---@meta

---JSON text conversion and a small JSON file store. The file store is one folder shared by all scripts.
---@class jsonlib
json = {}

---Converts `value` to JSON text. `pretty` adds line breaks and indentation. Fails when the value is too large or cannot be encoded.
---@param value any
---@param pretty? boolean
---@return string?
---@return string? error
function json.encode(value, pretty) end

---Parses JSON text and returns the value. JSON `null` becomes nil with no message.
---@param text string
---@return any?
---@return string? error
function json.decode(text) end

---Writes `value` as JSON to the shared store and returns true. Characters in `name` other than letters, digits, `_`, `-` and `.` are removed, and `.json` is appended when missing.
---@param name string
---@param value table
---@param pretty? boolean
---@return boolean?
---@return string? error
function json.save(name, value, pretty) end

---Reads and parses a file from the shared store. Fails when the file is missing, larger than 4 MiB or not valid JSON.
---@param name string
---@return any?
---@return string? error
function json.load(name) end

---Whether the shared store has a file called `name`. The name is cleaned the same way as in `json.save`.
---@param name string
---@return boolean
function json.exists(name) end

---Deletes a file from the shared store and returns true. Fails when it does not exist or cannot be deleted.
---@param name string
---@return boolean?
---@return string? error
function json.remove(name) end

---File names in the shared store, including the `.json` extension.
---@return string[]
function json.list() end
