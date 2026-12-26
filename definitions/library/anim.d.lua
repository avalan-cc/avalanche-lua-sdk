---@meta

---Keyed animation state. Each function keeps a number under a string key, private to the calling script, and moves it toward a target using the frame time.
---@class animlib
anim = {}

---Moves the value stored under `key` toward `max` when `up` is true, or toward `min` when it is false, by `speed` per second, clamped to min..max, and returns it.
---
---A new key starts at 1 when `up` is true and 0 otherwise. Keys are private to the calling script.
---@param key string
---@param up boolean
---@param speed number?
---@param min number?
---@param max number?
---@return number
function anim.step(key, up, speed, min, max) end

---Like `anim.step`, but a value already outside min..max is walked back toward the range by `speed` per second instead of being snapped into it.
---@param key string
---@param up boolean
---@param speed number?
---@param min number?
---@param max number?
---@return number
function anim.step_no_clamp(key, up, speed, min, max) end

---Moves the value stored under `key` a frame-rate independent step toward `target` (exponential approach, rate `speed`) and returns it. A new key starts at `target`.
---@param key string
---@param target number
---@param speed number?
---@return number
function anim.smooth(key, target, speed) end

---Smoothly moves the value stored under `key` toward 1 when `on` is true or 0 when it is false (rate `speed`) and returns it scaled by `max`. A new key starts at its target.
---@param key string
---@param on boolean
---@param speed number?
---@param max number?
---@return number
function anim.fade(key, on, speed, max) end

---Forgets the value stored under `key`, so the next call starts fresh.
---@param key string
function anim.reset(key) end

---Forgets every value the calling script has stored.
function anim.reset_all() end
