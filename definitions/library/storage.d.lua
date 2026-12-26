---@meta

---A key/value store private to the calling script. Values live in memory until `storage.save` writes them to disk.
---Values are booleans, numbers and strings. A string can be 256 KiB and a script can store 4 MiB in total.
---@class storagelib
storage = {}

---The value stored under `key`, or nil when there is none.
---@param key string
---@return any?
function storage.get(key) end

---Stores `value` under `key` and returns true. A nil value removes the key. Fails for other types and when a size limit is exceeded.
---@param key string
---@param value any
---@return boolean?
---@return string? error
function storage.set(key, value) end

---Whether a value is stored under `key`.
---@param key string
---@return boolean
function storage.has(key) end

---Removes `key`. Returns false when it was not stored.
---@param key string
---@return boolean
function storage.remove(key) end

---Removes all of the script's keys from memory. The file on disk is unchanged until `storage.save`.
function storage.clear() end

---The script's keys in no particular order.
---@return string[]
function storage.keys() end

---How many keys the script has stored.
---@return integer
function storage.count() end

---Approximate memory used by the script's values, in bytes.
---@return integer
function storage.size_bytes() end

---Writes the script's keys to disk and returns true.
---@return boolean?
---@return string? error
function storage.save() end

---Reads the script's file from disk into memory and returns true. Keys that are not in the file are kept. Fails when nothing was saved.
---@return boolean?
---@return string? error
function storage.load() end

---The script's keys and values as a JSON object.
---@return string
function storage.to_json() end

---Stores every boolean, number and string of a JSON object and returns true. Other existing keys are kept. Fails when no value could be stored.
---@param text string
---@return boolean?
---@return string? error
function storage.from_json(text) end

---The value that the script named `scope` stored under `key`, or nil when there is none. Reading another script's values needs a trusted script and returns nil otherwise.
---@param scope string
---@param key string
---@return any?
function storage.get_scoped(scope, key) end

---Stores `value` under `key` for the script named `scope` and returns true. A nil value removes the key. Needs a trusted script.
---@param scope string
---@param key string
---@param value any
---@return boolean?
---@return string? error
function storage.set_scoped(scope, key, value) end

---Adds `name` to the script's bucket list. Returns false when `name` is empty. Keys belong to a bucket when they start with "bucket:<name>:".
---@param name string
---@return boolean
function storage.create_bucket(name) end

---Removes `name` from the bucket list and deletes the keys that start with "bucket:<name>:". Returns false when `name` is empty.
---@param name string
---@return boolean
function storage.remove_bucket(name) end

---Names added with `storage.create_bucket`. The list is not saved to disk.
---@return string[]
function storage.buckets() end
