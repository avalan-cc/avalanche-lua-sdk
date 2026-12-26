---@meta

---Immediate-mode widgets for script windows, mirroring Dear ImGui.
---Calls are recorded on the game thread and replayed on the overlay thread, so every value a widget or query returns is the previous frame's result.
---@class uilib
ui = {}

---Style color slots for ui.push_style_color and ui.style_color.
---@enum StyleColor
StyleColor = {
    TEXT = 0,
    TEXT_DISABLED = 1,
    WINDOW_BG = 2,
    CHILD_BG = 3,
    POPUP_BG = 4,
    BORDER = 5,
    BORDER_SHADOW = 6,
    FRAME_BG = 7,
    FRAME_BG_HOVERED = 8,
    FRAME_BG_ACTIVE = 9,
    TITLE_BG = 10,
    TITLE_BG_ACTIVE = 11,
    TITLE_BG_COLLAPSED = 12,
    MENU_BAR_BG = 13,
    SCROLLBAR_BG = 14,
    SCROLLBAR_GRAB = 15,
    SCROLLBAR_GRAB_HOVERED = 16,
    SCROLLBAR_GRAB_ACTIVE = 17,
    CHECK_MARK = 18,
    SLIDER_GRAB = 20,
    SLIDER_GRAB_ACTIVE = 21,
    BUTTON = 22,
    BUTTON_HOVERED = 23,
    BUTTON_ACTIVE = 24,
    HEADER = 25,
    HEADER_HOVERED = 26,
    HEADER_ACTIVE = 27,
    SEPARATOR = 28,
    SEPARATOR_HOVERED = 29,
    SEPARATOR_ACTIVE = 30,
    RESIZE_GRIP = 31,
    RESIZE_GRIP_HOVERED = 32,
    RESIZE_GRIP_ACTIVE = 33,
    TAB = 36,
    TAB_HOVERED = 35,
    TAB_SELECTED = 37,
    PLOT_LINES = 42,
    PLOT_LINES_HOVERED = 43,
    PLOT_HISTOGRAM = 44,
    PLOT_HISTOGRAM_HOVERED = 45,
    TABLE_HEADER_BG = 46,
    TABLE_BORDER_STRONG = 47,
    TABLE_BORDER_LIGHT = 48,
    TABLE_ROW_BG = 49,
    TABLE_ROW_BG_ALT = 50,
    TEXT_SELECTED_BG = 52,
    DRAG_DROP_TARGET = 54,
    NAV_WINDOWING_HIGHLIGHT = 58,
    NAV_WINDOWING_DIM_BG = 59,
    MODAL_WINDOW_DIM_BG = 60,
    CHECKBOX_SELECTED_BG = 19,
    INPUT_TEXT_CURSOR = 34,
    TAB_SELECTED_OVERLINE = 38,
    TAB_DIMMED = 39,
    TAB_DIMMED_SELECTED = 40,
    TAB_DIMMED_SELECTED_OVERLINE = 41,
    TEXT_LINK = 51,
    TREE_LINES = 53,
    DRAG_DROP_TARGET_BG = 55,
    UNSAVED_MARKER = 56,
    NAV_CURSOR = 57,
    WINDOW_SHADOW = 61,
}

---Style variables for ui.push_style_var.
---@enum StyleVar
StyleVar = {
    ALPHA = 0,
    DISABLED_ALPHA = 1,
    WINDOW_PADDING = 2,
    WINDOW_ROUNDING = 3,
    WINDOW_BORDER_SIZE = 4,
    WINDOW_MIN_SIZE = 5,
    WINDOW_TITLE_ALIGN = 6,
    CHILD_ROUNDING = 7,
    CHILD_BORDER_SIZE = 8,
    POPUP_ROUNDING = 9,
    POPUP_BORDER_SIZE = 10,
    FRAME_PADDING = 11,
    FRAME_ROUNDING = 12,
    FRAME_BORDER_SIZE = 13,
    ITEM_SPACING = 14,
    ITEM_INNER_SPACING = 15,
    INDENT_SPACING = 16,
    CELL_PADDING = 17,
    SCROLLBAR_SIZE = 18,
    SCROLLBAR_ROUNDING = 19,
    GRAB_MIN_SIZE = 21,
    GRAB_ROUNDING = 22,
    TAB_ROUNDING = 25,
    BUTTON_TEXT_ALIGN = 38,
    SELECTABLE_TEXT_ALIGN = 39,
    SEPARATOR_TEXT_BORDER_SIZE = 41,
    SEPARATOR_TEXT_ALIGN = 42,
    SEPARATOR_TEXT_PADDING = 43,
    SCROLLBAR_PADDING = 20,
    IMAGE_ROUNDING = 23,
    IMAGE_BORDER_SIZE = 24,
    TAB_BORDER_SIZE = 26,
    TAB_MIN_WIDTH_BASE = 27,
    TAB_MIN_WIDTH_SHRINK = 28,
    TAB_BAR_BORDER_SIZE = 29,
    TAB_BAR_OVERLINE_SIZE = 30,
    TABLE_ANGLED_HEADERS_ANGLE = 31,
    TABLE_ANGLED_HEADERS_TEXT_ALIGN = 32,
    TREE_LINES_SIZE = 33,
    TREE_LINES_ROUNDING = 34,
    MENU_ITEM_ROUNDING = 35,
    SELECTABLE_ROUNDING = 36,
    DRAG_DROP_TARGET_ROUNDING = 37,
    SEPARATOR_SIZE = 40,
}

---When a ui.set_next_* or ui.set_window_* call takes effect. Use one value; do not combine them.
---@enum Cond
Cond = {
    NONE = 0,
    ALWAYS = 1,
    ONCE = 2,
    FIRST_USE_EVER = 4,
    APPEARING = 8,
}

---Arrow directions for ui.arrow_button.
---@enum Direction
Direction = {
    NONE = -1,
    LEFT = 0,
    RIGHT = 1,
    UP = 2,
    DOWN = 3,
}

---Flags for ui.begin_window and ui.window.
---@enum WindowFlags
WindowFlags = {
    NONE = 0,
    NO_TITLE_BAR = 0x1,
    NO_RESIZE = 0x2,
    NO_MOVE = 0x4,
    NO_SCROLLBAR = 0x8,
    NO_SCROLL_WITH_MOUSE = 0x10,
    NO_COLLAPSE = 0x20,
    ALWAYS_AUTO_RESIZE = 0x40,
    NO_BACKGROUND = 0x80,
    NO_SAVED_SETTINGS = 0x100,
    NO_MOUSE_INPUTS = 0x200,
    MENU_BAR = 0x400,
    HORIZONTAL_SCROLLBAR = 0x800,
    NO_FOCUS_ON_APPEARING = 0x1000,
    NO_BRING_TO_FRONT_ON_FOCUS = 0x2000,
    ALWAYS_VERTICAL_SCROLLBAR = 0x4000,
    ALWAYS_HORIZONTAL_SCROLLBAR = 0x8000,
    NO_NAV_INPUTS = 0x10000,
    NO_NAV_FOCUS = 0x20000,
    UNSAVED_DOCUMENT = 0x40000,
    NO_NAV = 0x30000,
    NO_DECORATION = 0x2b,
    NO_INPUTS = 0x30200,
    ---Avalanche flag: the window keeps taking input while the menu is open.
    INTERACTIVE_WHILE_MENU_OPEN = 0x40000000,
}

