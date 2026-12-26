---@meta

---@alias EventOptions table

---One event. Any number of scripts can subscribe to it.
---@class Event
local Event = {}

---Calls `handler` with the event's arguments every time the event fires. The subscription ends when the script unloads.
---
---```lua
---local sub = events.menu_opened:on(function() log.info("menu opened") end)
---sub:remove()
---```
---@param handler function
---@param options? EventOptions
---@return Subscription
function Event:on(handler, options) end

---Removes all of the calling script's handlers from this event and returns how many were removed.
---@return integer
function Event:remove_all() end

---Calls every handler of this event, in all scripts, with `args`. Handler errors are reported and do not reach the caller.
---@param ... any
function Event:fire(...) end

---Sets the shortest time in milliseconds between two firings of this event, for all scripts. 0 removes the limit.
---@param interval integer
function Event:set_throttle_ms(interval) end

---The limit set by `set_throttle_ms` in milliseconds, or 0 when there is none.
---@return integer
function Event:throttle_ms() end

---One handler added with `Event:on`.
---@class Subscription
local Subscription = {}

---Removes the handler. Returns false when it was already removed.
---@return boolean
function Subscription:remove() end

---Whether the handler is still registered. A handler switched off with `set_enabled` is still registered.
---@return boolean
---@nodiscard
function Subscription:is_active() end

---Switches the handler on or off without removing it. Switching it on also restores a handler that was switched off after repeated errors. Returns false when the handler was already removed.
---@param enabled boolean
---@return boolean
function Subscription:set_enabled(enabled) end

---Fires once per overlay frame. Draw calls made here appear on the overlay.
---
---Callable only in `draw` context.
---@class Event_draw : Event
local Event_draw = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_draw:on(handler, opts) end

---@type Event_draw
events.draw = nil

---Fires while the menu's preview panel is drawn. `rect` is the panel area `{x, y, w, h}` in pixels.
---
---Callable only in `draw` context.
---@class Event_preview_draw : Event
local Event_preview_draw = {}

---@param handler fun(rect: table)
---@param opts? EventOptions
---@return Subscription
function Event_preview_draw:on(handler, opts) end

---@type Event_preview_draw
events.preview_draw = nil

---Fires on the game thread at the start of the per-frame script pass.
---
---Callable only in `game` context.
---@class Event_pre_render : Event
local Event_pre_render = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_pre_render:on(handler, opts) end

---@type Event_pre_render
events.pre_render = nil

---Fires on the game thread in the per-frame script pass, after `pre_render`.
---
---Callable only in `game` context.
---@class Event_present : Event
local Event_present = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_present:on(handler, opts) end

---@type Event_present
events.present = nil

---Fires on the game thread at the end of the per-frame script pass, after `present`.
---
---Callable only in `game` context.
---@class Event_post_render : Event
local Event_post_render = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_post_render:on(handler, opts) end

---@type Event_post_render
events.post_render = nil

---Fires on the game thread once per frame while in a match. Use it for logic, not for drawing.
---
---Callable only in `game` context.
---@class Event_frame : Event
local Event_frame = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_frame:on(handler, opts) end

---@type Event_frame
events.frame = nil

---Fires on the game thread once per frame, also outside a match. Use `events.draw` for drawing.
---
---Callable only in `game` context.
---@class Event_render : Event
local Event_render = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_render:on(handler, opts) end

---@type Event_render
events.render = nil

---Fires when a key is pressed. `key` is a Win32 virtual-key code and `is_down` is true. A handler that returns true claims the press.
---@class Event_key_down : Event
local Event_key_down = {}

---@param handler fun(key: integer, is_down: boolean)
---@param opts? EventOptions
---@return Subscription
function Event_key_down:on(handler, opts) end

---@type Event_key_down
events.key_down = nil

---Fires when a key is released. `key` is a Win32 virtual-key code and `is_down` is false. A handler that returns true claims the release.
---@class Event_key_up : Event
local Event_key_up = {}

---@param handler fun(key: integer, is_down: boolean)
---@param opts? EventOptions
---@return Subscription
function Event_key_up:on(handler, opts) end

---@type Event_key_up
events.key_up = nil

---Fires for every key press and release, after `key_down` or `key_up`. `key` is a Win32 virtual-key code. A handler that returns true claims the input.
---@class Event_input : Event
local Event_input = {}

---@param handler fun(key: integer, is_down: boolean)
---@param opts? EventOptions
---@return Subscription
function Event_input:on(handler, opts) end

---@type Event_input
events.input = nil

---Fires when the mouse wheel turns. A handler that returns true claims the scroll.
---@class Event_scroll : Event
local Event_scroll = {}

---@param handler fun(delta: integer, is_horizontal: boolean)
---@param opts? EventOptions
---@return Subscription
function Event_scroll:on(handler, opts) end

---@type Event_scroll
events.scroll = nil

---Fires when the menu opens.
---@class Event_menu_opened : Event
local Event_menu_opened = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_menu_opened:on(handler, opts) end

---@type Event_menu_opened
events.menu_opened = nil

---Fires when the menu closes.
---@class Event_menu_closed : Event
local Event_menu_closed = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_menu_closed:on(handler, opts) end

---@type Event_menu_closed
events.menu_closed = nil

---Fires when the mouse cursor becomes visible.
---@class Event_cursor_shown : Event
local Event_cursor_shown = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_cursor_shown:on(handler, opts) end

---@type Event_cursor_shown
events.cursor_shown = nil

---Fires when the mouse cursor is hidden.
---@class Event_cursor_hidden : Event
local Event_cursor_hidden = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_cursor_hidden:on(handler, opts) end

---@type Event_cursor_hidden
events.cursor_hidden = nil

---Fires when text input starts.
---@class Event_typing_started : Event
local Event_typing_started = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_typing_started:on(handler, opts) end

---@type Event_typing_started
events.typing_started = nil

---Fires when text input ends.
---@class Event_typing_ended : Event
local Event_typing_ended = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_typing_ended:on(handler, opts) end

---@type Event_typing_ended
events.typing_ended = nil

---Fires for lines written to the script console. `severity` is 0 debug, 1 info, 2 warning or 3 error. Lines written while queued events are being delivered do not fire it.
---@class Event_console_output : Event
local Event_console_output = {}

---@param handler fun(text: string, severity: integer)
---@param opts? EventOptions
---@return Subscription
function Event_console_output:on(handler, opts) end

---@type Event_console_output
events.console_output = nil

---Fires after a script loaded successfully. `script` is its name.
---@class Event_loaded : Event
local Event_loaded = {}

---@param handler fun(script: string)
---@param opts? EventOptions
---@return Subscription
function Event_loaded:on(handler, opts) end

---@type Event_loaded
events.loaded = nil

---Fires when a script is about to be unloaded, while it can still run code. `script` is its name.
---@class Event_unload : Event
local Event_unload = {}

---@param handler fun(script: string)
---@param opts? EventOptions
---@return Subscription
function Event_unload:on(handler, opts) end

---@type Event_unload
events.unload = nil

---Fires after a script was reloaded. `script` is its name.
---@class Event_reloaded : Event
local Event_reloaded = {}

---@param handler fun(script: string)
---@param opts? EventOptions
---@return Subscription
function Event_reloaded:on(handler, opts) end

---@type Event_reloaded
events.reloaded = nil

---Fires once per script after the startup scripts have loaded. A script loaded later receives it after its own load.
---@class Event_scripts_loaded : Event
local Event_scripts_loaded = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_scripts_loaded:on(handler, opts) end

---@type Event_scripts_loaded
events.scripts_loaded = nil
