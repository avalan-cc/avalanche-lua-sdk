---@meta

---Timers and named time marks. All times are game time in seconds, so they do not advance while game time stands still.
---@class timerlib
timer = {}

---A pending timer returned by `timer.after` or `timer.every`. It is cancelled when its script unloads.
---@class Timer
local Timer = {}

---Stops the timer. Returns false when it already finished, was already cancelled or belongs to another script.
---@return boolean
function Timer:cancel() end

---Runs `callback` once after `seconds`. Values below 0.001 are raised to 0.001.
---
---```lua
---timer.after(1.5, function() log.info("done") end)
---```
---@param seconds number
---@param callback function
---@return Timer
function timer.after(seconds, callback) end

---Runs `callback` every `seconds` until the timer is cancelled. Values below 0.001 are raised to 0.001.
---@param seconds number
---@param callback function
---@return Timer
function timer.every(seconds, callback) end

---Pending timers of all scripts as rows `{id, script, remaining, period}`. `remaining` and `period` are seconds; `period` is 0 for one-shot timers.
---@return table[]
function timer.list() end

---Stores the current game time under `key`. Keys are private to the calling script.
---@param key string
function timer.mark(key) end

---Seconds since `timer.mark(key)` or the last `timer.throttle(key)` that returned true. Returns 1e9 when `key` has no mark.
---@param key string
---@return number
function timer.since(key) end

---Returns true at most once per `seconds` for `key`, and marks `key` each time it returns true. Shares its keys with `timer.mark`.
---@param key string
---@param seconds number
---@return boolean
function timer.throttle(key, seconds) end

---Forgets the mark stored under `key`, so the next `timer.throttle(key)` returns true.
---@param key string
function timer.reset(key) end
