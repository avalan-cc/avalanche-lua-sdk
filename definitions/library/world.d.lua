---@meta

---World geometry: positions and angles (`Vec3`, `Angle`), traces and line checks, point contents, unit conversion and nav paths. Distances are game units; `world.units_to_meters` converts.
---
---Line checks: `world.is_line_clear` is the one line check (the `HERO_LIB.is_line_free` implementation, which falls back to published visibility when an entity to ignore is given); `trace.hits_between` is its inverse.
---@class worldlib
world = {}

---Game units per metre.
world.UNITS_PER_METER = 39.37007874015748

---Metres per game unit.
world.METERS_PER_UNIT = 0.0254

---Converts metres to game units.
---@param meters number
---@return number
function world.meters_to_units(meters) end

---Converts game units to metres.
---@param units number
---@return number
function world.units_to_meters(units) end

---Ray from `from` to `to`; `options.skip` names an entity to ignore. Nil when the render thread has no answer yet.
---@param from Vec3
---@param to Vec3
---@param options table?
---@return TraceResult?
function world.trace_line(from, to, options) end

---Full trace with a filter (`world.trace_filter` result or spec table) and an optional shape (radius, or mins and maxs). Nil off the game thread or when the trace fails.
---@param from Vec3
---@param to Vec3
---@param filter any?
---@param shape any?
---@param maxs Vec3?
---@return TraceResult?
function world.trace(from, to, filter, shape, maxs) end

---Sphere sweep against the nav mesh; the result carries `material_hash`.
---@param from Vec3
---@param to Vec3
---@param radius number?
---@return TraceResult
function world.trace_hull(from, to, radius) end

---A reusable trace filter built from a spec table, or nil.
---@param spec table
---@return any
function world.trace_filter(spec) end

---Whether `to` is visible from `from`; nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param target Entity?
---@return boolean?
function world.is_visible(from, to, target) end

---`Contents` bits at `pos`.
---@param pos Vec3
---@return integer
function world.point_contents(pos) end

---Whether nothing blocks the line, and the fraction reached. Nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param ignore Entity?
---@param allowed number?
---@return boolean?
---@return number?
function world.is_line_clear(from, to, ignore, allowed) end

---Whether the aim path from `from` to `to` is blocked; nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param skip Entity?
---@return boolean?
function world.is_aim_blocked(from, to, skip) end

---Nav-mesh route from `start` to `goal`; fails with `no_path` or `pending`.
---@param start Vec3
---@param goal Vec3
---@return table
function world.find_path(start, goal) end

---Queues a route search; true when queued.
---@param start Vec3
---@param goal Vec3
---@return boolean
function world.request_path(start, goal) end

---The last finished route, or nil.
---@return table?
function world.last_path() end

---A position, direction or velocity in game units.
---@class Vec3
---@field x number X component.
---@field y number Y component.
---@field z number Z component.
Vec3 = {}

---A new vector; no arguments gives the zero vector.
---@param x number?
---@param y number?
---@param z number?
---@return Vec3
function Vec3.new(x, y, z) end

---The three components.
---@return number
---@return number
---@return number
function Vec3:unpack() end

---Length.
---@return number
function Vec3:length() end

---Length ignoring z.
---@return number
function Vec3:length_2d() end

---Squared length.
---@return number
function Vec3:length_sqr() end

---Whether all components are zero.
---@return boolean
function Vec3:is_zero() end

---Unit vector in the same direction.
---@return Vec3
function Vec3:normalized() end

---Dot product.
---@param other Vec3
---@return number
function Vec3:dot(other) end

---Cross product.
---@param other Vec3
---@return Vec3
function Vec3:cross(other) end

---Distance to `other` in game units.
---@param other Vec3
---@return number
function Vec3:distance(other) end

---Distance to `other` ignoring z, in game units.
---@param other Vec3
---@return number
function Vec3:distance_2d(other) end

---Squared distance to `other`.
---@param other Vec3
---@return number
function Vec3:distance_sqr(other) end

---Unit direction to `other`.
---@param other Vec3
---@return Vec3
function Vec3:dir_to(other) end

---View angle that looks from this point at `other`.
---@param other Vec3
---@return Angle
function Vec3:angle_to(other) end

---Angle between this vector and `other`, in degrees.
---@param other Vec3
---@return number
function Vec3:angle_between(other) end

---View angle of this direction.
---@return Angle
function Vec3:to_angle() end

---Point between this and `to`; `t` is clamped to 0..1.
---@param to Vec3
---@param t number?
---@return Vec3
function Vec3:lerp(to, t) end

---This vector rotated around the z axis.
---@param degrees number
---@return Vec3
function Vec3:rotate_yaw(degrees) end

---Text form with `decimals` decimals.
---@param decimals integer?
---@return string
function Vec3:to_string(decimals) end

---A view angle in degrees.
---@class Angle
---@field pitch number Pitch in degrees.
---@field yaw number Yaw in degrees.
---@field roll number Roll in degrees.
Angle = {}

---A new angle.
---@param pitch number?
---@param yaw number?
---@param roll number?
---@return Angle
function Angle.new(pitch, yaw, roll) end

---Forward unit vector.
---@return Vec3
function Angle:forward() end

---Right unit vector.
---@return Vec3
function Angle:right() end

---Up unit vector.
---@return Vec3
function Angle:up() end

---Angular distance to `other` in degrees.
---@param other Angle
---@return number
function Angle:fov_to(other) end

---Result of a trace. Value-typed: each result is a fresh userdata copy, so a TraceResult a script holds
---
---is not overwritten by a later call.
---@class TraceResult
---@field hit boolean Whether the trace hit something.
---@field fraction number Fraction of the way the trace travelled, 0..1.
---@field position Vec3 Hit position, or the end position when nothing was hit.
---@field normal Vec3 Surface normal at the hit.
---@field entity Entity Entity hit, or nil for geometry.
---@field is_geometry boolean Whether world geometry was hit.
---@field start_solid boolean Whether the trace started inside a solid (`world.trace` only).
---@field hitbox string Hitbox name (`world.trace` only).
---@field bone string Bone name of the hitbox (`world.trace` only).
---@field hitgroup integer Hit group (`world.trace` only).
---@field material_hash integer Surface material hash (`world.trace_hull` only).
TraceResult = {}