---Flags for ui.begin_child.
---@enum ChildFlags
ChildFlags = {
    NONE = 0,
    BORDERS = 0x1,
    ALWAYS_USE_WINDOW_PADDING = 0x2,
    RESIZE_X = 0x4,
    RESIZE_Y = 0x8,
    AUTO_RESIZE_X = 0x10,
    AUTO_RESIZE_Y = 0x20,
    ALWAYS_AUTO_RESIZE = 0x40,
    FRAME_STYLE = 0x80,
    NAV_FLATTENED = 0x100,
}

---Flags for the ui.input_text functions.
---@enum InputTextFlags
InputTextFlags = {
    NONE = 0,
    CHARS_DECIMAL = 0x1,
    CHARS_HEXADECIMAL = 0x2,
    CHARS_UPPERCASE = 0x8,
    CHARS_NO_BLANK = 0x10,
    AUTO_SELECT_ALL = 0x1000,
    ENTER_RETURNS_TRUE = 0x40,
    CALLBACK_COMPLETION = 0x40000,
    CALLBACK_HISTORY = 0x80000,
    CALLBACK_ALWAYS = 0x100000,
    CALLBACK_CHAR_FILTER = 0x200000,
    ALLOW_TAB_INPUT = 0x20,
    CTRL_ENTER_FOR_NEW_LINE = 0x100,
    NO_HORIZONTAL_SCROLL = 0x8000,
    ALWAYS_OVERWRITE = 0x800,
    READ_ONLY = 0x200,
    PASSWORD = 0x400,
    NO_UNDO_REDO = 0x10000,
    CHARS_SCIENTIFIC = 0x4,
    CALLBACK_RESIZE = 0x400000,
    CALLBACK_EDIT = 0x800000,
    ESCAPE_CLEARS_ALL = 0x80,
    PARSE_EMPTY_REF_VAL = 0x2000,
    DISPLAY_EMPTY_REF_VAL = 0x4000,
    ELIDE_LEFT = 0x20000,
    WORD_WRAP = 0x1000000,
}

---Flags for ui.selectable.
---@enum SelectableFlags
SelectableFlags = {
    NONE = 0,
    NO_AUTO_CLOSE_POPUPS = 0x1,
    SPAN_ALL_COLUMNS = 0x2,
    ALLOW_DOUBLE_CLICK = 0x4,
    DISABLED = 0x8,
    ALLOW_OVERLAP = 0x10,
    HIGHLIGHT = 0x20,
    SELECT_ON_NAV = 0x40,
}

---Flags for ui.begin_table.
---@enum TableFlags
TableFlags = {
    NONE = 0,
    RESIZABLE = 0x1,
    REORDERABLE = 0x2,
    HIDEABLE = 0x4,
    SORTABLE = 0x8,
    NO_SAVED_SETTINGS = 0x10,
    CONTEXT_MENU_IN_BODY = 0x20,
    ROW_BG = 0x40,
    BORDERS_INNER_H = 0x80,
    BORDERS_OUTER_H = 0x100,
    BORDERS_INNER_V = 0x200,
    BORDERS_OUTER_V = 0x400,
    BORDERS_H = 0x180,
    BORDERS_V = 0x600,
    BORDERS_INNER = 0x280,
    BORDERS_OUTER = 0x500,
    BORDERS = 0x780,
    NO_BORDERS_IN_BODY = 0x800,
    NO_BORDERS_IN_BODY_UNTIL_RESIZE = 0x1000,
    SIZING_FIXED_FIT = 0x2000,
    SIZING_FIXED_SAME = 0x4000,
    SIZING_STRETCH_PROP = 0x6000,
    SIZING_STRETCH_SAME = 0x8000,
    NO_HOST_EXTEND_X = 0x10000,
    NO_HOST_EXTEND_Y = 0x20000,
    NO_KEEP_COLUMNS_VISIBLE = 0x40000,
    PRECISE_WIDTHS = 0x80000,
    NO_CLIP = 0x100000,
    PAD_OUTER_X = 0x200000,
    NO_PAD_OUTER_X = 0x400000,
    NO_PAD_INNER_X = 0x800000,
    SCROLL_X = 0x1000000,
    SCROLL_Y = 0x2000000,
    SORT_MULTI = 0x4000000,
    SORT_TRISTATE = 0x8000000,
    HIGHLIGHT_HOVERED_COLUMN = 0x10000000,
}

---Flags for ui.table_setup_column, also returned by ui.table_column_flags.
---@enum TableColumnFlags
TableColumnFlags = {
    NONE = 0,
    DISABLED = 0x1,
    DEFAULT_HIDE = 0x2,
    DEFAULT_SORT = 0x4,
    WIDTH_STRETCH = 0x8,
    WIDTH_FIXED = 0x10,
    NO_RESIZE = 0x20,
    NO_REORDER = 0x40,
    NO_HIDE = 0x80,
    NO_CLIP = 0x100,
    NO_SORT = 0x200,
    NO_SORT_ASCENDING = 0x400,
    NO_SORT_DESCENDING = 0x800,
    NO_HEADER_LABEL = 0x1000,
    NO_HEADER_WIDTH = 0x2000,
    PREFER_SORT_ASCENDING = 0x4000,
    PREFER_SORT_DESCENDING = 0x8000,
    INDENT_ENABLE = 0x10000,
    INDENT_DISABLE = 0x20000,
    ANGLED_HEADER = 0x40000,
}

---Flags for ui.tree_node and ui.collapsing_header.
---@enum TreeNodeFlags
TreeNodeFlags = {
    NONE = 0,
    SELECTED = 0x1,
    FRAMED = 0x2,
    ALLOW_OVERLAP = 0x4,
    NO_TREE_PUSH_ON_OPEN = 0x8,
    NO_AUTO_OPEN_ON_LOG = 0x10,
    DEFAULT_OPEN = 0x20,
    OPEN_ON_DOUBLE_CLICK = 0x40,
    OPEN_ON_ARROW = 0x80,
    LEAF = 0x100,
    BULLET = 0x200,
    FRAME_PADDING = 0x400,
    SPAN_AVAIL_WIDTH = 0x800,
    SPAN_FULL_WIDTH = 0x1000,
    NAV_LEFT_JUMPS_TO_PARENT = 0x20000,
    COLLAPSING_HEADER = 0x1a,
    SPAN_LABEL_WIDTH = 0x2000,
    SPAN_ALL_COLUMNS = 0x4000,
    LABEL_SPAN_ALL_COLUMNS = 0x8000,
    DRAW_LINES_NONE = 0x40000,
    DRAW_LINES_FULL = 0x80000,
    DRAW_LINES_TO_NODES = 0x100000,
}

