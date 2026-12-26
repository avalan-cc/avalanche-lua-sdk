---@meta

---Hero players: the local player, team lists, radius scans and scoreboard data.
---A `Player` is the hero pawn. Scoreboard and identity reads that the engine keeps on the player controller (name, steam id, kills, net worth) are `Player` methods too.
---@class playerslib
players = {}

---Team numbers, as returned by `Entity:team`.
---@enum players.Team
players.Team = {
    UNASSIGNED = 0,
    SPECTATOR = 1,
    AMBER = 2,
    SAPPHIRE = 3,
    NEUTRAL = 4,
}

---Team selectors used by list and ESP functions.
---@enum players.TeamFilter
players.TeamFilter = {
    ALL = 0,
    ---Teammates of the local player.
    ALLY = 2,
    ---Enemies of the local player.
    ENEMY = 3,
}

---Engine stat ids for `Player:stat`.
---@enum players.StatType
players.StatType = {
    DPS = 0,
    MAX_HEALTH = 2,
    AMMO_COUNT = 3,
    BULLET_RESIST = 12,
    TECH_RESIST = 14,
    MELEE = 16,
    FIRE_RATE = 20,
    TECH_POWER = 59,
    BULLET_SPEED = 76,
    BULLET_SPEED_INCREASE = 77,
}

---Melee hold attack state (`EMeleeHold_AttackState`).
---@enum players.MeleeAttackState
players.MeleeAttackState = {
    NONE = 0,
    CHARGING = 1,
    GROUND_DASHING = 2,
    AIR_DASHING = 3,
    ATTACKING = 4,
    SLIDE_DASHING = 5,
}

---Melee hold attack type (`EMeleeHold_AttackType`).
---@enum players.MeleeAttackType
players.MeleeAttackType = {
    NONE = 0,
    LIGHT = 1,
    HEAVY = 2,
    HEAVY_AIR = 3,
    SLIDE = 4,
}

---Viscous telepunch state (`ETelepunchState_t`), as returned by `Ability:telepunch_state`.
---@enum players.TelepunchState
players.TelepunchState = {
    NONE = 0,
    ENEMY_PORTAL_TELEGRAPH = 1,
    SELF_PORTAL_TELEGRAPH = 2,
    WINDUP = 3,
    ATTACK = 4,
}

---Engine observer modes. No binding reads them today.
---@enum players.ObserverMode
players.ObserverMode = {
    NONE = 0,
    DEATHCAM = 1,
    FREEZECAM = 2,
    FIXED = 3,
    IN_EYE = 4,
    CHASE = 5,
    ROAMING = 6,
    DIRECTED = 7,
}

---A hero player pawn (`C_CitadelPlayerPawn`).
---@class Player : Entity
local Player = {}

---The player's controller entity, or nil.
---@return Entity?
function Player:controller() end

---Whether this is the local player.
---@return boolean
---@nodiscard
function Player:is_local() end

---Whether a bot controls this player.
---@return boolean
---@nodiscard
function Player:is_bot() end

---Whether the player's client is connected.
---@return boolean
---@nodiscard
function Player:is_connected() end

---The player's name.
---@return string
function Player:player_name() end

---64-bit Steam id.
---@return integer
function Player:steam_id() end

---The hero id (a `hero.HeroId` value), or nil when unknown.
---@return integer?
function Player:hero_id() end

---Display name of the hero.
---@return string
function Player:hero_name() end

---Hero codename for the pawn's subclass, or nil.
---@return string?
function Player:hero_codename() end

---Scoreboard kills.
---@return integer
function Player:kills() end

---Scoreboard deaths.
---@return integer
function Player:deaths() end

---Scoreboard assists.
---@return integer
function Player:assists() end

---Scoreboard denies.
---@return integer
function Player:denies() end

---Scoreboard last hits.
---@return integer
function Player:last_hits() end

---Hero level.
---@return integer
function Player:level() end

---Net worth in souls.
---@return integer
function Player:net_worth() end

---Value of currency slot `index`.
---@param index? integer
---@return integer
function Player:currency(index) end

---Whether the pawn is a hero.
---@return boolean
---@nodiscard
function Player:is_hero() end

---Whether the player is an enemy of the local player.
---@return boolean
---@nodiscard
function Player:is_enemy() end

---Whether the relation to the local player is exactly ally.
---@return boolean
---@nodiscard
function Player:is_ally() end

---Whether the relation to the local player is friendly. Wider than `is_ally`.
---@return boolean
---@nodiscard
function Player:is_teammate() end

---Eye position.
---@return Vec3
function Player:eye_pos() end

---Eye position as three numbers.
---@return number
---@return number
---@return number
function Player:eye_pos_xyz() end

