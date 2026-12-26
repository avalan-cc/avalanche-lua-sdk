---@meta

---Immediate 2D drawing on the overlay: shapes, text, images, shaders, clipping and retained layers.
---Positions and sizes are `Vec2` values in screen pixels and colors are `ColorValue`s. Drawing functions work only inside a draw callback.
---@class renderlib
render = {}

---@alias ColorValue any

---A 2D vector. Screen positions and sizes are in pixels.
---@class Vec2
---@field x number Horizontal component.
---@field y number Vertical component.
---@overload fun(x?: number, y?: number): Vec2
Vec2 = {}

---Euclidean length.
---@return number
function Vec2:length() end

---Euclidean distance to `other`.
---@param other Vec2
---@return number
function Vec2:distance(other) end

---A copy with length 1, or (0, 0) for a zero vector.
---@return Vec2
function Vec2:normalized() end

---True when this point lies in the rectangle spanned by corners `a` and `b`, edges included. The corners may be given in any order.
---@param a Vec2
---@param b Vec2
---@return boolean
---@nodiscard
function Vec2:is_in_rect(a, b) end

---Corners a rounded shape rounds. NONE turns rounding off; it is not zero.
---@enum Corner
Corner = {
    TOP_LEFT = 0x10,
    TOP_RIGHT = 0x20,
    TOP = 0x30,
    BOTTOM_LEFT = 0x40,
    LEFT = 0x50,
    BOTTOM_RIGHT = 0x80,
    RIGHT = 0xa0,
    BOTTOM = 0xc0,
    ALL = 0xf0,
    NONE = 0x100,
}

---Alignment and effect flags for render.text. Combine one horizontal value, one vertical value and effects; LEFT and TOP are 0.
---@enum TextAlign
TextAlign = {
    LEFT = 0,
    TOP = 0,
    CENTER = 0x1,
    RIGHT = 0x2,
    MIDDLE = 0x4,
    BOTTOM = 0x8,
    RESTORE_STATE = 0x800,
    OUTLINE = 0x10000,
    SHADOW = 0x20000,
}

---Font weights from 100 (thin) to 900 (black).
---@enum FontWeight
FontWeight = {
    THIN = 100,
    EXTRA_LIGHT = 200,
    LIGHT = 300,
    REGULAR = 400,
    MEDIUM = 500,
    SEMI_BOLD = 600,
    BOLD = 700,
    EXTRA_BOLD = 800,
    BLACK = 900,
}

---A font loaded by `render.load_font`, `render.load_font_file`, `render.load_game_font` or `render.register_font_family`. A file or game font that is still loading draws nothing and measures with the default family.
---@class Font
local Font = {}

---Line height, ascent and descent in pixels at `size`. `size` 0 uses the font's own size. Ascent and descent are 0.8 and 0.2 of the line height.
---@param size? number
---@return number
---@return number
---@return number
function Font:metrics(size) end

---A texture loaded by one of the `render.load_*` image functions. Loads run in the background; until one finishes the image has size 0 and draws nothing. Released when every script that loaded it has released it or unloaded.
---@class Image
local Image = {}

---Natural size in pixels. (0, 0) while loading or after a failed load.
---@return Vec2
function Image:size() end

---Same as Image:size, as two numbers.
---@return number
---@return number
function Image:size_xy() end

---Draws the image with its top-left corner at `pos`. A nil `size` uses the natural size; nil `tint` is white; UVs default to (0, 0) and (1, 1).
---
---`rotation` is in degrees around the image centre; `rounding` (pixels) is ignored when `rotation` is not 0.
---
---Callable only in `draw` context.
---@param pos Vec2
---@param size? Vec2
---@param tint? ColorValue
---@param uv_min? Vec2
---@param uv_max? Vec2
---@param rounding? number
---@param rotation? number
function Image:draw(pos, size, tint, uv_min, uv_max, rounding, rotation) end

---Same as Image:draw without rotation, with the image centred on `center`.
---
---Callable only in `draw` context.
---@param center Vec2
---@param size? Vec2
---@param tint? ColorValue
---@param uv_min? Vec2
---@param uv_max? Vec2
---@param rounding? number
function Image:draw_centered(center, size, tint, uv_min, uv_max, rounding) end

---Gives up the calling script's hold on the image. The texture is freed once no script holds it.
function Image:release() end

---A pixel shader, optionally with a vertex shader, compiled by `render.compile_shader`. Released when its script unloads.
---@class Shader
local Shader = {}

---Writes one to four floats to the shader constant `name`. Returns false when the shader has no such constant.
---@param name string
---@param x number
---@param y? number
---@param z? number
---@param w? number
---@return boolean
function Shader:set_float(name, x, y, z, w) end

