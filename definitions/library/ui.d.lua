---@meta

---Immediate-mode widgets for script windows, mirroring Dear ImGui.
---
---Calls are recorded on the game thread and replayed on the overlay thread, so every value a widget or query returns is the previous frame's result.
---@class uilib
ui = {}

---Opens a window, closed with `ui.end_window` whatever this returns; true when it is visible (previous frame's result).
---
---While the menu is open the window takes no input unless `flags` has `WindowFlags.INTERACTIVE_WHILE_MENU_OPEN`.
---@param name string
---@param flags WindowFlags?
---@return boolean
function ui.begin_window(name, flags) end

---Closes the window opened by the last `ui.begin_window`. Does nothing when this script has no window open.
function ui.end_window() end

---Opens the window `name` with default flags, runs `body` in protected mode when the window is visible, and closes the window, also after an error in `body`.
---@param name string
---@param body function?
function ui.window(name, body) end

---Opens a child region of `size` pixels (0 on an axis fills the remaining space), closed with `ui.end_child` whatever this returns.
---
---True when the child is visible (previous frame's result).
---@param id string
---@param size Vec2?
---@param child_flags ChildFlags?
---@param window_flags WindowFlags?
---@return boolean
function ui.begin_child(id, size, child_flags, window_flags) end

---Closes the child region opened by the last `ui.begin_child`.
function ui.end_child() end

---True when the current window is appearing this frame (previous frame's result).
---@return boolean
function ui.is_window_appearing() end

---True when the current window is collapsed (previous frame's result).
---@return boolean
function ui.is_window_collapsed() end

---True when the current window has focus (previous frame's result).
---@return boolean
function ui.is_window_focused() end

---True when the mouse is over the current window (previous frame's result).
---@return boolean
function ui.is_window_hovered() end

---Screen position of the current window's top-left corner in pixels (previous frame's result).
---@return Vec2
function ui.window_pos() end

---Same as ui.window_pos, as two numbers.
---@return number
---@return number
function ui.window_pos_xy() end

---Size of the current window in pixels (previous frame's result).
---@return Vec2
function ui.window_size() end

---Same as ui.window_size, as two numbers.
---@return number
---@return number
function ui.window_size_xy() end

---Width of the current window in pixels (previous frame's result).
---@return number
function ui.window_width() end

---Height of the current window in pixels (previous frame's result).
---@return number
function ui.window_height() end

---Sets the screen position in pixels of the next window opened, under condition `cond`.
---@param pos Vec2
---@param cond Cond?
function ui.set_next_window_pos(pos, cond) end

---Sets the size in pixels of the next window opened, under condition `cond`. 0 on an axis fits that axis to the content.
---@param size Vec2
---@param cond Cond?
function ui.set_next_window_size(size, cond) end

---Sets the content size in pixels of the next window opened, without title bar or padding. Negative values become 0.
---@param size Vec2
function ui.set_next_window_content_size(size) end

---Sets the collapsed state of the next window opened, under condition `cond`.
---@param collapsed boolean
---@param cond Cond?
function ui.set_next_window_collapsed(collapsed, cond) end

---Gives focus to the next window opened. Does nothing while the menu is open.
function ui.set_next_window_focus() end

---Sets the background opacity, 0..1, of the next window opened.
---@param alpha number
function ui.set_next_window_bg_alpha(alpha) end

---Moves the current window to the screen position `pos` in pixels, under condition `cond`.
---@param pos Vec2
---@param cond Cond?
function ui.set_window_pos(pos, cond) end

---Resizes the current window to `size` in pixels, under condition `cond`.
---@param size Vec2
---@param cond Cond?
function ui.set_window_size(size, cond) end

---Collapses or expands the current window, under condition `cond`.
---@param collapsed boolean
---@param cond Cond?
function ui.set_window_collapsed(collapsed, cond) end

---Gives focus to the current window. Does nothing while the menu is open.
function ui.set_window_focus() end

---Space in pixels left from the cursor to the edge of the current content region (previous frame's result).
---@return Vec2
function ui.content_region_avail() end

---Same as ui.content_region_avail, as two numbers.
---@return number
---@return number
function ui.content_region_avail_xy() end

---Bottom-right corner of the current content region in pixels, relative to the window position (previous frame's result).
---@return Vec2
function ui.content_region_max() end

---Same as ui.content_region_max, as two numbers.
---@return number
---@return number
function ui.content_region_max_xy() end

---Top-left corner of the current window's content rectangle in pixels, relative to the window position (previous frame's result).
---@return Vec2
function ui.window_content_region_min() end

---Same as ui.window_content_region_min, as two numbers.
---@return number
---@return number
function ui.window_content_region_min_xy() end

---Bottom-right corner of the current window's content rectangle in pixels, relative to the window position (previous frame's result).
---@return Vec2
function ui.window_content_region_max() end

---Same as ui.window_content_region_max, as two numbers.
---@return number
---@return number
function ui.window_content_region_max_xy() end

---Layout cursor position in pixels, relative to the current window (previous frame's result).
---@return Vec2
function ui.cursor_pos() end

---Same as ui.cursor_pos, as two numbers.
---@return number
---@return number
function ui.cursor_pos_xy() end

---Horizontal layout cursor position in pixels, relative to the current window (previous frame's result).
---@return number
function ui.cursor_pos_x() end

---Vertical layout cursor position in pixels, relative to the current window (previous frame's result).
---@return number
function ui.cursor_pos_y() end

---Moves the layout cursor to `pos` in pixels, relative to the current window.
---@param pos Vec2
function ui.set_cursor_pos(pos) end

---Moves the layout cursor horizontally to `x` pixels, relative to the current window.
---@param x number
function ui.set_cursor_pos_x(x) end

---Moves the layout cursor vertically to `y` pixels, relative to the current window.
---@param y number
function ui.set_cursor_pos_y(y) end

---Layout cursor position in screen pixels (previous frame's result).
---@return Vec2
function ui.cursor_screen_pos() end

---Same as ui.cursor_screen_pos, as two numbers.
---@return number
---@return number
function ui.cursor_screen_pos_xy() end

---Moves the layout cursor to the screen position `pos` in pixels.
---@param pos Vec2
function ui.set_cursor_screen_pos(pos) end

---Initial layout cursor position in pixels, relative to the current window (previous frame's result).
---@return Vec2
function ui.cursor_start_pos() end

---Same as ui.cursor_start_pos, as two numbers.
---@return number
---@return number
function ui.cursor_start_pos_xy() end

---Moves the baseline of the next text down by the frame padding so it lines up with framed widgets on the same line.
function ui.align_text_to_frame_padding() end

---Height in pixels of one line of text in the current font (previous frame's result).
---@return number
function ui.text_line_height() end

---Height in pixels of one line of text plus the vertical item spacing (previous frame's result).
---@return number
function ui.text_line_height_with_spacing() end

---Height in pixels of a framed widget: font size plus vertical frame padding (previous frame's result).
---@return number
function ui.frame_height() end

---Height in pixels of a framed widget plus the vertical item spacing (previous frame's result).
---@return number
function ui.frame_height_with_spacing() end

---True when the mouse is over the last item (previous frame's result).
---@return boolean
function ui.is_item_hovered() end

---True while the last item is active, for example held down (previous frame's result).
---@return boolean
function ui.is_item_active() end

---True when the last item has keyboard or gamepad focus (previous frame's result).
---@return boolean
function ui.is_item_focused() end

---True when the last item was clicked with the left mouse button (previous frame's result).
---@return boolean
function ui.is_item_clicked() end

---True when the last item is not clipped away (previous frame's result).
---@return boolean
function ui.is_item_visible() end

---True when the last item changed its value (previous frame's result).
---@return boolean
function ui.is_item_edited() end

---True when the last item became active (previous frame's result).
---@return boolean
function ui.is_item_activated() end

---True when the last item stopped being active (previous frame's result).
---@return boolean
function ui.is_item_deactivated() end

---True when the last item stopped being active after changing its value (previous frame's result).
---@return boolean
function ui.is_item_deactivated_after_edit() end

---True when the last tree node or header was opened or closed (previous frame's result).
---@return boolean
function ui.is_item_toggled_open() end

---True when the mouse is over any item (previous frame's result).
---@return boolean
function ui.is_any_item_hovered() end

---True when any item is active (previous frame's result).
---@return boolean
function ui.is_any_item_active() end

---True when any item has keyboard or gamepad focus (previous frame's result).
---@return boolean
function ui.is_any_item_focused() end

---Top-left corner of the last item in screen pixels (previous frame's result).
---@return Vec2
function ui.item_rect_min() end

---Same as ui.item_rect_min, as two numbers.
---@return number
---@return number
function ui.item_rect_min_xy() end

---Bottom-right corner of the last item in screen pixels (previous frame's result).
---@return Vec2
function ui.item_rect_max() end

---Same as ui.item_rect_max, as two numbers.
---@return number
---@return number
function ui.item_rect_max_xy() end

---Size of the last item in pixels (previous frame's result).
---@return Vec2
function ui.item_rect_size() end

---Same as ui.item_rect_size, as two numbers.
---@return number
---@return number
function ui.item_rect_size_xy() end

---Lets the next item be overlapped by items drawn after it, so those can take hover and clicks.
function ui.set_next_item_allow_overlap() end

---Makes the last item the default focused item of a window that is appearing.
function ui.set_item_default_focus() end

---Gives keyboard focus to the next item, or with `offset` to an item further on (-1 is the previous item). Does nothing while the menu is open.
---@param offset integer?
function ui.set_keyboard_focus_here(offset) end

---Pushes `key` (a string, an integer or a userdata) onto the ID stack so widgets with the same label get distinct IDs. Pop it with `ui.pop_id`.
---@param key any
function ui.push_id(key) end

---Pops the last ID this script pushed with `ui.push_id`. Does nothing when there is none.
function ui.pop_id() end

---The ID that `key` (a string, an integer or a userdata) hashes to under the current ID stack (previous frame's result).
---@param key any
---@return integer
function ui.id(key) end

---Overrides the style color `var` until the matching `ui.pop_style_color`.
---@param var StyleColor
---@param color ColorValue
function ui.push_style_color(var, color) end

---Removes the last `count` style colors this script pushed. `count` is capped at the number pushed.
---@param count integer?
function ui.pop_style_color(count) end

---Overrides the style variable `var` until the matching `ui.pop_style_var`. `value` is a number for one-value variables and a `Vec2` for two-value ones; a value of the wrong shape is ignored.
---@param var StyleVar
---@param value any
function ui.push_style_var(var, value) end

---Removes the last `count` style variables this script pushed. `count` is capped at the number pushed.
---@param count integer?
function ui.pop_style_var(count) end

---The current value of the style color `var` as a `Color` (previous frame's result).
---@param var StyleColor
---@return any
function ui.style_color(var) end

---Style values in pixels as a table with keys alpha, disabled_alpha, window_rounding, frame_rounding, child_rounding, popup_rounding, grab_rounding, tab_rounding, scrollbar_rounding and indent_spacing (numbers) and window_padding, frame_padding and item_spacing (Vec2) (previous frame's result).
---@return table
function ui.style() end

---Sets the width in pixels of the following widgets until `ui.pop_item_width`. Negative values align the right edge that many pixels from the window's right edge.
---@param width number
function ui.push_item_width(width) end

---Removes the last width this script pushed with `ui.push_item_width`.
function ui.pop_item_width() end

---Sets the width in pixels of the next widget. Negative values align the right edge that many pixels from the window's right edge.
---@param width number
function ui.set_next_item_width(width) end

---Width in pixels the next widget gets from the current item width settings (previous frame's result).
---@return number
function ui.calc_item_width() end

---Wraps text at `wrap_x` pixels from the window's left edge until `ui.pop_text_wrap_pos`. 0 wraps at the content region's right edge; a negative value turns wrapping off.
---@param wrap_x number?
function ui.push_text_wrap_pos(wrap_x) end

---Removes the last wrap position this script pushed with `ui.push_text_wrap_pos`.
function ui.pop_text_wrap_pos() end

---Draws the following text with `font`, a value returned by `ui.font`, at its default size until `ui.pop_font`. Any other value, or a font that no longer exists, is ignored.
---@param font any
function ui.push_font(font) end

---Removes the last font this script pushed with `ui.push_font`.
function ui.pop_font() end

---The current ImGui font as an opaque light userdata for `ui.push_font`, or nil when there is none (previous frame's result).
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
function ui.begin_group() end

---Ends the group started by the last `ui.begin_group`.
function ui.end_group() end

---Opens a tab bar. True when it is visible (previous frame's result); close it with `ui.end_tab_bar` whatever this returns.
---@param id string
---@param flags TabBarFlags?
---@return boolean
function ui.begin_tab_bar(id, flags) end

---Closes the tab bar opened by the last `ui.begin_tab_bar`.
function ui.end_tab_bar() end

---Adds a tab without a close button. True when it is the selected tab (previous frame's result); close it with `ui.end_tab_item` whatever this returns.
---@param label string
---@param flags TabItemFlags?
---@return boolean
function ui.begin_tab_item(label, flags) end

---Closes the tab opened by the last `ui.begin_tab_item`.
function ui.end_tab_item() end

---Adds a tab that acts as a button. True when it was clicked (previous frame's result).
---@param label string
---@param flags TabItemFlags?
---@return boolean
function ui.tab_item_button(label, flags) end

---Tells the current tab bar that the tab `label` is closed, before the tab bar is drawn.
---@param label string
function ui.set_tab_item_closed(label) end

---Opens the menu bar along the top of the screen. True when it is visible (previous frame's result); close it with `ui.end_main_menu_bar` whatever this returns.
---@return boolean
function ui.begin_main_menu_bar() end

---Closes the bar opened by the last `ui.begin_main_menu_bar`.
function ui.end_main_menu_bar() end

---Opens the menu bar of the current window, which needs `WindowFlags.MENU_BAR`. True when it is visible (previous frame's result); close it with `ui.end_menu_bar` whatever this returns.
---@return boolean
function ui.begin_menu_bar() end

---Closes the bar opened by the last `ui.begin_menu_bar`.
function ui.end_menu_bar() end

---Adds a sub-menu entry. True when the sub-menu is open (previous frame's result); close it with `ui.end_menu` whatever this returns.
---@param label string
---@param enabled boolean?
---@return boolean
function ui.begin_menu(label, enabled) end

---Closes the sub-menu opened by the last `ui.begin_menu`.
function ui.end_menu() end

---Adds a menu entry. `shortcut` is display text only; `selected` draws a check mark. True when it was clicked (previous frame's result).
---@param label string
---@param shortcut string?
---@param selected boolean?
---@param enabled boolean?
---@return boolean
function ui.menu_item(label, shortcut, selected, enabled) end

---Opens a tooltip window at the mouse; the items until `ui.end_tooltip` go into it.
function ui.begin_tooltip() end

---Closes the tooltip opened by the last `ui.begin_tooltip`.
function ui.end_tooltip() end

---Shows `text` in a tooltip at the mouse this frame.
---@param text string
function ui.set_tooltip(text) end

---Shows `text` in a tooltip when the last item is hovered.
---@param text string
function ui.set_item_tooltip(text) end

---Marks the popup `id` as open; draw it with `ui.begin_popup` or `ui.begin_popup_modal`.
---@param id string
---@param flags PopupFlags?
function ui.open_popup(id, flags) end

---Opens the popup `id` when the last item is clicked. Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---@param id string?
---@param flags PopupFlags?
function ui.open_popup_on_item_click(id, flags) end

---Closes the popup that is being drawn.
function ui.close_current_popup() end

---Draws the popup `id` when it is open. True when it is open (previous frame's result); close it with `ui.end_popup` whatever this returns.
---@param id string
---@param flags WindowFlags?
---@return boolean
function ui.begin_popup(id, flags) end

---Draws the modal popup `name`, which blocks input to other windows, when it is open. True when it is open (previous frame's result); close it with `ui.end_popup` whatever this returns.
---@param name string
---@param flags WindowFlags?
---@return boolean
function ui.begin_popup_modal(name, flags) end

---Opens and draws a popup when the last item is clicked, closed with `ui.end_popup` whatever this returns; true when it is open (previous frame's result).
---
---Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---@param id string?
---@param flags PopupFlags?
---@return boolean
function ui.begin_popup_context_item(id, flags) end

---Opens and draws a popup when the current window is clicked, closed with `ui.end_popup` whatever this returns; true when it is open (previous frame's result).
---
---Without `flags` it opens on right click; `flags` without a mouse button opens on left click.
---@param id string?
---@param flags PopupFlags?
---@return boolean
function ui.begin_popup_context_window(id, flags) end

---Closes the popup opened by the last `ui.begin_popup*` call.
function ui.end_popup() end

---True when the popup `id` is open (previous frame's result). `PopupFlags.ANY_POPUP_ID` and `ANY_POPUP_LEVEL` widen the test.
---@param id string
---@param flags PopupFlags?
---@return boolean
function ui.is_popup_open(id, flags) end

---Opens a table with `columns` columns (at least 1), closed with `ui.end_table` whatever this returns; `outer_size` and `inner_width` are in pixels.
---
---True when it is visible (previous frame's result).
---@param id string
---@param columns integer
---@param flags TableFlags?
---@param outer_size Vec2?
---@param inner_width number?
---@return boolean
function ui.begin_table(id, columns, flags, outer_size, inner_width) end

---Closes the table opened by the last `ui.begin_table`.
function ui.end_table() end

---Starts a new table row at least `min_height` pixels tall. `row_flags` is an ImGui table row flags value (1 = header row).
---@param row_flags integer?
---@param min_height number?
function ui.table_next_row(row_flags, min_height) end

---Moves to the next table column, starting a row when needed. True when the column is visible (previous frame's result).
---@return boolean
function ui.table_next_column() end

---Moves to the 0-based table column `column`. True when the column is visible (previous frame's result); false when `column` is out of range.
---@param column integer
---@return boolean
function ui.table_set_column_index(column) end

---Declares the next table column with its header label, flags, initial width or weight, and an ID for sort specs.
---@param label string
---@param flags TableColumnFlags?
---@param init_width number?
---@param user_id integer?
function ui.table_setup_column(label, flags, init_width, user_id) end

---Keeps the first `columns` columns and `rows` rows visible while the table scrolls. Must come before the first row.
---@param columns integer
---@param rows integer
function ui.table_setup_scroll_freeze(columns, rows) end

---Adds a header row with the labels given to `ui.table_setup_column`.
function ui.table_headers_row() end

---Draws one header cell in the current column.
---@param label string
function ui.table_header(label) end

---Adds a row of angled headers for the columns with `TableColumnFlags.ANGLED_HEADER`. Must come before the first row.
function ui.table_angled_headers_row() end

---Number of columns of the current table, 0 outside a table (previous frame's result).
---@return integer
function ui.table_column_count() end

---0-based index of the current table column (previous frame's result).
---@return integer
function ui.table_column_index() end

---0-based index of the current table row (previous frame's result).
---@return integer
function ui.table_row_index() end

---Header label of the 0-based column `column`, -1 for the current column; "" when out of range (previous frame's result).
---@param column integer?
---@return string
function ui.table_column_name(column) end

---Flags of the 0-based column `column`, -1 for the current column, including the enabled, visible, sorted and hovered status bits (previous frame's result).
---@param column integer?
---@return TableColumnFlags
function ui.table_column_flags(column) end

---Colors a table background. `target` is an ImGui table background target: 1 and 2 are the row colors, 3 a cell, where `column` is the 0-based column (-1 the current one).
---@param target integer
---@param color ColorValue
---@param column integer?
function ui.table_set_bg_color(target, color, column) end

---Writes "title - text" to the console and queues it with `severity` 0 (debug), 1 (info), 2 (warning) or 3 (error), clamped to 0..3.
---
---The queue holds 128 entries, nothing draws it, and `ui.drain_notifications` empties it.
---@param title string
---@param text string?
---@param severity integer?
function ui.notify(title, text, severity) end

---Removes and returns every queued notification as rows `{text, severity}`, oldest first. The queue is shared by all scripts.
---@return table[]
function ui.drain_notifications() end

---Shows `text` as a toast in the screen centre for `seconds` (0 or less means 3) and writes it to the console. Empty text is ignored, and at most 64 toasts wait for the next frame.
---@param text string
---@param seconds number?
function ui.notify_centered(text, seconds) end

---Draws `text` as is; no format directives are expanded.
---@param text string
function ui.text(text) end

---Draws `text` in `color`.
---@param color ColorValue
---@param text string
function ui.text_colored(color, text) end

---Draws `text` in the disabled text color.
---@param text string
function ui.text_disabled(text) end

---Draws `text`, wrapped at the end of the window or the current wrap position.
---@param text string
function ui.text_wrapped(text) end

---Draws `text` with `label` on its right, laid out like a value widget.
---@param label string
---@param text string
function ui.label_text(label, text) end

---Draws a bullet followed by `text`.
---@param text string
function ui.bullet_text(text) end

---Draws a bullet and keeps the cursor on the same line.
function ui.bullet() end

---Draws a horizontal separator line.
function ui.separator() end

---Draws a horizontal separator with `label` in it.
---@param label string
function ui.separator_text(label) end

---Adds vertical spacing.
function ui.spacing() end

---Moves the cursor to a new line.
function ui.new_line() end

---Places the next item on the same line. `offset_from_start_x` is pixels from the window's content start (0 = right after the previous item); `spacing` -1 uses the style spacing.
---@param offset_from_start_x number?
---@param spacing number?
function ui.same_line(offset_from_start_x, spacing) end

---Moves the content start right by `width` pixels; 0 uses the style indent spacing.
---@param width number?
function ui.indent(width) end

---Moves the content start left by `width` pixels; 0 uses the style indent spacing.
---@param width number?
function ui.unindent(width) end

---Reserves an empty item of `size` pixels.
---@param size Vec2
function ui.dummy(size) end

---Draws a button; nil `size` or a 0 component fits the label. True when the button was clicked (previous frame's result).
---@param label string
---@param size Vec2?
---@return boolean
function ui.button(label, size) end

---Draws a button with no frame padding. True when the button was clicked (previous frame's result).
---@param label string
---@return boolean
function ui.small_button(label) end

---Reserves a clickable area of `size` pixels with no visuals. `flags` is an ImGuiButtonFlags bit set (mouse buttons that trigger it). True when it was clicked (previous frame's result).
---@param id string
---@param size Vec2
---@param flags integer?
---@return boolean
function ui.invisible_button(id, size, flags) end

---Draws a square button with an arrow pointing in `dir`. True when the button was clicked (previous frame's result).
---@param id string
---@param dir Direction?
---@return boolean
function ui.arrow_button(id, dir) end

---Draws a color swatch button; nil `size` uses the default swatch size. True when the swatch was clicked (previous frame's result).
---@param desc_id string
---@param color ColorValue
---@param flags ColorEditFlags?
---@param size Vec2?
---@return boolean
function ui.color_button(desc_id, color, flags, size) end

---Draws a checkbox showing `value`. Returns the new value and true when it was toggled (previous frame's result).
---@param label string
---@param value boolean
---@return boolean
---@return boolean
function ui.checkbox(label, value) end

---Draws a checkbox that is ticked when all bits of `flags_value` are set in `flags`. Returns `flags` with those bits set or cleared and true when it was toggled (previous frame's result).
---@param label string
---@param flags integer
---@param flags_value integer
---@return integer
---@return boolean
function ui.checkbox_flags(label, flags, flags_value) end

---Draws a radio button shown selected when `active`. True when it was clicked (previous frame's result).
---@param label string
---@param active boolean
---@return boolean
function ui.radio_button(label, active) end

---Draws a progress bar filled to `fraction` (0..1). Nil `size` spans the available width at frame height; nil `overlay` shows the percentage.
---@param fraction number
---@param size Vec2?
---@param overlay string?
function ui.progress_bar(fraction, size, overlay) end

---Draws a float slider over `min`..`max`. A `format` with more than one conversion or an unsupported one falls back to "%.3f". Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value number
---@param min number
---@param max number
---@param format string?
---@param flags SliderFlags?
---@return number
---@return boolean
function ui.slider_float(label, value, min, max, format, flags) end

---Draws two float sliders over `min`..`max` for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.slider_float2(label, values, min, max, format, flags) end

---Draws three float sliders over `min`..`max` for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.slider_float3(label, values, min, max, format, flags) end

---Draws four float sliders over `min`..`max` for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param min number
---@param max number
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.slider_float4(label, values, min, max, format, flags) end

---Draws an angle slider. Returns the new angle in degrees and true when it changed (previous frame's result).
---@param label string
---@param degrees number
---@param min_degrees number?
---@param max_degrees number?
---@param format string?
---@param flags SliderFlags?
---@return number
---@return boolean
function ui.slider_angle(label, degrees, min_degrees, max_degrees, format, flags) end

---Draws an integer slider over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value integer
---@param min integer
---@param max integer
---@param format string?
---@param flags SliderFlags?
---@return integer
---@return boolean
function ui.slider_int(label, value, min, max, format, flags) end

---Draws two integer sliders over `min`..`max` for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.slider_int2(label, values, min, max, format, flags) end

---Draws three integer sliders over `min`..`max` for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.slider_int3(label, values, min, max, format, flags) end

---Draws four integer sliders over `min`..`max` for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param min integer
---@param max integer
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.slider_int4(label, values, min, max, format, flags) end

---Draws a vertical float slider of `size` pixels over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param size Vec2
---@param value number
---@param min number
---@param max number
---@param format string?
---@param flags SliderFlags?
---@return number
---@return boolean
function ui.vslider_float(label, size, value, min, max, format, flags) end

---Draws a vertical integer slider of `size` pixels over `min`..`max`. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param size Vec2
---@param value integer
---@param min integer
---@param max integer
---@param format string?
---@param flags SliderFlags?
---@return integer
---@return boolean
function ui.vslider_int(label, size, value, min, max, format, flags) end

---Draws a float drag field; `speed` is the change per mouse pixel and `min` = `max` = 0 means unbounded. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value number
---@param speed number?
---@param min number?
---@param max number?
---@param format string?
---@param flags SliderFlags?
---@return number
---@return boolean
function ui.drag_float(label, value, speed, min, max, format, flags) end

---Draws two float drag fields for `values[1..2]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param speed number?
---@param min number?
---@param max number?
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.drag_float2(label, values, speed, min, max, format, flags) end

---Draws three float drag fields for `values[1..3]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param speed number?
---@param min number?
---@param max number?
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.drag_float3(label, values, speed, min, max, format, flags) end

---Draws four float drag fields for `values[1..4]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param speed number?
---@param min number?
---@param max number?
---@param format string?
---@param flags SliderFlags?
---@return number[]
---@return boolean
function ui.drag_float4(label, values, speed, min, max, format, flags) end

---Draws a pair of float drag fields for a `low`..`high` range; nil `format_max` uses `format`. Returns the new low, the new high and true when either changed (previous frame's result).
---@param label string
---@param low number
---@param high number
---@param speed number?
---@param min number?
---@param max number?
---@param format string?
---@param format_max string?
---@param flags SliderFlags?
---@return number
---@return number
---@return boolean
function ui.drag_float_range2(label, low, high, speed, min, max, format, format_max, flags) end

---Draws an integer drag field; `speed` is the change per mouse pixel and `min` = `max` = 0 means unbounded. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value integer
---@param speed number?
---@param min integer?
---@param max integer?
---@param format string?
---@param flags SliderFlags?
---@return integer
---@return boolean
function ui.drag_int(label, value, speed, min, max, format, flags) end

---Draws two integer drag fields for `values[1..2]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param speed number?
---@param min integer?
---@param max integer?
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.drag_int2(label, values, speed, min, max, format, flags) end

---Draws three integer drag fields for `values[1..3]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param speed number?
---@param min integer?
---@param max integer?
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.drag_int3(label, values, speed, min, max, format, flags) end

---Draws four integer drag fields for `values[1..4]`; missing entries read as 0 and `min` = `max` = 0 means unbounded. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param speed number?
---@param min integer?
---@param max integer?
---@param format string?
---@param flags SliderFlags?
---@return integer[]
---@return boolean
function ui.drag_int4(label, values, speed, min, max, format, flags) end

---Draws a one-line text field holding up to `max_length` bytes (raised to fit `text`, capped at 1 MiB); callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---@param label string
---@param text string
---@param max_length integer?
---@param flags InputTextFlags?
---@return string
---@return boolean
function ui.input_text(label, text, max_length, flags) end

---Draws a multi-line text field of `size` pixels (nil uses the default size) holding up to `max_length` bytes; callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---@param label string
---@param text string
---@param max_length integer?
---@param flags InputTextFlags?
---@param size Vec2?
---@return string
---@return boolean
function ui.input_text_multiline(label, text, max_length, flags, size) end

---Draws a one-line text field that shows `hint` while empty, holding up to `max_length` bytes; callback flags are ignored. Returns the new text and true when it changed (previous frame's result).
---@param label string
---@param hint string
---@param text string
---@param max_length integer?
---@param flags InputTextFlags?
---@return string
---@return boolean
function ui.input_text_with_hint(label, hint, text, max_length, flags) end

---Draws an integer field with +/- buttons stepping by `step` (`step_fast` with Ctrl). Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value integer
---@param step integer?
---@param step_fast integer?
---@param flags InputTextFlags?
---@return integer
---@return boolean
function ui.input_int(label, value, step, step_fast, flags) end

---Draws two integer fields for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param flags InputTextFlags?
---@return integer[]
---@return boolean
function ui.input_int2(label, values, flags) end

---Draws three integer fields for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param flags InputTextFlags?
---@return integer[]
---@return boolean
function ui.input_int3(label, values, flags) end

---Draws four integer fields for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values integer[]
---@param flags InputTextFlags?
---@return integer[]
---@return boolean
function ui.input_int4(label, values, flags) end

---Draws a float field; `step` 0 hides the +/- buttons. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value number
---@param step number?
---@param step_fast number?
---@param format string?
---@param flags InputTextFlags?
---@return number
---@return boolean
function ui.input_float(label, value, step, step_fast, format, flags) end

---Draws two float fields for `values[1..2]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param format string?
---@param flags InputTextFlags?
---@return number[]
---@return boolean
function ui.input_float2(label, values, format, flags) end

---Draws three float fields for `values[1..3]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param format string?
---@param flags InputTextFlags?
---@return number[]
---@return boolean
function ui.input_float3(label, values, format, flags) end

---Draws four float fields for `values[1..4]`; missing entries read as 0. Returns a new array and true when any value changed (previous frame's result).
---@param label string
---@param values number[]
---@param format string?
---@param flags InputTextFlags?
---@return number[]
---@return boolean
function ui.input_float4(label, values, format, flags) end

---Draws a double-precision number field; `step` 0 hides the +/- buttons. Returns the new value and true when it changed (previous frame's result).
---@param label string
---@param value number
---@param step number?
---@param step_fast number?
---@param format string?
---@param flags InputTextFlags?
---@return number
---@return boolean
function ui.input_double(label, value, step, step_fast, format, flags) end

---Draws a combo box over `items` (strings or numbers) with the 1-based `current` selected, clamped to the list; `popup_max_items` -1 uses the default popup height. Returns the 1-based selection and true when it changed (previous frame's result).
---@param label string
---@param current integer
---@param items string[]
---@param popup_max_items integer?
---@return integer
---@return boolean
function ui.combo(label, current, items, popup_max_items) end

---Opens a custom combo box showing `preview`. True when the popup is open (previous frame's result); call `ui.end_combo` only then.
---@param label string
---@param preview string?
---@param flags ComboFlags?
---@return boolean
function ui.begin_combo(label, preview, flags) end

---Closes the combo box opened by `ui.begin_combo`.
function ui.end_combo() end

---Draws a list box over `items` (strings or numbers) with the 1-based `current` selected, clamped to the list; `height_items` -1 uses the default height. Returns the 1-based selection and true when it changed (previous frame's result).
---@param label string
---@param current integer
---@param items string[]
---@param height_items integer?
---@return integer
---@return boolean
function ui.list_box(label, current, items, height_items) end

---Opens a custom list box of `size` pixels (nil uses the default size). True when it is visible (previous frame's result); call `ui.end_list_box` only then.
---@param label string
---@param size Vec2?
---@return boolean
function ui.begin_list_box(label, size) end

---Closes the list box opened by `ui.begin_list_box`.
function ui.end_list_box() end

---Draws a selectable row, highlighted when `selected`; nil `size` spans the available width at text height. True when it was clicked (previous frame's result).
---@param label string
---@param selected boolean?
---@param flags SelectableFlags?
---@param size Vec2?
---@return boolean
function ui.selectable(label, selected, flags, size) end

---Draws color edit fields with a swatch; pass `ColorEditFlags.NO_ALPHA` to hide alpha. Returns the edited value as a `Color` and true when it changed (previous frame's result).
---@param label string
---@param color ColorValue
---@param flags ColorEditFlags?
---@return any
---@return boolean
function ui.color_edit(label, color, flags) end

---Draws a color picker; pass `ColorEditFlags.NO_ALPHA` to hide alpha. Returns the picked value as a `Color` and true when it changed (previous frame's result).
---@param label string
---@param color ColorValue
---@param flags ColorEditFlags?
---@return any
---@return boolean
function ui.color_picker(label, color, flags) end

---Draws a tree node. True when it is open (previous frame's result); then call `ui.tree_pop` unless `flags` has `NO_TREE_PUSH_ON_OPEN`.
---@param label string
---@param flags TreeNodeFlags?
---@return boolean
function ui.tree_node(label, flags) end

---Indents and pushes `id` onto the id stack as an open tree level; close it with `ui.tree_pop`.
---@param id string?
function ui.tree_push(id) end

---Closes the tree level opened by `ui.tree_node` or `ui.tree_push`; does nothing when none is open.
function ui.tree_pop() end

---Draws a collapsing header that needs no `ui.tree_pop`. True when it is open (previous frame's result).
---@param label string
---@param flags TreeNodeFlags?
---@return boolean
function ui.collapsing_header(label, flags) end

---Sets the open state of the next tree node or collapsing header; `cond` NONE applies it every call.
---@param is_open boolean
---@param cond Cond?
function ui.set_next_item_open(is_open, cond) end

---Draws `image` stretched to `size` pixels; draws nothing when the image has no texture.
---@param image Image
---@param size Vec2
function ui.image(image, size) end

---Draws `image` as a button of `size` pixels. True when it was clicked (previous frame's result); false when the image has no texture.
---@param id string
---@param image Image
---@param size Vec2
---@return boolean
function ui.image_button(id, image, size) end

---Pixels the mouse moved since `button` went down while it is held past the drag threshold, else (0, 0) (previous frame's result).
---@param button MouseButton?
---@return Vec2
function ui.mouse_drag_delta(button) end

---Same as ui.mouse_drag_delta, as two numbers.
---@param button MouseButton?
---@return number
---@return number
function ui.mouse_drag_delta_xy(button) end

---Restarts the drag delta of `button` from the current mouse position.
---@param button MouseButton?
function ui.reset_mouse_drag_delta(button) end

---The requested mouse cursor shape as an ImGuiMouseCursor value (-1 none, 0 arrow, 1 text input, ...) (previous frame's value).
---@return integer
function ui.mouse_cursor() end

---Requests a mouse cursor shape for this frame; `cursor` is an ImGuiMouseCursor value (-1 hides it, 0 arrow, 1 text input, ...).
---@param cursor integer
function ui.set_mouse_cursor(cursor) end

---Routes mouse and keyboard to script windows for this frame while the menu is closed; does nothing while the menu is open.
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
---@return string
function ui.clipboard_text() end

---Replaces the clipboard text with `text`.
---@param text string
function ui.set_clipboard_text(text) end