---Eye angles.
---@return Angle
function Player:eye_angles() end

---Forward vector of the eye angles.
---@return Vec3
function Player:view_dir() end

---Last movement input vector.
---@return Vec3
function Player:last_input_vector() end

---Muzzle attachment position, falling back to the eye position.
---@return Vec3
function Player:muzzle_pos() end

---Position of the named model attachment, or nil.
---@param name? string
---@return Vec3?
function Player:attachment_pos(name) end

---Origin the hero casts abilities from.
---@return Vec3?
function Player:cast_origin() end

---Origin lifted by the on-hero indicator offset, unless the hero is burrowed.
---@return Vec3?
function Player:indicator_pos() end

---Body aim point, led by two ticks of velocity when `lead` is true.
---@param lead? boolean
---@return Vec3?
function Player:target_pos(lead) end

---Aim point on the hitboxes. `options`: `mode`, `bits`, `z`, `bone`.
---@param options? table
---@return Vec3?
function Player:aim_point(options) end

---Number of skeleton bones.
---@return integer
function Player:bone_count() end

---Name of bone `index`.
---@param index integer
---@return string?
function Player:bone_name(index) end

---All bones with their positions.
---@return table
function Player:bones() end

---Map from body bone name to position.
---@param ignore_legs? boolean
---@return table
function Player:body_bones(ignore_legs) end

---Point on the hitboxes closest to the ray from `origin` along `dir`.
---@param origin Vec3
---@param dir Vec3
---@return Vec3?
function Player:closest_hitbox_point_to_ray(origin, dir) end

---Smallest angle in degrees between the view and any bone. `from` and `angles` default to the local view.
---@param from? Vec3
---@param angles? Angle
---@param only_yaw? boolean
---@return number
function Player:min_bone_fov(from, angles, only_yaw) end

---Model path.
---@return string
function Player:model_name() end

---Maximum move speed, not the current speed.
---@return number
function Player:max_move_speed() end

---Horizontal speed.
---@return number
function Player:speed_2d() end

---Bullet resist as a 0..1 fraction.
---@return number
function Player:bullet_resist() end

---Spirit resist as a 0..1 fraction.
---@return number
function Player:tech_resist() end

---Live value of `stat`.
---@param stat players.StatType
---@return number
function Player:stat(stat) end

---Summed `modifiers.ModifierValue` on the player, or `default`.
---@param value integer
---@param default? number
---@return number
function Player:modifier_value(value, default) end

---Seconds left on `modifiers.ModifierState` `state`, optionally from `caster` only.
---@param state integer
---@param caster? Entity
---@return number
function Player:modifier_state_remaining(state, caster) end

---Whether any of `states` is set.
---@param states integer[]
---@return boolean
---@nodiscard
function Player:has_any_modifier_state(states) end

---Whether a modifier with subclass token `token` is present.
---@param token integer
---@return boolean
---@nodiscard
function Player:has_modifier_by_id(token) end

---Barrier health.
---@return number
function Player:barrier_health() end

---Health without bonuses.
---@return number
function Player:base_health() end

---Maximum health without bonuses.
---@return number
function Player:base_max_health() end

---Damage taken over the last `seconds`.
---@param seconds? number
---@return number
function Player:damage_taken(seconds) end

---Current stamina. Known for the local player only today.
---@return number?
function Player:stamina() end

---Maximum stamina. Known for the local player only today.
---@return number?
function Player:max_stamina() end

---Current ability resource. Known for the local player only today.
---@return number?
function Player:ability_resource() end

---Maximum ability resource. Known for the local player only today.
---@return number?
function Player:max_ability_resource() end

---The player's abilities.
---@return Ability[]
function Player:abilities() end

---Ability in `abilities.AbilitySlot` `slot`, or nil.
---@param slot integer
---@return Ability?
function Player:ability(slot) end

---First ability whose class name contains `name`.
---@param name string
---@return Ability?
function Player:find_ability(name) end

---Ability whose binding name equals `name`.
---@param name string
---@return Ability?
function Player:find_ability_exact(name) end

---Ability with subclass token `token`.
---@param token integer
---@return Ability?
function Player:find_ability_by_id(token) end

---Whether an ability class name contains `name`.
---@param name string
---@return boolean
---@nodiscard
function Player:has_ability(name) end

---The primary weapon ability.
---@return Ability?
function Player:weapon() end

---Weapon info of the primary weapon.
---@return table?
function Player:weapon_info() end

---The ability currently selected for casting.
---@return Ability?
function Player:selected_ability() end

---Active item at 0-based `index` (0..4).
---@param index integer
---@return Ability?
function Player:item(index) end

---Active items.
---@return Ability[]
function Player:items() end

---Passive items.
---@return Ability[]
function Player:passive_items() end

