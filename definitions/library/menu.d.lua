---@meta

---The script menu: build tabs, sections and controls as `MenuNode`s, read and write their values, and place menu panels.
---@class menulib
menu = {}

---Value kind of a script menu node, as returned by `MenuNode:kind`.
---@enum MenuKind
MenuKind = {
    ---No value: containers, buttons, labels, separators and hitbox rows.
    NONE = 0,
    ---On/off switch; the value is a boolean.
    SWITCH = 1,
    ---Integer slider; the value is an integer.
    SLIDER_INT = 2,
    ---Float slider; the value is a number.
    SLIDER_FLOAT = 3,
    ---Single choice; the value is the 0-based index of the selected item.
    COMBO = 4,
    ---Color picker or attached color; the value is a Color.
    COLOR = 5,
    ---Key bind or custom bind; the value is a Key.
    BIND = 6,
    ---Multi choice (multi combo, multi select, item grid); the value is a {name = boolean} table.
    MULTI = 7,
    ---Text input; the value is a string.
    TEXT = 8,
}

---How a key bind acts, as returned by `MenuNode:bind_mode`.
---@enum BindMode
BindMode = {
    ---Each press flips the state.
    TOGGLE = 0,
    ---Active while the key is held.
    HOLD = 1,
    ---Always active.
    ALWAYS = 2,
}

---A node in the script menu tree: a tab, section, group, gear or a value row. Builders create a child under this node or return the existing child with the same name.
---@class MenuNode
local MenuNode = {}

---Creates or returns the child section `name`. `side` 0 puts it in the left column, 1 in the right, any other number lets the layout choose; nil keeps the current side.
---@param name string
---@param side? integer
---@return MenuNode
function MenuNode:add_section(name, side) end

---Creates or returns the child group `name`. `side` works as in `MenuNode:add_section`.
---@param name string
---@param side? integer
---@return MenuNode
function MenuNode:add_group(name, side) end

---Creates or returns the gear (pop-out settings container) `name`, optionally setting its icon glyph.
---@param name string
---@param icon? string
---@return MenuNode
function MenuNode:add_gear(name, icon) end

---Appends a separator row and returns it.
---@return MenuNode
function MenuNode:add_separator() end

---The direct child named `name`, or nil.
---@param name string
---@return MenuNode?
function MenuNode:find(name) end

---Creates or returns the switch row `name`. A saved value wins over `default_value`.
---@param name string
---@param default_value? boolean
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_switch(name, default_value, icon, tooltip) end

---Creates or returns an integer slider from `min` to `max`. `default_value` is `min` when nil; `format` is a printf format for the shown value.
---@param name string
---@param min integer
---@param max integer
---@param default_value? integer
---@param format? string
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_slider_int(name, min, max, default_value, format, icon, tooltip) end

---Creates or returns a float slider from `min` to `max`. `default_value` is `min` when nil; `format` is a printf format for the shown value.
---@param name string
---@param min number
---@param max number
---@param default_value? number
---@param format? string
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_slider_float(name, min, max, default_value, format, icon, tooltip) end

---Creates or returns a single-choice row over `items`. `default_value` and the value are 0-based item indexes.
---@param name string
---@param items string[]
---@param default_value? integer
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_combo(name, items, default_value, icon, tooltip) end

---Creates or returns a multi-choice drop-down over `items`. `default_on` lists the item names that start on.
---@param name string
---@param items string[]
---@param default_on? string[]
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_multi_combo(name, items, default_on, icon, tooltip) end

---Creates or returns a multi-choice list over `items`. `default_on` lists the item names that start on.
---@param name string
---@param items string[]
---@param default_on? string[]
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_multi_select(name, items, default_on, icon, tooltip) end

---Creates or returns a multi-choice row drawn as an icon grid. Its kind is `MenuKind.MULTI`.
---@param name string
---@param items string[]
---@param default_on? string[]
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_item_grid(name, items, default_on, icon, tooltip) end

---Appends one choice to this multi node, switches it to the icon-grid look, and returns this node.
---@param item string
---@return MenuNode
function MenuNode:add_item(item) end

---Creates or returns a key bind row. New binds start in hold mode with `default_key`.
---@param name string
---@param default_key? Key
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_bind(name, default_key, icon, tooltip) end

---Creates or returns a color row. `default_value` is opaque white when nil.
---@param name string
---@param default_value? ColorValue
---@param icon? string
---@param tooltip? string
---@return MenuNode
function MenuNode:add_color_picker(name, default_value, icon, tooltip) end