---Writes a 32-bit integer to the shader constant `name`. Returns false when the shader has no such constant.
---@param name string
---@param value integer
---@return boolean
function Shader:set_int(name, value) end

---Writes up to 16 floats from `values` to the shader constant `name`; extra values are ignored. Returns false for an empty array or an unknown constant.
---@param name string
---@param values number[]
---@return boolean
function Shader:set_matrix(name, values) end

---Binds `image` to texture slot `slot`; nil clears the slot. Returns false for a bad slot.
---@param slot integer
---@param image? Image
---@return boolean
function Shader:set_texture(slot, image) end

---Draws a quad at `pos` of `size` pixels through the shader. Texture slot 0 (or the font atlas when it is empty) is sampled with UVs (0, 0) to (1, 1); nil `tint` is white. Returns false when the shader is not ready.
---
---Callable only in `draw` context.
---@param pos Vec2
---@param size Vec2
---@param tint? ColorValue
---@return boolean
function Shader:draw(pos, size, tint) end

---Frees the shader. Returns false when it was already freed.
---@return boolean
function Shader:release() end

---True when the pixel shader exists on the device.
---@return boolean
---@nodiscard
function Shader:is_ready() end

---A table `{valid, ready, name, uniform_count}`: `name` is the name given to `render.compile_shader` and `uniform_count` the number of shader constants found.
---@return table
function Shader:info() end

---A point for `render.polygon` and `render.filled_polygon`, with texture coordinates and a color.
---@class Vertex
---@field x number Screen x in pixels.
---@field y number Screen y in pixels.
---@field u number Texture u coordinate.
---@field v number Texture v coordinate.
---@field color ColorValue Vertex color; reads return a `Color`.
---@overload fun(x?: number, y?: number, u?: number, v?: number, color?: ColorValue): Vertex
Vertex = {}

---The values a retained layer depends on. Numbers, strings and booleans are compared by value; other values only by their type.
---@class Signature
---@overload fun(values: any): Signature
Signature = {}

---A retained layer returned by `render.layer`.
---@class Layer
local Layer = {}

---Forces the next render.layer call with this id to record again.
function Layer:invalidate() end

---The id the layer was created with.
---@return string
function Layer:id() end

---Draws a line from `a` to `b`. `thickness` is in pixels.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param color ColorValue
---@param thickness? number
function render.line(a, b, color, thickness) end

---Draws the outline of the box with corners `a` and `b`. `rounding` is the corner radius in pixels, applied to `corners`.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param color ColorValue
---@param rounding? number
---@param thickness? number
---@param corners? Corner
function render.rect(a, b, color, rounding, thickness, corners) end

---Fills the box with corners `a` and `b`. `rounding` is the corner radius in pixels, applied to `corners`.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param color ColorValue
---@param rounding? number
---@param corners? Corner
function render.filled_rect(a, b, color, rounding, corners) end

---Draws the outline of a circle. `radius` and `thickness` are in pixels.
---
---Callable only in `draw` context.
---@param center Vec2
---@param radius number
---@param color ColorValue
---@param thickness? number
function render.circle(center, radius, color, thickness) end

---Fills a circle. Radii below 1 pixel draw nothing.
---
---Callable only in `draw` context.
---@param center Vec2
---@param radius number
---@param color ColorValue
function render.filled_circle(center, radius, color) end

---Draws part of a circle outline starting at `start` degrees and covering `fraction` (0..1) of the full turn.
---
---Callable only in `draw` context.
---@param center Vec2
---@param radius number
---@param color ColorValue
---@param thickness? number
---@param start? number
---@param fraction? number
function render.arc(center, radius, color, thickness, start, fraction) end

---Fills a circle blending from `inner` at the centre to `outer` at the edge.
---
---Callable only in `draw` context.
---@param center Vec2
---@param radius number
---@param inner ColorValue
---@param outer ColorValue
function render.circle_gradient(center, radius, inner, outer) end

---Draws the outline of a triangle.
---
---Callable only in `draw` context.
---@param p1 Vec2
---@param p2 Vec2
---@param p3 Vec2
---@param color ColorValue
---@param thickness? number
function render.triangle(p1, p2, p3, color, thickness) end

---Fills a triangle.
---
---Callable only in `draw` context.
---@param p1 Vec2
---@param p2 Vec2
---@param p3 Vec2
---@param color ColorValue
function render.filled_triangle(p1, p2, p3, color) end

---Draws a closed outline through `points`, an array of Vec2 or Vertex. Fewer than 2 points draw nothing.
---
---Callable only in `draw` context.
---@param points table
---@param color ColorValue
---@param thickness? number
function render.polygon(points, color, thickness) end

---Fills the convex polygon through `points`, an array of Vec2 or Vertex. Fewer than 3 points draw an outline.
---
---Callable only in `draw` context.
---@param points table
---@param color ColorValue
function render.filled_polygon(points, color) end