---Owned item with name token `token`, or nil.
---@param token string
---@return Ability?
function Player:find_item(token) end

---Whether an item with subclass token `token` is owned.
---@param token integer
---@return boolean
---@nodiscard
function Player:has_item(token) end

---Whether this player sees `entity`.
---@param entity Entity
---@return boolean
---@nodiscard
function Player:can_see(entity) end

---Whether the local player can see this player.
---@return boolean
---@nodiscard
function Player:is_visible() end

---Whether the line from `from` (default: the local view origin) to the torso is clear.
---@param from? Vec3
---@param allowed? integer
---@return boolean
---@nodiscard
function Player:has_line_of_sight(from, allowed) end

---Whether targeting should skip this player.
---@return boolean
---@nodiscard
function Player:is_ignored_target() end

---Whether the player can be last hit.
---@param flag? boolean
---@return boolean
---@nodiscard
function Player:can_be_last_hit(flag) end

---Whether the player matches all predicates (integers or comma-separated strings).
---@param ... any
---@return boolean
function Player:matches_predicates(...) end

---Stunned.
---@return boolean
---@nodiscard
function Player:is_stunned() end

---Silenced, hidden silence included.
---@return boolean
---@nodiscard
function Player:is_silenced() end

---Disarmed.
---@return boolean
---@nodiscard
function Player:is_disarmed() end

---Muted (items disabled by mute).
---@return boolean
---@nodiscard
function Player:is_muted() end

---Immobilized.
---@return boolean
---@nodiscard
function Player:is_rooted() end

---Unstoppable.
---@return boolean
---@nodiscard
function Player:is_unstoppable() end

---Invulnerable, no-incoming-damage included.
---@return boolean
---@nodiscard
function Player:is_invulnerable() end

---Spirit invulnerable or spirit damage invulnerable.
---@return boolean
---@nodiscard
function Player:is_tech_invulnerable() end

---Invisible to enemies.
---@return boolean
---@nodiscard
function Player:is_invisible_to_enemy() end

---Untargetable by enemies: spirit untargetable, invulnerable flags, dormant or unseen.
---@return boolean
---@nodiscard
function Player:is_untargetable() end

---Stunned, frozen, silenced or disarmed.
---@return boolean
---@nodiscard
function Player:is_disabled() end

---Under hard crowd control.
---@return boolean
---@nodiscard
function Player:is_hard_ccd() end

---In a state that cannot be damaged: cube, out of game, invulnerable, tornado or stone form.
---@return boolean
---@nodiscard
function Player:is_inactive_target() end

---Asleep.
---@return boolean
---@nodiscard
function Player:is_asleep() end

---Any ability is casting.
---@return boolean
---@nodiscard
function Player:is_casting() end

---Any ability is channeling.
---@return boolean
---@nodiscard
function Player:is_channeling() end

---Whether any of the named abilities is channeling.
---@param names string[]
---@return boolean
---@nodiscard
function Player:is_channeling_any(names) end

---Whether any of the named abilities is in its cast delay.
---@param names string[]
---@return boolean
---@nodiscard
function Player:is_in_cast_delay_any(names) end

---Busy with an action.
---@param checking_item? boolean
---@return boolean
---@nodiscard
function Player:is_busy_with_action(checking_item) end

---On the ground.
---@return boolean
---@nodiscard
function Player:is_on_ground() end

---Flying.
---@return boolean
---@nodiscard
function Player:is_flying() end

---Ground or air dashing.
---@return boolean
---@nodiscard
function Player:is_dashing() end

---Reloading.
---@return boolean
---@nodiscard
function Player:is_reloading() end

---Zoomed in.
---@return boolean
---@nodiscard
function Player:is_zoomed() end

---On a zipline (riding, intro, locked or boosting).
---@return boolean
---@nodiscard
function Player:is_using_zipline() end

---Boosting on a zipline.
---@return boolean
---@nodiscard
function Player:is_using_zipline_boost() end

---Has a spell-avoid modifier value.
---@return boolean
---@nodiscard
function Player:is_avoiding_spells() end

---In ethereal shift.
---@return boolean
---@nodiscard
function Player:is_in_ethereal_shift() end

---In Ivy's stone form.
---@return boolean
---@nodiscard
function Player:is_in_ivy_stone_form() end

---In Mirage's tornado.
---@return boolean
---@nodiscard
function Player:is_in_mirage_tornado() end

---In Viscous's cube.
---@return boolean
---@nodiscard
function Player:is_in_viscous_cube() end

---Charging or in a heavy melee attack.
---@return boolean
---@nodiscard
function Player:is_in_heavy_melee() end

---Charging a heavy melee.
---@return boolean
---@nodiscard
function Player:is_charging_heavy_melee() end

