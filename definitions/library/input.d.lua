---@meta

---Keyboard and mouse state: held keys, per-script press and release edges, cursor position, wheel movement and the overlay's menu, cursor and typing state.
---
---Keys use Win32 virtual-key numbering (`Key`).
---@class inputlib
input = {}

---True while `key` is held in game. Codes outside 0..255 return false.
---@param key Key
---@return boolean
function input.is_key_down(key) end

---True on the first call after `key` went down, tracked per script; false while the user is typing.
---@param key Key
---@return boolean
function input.is_key_pressed(key) end

---True on the first call after `key` came up, tracked per script; false while the user is typing.
---@param key Key
---@return boolean
function input.is_key_released(key) end

---Converts a stored menu key code, as found in hero config tables, to a `Key`. Returns `Key.NONE` when the code has no virtual key.
---@param code integer
---@return Key
function input.config_key_to_vk(code) end

---Cursor position in overlay pixels. Falls back to the ImGui mouse position when the OS cursor cannot be read, and to (0, 0) before the overlay starts.
---@return Vec2
function input.cursor_pos() end

---Same as input.cursor_pos, as two numbers.
---@return number
---@return number
function input.cursor_pos_xy() end

---Mouse movement since the previous overlay frame, in pixels. (0, 0) before the overlay starts.
---@return Vec2
function input.mouse_delta() end

---Same as input.mouse_delta, as two numbers.
---@return number
---@return number
function input.mouse_delta_xy() end

---True when the cursor is inside the rectangle at `pos` with `size`, edges included. False when the cursor position cannot be read.
---@param pos Vec2
---@param size Vec2
---@return boolean
function input.is_cursor_in_rect(pos, size) end

---True while the overlay draws the mouse cursor.
---@return boolean
function input.is_cursor_visible() end

---True when the menu is closed and the cursor is hidden. It does not report whether a match is running.
---@return boolean
function input.is_in_game() end

---True while a text field has keyboard focus.
---@return boolean
function input.is_typing() end

---Vertical wheel movement this frame, summed from the wheel window messages; positive is away from the user. Every caller in the same frame gets the same value.
---@return integer
function input.mouse_wheel() end

---Horizontal wheel movement this frame, summed from the wheel window messages. Every caller in the same frame gets the same value.
---@return integer
function input.mouse_wheel_h() end

---True while `button` is held in the latest overlay frame.
---@param button MouseButton?
---@return boolean
function input.is_mouse_down(button) end

---True when `button` went down in the latest overlay frame.
---@param button MouseButton?
---@return boolean
function input.is_mouse_clicked(button) end

---True when `button` was released in the latest overlay frame.
---@param button MouseButton?
---@return boolean
function input.is_mouse_released(button) end

---True when `button` was double-clicked in the latest overlay frame.
---@param button MouseButton?
---@return boolean
function input.is_mouse_double_clicked(button) end