---Draws connected line segments through `points`, an array of Vec2 or Vertex, joining the last point to the first when `closed`.
---
---Callable only in `draw` context.
---@param points table
---@param color ColorValue
---@param thickness? number
---@param closed? boolean
function render.polyline(points, color, thickness, closed) end

---Draws a cubic Bezier curve from `p0` to `p3` with control points `p1` and `p2`. `segments` is clamped to 2..256.
---
---Callable only in `draw` context.
---@param p0 Vec2
---@param p1 Vec2
---@param p2 Vec2
---@param p3 Vec2
---@param color ColorValue
---@param segments? integer
---@param thickness? number
function render.bezier(p0, p1, p2, p3, color, segments, thickness) end

---Fills the box with corners `a` and `b`, blending the four corner colors. `rounding` is the corner radius in pixels.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param top_left ColorValue
---@param top_right ColorValue
---@param bottom_left ColorValue
---@param bottom_right ColorValue
---@param rounding? number
function render.gradient(a, b, top_left, top_right, bottom_left, bottom_right, rounding) end

---Draws the outline of the box with corners `a` and `b`, blending from `top` to `bottom`. `thickness` is at least 1 pixel.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param top ColorValue
---@param bottom ColorValue
---@param thickness? number
function render.outline_gradient(a, b, top, bottom, thickness) end

---Draws a soft shadow `size` pixels wide around the box with corners `a` and `b`. A nil `color` is black at alpha 160.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param color? ColorValue
---@param size? number
---@param rounding? number
function render.shadow(a, b, color, size, rounding) end

---Draws a soft shadow `size` pixels wide around a circle. A nil `color` is black at alpha 160.
---
---Callable only in `draw` context.
---@param center Vec2
---@param radius number
---@param color? ColorValue
---@param size? number
function render.shadow_circle(center, radius, color, size) end

---Fills the box with corners `a` and `b` with a dark translucent panel and a light sheen on its upper half, scaled by `alpha` (0..1). Nothing is drawn when `strength` is not above 0; no pixels are blurred.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param strength? number
---@param alpha? number
---@param rounding? number
function render.blur(a, b, strength, alpha, rounding) end

---Limits drawing to the box with corners `a` and `b` until the matching render.pop_clip. With `intersect` the box is cut to the current clip.
---
---Callable only in `draw` context.
---@param a Vec2
---@param b Vec2
---@param intersect? boolean
function render.push_clip(a, b, intersect) end

---Removes the clip box pushed last by this script. Does nothing when there is none.
---
---Callable only in `draw` context.
function render.pop_clip() end

---Multiplies the alpha of everything the script draws next by `alpha` (0..1), until render.reset_global_alpha, the next call, or the end of the script's draw callback.
---
---Callable only in `draw` context.
---@param alpha number
function render.set_global_alpha(alpha) end

---Ends the alpha set by render.set_global_alpha.
---
---Callable only in `draw` context.
function render.reset_global_alpha() end

---Draws `text` at `pos` aligned by `align`. A nil `font` uses the default font; `size` 0 uses the font's own size.
---
---Text in a font that is still loading is not drawn.
---
---Callable only in `draw` context.
---@param pos Vec2
---@param text string
---@param color ColorValue
---@param font? Font
---@param size? number
---@param align? TextAlign
function render.text(pos, text, color, font, size, align) end

---Width and height in pixels of `text` drawn with `font` at `size`. A nil `font` uses the default font; `size` 0 uses the font's own size.
---@param text string
---@param font? Font
---@param size? number
---@return Vec2
function render.measure_text(text, font, size) end

---Same as render.measure_text, as two numbers.
---@param text string
---@param font? Font
---@param size? number
---@return number
---@return number
function render.measure_text_xy(text, font, size) end

---A font of the installed family `family` at `size` pixels and `weight`. An empty or unknown family uses the default family. Asking twice for the same font returns the same handle.
---@param family? string
---@param size? number
---@param weight? FontWeight
---@return Font
function render.load_font(family, size, weight) end

---Installs the font file at `path` in the background and returns a font of its family at `size` pixels and `weight`.
---
---Fails when `path` is empty, the font manager is not ready, or the file holds no font.
---@param path string
---@param size? number
---@param weight? FontWeight
---@return Font?
---@return string? error
function render.load_font_file(path, size, weight) end

---A font of the game's own font family `name` at `size` pixels and `weight`. Before the game font index is built the font is returned pending and draws nothing if the name turns out unknown.
---
---Fails when the font manager is not ready or the name is not a game font.
---@param name string
---@param size? number
---@param weight? FontWeight
---@return Font?
---@return string? error
function render.load_game_font(name, size, weight) end

