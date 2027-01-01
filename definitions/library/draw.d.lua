---@meta

---Primitive axis-aligned rectangle value class.
---@class drawlib
draw = {}

---Axis-aligned rectangle with position + size, in screen pixels.
---@class Rect
---@field x number Left edge, pixels.
---@field y number Top edge, pixels.
---@field w number Width, pixels. Must be >= 0.
---@field h number Height, pixels. Must be >= 0.
Rect = {}

---Make a new Rect at `(x, y)` with size `(w, h)`.
---@param x number
---@param y number
---@param w number
---@param h number
---@return Rect
function Rect.new(x, y, w, h) end

---True when the point `(x, y)` lies inside the rectangle (edges included).
---@param x number
---@param y number
---@return boolean
function Rect:contains(x, y) end
