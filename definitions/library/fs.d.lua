---@meta

---Files in the calling script's own folder. Trusted scripts can also use subfolders and read files at absolute paths.
---A flat name has no folder part. Relative paths start at the script's folder and cannot leave it. Absolute paths are read-only.
---@class fslib
fs = {}

---An open file returned by `fs.open`. It closes when it is garbage collected.
---@class File
local File = {}

---Reads from the current position. `format` is "a" for the rest of the file, "l" for a line without its line break, "L" for a line with it, "n" for a number, or a byte count. The default is "a".
---
---Returns nil at the end of the file for "l", "L" and "n", and when the file is closed. A leading `*` in `format` is accepted.
---@param format? any
---@return any?
function File:read(format) end

---Writes `text` at the current position, or at the end in append mode, and returns true.
---@param text string
---@return boolean?
---@return string? error
function File:write(text) end

---The remaining lines as an array, not an iterator. Empty when the file is closed.
---@return string[]
function File:lines() end

---Moves the position by `offset` bytes from "set" (start), "cur" (current) or "end", and returns the new position in bytes from the start.
---@param whence? string
---@param offset? integer
---@return integer?
---@return string? error
function File:seek(whence, offset) end

---Writes buffered data to disk and returns true. Does nothing for a file opened for reading.
---@return boolean?
---@return string? error
function File:flush() end

---Whether the file is still open.
---@return boolean
---@nodiscard
function File:is_open() end

---Closes the file. Returns false when it was already closed.
---@return boolean
function File:close() end

---Contents of the file `name` in the script's folder. `name` must be flat. Fails when the file is missing or larger than 1 MiB.
---@param name string
---@return string?
---@return string? error
function fs.read(name) end

---Replaces the file `name` in the script's folder with `text` and returns true. `name` must be flat and `text` at most 1 MiB.
---@param name string
---@param text string
---@return boolean?
---@return string? error
function fs.write(name, text) end

---Names of the files in the script's folder. Subfolders are not listed.
---@return string[]
function fs.list() end

---Whether `path` exists. Any script can test a flat name in its own folder; other paths need a trusted script and return false otherwise.
---
---A flat name matches files only; other paths match files and folders.
---@param path string
---@return boolean
function fs.exists(path) end

---Deletes a file and returns true. Any script can delete a flat name in its own folder. Trusted scripts can also delete files in subfolders, and empty folders.
---@param path string
---@return boolean?
---@return string? error
function fs.remove(path) end

---Opens a file. `mode` is "r", "w" or "a", with optional "+" for read and write and "b" to keep carriage returns when reading lines. Needs a trusted script.
---
---"w" and "a" create the file and its missing folders. Absolute paths can only be opened with "r".
---@param path string
---@param mode? string
---@return File?
---@return string? error
function fs.open(path, mode) end

---All lines of a file as an array, without line breaks. Needs a trusted script.
---@param path string
---@return string[]?
---@return string? error
function fs.lines(path) end

---Moves or renames a file inside the script's folder, replacing `to` if it exists, and returns true. Needs a trusted script.
---@param from string
---@param to string
---@return boolean?
---@return string? error
function fs.rename(from, to) end
