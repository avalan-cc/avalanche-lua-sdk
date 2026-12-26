---@meta

---Particle systems: create one with `particles.create`, move it with control points, destroy it when done. Particles a script creates are owned by that script. The particle events report the game's own particles.
---The old integer-handle `particle.*` functions are methods on `Particle`: `particle.set_origin(h, pos)` is `p:set_origin(pos)`.
---@class particleslib
particles = {}

---Particle attach types (engine `PATTACH_` values). The old PascalCase `ParticleAttach` table lacked POINT, so its values from 4 up were one less than these: map it by name.
---@enum particles.ParticleAttach
particles.ParticleAttach = {
    INVALID = -1,
    ABSORIGIN = 0,
    ABSORIGIN_FOLLOW = 1,
    CUSTOMORIGIN = 2,
    CUSTOMORIGIN_FOLLOW = 3,
    POINT = 4,
    POINT_FOLLOW = 5,
    EYES_FOLLOW = 6,
    OVERHEAD_FOLLOW = 7,
    WORLDORIGIN = 8,
    ROOTBONE_FOLLOW = 9,
    RENDERORIGIN_FOLLOW = 10,
    MAIN_VIEW = 11,
    WATERWAKE = 12,
    CENTER_FOLLOW = 13,
    CUSTOM_GAME_STATE_1 = 14,
    ---Legacy `HealthbarInfront`.
    HEALTHBAR = 15,
}

---A particle system created by a script.
---@class Particle
local Particle = {}

---Whether the particle still exists.
---@return boolean
---@nodiscard
function Particle:is_valid() end

---Engine particle index.
---@return integer
function Particle:index() end

---Starts a particle that was created but not started.
---@return Particle
function Particle:activate() end

---Attaches control point `cp` to `entity`.
---@param cp integer
---@param entity Entity
---@param attach? particles.ParticleAttach
---@param attach_point? string
---@return Particle
function Particle:attach(cp, entity, attach, attach_point) end

---Destroys the particle.
---@param immediate? boolean
---@return boolean
function Particle:destroy(immediate) end

---Stops the particle, optionally playing its end cap.
---@param hard? boolean
---@param play_end_cap? boolean
function Particle:stop(hard, play_end_cap) end

---Particle details.
---@return table
function Particle:info() end

---Position of control point `cp`.
---@param cp integer
---@return Vec3?
function Particle:control_point(cp) end

---Moves control point `cp` to `pos`.
---@param cp integer
---@param pos Vec3
---@return Particle
function Particle:set_control_point(cp, pos) end

---Binds control point `cp` to `entity`.
---@param cp integer
---@param entity Entity
function Particle:set_control_point_entity(cp, entity) end

---Sets the forward vector of control point `cp`.
---@param cp integer
---@param forward Vec3
function Particle:set_control_point_forward(cp, forward) end

---Sets the orientation of control point `cp` from a forward vector.
---@param cp integer
---@param forward Vec3
function Particle:set_control_point_orientation(cp, forward) end

---Sets the direction of control point `cp`.
---@param cp integer
---@param dir Vec3
---@return Particle
function Particle:set_forward(cp, dir) end

---Sets the orientation of control point `cp`.
---@param cp integer
---@param angle Angle
---@return Particle
function Particle:set_orientation(cp, angle) end

---Moves the particle to `pos`.
---@param pos Vec3
function Particle:set_origin(pos) end

---Sets the alpha, 0..1.
---@param alpha number
function Particle:set_alpha(alpha) end

---Creates particle system `path`, attached by `attach` to `entity`.
---@param path string
---@param attach? particles.ParticleAttach
---@param entity? Entity
---@return Particle?
function particles.create(path, attach, entity) end

---Creates particle system `path` at `origin`.
---@param path string
---@param origin Vec3
---@param attach? particles.ParticleAttach
---@param entity? Entity
---@return Particle?
function particles.create_at(path, origin, attach, entity) end

---Creates and starts particle system `name`, at `pos` when given.
---@param name string
---@param pos? Vec3
---@return Particle?
function particles.spawn(name, pos) end

---Live particles created through this API.
---@return Particle[]
function particles.active() end

---Live particles created from `path`.
---@param path string
---@return Particle[]
function particles.by_path(path) end

---Number of live particles created through this API.
---@return integer
function particles.active_count() end

---Number of live particles created from `path`.
---@param path string
---@return integer
function particles.count_by_path(path) end

---Destroys every particle created through this API and returns how many there were.
---@return integer
function particles.destroy_all() end

---Destroys the particles created from `path` and returns how many there were.
---@param path string
---@return integer
function particles.destroy_by_path(path) end

---Particle engine status.
---@return string
function particles.status() end

---Particle statistics.
---@return table
function particles.stats() end

---Whether the particle engine is ready.
---@return boolean
---@nodiscard
function particles.is_available() end

---Control point `cp` of the game's particle `index` (the index the particle events give).
---@param index integer
---@param cp integer
---@return Vec3?
function particles.control_point(index, cp) end

---The game created a particle.
---@class Event_particle_created : Event
local Event_particle_created = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_particle_created:on(handler, opts) end

---@type Event_particle_created
events.particle_created = nil

---The game updated a particle.
---@class Event_particle_updated : Event
local Event_particle_updated = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_particle_updated:on(handler, opts) end

---@type Event_particle_updated
events.particle_updated = nil

---The game moved a particle's transform.
---@class Event_particle_transform_updated : Event
local Event_particle_transform_updated = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_particle_transform_updated:on(handler, opts) end

---@type Event_particle_transform_updated
events.particle_transform_updated = nil

---The game destroyed a particle.
---@class Event_particle_destroyed : Event
local Event_particle_destroyed = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_particle_destroyed:on(handler, opts) end

---@type Event_particle_destroyed
events.particle_destroyed = nil
