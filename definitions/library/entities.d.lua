---@meta

---Source 2 entity queries: the entity list, lookups by index, handle, class and name, and radius scans.
---Every function that returns an entity returns an `Entity` object (or a subclass such as `Player` or `Ability`) or nil.
---Player queries (local player, teams, scoreboard) live in `players`.
---@class entitieslib
entities = {}

---Raw value of an empty entity handle.
entities.INVALID_HANDLE = 0xFFFFFFFF

---Engine `FL_` entity flags, as returned by `Entity:flags`.
---
---Values follow the SDK (`Flags_t`); the legacy table used Source 1 values for `Client` and `FakeClient`.
---@enum entities.EntityFlags
entities.EntityFlags = {
    ---On the ground.
    ON_GROUND = 0x1,
    ---Crouched.
    DUCKING = 0x2,
    ---Jumping out of water.
    WATERJUMP = 0x4,
    ---Controlled by a bot.
    BOT = 0x10,
    ---Frozen in place.
    FROZEN = 0x20,
    ---Using a control.
    ATCONTROLS = 0x40,
    ---A player client (legacy value was 0x10000).
    CLIENT = 0x80,
    ---A fake client (legacy value was 0x20000).
    FAKE_CLIENT = 0x100,
    ---Flying.
    FLY = 0x400,
}

---Entity life state, as returned by `Entity:life_state`.
---@enum entities.LifeState
entities.LifeState = {
    ALIVE = 0,
    DYING = 1,
    DEAD = 2,
    RESPAWNABLE = 3,
    DISCARD_BODY = 4,
}

---Engine `MOVETYPE_` values (SDK numbering, not the Source 1 numbering of the legacy table).
---@enum entities.MoveType
entities.MoveType = {
    NONE = 0,
    ---Also the legacy `ISOMETRIC`.
    OBSOLETE = 1,
    WALK = 2,
    FLY = 3,
    FLYGRAVITY = 4,
    VPHYSICS = 5,
    PUSH = 6,
    NOCLIP = 7,
    OBSERVER = 8,
    STEP = 9,
    SYNC = 10,
    CUSTOM = 11,
}

---Glow render modes used by the glow feature.
---@enum entities.GlowMode
entities.GlowMode = {
    DISABLED = 0,
    OUTLINE = 1,
    FILL = 2,
    HP = 3,
}

---Lane trooper kinds (schema enum `TrooperType_t`). Values come from the game schema at boot; the listed values are the fallback used when the schema has no entry.
---@enum entities.TrooperType
entities.TrooperType = {
    ---Schema `TROOPERNORMAL`.
    RANGED = 1,
    ---Schema `TROOPERMEDIC`.
    MEDIC = 2,
    ---Schema `TROOPERMELEE`.
    MELEE = 3,
    ---Schema `TROOPERZIPLINECONTAINER`.
    ZIPLINE_CONTAINER = 4,
}

---Neutral camp tiers (schema enum `ENeutralNPCType`). Values come from the game schema at boot; the listed values are the fallback.
---@enum entities.NeutralTrooperType
entities.NeutralTrooperType = {
    ---Schema `NEUTRALNPCWEAK`; legacy key TIER1.
    TIER_1 = 1,
    ---Schema `NEUTRALNPCNORMAL`; legacy key TIER2.
    TIER_2 = 2,
    ---Schema `NEUTRALNPCSTRONG`; legacy key TIER3.
    TIER_3 = 3,
}

---A live game entity. Handles are stable (index plus serial); a stale handle raises on use.
---
---Unknown fields read and write the entity's schema fields by `m_` name.
---@class Entity
local Entity = {}

---Entity list index.
---@return integer
function Entity:index() end

---Serial number of the handle. With `index` it forms a stable key.
---@return integer
function Entity:serial() end

---Raw 32-bit entity handle, for comparing with engine fields. Resolve one with `entities.by_handle`.
---@return integer
function Entity:handle() end

---Whether the entity still exists.
---@return boolean
---@nodiscard
function Entity:is_valid() end

---Whether the entity is alive.
---@return boolean
---@nodiscard
function Entity:is_alive() end

---Whether the entity is dormant (not networked this tick).
---@return boolean
---@nodiscard
function Entity:is_dormant() end

---The entity's class name (`m_iszClassname`).
---@return string
function Entity:class_name() end

---The designer name (`m_iszClassname`), falling back to the class name.
---@return string
function Entity:designer_name() end

