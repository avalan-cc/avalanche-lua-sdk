---@meta

---Color values, color constructors and helpers for packed colors. Channels are 0 to 255.
---
---A packed color is the integer 0xRRGGBBAA. It can be stored, faded and passed around without creating a `Color`.
---@class colorlib
color = {}

---Opaque white.
---@return Color
function color.white() end

---Opaque black.
---@return Color
function color.black() end

---Opaque red.
---@return Color
function color.red() end

---Opaque green.
---@return Color
function color.green() end

---Opaque blue.
---@return Color
function color.blue() end

---Opaque yellow.
---@return Color
function color.yellow() end

---Fully transparent black.
---@return Color
function color.clear() end

---Creates a color from an integer 0xRRGGBB or a string "RRGGBB" or "RRGGBBAA", with or without a leading `#`.
---
---`alpha` (0 to 255) replaces the alpha from the string. Without either, the color is opaque.
---@param hex any
---@param alpha number?
---@return Color
function color.from_hex(hex, alpha) end

---Creates a color from hue in degrees, saturation 0..1, value 0..1 and alpha 0 to 255. Hue wraps at 360.
---@param hue number
---@param saturation number?
---@param value number?
---@param alpha number?
---@return Color
function color.from_hsv(hue, saturation, value, alpha) end

---Creates a color from a packed 0xAARRGGBB integer.
---@param packed integer
---@return Color
function color.from_argb(packed) end

---A fully saturated color whose hue goes once around the color wheel as `t` goes from 0 to 1. `t` wraps.
---@param t number
---@param alpha number?
---@return Color
function color.rainbow(t, alpha) end

---Packs channels from 0 to 255 into a 0xRRGGBBAA integer.
---@param r number
---@param g number
---@param b number
---@param a number?
---@return integer
function color.pack(r, g, b, a) end

---Red, green, blue and alpha of a packed 0xRRGGBBAA integer, each 0 to 255.
---@param packed integer
---@return integer
---@return integer
---@return integer
---@return integer
function color.unpack(packed) end

---The packed color with its alpha set to `alpha`, 0 to 255.
---@param packed integer
---@param alpha number?
---@return integer
function color.pack_alpha(packed, alpha) end

---The packed color with its alpha multiplied by `scale`. The result is clamped to 0..255.
---@param packed integer
---@param scale number
---@return integer
function color.pack_scale_alpha(packed, scale) end

---A color with red, green, blue and alpha channels from 0 to 255.
---@class Color
---@field r integer Red, 0 to 255.
---@field g integer Green, 0 to 255.
---@field b integer Blue, 0 to 255.
---@field a integer Alpha, 0 (transparent) to 255 (opaque).
Color = {}

---Creates a color from channel values, which are rounded and clamped to 0..255. Missing channels are 255.
---
---With exactly one argument, that argument is a packed 0xRRGGBBAA integer.
---@param r number?
---@param g number?
---@param b number?
---@param a number?
---@return Color
function Color.new(r, g, b, a) end

---Blends all four channels toward `other`. `t` is clamped to 0..1; 0 gives this color and 1 gives `other`.
---@param other Color
---@param t number
---@return Color
function Color:lerp(other, t) end

---A copy with its alpha set to `alpha`, 0 to 255.
---@param alpha number
---@return Color
function Color:with_alpha(alpha) end

---A copy with its alpha multiplied by `scale`. The result is clamped to 0..255.
---@param scale number
---@return Color
function Color:scale_alpha(scale) end

---A copy with red, green and blue multiplied by `scale` and clamped to 0..255. Alpha is unchanged.
---@param scale number
---@return Color
function Color:scale(scale) end

---Perceived brightness from 0 to 255. Alpha is ignored.
---@return number
function Color:luminance() end

---The color as a packed 0xRRGGBBAA integer.
---@return integer
function Color:to_rgba() end

---The color as a packed 0xAARRGGBB integer.
---@return integer
function Color:to_argb() end

---The color as a packed 0xAABBGGRR integer.
---@return integer
function Color:to_abgr() end

---The color as "#RRGGBBAA" in upper case.
---@return string
function Color:to_hex() end