---Flags for ui.begin_combo.
---@enum ComboFlags
ComboFlags = {
    NONE = 0,
    POPUP_ALIGN_LEFT = 0x1,
    HEIGHT_SMALL = 0x2,
    HEIGHT_REGULAR = 0x4,
    HEIGHT_LARGE = 0x8,
    HEIGHT_LARGEST = 0x10,
    NO_ARROW_BUTTON = 0x20,
    NO_PREVIEW = 0x40,
    WIDTH_FIT_PREVIEW = 0x80,
}

---Flags for the ui popup functions.
---@enum PopupFlags
PopupFlags = {
    NONE = 0,
    MOUSE_BUTTON_LEFT = 0x4,
    MOUSE_BUTTON_RIGHT = 0x8,
    MOUSE_BUTTON_MIDDLE = 0xc,
    NO_OPEN_OVER_EXISTING_POPUP = 0x80,
    NO_OPEN_OVER_ITEMS = 0x100,
    ANY_POPUP_ID = 0x400,
    ANY_POPUP_LEVEL = 0x800,
    ANY_POPUP = 0xc00,
    NO_REOPEN = 0x20,
}

---Flags for ui.begin_tab_item and ui.tab_item_button.
---@enum TabItemFlags
TabItemFlags = {
    NONE = 0,
    UNSAVED_DOCUMENT = 0x1,
    SET_SELECTED = 0x2,
    NO_CLOSE_WITH_MIDDLE_MOUSE_BUTTON = 0x4,
    NO_PUSH_ID = 0x8,
    NO_TOOLTIP = 0x10,
    NO_REORDER = 0x20,
    LEADING = 0x40,
    TRAILING = 0x80,
    NO_ASSUMED_CLOSURE = 0x100,
}

---Flags for ui.begin_tab_bar.
---@enum TabBarFlags
TabBarFlags = {
    NONE = 0,
    REORDERABLE = 0x1,
    AUTO_SELECT_NEW_TABS = 0x2,
    TAB_LIST_POPUP_BUTTON = 0x4,
    NO_CLOSE_WITH_MIDDLE_MOUSE_BUTTON = 0x8,
    NO_TAB_LIST_SCROLLING_BUTTONS = 0x10,
    NO_TOOLTIP = 0x20,
    FITTING_POLICY_SHRINK = 0x100,
    FITTING_POLICY_SCROLL = 0x200,
    DRAW_SELECTED_OVERLINE = 0x40,
    FITTING_POLICY_MIXED = 0x80,
}

---Flags for the ui slider and drag widgets.
---@enum SliderFlags
SliderFlags = {
    NONE = 0,
    ALWAYS_CLAMP = 0x600,
    LOGARITHMIC = 0x20,
    NO_ROUND_TO_FORMAT = 0x40,
    NO_INPUT = 0x80,
    WRAP_AROUND = 0x100,
    CLAMP_ON_INPUT = 0x200,
    CLAMP_ZERO_RANGE = 0x400,
    NO_SPEED_TWEAKS = 0x800,
    COLOR_MARKERS = 0x1000,
}

---Flags for ui.color_edit, ui.color_picker and ui.color_button.
---@enum ColorEditFlags
ColorEditFlags = {
    NONE = 0,
    NO_ALPHA = 0x2,
    NO_PICKER = 0x4,
    NO_OPTIONS = 0x8,
    NO_SMALL_PREVIEW = 0x10,
    NO_INPUTS = 0x20,
    NO_TOOLTIP = 0x40,
    NO_LABEL = 0x80,
    NO_SIDE_PREVIEW = 0x100,
    NO_DRAG_DROP = 0x200,
    NO_BORDER = 0x400,
    ALPHA_BAR = 0x40000,
    ALPHA_PREVIEW_HALF = 0x4000,
    HDR = 0x80000,
    DISPLAY_RGB = 0x100000,
    DISPLAY_HSV = 0x200000,
    DISPLAY_HEX = 0x400000,
    UINT8 = 0x800000,
    FLOAT = 0x1000000,
    PICKER_HUE_BAR = 0x2000000,
    PICKER_HUE_WHEEL = 0x4000000,
    INPUT_RGB = 0x10000000,
    INPUT_HSV = 0x20000000,
    NO_COLOR_MARKERS = 0x800,
    ALPHA_OPAQUE = 0x1000,
    ALPHA_NO_BG = 0x2000,
    PICKER_NO_ROTATE = 0x8000000,
}