---Whether a melee would reach, with the melee range and the reach, leading by `lead` seconds.
---@param lead? number
---@return boolean
---@return number
---@return number
---@nodiscard
function Player:is_melee_in_reach(lead) end

---Whether parry is blocked. Known for the local player only today.
---@return boolean
---@nodiscard
function Player:is_parry_blocked() end

---Whether parry is ready. Known for the local player only today.
---@return boolean
---@nodiscard
function Player:can_parry() end

---Whether the player can attack.
---@return boolean
---@nodiscard
function Player:can_attack() end

---Whether the player can cast abilities.
---@return boolean
---@nodiscard
function Player:can_cast_abilities() end

---Whether the player can move.
---@return boolean
---@nodiscard
function Player:can_move() end

---Whether the player can use items.
---@return boolean
---@nodiscard
function Player:can_use_item() end

---Seventeen named status booleans (stunned, silenced, rooted, ...).
---@return table
function Player:status_flags() end

---Melee state `{state, type, start_time, charging, is_heavy}`.
---@return table?
function Player:melee_state() end

---Melee range tier.
---@return integer
function Player:melee_range_tier() end

---Dash-jump window `{can_dash_jump, window_start, window_end, consecutive_air_dashes, ok}`.
---@return table?
function Player:dash_jump_state() end

---Seconds left on the current disable; nil off the game thread.
---@return number?
function Player:disable_remaining() end

---Seconds left on the ground autocast, whether it is protected, and its destination.
---@param conditions? table
---@return number
---@return boolean
---@return Vec3?
function Player:ground_autocast_remaining(conditions) end

---Where a ground autocast of `ability` at `pos` lands.
---@param pos Vec3
---@param ability Ability
---@return Vec3?
function Player:project_ground_autocast(pos, ability) end

---Simulated origin, velocity and on-ground flag after `seconds`. `mode` is a `prediction.MoveSimType` value.
---@param seconds number
---@param mode? integer
---@return Vec3
---@return Vec3
---@return boolean
function Player:simulate_movement(seconds, mode) end

---Simulated positions, one per tick. `limit` is a tick count or a function that returns true to stop.
---@param mode? integer
---@param limit? any
---@return Vec3[]
function Player:simulate_movement_path(mode, limit) end

---Predicted path over `ticks` ticks.
---@param ticks? integer
---@return Vec3[]
function Player:simulate_path(ticks) end

---Bullet speed of the primary weapon.
---@return number?
function Player:bullet_speed() end

---Bullet gravity of the primary weapon, optionally for a shot of `distance` game units.
---@param distance? number
---@return number?
function Player:bullet_gravity(distance) end

---Stored lag compensation records.
---
---Callable only in `game` context.
---@return table?
function Player:backtrack_records() end

---The best lag compensation record.
---
---Callable only in `game` context.
---@return table?
function Player:best_backtrack_record() end

---The lag compensation record for `tick`.
---
---Callable only in `game` context.
---@param tick integer
---@return table?
function Player:backtrack_record_at(tick) end

---The local player, or nil.
---@return Player?
function players.local_player() end

---All hero players, at most 1024.
---@return Player[]
function players.all() end

---Living hero players.
---@return Player[]
function players.alive() end

---Dead hero players.
---@return Player[]
function players.dead() end

---Enemy players, dead ones included. Cached per tick.
---@return Player[]
function players.enemies() end

---Allied players, dead ones included.
---@return Player[]
function players.allies() end

---The player pawn at entity index `index`.
---@param index integer
---@return Player?
function players.by_index(index) end

---The pawn of a player controller entity.
---@param controller Entity
---@return Player?
function players.from_controller(controller) end

---Number of hero players.
---@return integer
function players.count() end

---Calls `callback(player)` for every hero player.
---@param callback function
function players.for_each(callback) end

---Living players within `radius` of `center` (nil: the local player). `options`: `allies`, `enemies`, `visible_only`, `active_only`, `include_local`.
---@param center? Vec3
---@param radius? number
---@param options? table
---@return Player[]
function players.in_radius(center, radius, options) end

---Number of players `in_radius` would return.
---@param center? Vec3
---@param radius? number
---@param options? table
---@return integer
function players.count_in_radius(center, radius, options) end

---The nearest living enemy.
---@return Player?
function players.nearest_enemy() end

---The nearest living ally.
---@return Player?
function players.nearest_ally() end

---Enemy players within `range` and `angle` degrees of the local view.
---@param range number
---@param angle number
---@return Player[]
function players.enemies_in_view_cone(range, angle) end

---Per-player stat rows: player slot, team, hero id, local flag, shots, hits, headshots, damage and accuracy. Percentages are 0..100.
---@return table[]
function players.stats() end