---The schema class name of the entity, not `m_iszClassname`.
---@return string?
function Entity:schema_class_name() end

---Address of the entity object.
---
---Requires capability `schema.raw_read`.
---@return integer?
function Entity:address() end

---Schema view of the entity's subclass vdata, or nil.
---@return any
function Entity:vdata() end

---The owner entity, or nil.
---@return Entity?
function Entity:owner() end

---Entities owned by this one.
---@return Entity[]
function Entity:owned_entities() end

---Team number, a `players.Team` value.
---@return integer
function Entity:team() end

---Whether `other` is on the same team.
---@param other Entity
---@return boolean
---@nodiscard
function Entity:is_same_team(other) end

---Current health.
---@return integer
function Entity:health() end

---Maximum health.
---@return integer
function Entity:max_health() end

---Health as a 0..1 fraction of maximum health.
---@return number
function Entity:health_fraction() end

---Health expected after `delay` seconds, plus `add`, optionally counting barrier.
---@param delay? number
---@param add? number
---@param with_barrier? boolean
---@return number?
function Entity:predict_health(delay, add, with_barrier) end

---Spirit damage this entity would take from `base`, and the amount blocked.
---
---Callable only in `game` context.
---@param base number
---@param ability? Ability
---@return number
---@return number
function Entity:estimate_spirit_damage(base, ability) end

---Absolute origin.
---@return Vec3
function Entity:origin() end

---Absolute origin as three numbers.
---@return number
---@return number
---@return number
function Entity:origin_xyz() end

---Velocity in game units per second.
---@return Vec3
function Entity:velocity() end

---Velocity as three numbers.
---@return number
---@return number
---@return number
function Entity:velocity_xyz() end

---Length of the velocity.
---@return number
function Entity:speed() end

---Distance to `other` in game units. For a point use `entity:origin():distance(pos)`.
---@param other Entity
---@return number
function Entity:distance_to(other) end

---`EntityFlags` bits.
---@return integer
function Entity:flags() end

---Life state.
---@return entities.LifeState
function Entity:life_state() end

---Whether this is a hero pawn (`Player`).
---@return boolean
---@nodiscard
function Entity:is_pawn() end

---Whether this is any player pawn.
---@return boolean
---@nodiscard
function Entity:is_player() end

---Whether this is an NPC.
---@return boolean
---@nodiscard
function Entity:is_npc() end

---Whether this is an ability.
---@return boolean
---@nodiscard
function Entity:is_ability() end

---Whether the entity's role is a creep.
---@return boolean
---@nodiscard
function Entity:is_creep() end

---Whether the entity's role is a deployable.
---@return boolean
---@nodiscard
function Entity:is_deployable() end

---Whether the entity's role is a projectile.
---@return boolean
---@nodiscard
function Entity:is_projectile() end

---Whether the entity's role is a soul orb.
---@return boolean
---@nodiscard
function Entity:is_soul() end

---Whether the entity carries the rift trooper buff.
---@return boolean
---@nodiscard
function Entity:is_rift_buffed() end

---NPC kind slug, or nil when the entity is not a known NPC.
---@return string?
function Entity:npc_kind() end

---A `TrooperType` value, or nil.
---@return integer?
function Entity:trooper_type() end

---A `NeutralTrooperType` value, or nil.
---@return integer?
function Entity:neutral_trooper_type() end

---This entity as a `Player`, or nil when it is not a hero pawn.
---@return Player?
function Entity:as_player() end

---This entity as an `Ability`, or nil when it is not one.
---@return Ability?
function Entity:as_ability() end

---Index of the named bone, or -1.
---@param name string
---@return integer
function Entity:bone_index(name) end

---World position of the named bone, or nil when it is missing.
---@param bone string
---@return Vec3?
function Entity:bone_pos(bone) end

---Hitbox data; filled for player pawns only.
---@return table
function Entity:hitboxes() end

---Collision mins and maxs, or nil.
---@return Vec3?
---@return Vec3?
function Entity:collision_bounds() end

---World and screen bounding box: `{world = {mins, maxs}, mins, maxs, screen = {x, y, w, h, visible}}`.
---@return table?
function Entity:bbox() end

---Screen rectangle `{x, y, w, h}`, or nil when a corner is off screen.
---@return table?
function Entity:screen_rect() end

---Animation graph parameters `{sequence, playback_rate, sequence_start}`.
---@return table?
function Entity:animgraph_params() end

---Removes this entity's glow.
---@return boolean
function Entity:clear_glow() end

