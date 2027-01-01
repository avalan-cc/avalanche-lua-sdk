---@meta

---Event objects. Subscribe with `events.<name>:on(handler)`.
---
---`events[name]` with a name that is not listed here returns an `Event` for a script-defined event.
---@class eventslib
events = {}

---Fires once per overlay frame. Draw calls made here appear on the overlay.
---@type Event
---@field on fun(self: Event, handler: fun())
events.draw = nil

---Fires while the menu's preview panel is drawn. `rect` is the panel area `{x, y, w, h}` in pixels.
---@type Event
---@field on fun(self: Event, handler: fun(rect: table))
events.preview_draw = nil

---Fires on the game thread at the start of the per-frame script pass.
---@type Event
---@field on fun(self: Event, handler: fun())
events.pre_render = nil

---Fires on the game thread in the per-frame script pass, after `pre_render`.
---@type Event
---@field on fun(self: Event, handler: fun())
events.present = nil

---Fires on the game thread at the end of the per-frame script pass, after `present`.
---@type Event
---@field on fun(self: Event, handler: fun())
events.post_render = nil

---Fires on the game thread once per frame while in a match. Use it for logic, not for drawing.
---@type Event
---@field on fun(self: Event, handler: fun())
events.frame = nil

---Fires on the game thread once per frame, also outside a match. Use `events.draw` for drawing.
---@type Event
---@field on fun(self: Event, handler: fun())
events.render = nil

---Fires when a key is pressed. `key` is a Win32 virtual-key code and `is_down` is true. A handler that returns true claims the press.
---@type Event
---@field on fun(self: Event, handler: fun(key: integer, is_down: boolean))
events.key_down = nil

---Fires when a key is released. `key` is a Win32 virtual-key code and `is_down` is false. A handler that returns true claims the release.
---@type Event
---@field on fun(self: Event, handler: fun(key: integer, is_down: boolean))
events.key_up = nil

---Fires for every key press and release, after `key_down` or `key_up`. `key` is a Win32 virtual-key code. A handler that returns true claims the input.
---@type Event
---@field on fun(self: Event, handler: fun(key: integer, is_down: boolean))
events.input = nil

---Fires when the mouse wheel turns. A handler that returns true claims the scroll.
---@type Event
---@field on fun(self: Event, handler: fun(delta: integer, is_horizontal: boolean))
events.scroll = nil

---Fires when the menu opens.
---@type Event
---@field on fun(self: Event, handler: fun())
events.menu_opened = nil

---Fires when the menu closes.
---@type Event
---@field on fun(self: Event, handler: fun())
events.menu_closed = nil

---Fires when the mouse cursor becomes visible.
---@type Event
---@field on fun(self: Event, handler: fun())
events.cursor_shown = nil

---Fires when the mouse cursor is hidden.
---@type Event
---@field on fun(self: Event, handler: fun())
events.cursor_hidden = nil

---Fires when text input starts.
---@type Event
---@field on fun(self: Event, handler: fun())
events.typing_started = nil

---Fires when text input ends.
---@type Event
---@field on fun(self: Event, handler: fun())
events.typing_ended = nil

---Fires for lines written to the script console. `severity` is 0 debug, 1 info, 2 warning or 3 error. Lines written while queued events are being delivered do not fire it.
---@type Event
---@field on fun(self: Event, handler: fun(text: string, severity: integer))
events.console_output = nil

---Fires after a script loaded successfully. `script` is its name.
---@type Event
---@field on fun(self: Event, handler: fun(script: string))
events.loaded = nil

---Fires when a script is about to be unloaded, while it can still run code. `script` is its name.
---@type Event
---@field on fun(self: Event, handler: fun(script: string))
events.unload = nil

---Fires after a script was reloaded. `script` is its name.
---@type Event
---@field on fun(self: Event, handler: fun(script: string))
events.reloaded = nil

---Fires once in a script when that script is being unloaded, as its last event. Other scripts' unloads do not fire it; use `unload` for those.
---
---`reason` is "reload" when the script is loaded again, "user" when it was switched off or removed, "unload" when the engine drops it and "error" when its own load failed.
---@type Event
---@field on fun(self: Event, handler: fun(reason: string))
events.shutdown = nil

---Fires once per script after the startup scripts have loaded. A script loaded later receives it after its own load.
---@type Event
---@field on fun(self: Event, handler: fun())
events.scripts_loaded = nil

---One event. Any number of scripts can subscribe to it.
---@class Event
Event = {}

---Calls `handler` with the event's arguments every time the event fires. The subscription ends when the script unloads.
---@param handler function
---@param options EventOptions?
---@return Subscription
function Event:on(handler, options) end

---Removes all of the calling script's handlers from this event and returns how many were removed.
---@return integer
function Event:remove_all() end

---Calls every handler of this event, in all scripts, with `args`. Handler errors are reported and do not reach the caller.
---@param args any
function Event:fire(args) end

---Sets the shortest time in milliseconds between two firings of this event, for all scripts. 0 removes the limit.
---@param interval integer
function Event:set_throttle_ms(interval) end

---The limit set by `set_throttle_ms` in milliseconds, or 0 when there is none.
---@return integer
function Event:throttle_ms() end

---One handler added with `Event:on`.
---@class Subscription
Subscription = {}

---Removes the handler. Returns false when it was already removed.
---@return boolean
function Subscription:remove() end

---Whether the handler is still registered. A handler switched off with `set_enabled` is still registered.
---@return boolean
function Subscription:is_active() end

---Switches the handler on or off without removing it. Switching it on also restores a handler that was switched off after repeated errors. Returns false when the handler was already removed.
---@param enabled boolean
---@return boolean
function Subscription:set_enabled(enabled) end