---Creates or returns a color swatch attached to the previous row. `default_value` is opaque white when nil.
---@param name string
---@param default_value? ColorValue
---@return MenuNode
function MenuNode:add_color_attach(name, default_value) end

---Creates or returns a button row that calls `callback` when clicked.
---@param name string
---@param callback function
---@return MenuNode
function MenuNode:add_button(name, callback) end

---Creates or returns a text-only row showing `text`.
---@param text string
---@return MenuNode
function MenuNode:add_label(text) end

---Creates or returns a text input row.
---@param name string
---@param default_value? string
---@return MenuNode
function MenuNode:add_text_input(name, default_value) end

---Creates or returns a combo row listing the menu themes.
---@param name string
---@return MenuNode
function MenuNode:add_theme_picker(name) end

---Creates or returns a custom bind row. Its kind is `MenuKind.BIND`.
---@param name string
---@return MenuNode
function MenuNode:add_custom_bind(name) end

---Claims an on-screen panel driven by this switch or combo row. `opts` is {id = string of 1-31 characters a-z, 0-9 and _, cell = 0..8 (default 4, top-left to bottom-right), interactive = boolean}.
---
---Returns nil and reports an error when this is not a script's switch or combo row, `opts` is invalid or the id is taken.
---@param opts table
---@return MenuPanel?
function MenuNode:panel(opts) end

---The current value; its type follows `kind()`: boolean, integer, number, string, Key, a Color for color rows, or a {name = boolean} table for multi rows. Nil for nodes without a value.
---@return any
function MenuNode:value() end

---Writes the value, clamped to the row's range. Pass the type `value()` returns; color rows take a ColorValue and multi rows a {name = boolean} table. Values of the wrong type are ignored.
---@param value any
function MenuNode:set_value(value) end

---The value kind of this node.
---@return MenuKind
function MenuNode:kind() end

---Bitmask of the items that are on in this multi row; bit 0 is the first item. Only the first 63 items are counted.
---@return integer
function MenuNode:mask() end

---True when the item is on in this multi row. `item` is a 1-based index or an item name.
---@param item any
---@return boolean
---@nodiscard
function MenuNode:is_item_on(item) end

---The item names of this combo or multi row, in order.
---@return string[]
function MenuNode:items() end

---The item names that are on in a multi row, or the selected item of a combo row. Empty for other kinds.
---@return string[]
function MenuNode:enabled_items() end

---True while this bind row is active according to the bind system. Always false for switch rows.
---@return boolean
---@nodiscard
function MenuNode:is_down() end

---True while the bound key is physically held. False while the user is typing and for switch rows.
---@return boolean
---@nodiscard
function MenuNode:is_key_held() end

---True on the frame the bound key goes down. False while the user is typing.
---@return boolean
---@nodiscard
function MenuNode:is_pressed() end

---The toggle state of this bind row; each press of the bound key flips it. Reading it advances the latch, so read it once per frame.
---@return boolean
---@nodiscard
function MenuNode:is_toggled() end

---Sets the toggle state read by `is_toggled`.
---@param on boolean
function MenuNode:set_toggled(on) end

---The bound key, or `Key.NONE` when unbound.
---@return Key
function MenuNode:key_code() end

---True when a key is bound.
---@return boolean
---@nodiscard
function MenuNode:is_bound() end

---The mode of this bind row.
---@return BindMode
function MenuNode:bind_mode() end

---Binds `key` with `mode` to this bind row.
---@param key Key
---@param mode? BindMode
function MenuNode:set_bind(key, mode) end

---True while a bind-system row that targets this node is active.
---@return boolean
---@nodiscard
function MenuNode:is_active() end

---The bind attached to this switch or combo row: its mode ("hold", "toggle" or "always") and the key name. Two nils when the row has no bind.
---@return string?
---@return string?
function MenuNode:row_bind() end

---True when the row is enabled, after its links and disable condition are evaluated.
---@return boolean
---@nodiscard
function MenuNode:is_enabled() end

---True when the row is shown, after its owner script, links and visible conditions are evaluated. A container is visible only with a visible child.
---@return boolean
---@nodiscard
function MenuNode:is_visible() end

---False once the node has been removed from the menu.
---@return boolean
---@nodiscard
function MenuNode:is_valid() end

---FNV-1a hash of the node path.
---@return integer
function MenuNode:token() end

---The node name as shown in the menu.
---@return string
function MenuNode:name() end

---The full slash-separated path, for example "Tab/Section/Row".
---@return string
function MenuNode:path() end

---The tooltip text, empty when none.
---@return string
function MenuNode:tooltip() end

---Sets the tooltip text and returns this node.
---@param text string
---@return MenuNode
function MenuNode:set_tooltip(text) end