---Opens a window, closed with `ui.end_window` whatever this returns; true when it is visible (previous frame's result).
---
---While the menu is open the window takes no input unless `flags` has `WindowFlags.INTERACTIVE_WHILE_MENU_OPEN`.
---
---Callable only in `draw` context.
---@param name string
---@param flags? WindowFlags
---@return boolean
function ui.begin_window(name, flags) end

---Closes the window opened by the last `ui.begin_window`. Does nothing when this script has no window open.
---
---Callable only in `draw` context.
function ui.end_window() end

---Opens the window `name` with default flags, runs `body` in protected mode when the window is visible, and closes the window, also after an error in `body`.
---
---Callable only in `draw` context.
---@param name string
---@param body? function
function ui.window(name, body) end

---Opens a child region of `size` pixels (0 on an axis fills the remaining space), closed with `ui.end_child` whatever this returns.
---
---True when the child is visible (previous frame's result).
---
---Callable only in `draw` context.
---@param id string
---@param size? Vec2
---@param child_flags? ChildFlags
---@param window_flags? WindowFlags
---@return boolean
function ui.begin_child(id, size, child_flags, window_flags) end

---Closes the child region opened by the last `ui.begin_child`.
---
---Callable only in `draw` context.
function ui.end_child() end

---True when the current window is appearing this frame (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_window_appearing() end

---True when the current window is collapsed (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_window_collapsed() end

---True when the current window has focus (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_window_focused() end

---True when the mouse is over the current window (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_window_hovered() end

---Screen position of the current window's top-left corner in pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.window_pos() end

---Same as ui.window_pos, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.window_pos_xy() end

---Size of the current window in pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.window_size() end

---Same as ui.window_size, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.window_size_xy() end

---Width of the current window in pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.window_width() end

---Height of the current window in pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.window_height() end

---Sets the screen position in pixels of the next window opened, under condition `cond`.
---
---Callable only in `draw` context.
---@param pos Vec2
---@param cond? Cond
function ui.set_next_window_pos(pos, cond) end

---Sets the size in pixels of the next window opened, under condition `cond`. 0 on an axis fits that axis to the content.
---
---Callable only in `draw` context.
---@param size Vec2
---@param cond? Cond
function ui.set_next_window_size(size, cond) end

---Sets the content size in pixels of the next window opened, without title bar or padding. Negative values become 0.
---
---Callable only in `draw` context.
---@param size Vec2
function ui.set_next_window_content_size(size) end

---Sets the collapsed state of the next window opened, under condition `cond`.
---
---Callable only in `draw` context.
---@param collapsed boolean
---@param cond? Cond
function ui.set_next_window_collapsed(collapsed, cond) end

---Gives focus to the next window opened. Does nothing while the menu is open.
---
---Callable only in `draw` context.
function ui.set_next_window_focus() end

---Sets the background opacity, 0..1, of the next window opened.
---
---Callable only in `draw` context.
---@param alpha number
function ui.set_next_window_bg_alpha(alpha) end

---Moves the current window to the screen position `pos` in pixels, under condition `cond`.
---
---Callable only in `draw` context.
---@param pos Vec2
---@param cond? Cond
function ui.set_window_pos(pos, cond) end

---Resizes the current window to `size` in pixels, under condition `cond`.
---
---Callable only in `draw` context.
---@param size Vec2
---@param cond? Cond
function ui.set_window_size(size, cond) end

---Collapses or expands the current window, under condition `cond`.
---
---Callable only in `draw` context.
---@param collapsed boolean
---@param cond? Cond
function ui.set_window_collapsed(collapsed, cond) end

---Gives focus to the current window. Does nothing while the menu is open.
---
---Callable only in `draw` context.
function ui.set_window_focus() end

---Space in pixels left from the cursor to the edge of the current content region (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.content_region_avail() end

---Same as ui.content_region_avail, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.content_region_avail_xy() end

---Bottom-right corner of the current content region in pixels, relative to the window position (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.content_region_max() end

---Same as ui.content_region_max, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.content_region_max_xy() end

---Top-left corner of the current window's content rectangle in pixels, relative to the window position (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.window_content_region_min() end

---Same as ui.window_content_region_min, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.window_content_region_min_xy() end

---Bottom-right corner of the current window's content rectangle in pixels, relative to the window position (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.window_content_region_max() end

---Same as ui.window_content_region_max, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.window_content_region_max_xy() end

---Layout cursor position in pixels, relative to the current window (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.cursor_pos() end

---Same as ui.cursor_pos, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.cursor_pos_xy() end

---Horizontal layout cursor position in pixels, relative to the current window (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.cursor_pos_x() end

---Vertical layout cursor position in pixels, relative to the current window (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.cursor_pos_y() end

---Moves the layout cursor to `pos` in pixels, relative to the current window.
---
---Callable only in `draw` context.
---@param pos Vec2
function ui.set_cursor_pos(pos) end

---Moves the layout cursor horizontally to `x` pixels, relative to the current window.
---
---Callable only in `draw` context.
---@param x number
function ui.set_cursor_pos_x(x) end

---Moves the layout cursor vertically to `y` pixels, relative to the current window.
---
---Callable only in `draw` context.
---@param y number
function ui.set_cursor_pos_y(y) end

---Layout cursor position in screen pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.cursor_screen_pos() end

---Same as ui.cursor_screen_pos, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.cursor_screen_pos_xy() end

---Moves the layout cursor to the screen position `pos` in pixels.
---
---Callable only in `draw` context.
---@param pos Vec2
function ui.set_cursor_screen_pos(pos) end

---Initial layout cursor position in pixels, relative to the current window (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.cursor_start_pos() end

---Same as ui.cursor_start_pos, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.cursor_start_pos_xy() end

---Moves the baseline of the next text down by the frame padding so it lines up with framed widgets on the same line.
---
---Callable only in `draw` context.
function ui.align_text_to_frame_padding() end

---Height in pixels of one line of text in the current font (previous frame's result).
---@return number
function ui.text_line_height() end

---Height in pixels of one line of text plus the vertical item spacing (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.text_line_height_with_spacing() end

---Height in pixels of a framed widget: font size plus vertical frame padding (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.frame_height() end

---Height in pixels of a framed widget plus the vertical item spacing (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.frame_height_with_spacing() end

---True when the mouse is over the last item (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_hovered() end

---True while the last item is active, for example held down (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_active() end

---True when the last item has keyboard or gamepad focus (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_focused() end

---True when the last item was clicked with the left mouse button (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_clicked() end

---True when the last item is not clipped away (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_visible() end

---True when the last item changed its value (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_edited() end

---True when the last item became active (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_activated() end

---True when the last item stopped being active (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_deactivated() end

---True when the last item stopped being active after changing its value (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_deactivated_after_edit() end

---True when the last tree node or header was opened or closed (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_item_toggled_open() end

---True when the mouse is over any item (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_any_item_hovered() end

---True when any item is active (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_any_item_active() end

---True when any item has keyboard or gamepad focus (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
---@nodiscard
function ui.is_any_item_focused() end

---Top-left corner of the last item in screen pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.item_rect_min() end

---Same as ui.item_rect_min, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.item_rect_min_xy() end

---Bottom-right corner of the last item in screen pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.item_rect_max() end

---Same as ui.item_rect_max, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.item_rect_max_xy() end

---Size of the last item in pixels (previous frame's result).
---
---Callable only in `draw` context.
---@return Vec2
function ui.item_rect_size() end

---Same as ui.item_rect_size, as two numbers.
---
---Callable only in `draw` context.
---@return number
---@return number
function ui.item_rect_size_xy() end

---Lets the next item be overlapped by items drawn after it, so those can take hover and clicks.
---
---Callable only in `draw` context.
function ui.set_next_item_allow_overlap() end

---Makes the last item the default focused item of a window that is appearing.
---
---Callable only in `draw` context.
function ui.set_item_default_focus() end

---Gives keyboard focus to the next item, or with `offset` to an item further on (-1 is the previous item). Does nothing while the menu is open.
---
---Callable only in `draw` context.
---@param offset? integer
function ui.set_keyboard_focus_here(offset) end

---Pushes `key` (a string, an integer or a userdata) onto the ID stack so widgets with the same label get distinct IDs. Pop it with `ui.pop_id`.
---
---Callable only in `draw` context.
---@param key any
function ui.push_id(key) end

---Pops the last ID this script pushed with `ui.push_id`. Does nothing when there is none.
---
---Callable only in `draw` context.
function ui.pop_id() end

---The ID that `key` (a string, an integer or a userdata) hashes to under the current ID stack (previous frame's result).
---
---Callable only in `draw` context.
---@param key any
---@return integer
function ui.id(key) end

---Overrides the style color `var` until the matching `ui.pop_style_color`.
---
---Callable only in `draw` context.
---@param var StyleColor
---@param color ColorValue
function ui.push_style_color(var, color) end

---Removes the last `count` style colors this script pushed. `count` is capped at the number pushed.
---
---Callable only in `draw` context.
---@param count? integer
function ui.pop_style_color(count) end

---Overrides the style variable `var` until the matching `ui.pop_style_var`. `value` is a number for one-value variables and a `Vec2` for two-value ones; a value of the wrong shape is ignored.
---
---Callable only in `draw` context.
---@param var StyleVar
---@param value any
function ui.push_style_var(var, value) end

---Removes the last `count` style variables this script pushed. `count` is capped at the number pushed.
---
---Callable only in `draw` context.
---@param count? integer
function ui.pop_style_var(count) end

---The current value of the style color `var` as a `Color` (previous frame's result).
---
---Callable only in `draw` context.
---@param var StyleColor
---@return any
function ui.style_color(var) end

---Style values in pixels as a table with keys alpha, disabled_alpha, window_rounding, frame_rounding, child_rounding, popup_rounding, grab_rounding, tab_rounding, scrollbar_rounding and indent_spacing (numbers) and window_padding, frame_padding and item_spacing (Vec2) (previous frame's result).
---
---Callable only in `draw` context.
---@return table
function ui.style() end

---Sets the width in pixels of the following widgets until `ui.pop_item_width`. Negative values align the right edge that many pixels from the window's right edge.
---
---Callable only in `draw` context.
---@param width number
function ui.push_item_width(width) end

---Removes the last width this script pushed with `ui.push_item_width`.
---
---Callable only in `draw` context.
function ui.pop_item_width() end

---Sets the width in pixels of the next widget. Negative values align the right edge that many pixels from the window's right edge.
---
---Callable only in `draw` context.
---@param width number
function ui.set_next_item_width(width) end

---Width in pixels the next widget gets from the current item width settings (previous frame's result).
---
---Callable only in `draw` context.
---@return number
function ui.calc_item_width() end

---Wraps text at `wrap_x` pixels from the window's left edge until `ui.pop_text_wrap_pos`. 0 wraps at the content region's right edge; a negative value turns wrapping off.
---
---Callable only in `draw` context.
---@param wrap_x? number
function ui.push_text_wrap_pos(wrap_x) end

---Removes the last wrap position this script pushed with `ui.push_text_wrap_pos`.
---
---Callable only in `draw` context.
function ui.pop_text_wrap_pos() end

---Draws the following text with `font`, a value returned by `ui.font`, at its default size until `ui.pop_font`. Any other value, or a font that no longer exists, is ignored.
---
---Callable only in `draw` context.
---@param font any
function ui.push_font(font) end

---Removes the last font this script pushed with `ui.push_font`.
---
---Callable only in `draw` context.
function ui.pop_font() end

---The current ImGui font as an opaque light userdata for `ui.push_font`, or nil when there is none (previous frame's result).
---
---Callable only in `draw` context.
---@return any
function ui.font() end

---Size in pixels of the current font (previous frame's result).
---@return number
function ui.font_size() end

---Size in pixels of `text` in the current font, without wrapping (previous frame's result).
---@param text string
---@return Vec2
function ui.calc_text_size(text) end

---Same as ui.calc_text_size, as two numbers.
---@param text string
---@return number
---@return number
function ui.calc_text_size_xy(text) end

---Starts a group: the items until `ui.end_group` are laid out and queried as one item.
---
---Callable only in `draw` context.
function ui.begin_group() end

---Ends the group started by the last `ui.begin_group`.
---
---Callable only in `draw` context.
function ui.end_group() end

---Opens a tab bar. True when it is visible (previous frame's result); close it with `ui.end_tab_bar` whatever this returns.
---
---Callable only in `draw` context.
---@param id string
---@param flags? TabBarFlags
---@return boolean
function ui.begin_tab_bar(id, flags) end

---Closes the tab bar opened by the last `ui.begin_tab_bar`.
---
---Callable only in `draw` context.
function ui.end_tab_bar() end

---Adds a tab without a close button. True when it is the selected tab (previous frame's result); close it with `ui.end_tab_item` whatever this returns.
---
---Callable only in `draw` context.
---@param label string
---@param flags? TabItemFlags
---@return boolean
function ui.begin_tab_item(label, flags) end

---Closes the tab opened by the last `ui.begin_tab_item`.
---
---Callable only in `draw` context.
function ui.end_tab_item() end

---Adds a tab that acts as a button. True when it was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param flags? TabItemFlags
---@return boolean
function ui.tab_item_button(label, flags) end

---Tells the current tab bar that the tab `label` is closed, before the tab bar is drawn.
---
---Callable only in `draw` context.
---@param label string
function ui.set_tab_item_closed(label) end

---Opens the menu bar along the top of the screen. True when it is visible (previous frame's result); close it with `ui.end_main_menu_bar` whatever this returns.
---
---Callable only in `draw` context.
---@return boolean
function ui.begin_main_menu_bar() end

---Closes the bar opened by the last `ui.begin_main_menu_bar`.
---
---Callable only in `draw` context.
function ui.end_main_menu_bar() end

---Opens the menu bar of the current window, which needs `WindowFlags.MENU_BAR`. True when it is visible (previous frame's result); close it with `ui.end_menu_bar` whatever this returns.
---
---Callable only in `draw` context.
---@return boolean
function ui.begin_menu_bar() end

---Closes the bar opened by the last `ui.begin_menu_bar`.
---
---Callable only in `draw` context.
function ui.end_menu_bar() end

---Adds a sub-menu entry. True when the sub-menu is open (previous frame's result); close it with `ui.end_menu` whatever this returns.
---
---Callable only in `draw` context.
---@param label string
---@param enabled? boolean
---@return boolean
function ui.begin_menu(label, enabled) end

---Closes the sub-menu opened by the last `ui.begin_menu`.
---
---Callable only in `draw` context.
function ui.end_menu() end

---Adds a menu entry. `shortcut` is display text only; `selected` draws a check mark. True when it was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param shortcut? string
---@param selected? boolean
---@param enabled? boolean
---@return boolean
function ui.menu_item(label, shortcut, selected, enabled) end

---Opens a tooltip window at the mouse; the items until `ui.end_tooltip` go into it.
---
---Callable only in `draw` context.
function ui.begin_tooltip() end

---Closes the tooltip opened by the last `ui.begin_tooltip`.
---
---Callable only in `draw` context.
function ui.end_tooltip() end

---Shows `text` in a tooltip at the mouse this frame.
---
---Callable only in `draw` context.
---@param text string
function ui.set_tooltip(text) end

---Shows `text` in a tooltip when the last item is hovered.
---
---Callable only in `draw` context.
---@param text string
function ui.set_item_tooltip(text) end

---Marks the popup `id` as open; draw it with `ui.begin_popup` or `ui.begin_popup_modal`.
---
---Callable only in `draw` context.
---@param id string
---@param flags? PopupFlags
function ui.open_popup(id, flags) end

---Opens the popup `id` when the last item is clicked. Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---
---Callable only in `draw` context.
---@param id? string
---@param flags? PopupFlags
function ui.open_popup_on_item_click(id, flags) end

---Closes the popup that is being drawn.
---
---Callable only in `draw` context.
function ui.close_current_popup() end

---Draws the popup `id` when it is open. True when it is open (previous frame's result); close it with `ui.end_popup` whatever this returns.
---
---Callable only in `draw` context.
---@param id string
---@param flags? WindowFlags
---@return boolean
function ui.begin_popup(id, flags) end

---Draws the modal popup `name`, which blocks input to other windows, when it is open. True when it is open (previous frame's result); close it with `ui.end_popup` whatever this returns.
---
---Callable only in `draw` context.
---@param name string
---@param flags? WindowFlags
---@return boolean
function ui.begin_popup_modal(name, flags) end

---Opens and draws a popup when the last item is clicked, closed with `ui.end_popup` whatever this returns; true when it is open (previous frame's result).
---
---Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---
---Callable only in `draw` context.
---@param id? string
---@param flags? PopupFlags
---@return boolean
function ui.begin_popup_context_item(id, flags) end

---Opens and draws a popup when the current window is clicked, closed with `ui.end_popup` whatever this returns; true when it is open (previous frame's result).
---
---Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---
---Callable only in `draw` context.
---@param id? string
---@param flags? PopupFlags
---@return boolean
function ui.begin_popup_context_window(id, flags) end

---Closes the popup opened by the last `ui.begin_popup*` call.
---
---Callable only in `draw` context.
function ui.end_popup() end

---True when the popup `id` is open (previous frame's result). `PopupFlags.ANY_POPUP_ID` and `ANY_POPUP_LEVEL` widen the test.
---
---Callable only in `draw` context.
---@param id string
---@param flags? PopupFlags
---@return boolean
---@nodiscard
function ui.is_popup_open(id, flags) end

---Opens a table with `columns` columns (at least 1), closed with `ui.end_table` whatever this returns; `outer_size` and `inner_width` are in pixels.
---
---True when it is visible (previous frame's result).
---
---Callable only in `draw` context.
---@param id string
---@param columns integer
---@param flags? TableFlags
---@param outer_size? Vec2
---@param inner_width? number
---@return boolean
function ui.begin_table(id, columns, flags, outer_size, inner_width) end

---Closes the table opened by the last `ui.begin_table`.
---
---Callable only in `draw` context.
function ui.end_table() end

---Starts a new table row at least `min_height` pixels tall. `row_flags` is an ImGui table row flags value (1 = header row).
---
---Callable only in `draw` context.
---@param row_flags? integer
---@param min_height? number
function ui.table_next_row(row_flags, min_height) end

---Moves to the next table column, starting a row when needed. True when the column is visible (previous frame's result).
---
---Callable only in `draw` context.
---@return boolean
function ui.table_next_column() end

---Moves to the 0-based table column `column`. True when the column is visible (previous frame's result); false when `column` is out of range.
---
---Callable only in `draw` context.
---@param column integer
---@return boolean
function ui.table_set_column_index(column) end

---Declares the next table column with its header label, flags, initial width or weight, and an ID for sort specs.
---
---Callable only in `draw` context.
---@param label string
---@param flags? TableColumnFlags
---@param init_width? number
---@param user_id? integer
function ui.table_setup_column(label, flags, init_width, user_id) end

---Keeps the first `columns` columns and `rows` rows visible while the table scrolls. Must come before the first row.
---
---Callable only in `draw` context.
---@param columns integer
---@param rows integer
function ui.table_setup_scroll_freeze(columns, rows) end

---Adds a header row with the labels given to `ui.table_setup_column`.
---
---Callable only in `draw` context.
function ui.table_headers_row() end

---Draws one header cell in the current column.
---
---Callable only in `draw` context.
---@param label string
function ui.table_header(label) end

---Adds a row of angled headers for the columns with `TableColumnFlags.ANGLED_HEADER`. Must come before the first row.
---
---Callable only in `draw` context.
function ui.table_angled_headers_row() end

---Number of columns of the current table, 0 outside a table (previous frame's result).
---
---Callable only in `draw` context.
---@return integer
function ui.table_column_count() end

---0-based index of the current table column (previous frame's result).
---
---Callable only in `draw` context.
---@return integer
function ui.table_column_index() end

---0-based index of the current table row (previous frame's result).
---
---Callable only in `draw` context.
---@return integer
function ui.table_row_index() end

---Header label of the 0-based column `column`, -1 for the current column; "" when out of range (previous frame's result).
---
---Callable only in `draw` context.
---@param column? integer
---@return string
function ui.table_column_name(column) end

---Flags of the 0-based column `column`, -1 for the current column, including the enabled, visible, sorted and hovered status bits (previous frame's result).
---
---Callable only in `draw` context.
---@param column? integer
---@return TableColumnFlags
function ui.table_column_flags(column) end

---Colors a table background. `target` is an ImGui table background target: 1 and 2 are the row colors, 3 a cell, where `column` is the 0-based column (-1 the current one).
---
---Callable only in `draw` context.
---@param target integer
---@param color ColorValue
---@param column? integer
function ui.table_set_bg_color(target, color, column) end

---Writes "title - text" to the console and queues it with `severity` 0 (debug), 1 (info), 2 (warning) or 3 (error), clamped to 0..3.
---
---The queue holds 128 entries, nothing draws it, and `ui.drain_notifications` empties it.
---@param title string
---@param text? string
---@param severity? integer
function ui.notify(title, text, severity) end

---Removes and returns every queued notification as rows `{text, severity}`, oldest first. The queue is shared by all scripts.
---@return table[]
function ui.drain_notifications() end

---Shows `text` as a toast in the screen centre for `seconds` (0 or less means 3) and writes it to the console. Empty text is ignored, and at most 64 toasts wait for the next frame.
---@param text string
---@param seconds? number
function ui.notify_centered(text, seconds) end

---Draws `text` as is; no format directives are expanded.
---
---Callable only in `draw` context.
---@param text string
function ui.text(text) end

---Draws `text` in `color`.
---
---Callable only in `draw` context.
---@param color ColorValue
---@param text string
function ui.text_colored(color, text) end

---Draws `text` in the disabled text color.
---
---Callable only in `draw` context.
---@param text string
function ui.text_disabled(text) end

---Draws `text`, wrapped at the end of the window or the current wrap position.
---
---Callable only in `draw` context.
---@param text string
function ui.text_wrapped(text) end

---Draws `text` with `label` on its right, laid out like a value widget.
---
---Callable only in `draw` context.
---@param label string
---@param text string
function ui.label_text(label, text) end

---Draws a bullet followed by `text`.
---
---Callable only in `draw` context.
---@param text string
function ui.bullet_text(text) end

---Draws a bullet and keeps the cursor on the same line.
---
---Callable only in `draw` context.
function ui.bullet() end

---Draws a horizontal separator line.
---
---Callable only in `draw` context.
function ui.separator() end

---Draws a horizontal separator with `label` in it.
---
---Callable only in `draw` context.
---@param label string
function ui.separator_text(label) end

---Adds vertical spacing.
---
---Callable only in `draw` context.
function ui.spacing() end

---Moves the cursor to a new line.
---
---Callable only in `draw` context.
function ui.new_line() end

---Places the next item on the same line. `offset_from_start_x` is pixels from the window's content start (0 = right after the previous item); `spacing` -1 uses the style spacing.
---
---Callable only in `draw` context.
---@param offset_from_start_x? number
---@param spacing? number
function ui.same_line(offset_from_start_x, spacing) end

---Moves the content start right by `width` pixels; 0 uses the style indent spacing.
---
---Callable only in `draw` context.
---@param width? number
function ui.indent(width) end

---Moves the content start left by `width` pixels; 0 uses the style indent spacing.
---
---Callable only in `draw` context.
---@param width? number
function ui.unindent(width) end

---Reserves an empty item of `size` pixels.
---
---Callable only in `draw` context.
---@param size Vec2
function ui.dummy(size) end

---Draws a button; nil `size` or a 0 component fits the label. True when the button was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param size? Vec2
---@return boolean
function ui.button(label, size) end

---Draws a button with no frame padding. True when the button was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@return boolean
function ui.small_button(label) end

---Reserves a clickable area of `size` pixels with no visuals. `flags` is an ImGuiButtonFlags bit set (mouse buttons that trigger it). True when it was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param id string
---@param size Vec2
---@param flags? integer
---@return boolean
function ui.invisible_button(id, size, flags) end

---Draws a square button with an arrow pointing in `dir`. True when the button was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param id string
---@param dir? Direction
---@return boolean
function ui.arrow_button(id, dir) end

---Draws a color swatch button; nil `size` uses the default swatch size. True when the swatch was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param desc_id string
---@param color ColorValue
---@param flags? ColorEditFlags
---@param size? Vec2
---@return boolean
function ui.color_button(desc_id, color, flags, size) end

---Draws a checkbox showing `value`. Returns the new value and true when it was toggled (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value boolean
---@return boolean
---@return boolean
function ui.checkbox(label, value) end

---Draws a checkbox that is ticked when all bits of `flags_value` are set in `flags`. Returns `flags` with those bits set or cleared and true when it was toggled (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param flags integer
---@param flags_value integer
---@return integer
---@return boolean
function ui.checkbox_flags(label, flags, flags_value) end

---Draws a radio button shown selected when `active`. True when it was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param active boolean
---@return boolean
function ui.radio_button(label, active) end

---Draws a progress bar filled to `fraction` (0..1). Nil `size` spans the available width at frame height; nil `overlay` shows the percentage.
---
---Callable only in `draw` context.
---@param fraction number
---@param size? Vec2
---@param overlay? string
function ui.progress_bar(fraction, size, overlay) end

---Draws a float slider over `min`..`max`. A `format` with more than one conversion or an unsupported one falls back to "%.3f". Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value number
---@param min number
---@param max number
---@param format? string
---@param flags? SliderFlags
---@return number
---@return boolean
function ui.slider_float(label, value, min, max, format, flags) end

---Draws two float sliders over `min`..`max` for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.slider_float2(label, values, min, max, format, flags) end

---Draws three float sliders over `min`..`max` for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.slider_float3(label, values, min, max, format, flags) end

---Draws four float sliders over `min`..`max` for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.slider_float4(label, values, min, max, format, flags) end

---Draws an angle slider. Returns the new angle in degrees and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param degrees number
---@param min_degrees? number
---@param max_degrees? number
---@param format? string
---@param flags? SliderFlags
---@return number
---@return boolean
function ui.slider_angle(label, degrees, min_degrees, max_degrees, format, flags) end

---Draws an integer slider over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value integer
---@param min integer
---@param max integer
---@param format? string
---@param flags? SliderFlags
---@return integer
---@return boolean
function ui.slider_int(label, value, min, max, format, flags) end

---Draws two integer sliders over `min`..`max` for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.slider_int2(label, values, min, max, format, flags) end

---Draws three integer sliders over `min`..`max` for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.slider_int3(label, values, min, max, format, flags) end

---Draws four integer sliders over `min`..`max` for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.slider_int4(label, values, min, max, format, flags) end

---Draws a vertical float slider of `size` pixels over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param size Vec2
---@param value number
---@param min number
---@param max number
---@param format? string
---@param flags? SliderFlags
---@return number
---@return boolean
function ui.vslider_float(label, size, value, min, max, format, flags) end

---Draws a vertical integer slider of `size` pixels over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param size Vec2
---@param value integer
---@param min integer
---@param max integer
---@param format? string
---@param flags? SliderFlags
---@return integer
---@return boolean
function ui.vslider_int(label, size, value, min, max, format, flags) end

---Draws a float drag field; `speed` is the change per mouse pixel and `min` = `max` = 0 means unbounded. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value number
---@param speed? number
---@param min? number
---@param max? number
---@param format? string
---@param flags? SliderFlags
---@return number
---@return boolean
function ui.drag_float(label, value, speed, min, max, format, flags) end

---Draws two float drag fields for `values[1..2]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param speed? number
---@param min? number
---@param max? number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.drag_float2(label, values, speed, min, max, format, flags) end

---Draws three float drag fields for `values[1..3]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param speed? number
---@param min? number
---@param max? number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.drag_float3(label, values, speed, min, max, format, flags) end

---Draws four float drag fields for `values[1..4]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param speed? number
---@param min? number
---@param max? number
---@param format? string
---@param flags? SliderFlags
---@return number[]
---@return boolean
function ui.drag_float4(label, values, speed, min, max, format, flags) end

---Draws a pair of float drag fields for a `low`..`high` range; nil `format_max` uses `format`. Returns the new low, the new high and true when either changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param low number
---@param high number
---@param speed? number
---@param min? number
---@param max? number
---@param format? string
---@param format_max? string
---@param flags? SliderFlags
---@return number
---@return number
---@return boolean
function ui.drag_float_range2(label, low, high, speed, min, max, format, format_max, flags) end

---Draws an integer drag field; `speed` is the change per mouse pixel and `min` = `max` = 0 means unbounded. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value integer
---@param speed? number
---@param min? integer
---@param max? integer
---@param format? string
---@param flags? SliderFlags
---@return integer
---@return boolean
function ui.drag_int(label, value, speed, min, max, format, flags) end

---Draws two integer drag fields for `values[1..2]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param speed? number
---@param min? integer
---@param max? integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.drag_int2(label, values, speed, min, max, format, flags) end

---Draws three integer drag fields for `values[1..3]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param speed? number
---@param min? integer
---@param max? integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.drag_int3(label, values, speed, min, max, format, flags) end

---Draws four integer drag fields for `values[1..4]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param speed? number
---@param min? integer
---@param max? integer
---@param format? string
---@param flags? SliderFlags
---@return integer[]
---@return boolean
function ui.drag_int4(label, values, speed, min, max, format, flags) end

---Draws a one-line text field holding up to `max_length` bytes (raised to fit `text`, capped at 1 MiB); callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param text string
---@param max_length? integer
---@param flags? InputTextFlags
---@return string
---@return boolean
function ui.input_text(label, text, max_length, flags) end

---Draws a multi-line text field of `size` pixels (nil uses the default size) holding up to `max_length` bytes; callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param text string
---@param max_length? integer
---@param flags? InputTextFlags
---@param size? Vec2
---@return string
---@return boolean
function ui.input_text_multiline(label, text, max_length, flags, size) end

---Draws a one-line text field that shows `hint` while empty, holding up to `max_length` bytes; callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param hint string
---@param text string
---@param max_length? integer
---@param flags? InputTextFlags
---@return string
---@return boolean
function ui.input_text_with_hint(label, hint, text, max_length, flags) end

---Draws an integer field with +/- buttons stepping by `step` (`step_fast` with Ctrl). Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value integer
---@param step? integer
---@param step_fast? integer
---@param flags? InputTextFlags
---@return integer
---@return boolean
function ui.input_int(label, value, step, step_fast, flags) end

---Draws two integer fields for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param flags? InputTextFlags
---@return integer[]
---@return boolean
function ui.input_int2(label, values, flags) end

---Draws three integer fields for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param flags? InputTextFlags
---@return integer[]
---@return boolean
function ui.input_int3(label, values, flags) end

---Draws four integer fields for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values integer[]
---@param flags? InputTextFlags
---@return integer[]
---@return boolean
function ui.input_int4(label, values, flags) end

---Draws a float field; `step` 0 hides the +/- buttons. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value number
---@param step? number
---@param step_fast? number
---@param format? string
---@param flags? InputTextFlags
---@return number
---@return boolean
function ui.input_float(label, value, step, step_fast, format, flags) end

---Draws two float fields for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param format? string
---@param flags? InputTextFlags
---@return number[]
---@return boolean
function ui.input_float2(label, values, format, flags) end

---Draws three float fields for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param format? string
---@param flags? InputTextFlags
---@return number[]
---@return boolean
function ui.input_float3(label, values, format, flags) end

---Draws four float fields for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param values number[]
---@param format? string
---@param flags? InputTextFlags
---@return number[]
---@return boolean
function ui.input_float4(label, values, format, flags) end

---Draws a double-precision number field; `step` 0 hides the +/- buttons. Returns the new value and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param value number
---@param step? number
---@param step_fast? number
---@param format? string
---@param flags? InputTextFlags
---@return number
---@return boolean
function ui.input_double(label, value, step, step_fast, format, flags) end

---Draws a combo box over `items` (strings or numbers) with the 1-based `current` selected, clamped to the list; `popup_max_items` -1 uses the default popup height. Returns the 1-based selection and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param current integer
---@param items string[]
---@param popup_max_items? integer
---@return integer
---@return boolean
function ui.combo(label, current, items, popup_max_items) end

---Opens a custom combo box showing `preview`. True when the popup is open (previous frame's result); call `ui.end_combo` only then.
---
---Callable only in `draw` context.
---@param label string
---@param preview? string
---@param flags? ComboFlags
---@return boolean
function ui.begin_combo(label, preview, flags) end

---Closes the combo box opened by `ui.begin_combo`.
---
---Callable only in `draw` context.
function ui.end_combo() end

---Draws a list box over `items` (strings or numbers) with the 1-based `current` selected, clamped to the list; `height_items` -1 uses the default height. Returns the 1-based selection and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param current integer
---@param items string[]
---@param height_items? integer
---@return integer
---@return boolean
function ui.list_box(label, current, items, height_items) end

---Opens a custom list box of `size` pixels (nil uses the default size). True when it is visible (previous frame's result); call `ui.end_list_box` only then.
---
---Callable only in `draw` context.
---@param label string
---@param size? Vec2
---@return boolean
function ui.begin_list_box(label, size) end

---Closes the list box opened by `ui.begin_list_box`.
---
---Callable only in `draw` context.
function ui.end_list_box() end

---Draws a selectable row, highlighted when `selected`; nil `size` spans the available width at text height. True when it was clicked (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param selected? boolean
---@param flags? SelectableFlags
---@param size? Vec2
---@return boolean
function ui.selectable(label, selected, flags, size) end

---Draws color edit fields with a swatch; pass `ColorEditFlags.NO_ALPHA` to hide alpha. Returns the edited value as a `Color` and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param color ColorValue
---@param flags? ColorEditFlags
---@return any
---@return boolean
function ui.color_edit(label, color, flags) end

---Draws a color picker; pass `ColorEditFlags.NO_ALPHA` to hide alpha. Returns the picked value as a `Color` and true when it changed (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param color ColorValue
---@param flags? ColorEditFlags
---@return any
---@return boolean
function ui.color_picker(label, color, flags) end

---Draws a tree node. True when it is open (previous frame's result); then call `ui.tree_pop` unless `flags` has `NO_TREE_PUSH_ON_OPEN`.
---
---Callable only in `draw` context.
---@param label string
---@param flags? TreeNodeFlags
---@return boolean
function ui.tree_node(label, flags) end

---Indents and pushes `id` onto the id stack as an open tree level; close it with `ui.tree_pop`.
---
---Callable only in `draw` context.
---@param id? string
function ui.tree_push(id) end

---Closes the tree level opened by `ui.tree_node` or `ui.tree_push`; does nothing when none is open.
---
---Callable only in `draw` context.
function ui.tree_pop() end

---Draws a collapsing header that needs no `ui.tree_pop`. True when it is open (previous frame's result).
---
---Callable only in `draw` context.
---@param label string
---@param flags? TreeNodeFlags
---@return boolean
function ui.collapsing_header(label, flags) end

---Sets the open state of the next tree node or collapsing header; `cond` NONE applies it every call.
---
---Callable only in `draw` context.
---@param is_open boolean
---@param cond? Cond
function ui.set_next_item_open(is_open, cond) end

---Draws `image` stretched to `size` pixels; draws nothing when the image has no texture.
---
---Callable only in `draw` context.
---@param image Image
---@param size Vec2
function ui.image(image, size) end

---Draws `image` as a button of `size` pixels. True when it was clicked (previous frame's result); false when the image has no texture.
---
---Callable only in `draw` context.
---@param id string
---@param image Image
---@param size Vec2
---@return boolean
function ui.image_button(id, image, size) end

---Pixels the mouse moved since `button` went down while it is held past the drag threshold, else (0, 0) (previous frame's result).
---
---Callable only in `draw` context.
---@param button? MouseButton
---@return Vec2
function ui.mouse_drag_delta(button) end

---Same as ui.mouse_drag_delta, as two numbers.
---
---Callable only in `draw` context.
---@param button? MouseButton
---@return number
---@return number
function ui.mouse_drag_delta_xy(button) end

---Restarts the drag delta of `button` from the current mouse position.
---
---Callable only in `draw` context.
---@param button? MouseButton
function ui.reset_mouse_drag_delta(button) end

---The requested mouse cursor shape as an ImGuiMouseCursor value (-1 none, 0 arrow, 1 text input, ...) (previous frame's value).
---
---Callable only in `draw` context.
---@return integer
function ui.mouse_cursor() end

---Requests a mouse cursor shape for this frame; `cursor` is an ImGuiMouseCursor value (-1 hides it, 0 arrow, 1 text input, ...).
---
---Callable only in `draw` context.
---@param cursor integer
function ui.set_mouse_cursor(cursor) end

---Routes mouse and keyboard to script windows for this frame while the menu is closed; does nothing while the menu is open.
---
---Callable only in `draw` context.
function ui.capture_input() end

---UI input state as `{delta_time, display_size, framerate, want_capture_mouse, want_capture_keyboard}`; `delta_time` is seconds, `display_size` a Vec2 in pixels. Zeros before the UI is initialised.
---@return table
function ui.io() end

---Main viewport as `{pos, size, work_pos, work_size, dpi_scale}`; positions and sizes are Vec2 in pixels, `dpi_scale` is the framebuffer scale (1 when unknown).
---@return table
function ui.main_viewport() end

---Seconds since the UI was initialised; 0 before that.
---@return number
function ui.time() end

---Number of UI frames rendered since initialisation; 0 before that.
---@return integer
function ui.frame_count() end

---Current clipboard text; empty when the clipboard holds no text.
---
---Callable only in `draw` context.
---@return string
function ui.clipboard_text() end

---Replaces the clipboard text with `text`.
---@param text string
function ui.set_clipboard_text(text) end
