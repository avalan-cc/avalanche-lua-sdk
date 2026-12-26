---@meta

---World geometry: positions and angles (`Vec3`, `Angle`), traces and line checks, point contents, unit conversion and nav paths. Distances are game units; `world.units_to_meters` converts.
---Line checks: `world.is_line_clear` is the one line check (the `HERO_LIB.is_line_free` implementation, which falls back to published visibility when an entity to ignore is given); `trace.hits_between` is its inverse.
---@class worldlib
world = {}

---Game units per metre.
world.UNITS_PER_METER = 39.37007874015748

---Metres per game unit.
world.METERS_PER_UNIT = 0.0254

---Trace masks for `world.trace` filters.
---@enum world.TraceMask
world.TraceMask = {
    ALL = 0xFFFFFFFF,
    ---Legacy `SOLID_MASK`, `Solid`.
    SOLID = 0x0203000B,
    ---Legacy `PLAYER_MASK`, `PLAYER`, `PlayerSolid`.
    PLAYER_SOLID = 0x0201400B,
    ---Legacy `SHOT_MASK`, `Shot`.
    SHOT = 0x60024003,
    ---Legacy `VISIBLE_MASK`, `Visible`.
    VISIBLE = 0x02003001,
    WATER = 0x20,
}

---Contents bits returned by `world.point_contents`. The script contents entries of `trace.mask` are folded in. Player clip and monster clip are left out until their bits are confirmed.
---@enum world.Contents
world.Contents = {
    EMPTY = 0,
    ---Legacy `trace.mask.SOLID_BRUSH_ONLY`.
    SOLID = 0x1,
    WINDOW = 0x2,
    AUX = 0x4,
    GRATE = 0x8,
    SLIME = 0x10,
    WATER = 0x20,
    MIST = 0x40,
    OPAQUE = 0x80,
    TEST_FOG_VOLUME = 0x100,
    TEAM_1 = 0x800,
    TEAM_2 = 0x1000,
    IGNORE_NO_DRAW_OPAQUE = 0x2000,
    MOVABLE = 0x4000,
    AREA_PORTAL = 0x8000,
    LADDER = 0x40000,
    ---Legacy `trace.mask.BLOCKLOS`.
    BLOCK_LOS = 0x80000,
    MONSTER = 0x2000000,
    DEBRIS = 0x4000000,
    DETAIL = 0x8000000,
    TRANSLUCENT = 0x10000000,
    HITBOX = 0x40000000,
    VIS_TESTABLE = 0x80000000,
}

---Hit groups.
---@enum world.HitGroup
world.HitGroup = {
    GENERIC = 0,
    HEAD = 1,
    CHEST = 2,
    STOMACH = 3,
    LEFT_ARM = 4,
    RIGHT_ARM = 5,
    LEFT_LEG = 6,
    RIGHT_LEG = 7,
    NECK = 8,
    GEAR = 10,
    SPECIAL = 11,
}

---Damage type bits.
---@enum world.DamageType
world.DamageType = {
    GENERIC = 0,
    BULLET = 0x2,
    SLASH = 0x4,
    BURN = 0x8,
    WATER = 0x10,
    FALL = 0x20,
    EXPLOSION = 0x40,
    PHYSGUN = 0x100,
    RADIATION = 0x400,
    DROWN = 0x800,
    NERVE = 0x2000,
    POISON = 0x4000,
    SHOCK = 0x10000,
    SONIC = 0x20000,
    MELEE = 0x40000,
    ENERGY = 0x80000,
}

---Collision solid types.
---@enum world.SolidType
world.SolidType = {
    NONE = 0,
    BSP = 1,
    BBOX = 2,
    OBB = 3,
    VPHYSICS = 6,
}

---A position, direction or velocity in game units.
---@class Vec3
---@field x number X component.
---@field y number Y component.
---@field z number Z component.
---@overload fun(x?: number, y?: number, z?: number): Vec3
Vec3 = {}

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
---@nodiscard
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
---@param t? number
---@return Vec3
function Vec3:lerp(to, t) end

---This vector rotated around the z axis.
---@param degrees number
---@return Vec3
function Vec3:rotate_yaw(degrees) end

---Text form with `decimals` decimals.
---@param decimals? integer
---@return string
function Vec3:to_string(decimals) end

---A view angle in degrees.
---@class Angle
---@field pitch number Pitch in degrees.
---@field yaw number Yaw in degrees.
---@field roll number Roll in degrees.
---@overload fun(pitch?: number, yaw?: number, roll?: number): Angle
Angle = {}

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

---Result of a trace.
---@class TraceResult
---@field hit boolean Whether the trace hit something.
---@field fraction number Fraction of the way the trace travelled, 0..1.
---@field position Vec3 Hit position, or the end position when nothing was hit.
---@field end_pos Vec3 End position of the trace.
---@field normal Vec3 Surface normal at the hit.
---@field entity Entity? Entity hit, or nil for geometry.
---@field is_geometry boolean Whether world geometry was hit.
---@field start_solid boolean Whether the trace started inside a solid (`world.trace` only).
---@field hitbox string? Hitbox name (`world.trace` only).
---@field bone string? Bone name of the hitbox (`world.trace` only).
---@field hitgroup integer? Hit group (`world.trace` only).
---@field material_hash integer? Surface material hash (`world.trace_hull` only).
local TraceResult = {}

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
---@param options? table
---@return TraceResult?
function world.trace_line(from, to, options) end

---Full trace with a filter (`world.trace_filter` result or spec table) and an optional shape (radius, or mins and maxs). Nil off the game thread or when the trace fails.
---@param from Vec3
---@param to Vec3
---@param filter? any
---@param shape? any
---@param maxs? Vec3
---@return TraceResult?
function world.trace(from, to, filter, shape, maxs) end

---Sphere sweep against the nav mesh; the result carries `material_hash`.
---@param from Vec3
---@param to Vec3
---@param radius? number
---@return TraceResult
function world.trace_hull(from, to, radius) end

---A reusable trace filter built from a spec table, or nil.
---@param spec table
---@return any
function world.trace_filter(spec) end

---Whether `to` is visible from `from`; nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param target? Entity
---@return boolean?
---@nodiscard
function world.is_visible(from, to, target) end

---`Contents` bits at `pos`.
---@param pos Vec3
---@return integer
function world.point_contents(pos) end

---Whether nothing blocks the line, and the fraction reached. Nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param ignore? Entity
---@param allowed? number
---@return boolean?
---@return number?
---@nodiscard
function world.is_line_clear(from, to, ignore, allowed) end

---Whether the aim path from `from` to `to` is blocked; nil when no answer yet.
---@param from Vec3
---@param to Vec3
---@param skip? Entity
---@return boolean?
---@nodiscard
function world.is_aim_blocked(from, to, skip) end

---Nav-mesh route from `start` to `goal`; fails with `no_path` or `pending`.
---@param start Vec3
---@param goal Vec3
---@return table?
---@return string? error
function world.find_path(start, goal) end

---Queues a route search; true when queued.
---@param start Vec3
---@param goal Vec3
---@return boolean
function world.request_path(start, goal) end

---The last finished route, or nil.
---@return table?
function world.last_path() end