---Names of particles recently attached to this entity.
---@return string[]
function Entity:particles() end

---Whether a recent particle matches `name`.
---@param name string
---@return boolean
---@nodiscard
function Entity:has_particle(name) end

---Whether a particle with `path` is active on this entity.
---@param path string
---@return boolean
---@nodiscard
function Entity:has_active_particle(path) end

---Whether any of `names` matches a recent particle.
---@param names string[]
---@return boolean
---@nodiscard
function Entity:has_any_particle(names) end

---Seconds since the newest particle matching any of `names`, or nil.
---@param names string[]
---@return number?
function Entity:particle_age(names) end

---The modifier with `name`, or nil.
---@param name string
---@return Modifier?
function Entity:modifier(name) end

---The modifier with subclass token `token`, optionally applied by `caster`.
---@param token integer
---@param caster? Entity
---@return Modifier?
function Entity:modifier_by_id(token, caster) end

---All modifiers on the entity, disabled ones included.
---@return Modifier[]
function Entity:modifiers() end

---Number of modifiers, disabled ones included.
---@return integer
function Entity:modifier_count() end

---Names of all modifiers.
---@return string[]
function Entity:modifier_names() end

---Whether a modifier named `name` is present.
---@param name string
---@return boolean
---@nodiscard
function Entity:has_modifier(name) end

---Whether any of `names` is present.
---@param names string[]
---@return boolean
---@nodiscard
function Entity:has_any_modifier(names) end

---Whether all of `names` are present.
---@param names string[]
---@return boolean
---@nodiscard
function Entity:has_all_modifiers(names) end

---Whether a modifier name contains `substring`.
---@param substring string
---@return boolean
---@nodiscard
function Entity:has_modifier_like(substring) end

---Number of modifiers whose name contains `substring`.
---@param substring string
---@return integer
function Entity:count_modifiers_like(substring) end

---Sum of stacks over the named modifiers.
---@param names string[]
---@return integer
function Entity:sum_modifier_stacks(names) end

---Longest remaining time in seconds over the named modifiers; -1 when any of them is permanent.
---@param names string[]
---@return number
function Entity:max_modifier_remaining(names) end

---Whether the `modifiers.ModifierState` bit `state` is set.
---@param state integer
---@return boolean
---@nodiscard
function Entity:has_modifier_state(state) end

---All `modifiers.ModifierState` values that are set.
---@return integer[]
function Entity:modifier_states() end

---Every live entity record, at most 4096. Returns an array.
---@return Entity[]
function entities.all() end

---The entity at list index `index`, or nil.
---@param index integer
---@return Entity?
function entities.by_index(index) end

---The entity for raw handle `handle`, or nil.
---@param handle integer
---@return Entity?
function entities.by_handle(handle) end

---Entities whose binding class equals `class_name`; role aliases such as "player" are accepted.
---@param class_name string
---@return Entity[]
function entities.by_class(class_name) end

---Entities whose class name starts with `prefix`, at most 1024.
---@param prefix string
---@return Entity[]
function entities.by_class_prefix(prefix) end

---Entities whose designer name equals `name`.
---@param name string
---@return Entity[]
function entities.by_designer_name(name) end

---Entities of a kind slug such as "deployables". `options`: `origin`, `max_range_u`, `team`, `mine`, `require_visible`, `limit`.
---@param kind string
---@param options? table
---@return Entity[]
function entities.by_kind(kind, options) end

---Map from NPC kind slug to its class names.
---@return table
function entities.npc_kind_classes() end

---Entities within `radius` of `center` (nil: the local player), at most 128.
---@param center? Vec3
---@param radius? number
---@return Entity[]
function entities.in_radius(center, radius) end

---Deployables within `radius` of `center` (nil: the local player), at most 128.
---@param center? Vec3
---@param radius? number
---@return Entity[]
function entities.deployables_in_radius(center, radius) end

---Neutral NPCs within `radius` of `center` (nil: the local player).
---@param center? Vec3
---@param radius? number
---@return Entity[]
function entities.neutrals_in_radius(center, radius) end

---Soul orbs within `radius` of `center` (nil: the local player).
---@param center? Vec3
---@param radius? number
---@return Entity[]
function entities.souls_in_radius(center, radius) end

---Lane troopers within `radius` of `center` (nil: the local player).
---@param center? Vec3
---@param radius? number
---@return Entity[]
function entities.troopers_in_radius(center, radius) end