---Changes the name shown for this node. The path stays the same.
---@param text string
function MenuNode:set_label(text) end

---Sets the icon glyph and returns this node.
---@param glyph string
---@return MenuNode
function MenuNode:set_icon(glyph) end

---Sets the row image by name and returns this node.
---@param name string
---@return MenuNode
function MenuNode:set_image(name) end

---Sets whether this gear opens mirrored and returns this node.
---@param on boolean
---@return MenuNode
function MenuNode:set_gear_mirror(on) end

---Sets the function called with this node after its value changes, replacing the previous one. Returns this node.
---@param callback function
---@return MenuNode
function MenuNode:set_callback(callback) end

---Removes the change callback and returns this node.
---@return MenuNode
function MenuNode:unset_callback() end

---Shows or hides the row and returns this node. Links and visible conditions still apply.
---@param visible boolean
---@return MenuNode
function MenuNode:set_visible(visible) end

---Enables or disables the row and returns this node. Links and the disable condition still apply.
---@param enabled? boolean
---@return MenuNode
function MenuNode:set_enabled(enabled) end

---Shows the row only while `condition()` returns true. Returns this node.
---@param condition function
---@return MenuNode
function MenuNode:set_visible_condition(condition) end

---Disables the row while `condition()` returns true. Returns this node.
---@param condition function
---@return MenuNode
function MenuNode:set_disable_condition(condition) end

---Shows the row only while the value of `other` is truthy. Returns this node.
---@param other MenuNode
---@return MenuNode
function MenuNode:link_visible(other) end

---Enables the row only while the value of `other` is truthy. Returns this node.
---@param other MenuNode
---@return MenuNode
function MenuNode:link_disabled(other) end

---Shows the row only while `other` equals `value` (a boolean or number), or for a multi row while the item named `value` is on. `negate` inverts the test. Returns this node.
---@param other MenuNode
---@param value any
---@param negate? boolean
---@return MenuNode
function MenuNode:set_visible_when(other, value, negate) end

---Removes the node and its children from the menu.
---@return boolean
function MenuNode:remove() end

---Restores the default value. Multi rows are not reset.
function MenuNode:reset() end

---An on-screen panel placed by the user, claimed with `MenuNode:panel`.
---@class MenuPanel
local MenuPanel = {}

---Places a panel of `size` pixels and returns its top-left position, scale and alpha. Nil when the panel is not placed.
---@param size Vec2
---@return Vec2?
---@return number
---@return number
function MenuPanel:place(size) end

---Same as `MenuPanel:place`, with the position as two numbers: x, y, scale, alpha.
---@param size Vec2
---@return number?
---@return number
---@return number
---@return number
function MenuPanel:place_xy(size) end

---True while the user drags the panel. False outside the render thread.
---@return boolean
---@nodiscard
function MenuPanel:is_dragging() end

---Creates or returns the node at `path`: the first segment is a tab, middle segments are sections and the last is a group. With no segments it returns the tab "Lua". The game layer may move hero paths under its own root.
---@param ... string
---@return MenuNode
function menu.create(...) end

---The existing node at `path` (tab name first), or nil.
---@param ... string
---@return MenuNode?
function menu.find(...) end

---Creates or returns the tab `name`.
---@param name string
---@return MenuNode
function menu.tab(name) end

---The root of the game's reserved page `id`. An id with no reserved page creates a stand-alone tab titled from the id (`my_page` -> "My Page") and logs an error once.
---@param id string
---@return MenuNode
function menu.page(id) end

---The menu theme as a table: `accent`, and sub-tables `window`, `widget`, `text`, `status` of Colors plus `metrics` of pixel sizes. The same table is returned while the theme is unchanged.
---@return table
function menu.style() end

---One theme color as a Color: "primary", "background" (or "main_background"), "shadow"; any other name gives the primary text color.
---@param name string
---@return any
function menu.style_color(name) end

---True while the menu is visible.
---@return boolean
---@nodiscard
function menu.is_open() end

---Shows or hides a native option row by slug. `visible` is a boolean, a function returning one, or nil to clear. Hidden rows are drawn disabled today.
---@param option string
---@param visible? any
---@return boolean
function menu.set_option_visible(option, visible) end

---Disables a native option row by slug. `disabled` is a boolean, a function returning one, or nil to clear.
---@param option string
---@param disabled? any
---@return boolean
function menu.set_option_disabled(option, disabled) end

---Removes this script's visible and disabled overrides from a native option row. Returns false when there were none.
---@param option string
---@return boolean
function menu.clear_option_overrides(option) end
