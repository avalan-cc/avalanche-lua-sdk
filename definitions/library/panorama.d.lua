---@meta

---The game's Panorama UI: find, create and change panels and run Panorama JavaScript. Every member needs the `panorama` capability.
---@class panoramalib
panorama = {}

---A Panorama panel. Setters return the panel so calls chain.
---
---Requires capability `panorama`.
---@class Panel
local Panel = {}

---Whether the panel still exists (live query).
---
---Requires capability `panorama`.
---@return boolean
---@nodiscard
function Panel:is_valid() end

---Whether the panel's selector is non-empty. This is what the old `valid()` checked; use `is_valid` for existence.
---
---Requires capability `panorama`.
---@return boolean
---@nodiscard
function Panel:has_selector() end

---Panel id.
---
---Requires capability `panorama`.
---@return string
function Panel:id() end

---Direct children.
---
---Requires capability `panorama`.
---@return Panel[]
function Panel:children() end

---Child at `index`.
---
---Requires capability `panorama`.
---@param index integer
---@return Panel?
function Panel:child(index) end

---Number of children, or nil.
---
---Requires capability `panorama`.
---@return integer?
function Panel:child_count() end

---Direct child with id `id`.
---
---Requires capability `panorama`.
---@param id string
---@return Panel?
function Panel:find_child(id) end

---Descendant reached by following a list of ids.
---
---Requires capability `panorama`.
---@param ids any
---@return Panel?
function Panel:find_child_by_path(ids) end

---Descendant with CSS class `class_name`.
---
---Requires capability `panorama`.
---@param class_name string
---@return Panel?
function Panel:find_child_with_class(class_name) end

---Every descendant with id `id` (recursive).
---
---Requires capability `panorama`.
---@param id string
---@return Panel[]
function Panel:find_children(id) end

---Whether the panel has CSS class `class_name`; nil when unknown.
---
---Requires capability `panorama`.
---@param class_name string
---@return boolean?
---@nodiscard
function Panel:has_class(class_name) end

---Adds CSS class `class_name`.
---
---Requires capability `panorama`.
---@param class_name string
---@return Panel
function Panel:add_class(class_name) end

---Removes CSS class `class_name`.
---
---Requires capability `panorama`.
---@param class_name string
---@return Panel
function Panel:remove_class(class_name) end

---Attribute `name`.
---
---Requires capability `panorama`.
---@param name string
---@return string?
function Panel:attribute(name) end

---Sets attribute `name`.
---
---Requires capability `panorama`.
---@param name string
---@param value string
---@return Panel
function Panel:set_attribute(name, value) end

---Sets one style property, or several from a table.
---
---Requires capability `panorama`.
---@param property any
---@param value? string
---@return Panel
function Panel:set_style(property, value) end

---Sets the panel text.
---
---Requires capability `panorama`.
---@param text string
---@return Panel
function Panel:set_text(text) end

---Shows or hides the panel.
---
---Requires capability `panorama`.
---@param visible boolean
---@return Panel
function Panel:set_visible(visible) end

---Position and size: x, y, width, height, or nil.
---
---Requires capability `panorama`.
---@return number?
---@return number?
---@return number?
---@return number?
function Panel:bounds() end

---Runs JavaScript in the panel's context.
---
---Requires capability `panorama`.
---@param js string
---@return Panel
function Panel:run_script(js) end

---Deletes the panel (asynchronously).
---
---Requires capability `panorama`.
---@return Panel
function Panel:remove() end

---Whether Panorama is ready.
---
---Requires capability `panorama`.
---@return boolean
---@nodiscard
function panorama.is_available() end

---The root panel.
---
---Requires capability `panorama`.
---@return Panel?
function panorama.root() end

---The current context panel.
---
---Requires capability `panorama`.
---@return Panel?
function panorama.context() end

---Panel with id `id`.
---
---Requires capability `panorama`.
---@param id string
---@return Panel?
function panorama.find(id) end

---Panel reached by following a list of ids from the root.
---
---Requires capability `panorama`.
---@param ids any
---@return Panel?
function panorama.find_path(ids) end

---Creates a panel of type `panel_type` under `parent`.
---
---Requires capability `panorama`.
---@param panel_type string
---@param parent? Panel
---@param id? string
---@return Panel?
function panorama.create(panel_type, parent, id) end

---Runs JavaScript, in `panel`'s context when given.
---
---Requires capability `panorama`.
---@param js string
---@param panel? Panel
---@return boolean
function panorama.run_script(js, panel) end
