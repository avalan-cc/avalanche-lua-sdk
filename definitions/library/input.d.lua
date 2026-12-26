---@meta

---Keyboard and mouse state: held keys, per-script press and release edges, cursor position, wheel movement and the overlay's menu, cursor and typing state.
---Keys use Win32 virtual-key numbering (`Key`).
---@class inputlib
input = {}

---Keyboard and mouse keys in Win32 virtual-key numbering. The bindings convert ImGui key codes and stored menu bind codes to and from these values.
---@enum Key
Key = {
    ---No key.
    NONE = 0,
    MOUSE_LEFT = 1,
    MOUSE_RIGHT = 2,
    MOUSE_MIDDLE = 4,
    MOUSE_X1 = 5,
    MOUSE_X2 = 6,
    BACKSPACE = 8,
    TAB = 9,
    ENTER = 13,
    KEYPAD_ENTER = 13,
    ---Either Shift key.
    SHIFT = 16,
    ---Either Ctrl key.
    CTRL = 17,
    ---Either Alt key.
    ALT = 18,
    PAUSE = 19,
    CAPS_LOCK = 20,
    ESCAPE = 27,
    SPACE = 32,
    PAGE_UP = 33,
    PAGE_DOWN = 34,
    END = 35,
    HOME = 36,
    LEFT_ARROW = 37,
    UP_ARROW = 38,
    RIGHT_ARROW = 39,
    DOWN_ARROW = 40,
    PRINT_SCREEN = 44,
    INSERT = 45,
    DELETE = 46,
    DIGIT_0 = 48,
    DIGIT_1 = 49,
    DIGIT_2 = 50,
    DIGIT_3 = 51,
    DIGIT_4 = 52,
    DIGIT_5 = 53,
    DIGIT_6 = 54,
    DIGIT_7 = 55,
    DIGIT_8 = 56,
    DIGIT_9 = 57,
    A = 65,
    B = 66,
    C = 67,
    D = 68,
    E = 69,
    F = 70,
    G = 71,
    H = 72,
    I = 73,
    J = 74,
    K = 75,
    L = 76,
    M = 77,
    N = 78,
    O = 79,
    P = 80,
    Q = 81,
    R = 82,
    S = 83,
    T = 84,
    U = 85,
    V = 86,
    W = 87,
    X = 88,
    Y = 89,
    Z = 90,
    LEFT_SUPER = 91,
    RIGHT_SUPER = 92,
    MENU = 93,
    KEYPAD_0 = 96,
    KEYPAD_1 = 97,
    KEYPAD_2 = 98,
    KEYPAD_3 = 99,
    KEYPAD_4 = 100,
    KEYPAD_5 = 101,
    KEYPAD_6 = 102,
    KEYPAD_7 = 103,
    KEYPAD_8 = 104,
    KEYPAD_9 = 105,
    KEYPAD_MULTIPLY = 106,
    KEYPAD_ADD = 107,
    KEYPAD_SUBTRACT = 109,
    KEYPAD_DECIMAL = 110,
    KEYPAD_DIVIDE = 111,
    F1 = 112,
    F2 = 113,
    F3 = 114,
    F4 = 115,
    F5 = 116,
    F6 = 117,
    F7 = 118,
    F8 = 119,
    F9 = 120,
    F10 = 121,
    F11 = 122,
    F12 = 123,
    F13 = 124,
    F14 = 125,
    F15 = 126,
    F16 = 127,
    F17 = 128,
    F18 = 129,
    F19 = 130,
    F20 = 131,
    F21 = 132,
    F22 = 133,
    F23 = 134,
    F24 = 135,
    NUM_LOCK = 144,
    SCROLL_LOCK = 145,
    KEYPAD_EQUAL = 146,
    LEFT_SHIFT = 160,
    RIGHT_SHIFT = 161,
    LEFT_CTRL = 162,
    RIGHT_CTRL = 163,
    LEFT_ALT = 164,
    RIGHT_ALT = 165,
    APP_BACK = 166,
    APP_FORWARD = 167,
    SEMICOLON = 186,
    EQUAL = 187,
    COMMA = 188,
    MINUS = 189,
    PERIOD = 190,
    SLASH = 191,
    GRAVE_ACCENT = 192,
    LEFT_BRACKET = 219,
    BACKSLASH = 220,
    RIGHT_BRACKET = 221,
    APOSTROPHE = 222,
    OEM_102 = 226,
}

---Mouse buttons for the ui mouse queries, in ImGui numbering.
---@enum MouseButton
MouseButton = {
    LEFT = 0,
    RIGHT = 1,
    MIDDLE = 2,
}

---True while `key` is held in game. Codes outside 0..255 return false.
---@param key Key
---@return boolean
---@nodiscard
function input.is_key_down(key) end

---True on the first call after `key` went down, tracked per script; false while the user is typing.
---@param key Key
---@return boolean
---@nodiscard
function input.is_key_pressed(key) end

---True on the first call after `key` came up, tracked per script; false while the user is typing.
---@param key Key
---@return boolean
---@nodiscard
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
---@nodiscard
function input.is_cursor_in_rect(pos, size) end

---True while the overlay draws the mouse cursor.
---@return boolean
---@nodiscard
function input.is_cursor_visible() end

---True when the menu is closed and the cursor is hidden. It does not report whether a match is running.
---@return boolean
---@nodiscard
function input.is_in_game() end

---True while a text field has keyboard focus.
---@return boolean
---@nodiscard
function input.is_typing() end

---Vertical wheel movement this frame, summed from the wheel window messages; positive is away from the user. Every caller in the same frame gets the same value.
---@return integer
function input.mouse_wheel() end

---Horizontal wheel movement this frame, summed from the wheel window messages. Every caller in the same frame gets the same value.
---@return integer
function input.mouse_wheel_h() end

---True while `button` is held in the latest overlay frame.
---@param button? MouseButton
---@return boolean
---@nodiscard
function input.is_mouse_down(button) end

---True when `button` went down in the latest overlay frame.
---@param button? MouseButton
---@return boolean
---@nodiscard
function input.is_mouse_clicked(button) end

---True when `button` was released in the latest overlay frame.
---@param button? MouseButton
---@return boolean
---@nodiscard
function input.is_mouse_released(button) end

---True when `button` was double-clicked in the latest overlay frame.
---@param button? MouseButton
---@return boolean
---@nodiscard
function input.is_mouse_double_clicked(button) end