---Registers the font family `family`, installing the font file at `path` first when given, and returns a font of it at `size` pixels and `weight`.
---@param family string
---@param path? string
---@param weight? FontWeight
---@param size? number
---@return Font
function render.register_font_family(family, path, weight, size) end

---Makes `font` the font used when a text call passes no font. nil restores the built-in default.
---@param font? Font
function render.set_default_font(font) end

---Loads the game image at `path` in the background. `.svg` and `.vsvg_c` files are rasterised at 128 x 128 pixels; other paths go through the game's panorama image loader.
---
---Fails when `path` is empty or no load slot is free.
---@param path string
---@return Image?
---@return string? error
function render.load_image(path) end

---Rasterises the game SVG at `path` in the background at `size` pixels, 128 x 128 when nil.
---
---Fails when `path` is empty or no load slot is free.
---@param path string
---@param size? Vec2
---@return Image?
---@return string? error
function render.load_svg(path, size) end

---Rasterises the SVG markup `svg` (at most 256 KiB) in the background at `size` pixels, or at the markup's own size when nil.
---
---Fails when `svg` is empty, too large, or no load slot is free.
---@param svg string
---@param size? Vec2
---@return Image?
---@return string? error
function render.load_svg_string(svg, size) end

---Decodes the PNG file contents `bytes` in the background. `size` is used only when the decoded image reports no size.
---
---Fails when `bytes` is shorter than 8 bytes or no load slot is free.
---@param bytes string
---@param size? Vec2
---@return Image?
---@return string? error
function render.load_image_from_memory(bytes, size) end

---Loads the game images at `mask` and `image` in the background and combines them, with the mask's size.
---
---Fails when either path is empty or no load slot is free.
---@param mask string
---@param image string
---@return Image?
---@return string? error
function render.load_masked_image(mask, image) end

---Loads the game UI image resource at `path` through the game's image resource manager. Loading the same path again returns the same image.
---
---Fails when `path` is empty or the game cannot provide the texture.
---@param path string
---@return Image?
---@return string? error
function render.load_game_image(path) end

---Compiles the HLSL pixel shader `source` (entry point `main`, ps_5_0) and, when given, the vertex shader `vertex_source` (vs_5_0). `name` is reported by Shader:info.
---
---Fails with the compiler's message, or when `source` is empty or the render device is not ready.
---@param source string
---@param vertex_source? string
---@param name? string
---@return Shader?
---@return string? error
function render.compile_shader(source, vertex_source, name) end

---A table `{count, reload_count}`: shaders compiled since load and `reload_count`, which nothing increments any more.
---@return table
function render.shader_stats() end

---Starts cached drawing block `id` at `origin`. Returns true when the caller must draw the block and close it with render.end_cache; false when the block's recorded drawing was replayed, moved to `origin`, because the `signature` values equal the last ones.
---
---Numbers, strings and booleans in `signature` are compared by value; other values only by type.
---
---Callable only in `draw` context.
---@deprecated Use render.layer.
---@param id string
---@param origin Vec2
---@param ... any
---@return boolean
function render.begin_cache(id, origin, ...) end

---Closes the block opened by render.begin_cache and records it.
---
---Callable only in `draw` context.
---@deprecated Use render.layer.
function render.end_cache() end

---Draws retained layer `id`; calls `draw` to record it again only when `signature` differs from the previous call's, otherwise replays the recorded commands.
---
---Callable only in `draw` context.
---@param id string
---@param signature Signature
---@param draw function
---@return Layer
function render.layer(id, signature, draw) end

---Allows (true, the default) or forbids (false) the overlay to replay the calling script's settled draw callback output instead of running the callback.
---@param enabled boolean
function render.set_auto_cache(enabled) end

---Overlay viewport size in pixels.
---@return Vec2
function render.screen_size() end

---Same as render.screen_size, as two numbers.
---@return number
---@return number
function render.screen_size_xy() end

---Centre of the overlay viewport in pixels.
---@return Vec2
function render.screen_center() end

---Same as render.screen_center, as two numbers.
---@return number
---@return number
function render.screen_center_xy() end

---The game's world-to-projection matrix as 16 numbers, row by row, or nil when no view is available.
---@return number[]?
function render.view_matrix() end

---Seconds per overlay frame (1 / fps), 0 before the first frame.
---@return number
function render.frame_time() end

---Overlay frames per second as averaged by the UI library.
---@return number
function render.fps() end

---Number of overlay frames submitted since load.
---@return integer
function render.present_count() end

---True when the menu option "Lua show visuals" is on.
---@return boolean
---@nodiscard
function render.is_visuals_enabled() end

---Draw-call counts since load: keys `text`, `line`, `rect`, `circle`, `triangle`, `polygon`, `image`, `line_3d`, `circle_3d`, `box_3d`, `arrow_3d`, `sphere_3d`, `world_to_screen` and `present_count`.
---@return table
function render.stats() end
