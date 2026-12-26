---@meta

---Abilities and items. Get one from a player with `Player:ability`, `find_ability` or `items`; this namespace holds the `Ability` class and its enums.
---@class abilitieslib
abilities = {}

---Engine ability slots (`EAbilitySlots_t`, `ESlot_` prefix dropped).
---@enum abilities.AbilitySlot
abilities.AbilitySlot = {
    ---Legacy `Signature1`, `ESlot_Ability_0`, `SLOT.ABILITY_1`.
    SIGNATURE_1 = 0,
    SIGNATURE_2 = 1,
    SIGNATURE_3 = 2,
    ---The ultimate; legacy `SLOT.ULTIMATE`.
    SIGNATURE_4 = 3,
    ---Engine `ESlot_ActiveItem_1`.
    ITEM_1 = 4,
    ITEM_2 = 5,
    ITEM_3 = 6,
    ITEM_4 = 7,
    ITEM_5 = 8,
    HELD = 9,
    ZIP_LINE = 10,
    MANTLE = 11,
    CLIMB_ROPE = 12,
    JUMP = 13,
    SLIDE = 14,
    TELEPORT = 15,
    ZIP_LINE_BOOST = 16,
    INNATE_1 = 18,
    INNATE_2 = 19,
    INNATE_3 = 20,
    WEAPON_SECONDARY = 21,
    WEAPON_PRIMARY = 22,
    WEAPON_MELEE = 23,
    ---Engine `EMaxAbilitySlots`.
    COUNT = 24,
}

---Ability order results (`ECitadelAbilityOrders`, `ECitadelAbilityOrder_` prefix dropped), filled from the game schema at boot.
---@enum abilities.AbilityOrder
abilities.AbilityOrder = {
}

---Quick-cast modes.
---@enum abilities.CastMode
abilities.CastMode = {
    DEFAULT = 0,
    INSTANT = 1,
    CONFIRM = 2,
    QUICK = 3,
}

---Ability targeting shapes.
---@enum abilities.TargetingShape
abilities.TargetingShape = {
    NONE = 0,
    LINE = 2,
    AOE = 3,
    CONE = 4,
    RADIUS = 5,
}

---Ability targeting locations.
---@enum abilities.TargetingLocation
abilities.TargetingLocation = {
    NONE = 0,
    SELF = 1,
    UNIT = 2,
    GROUND = 3,
    UNIT_OR_GROUND = 4,
    FIXED_RANGE_GROUND = 5,
    MINIMAP_GROUND = 6,
    MINIMAP_UNIT = 7,
    CUSTOM = 8,
    DEPLOYED_OBJECT = 9,
}

---Ability target type bits, as returned by `Ability:target_types`.
---@enum abilities.TargetType
abilities.TargetType = {
    HERO_FRIENDLY = 0x1,
    HERO_ENEMY = 0x100,
}

---An ability or item (`C_CitadelBaseAbility`). Unknown fields read schema fields by `m_` name.
---
---Old functions that took an ability slot number take the ability itself: `players.local_player():ability(slot)`.
---@class Ability : Entity
local Ability = {}

---Whether the ability can be cast now, and whether it is casting.
---@return boolean
---@return boolean
---@nodiscard
function Ability:is_ready() end

---Whether the engine allows activation.
---@return boolean
---@nodiscard
function Ability:can_activate() end

---`is_ready` and `can_activate` together.
---@return boolean
---@nodiscard
function Ability:can_cast() end

---Whether the ability can be placed on `target`.
---@param target Player
---@return boolean
---@nodiscard
function Ability:can_place_on(target) end

---Whether the ability accepts an imbue.
---@return boolean
---@nodiscard
function Ability:can_be_imbued() end

---Whether an upgrade is available.
---@return boolean
---@nodiscard
function Ability:can_be_upgraded() end

---On cooldown; with `chargeable`, also true when out of charges.
---@param chargeable? boolean
---@return boolean
---@nodiscard
function Ability:is_on_cooldown(chargeable) end

---Seconds of cooldown left.
---@return number
function Ability:cooldown_remaining() end

---Seconds of cooldown left including charge restore.
---@return number
function Ability:true_cooldown_remaining() end

---Game time the cooldown started.
---@return number
function Ability:cooldown_start() end

---Game time the cooldown ends.
---@return number
function Ability:cooldown_end() end

---Length of the current cooldown in seconds.
---@return number
function Ability:cooldown_duration() end

---Charges left.
---@return integer
function Ability:charges() end

---Maximum charges (scaled `AbilityCharges`, rounded).
---@return integer
function Ability:max_charges() end

---Scaled cooldown between charges.
---@return number
function Ability:charge_cooldown() end

---Game time the current charge started restoring.
---@return number
function Ability:charge_recharge_start() end

---Game time the current charge is restored.
---@return number
function Ability:charge_recharge_end() end

---The ability's slot, or nil.
---@return abilities.AbilitySlot?
function Ability:slot() end

---Index in the owner's ability list.
---@return integer
function Ability:ability_index() end

---Engine ability type.
---@return integer
function Ability:ability_type() end

---Activation order.
---@return integer
function Ability:activation_order() end

---Upgrade level, or nil for a dead ability.
---@return integer?
function Ability:upgrade_level() end

---Whether the upgrade level is at least `level`.
---@param level integer
---@return boolean
---@nodiscard
function Ability:has_upgrade(level) end

---Upgrade bits.
---@return integer
function Ability:upgrade_bits() end

---Packed upgrade word.
---@return integer
function Ability:upgrade_info() end

---Upgrades `{level, bits, packed, max}`.
---@return table
function Ability:upgrades() end

---Cast range in game units.
---@return number
function Ability:cast_range() end

---Area radius from the scaled property.
---@return number
function Ability:aoe_radius() end

---Area radius from the engine.
---@return number
function Ability:native_aoe_radius() end

---Cast point in seconds.
---@return number
function Ability:cast_point() end

---Cast delay in seconds.
---@return number
function Ability:cast_delay() end

---Game time the cast started.
---@return number
function Ability:cast_start_time() end

---Game time the cast completed.
---@return number
function Ability:cast_completed_time() end

---Game time the cast delay started.
---@return number
function Ability:cast_delay_start_time() end

---Game time the post-cast delay ends.
---@return number
function Ability:post_cast_delay_end() end

---Game time the channel started.
---@return number
function Ability:channel_start_time() end

---Game time movement control became active.
---@return number
function Ability:movement_control_active_time() end

---Game time the selection last changed.
---@return number
function Ability:selected_changed_time() end

---Game time the alt-cast hold started.
---@return number
function Ability:alt_cast_hold_start_time() end

---Game time the alt-cast double tap started.
---@return number
function Ability:alt_cast_doubletap_start_time() end

---Progress through the cast delay, 0..1.
---@return number
function Ability:cast_delay_fraction() end

---The engine's cast delay flag.
---@return boolean
---@nodiscard
function Ability:is_in_cast_delay() end

---Whether now (plus a one second look-ahead) lies between the cast start and start plus delay.
---@param no_start_offset? boolean
---@param delay? number
---@param start? number
---@return boolean
---@nodiscard
function Ability:is_in_cast_window(no_start_offset, delay, start) end

---Whether a self cast is still pending.
---@return boolean
---@nodiscard
function Ability:is_in_self_cast_delay() end

---Channeling, as the combo engine sees it.
---@return boolean
---@nodiscard
function Ability:is_channeling() end

---Whether the ability has the channelled behaviour.
---@return boolean
---@nodiscard
function Ability:is_channeled() end

---Whether the ability takes a target (no NO_TARGET behaviour).
---@return boolean
---@nodiscard
function Ability:is_targeted() end

---Whether the ability targets a unit.
---@return boolean
---@nodiscard
function Ability:is_unit_targeted() end

---Whether the ability is selected for casting.
---@return boolean
---@nodiscard
function Ability:is_selected() end

---Whether the selection is in alt mode.
---@return boolean
---@nodiscard
function Ability:is_alt_selection_mode() end

---Whether the engine will execute the ability.
---@return boolean
---@nodiscard
function Ability:is_execute_pending() end

---Toggle state.
---@return boolean
---@nodiscard
function Ability:is_toggled() end

---Whether the item refreshes other abilities.
---@return boolean
---@nodiscard
function Ability:is_refresh_item() end

---Whether a refresh target exists.
---@return boolean
---@nodiscard
function Ability:has_refresh_target() end

---Whether the ability has an alt cast.
---@return boolean
---@nodiscard
function Ability:has_alt_cast() end

---Whether this ability is imbued for `ability`.
---@param ability Ability
---@return boolean
---@nodiscard
function Ability:has_imbue_for(ability) end

---Abilities imbued by this one.
---@return Ability[]
function Ability:imbued_abilities() end

---Whether the ability was cast within `recovery` seconds.
---@param recovery? number
---@return boolean
---@nodiscard
function Ability:is_recently_cast(recovery) end

---Seconds since the last cast, or nil when never cast.
---@return number?
function Ability:time_since_cast() end

---The quick-cast mode.
---@return abilities.CastMode?
function Ability:cast_mode() end

---The default quick-cast mode.
---@return abilities.CastMode?
function Ability:default_cast_mode() end

---Input button mask that casts the ability.
---@return integer?
function Ability:input_mask() end

---Held and pressed cast button masks.
---@return integer
---@return integer
function Ability:cast_buttons() end

---`TargetType` bits.
---@return integer
function Ability:target_types() end

---Targeting shape.
---@return abilities.TargetingShape
function Ability:targeting_shape() end

---Targeting location.
---@return abilities.TargetingLocation
function Ability:targeting_location() end

---Cone angle in degrees.
---@return number
function Ability:targeting_cone_angle() end

---Cone half width.
---@return number
function Ability:targeting_cone_half_width() end

---The current target.
---@return Entity?
function Ability:target() end

---Slot the ability was stolen into, or nil.
---@return integer?
function Ability:stolen_slot() end

---Icon image path.
---@return string
function Ability:image_path() end

---Property `key` (cached per tick). Built-in keys: cast_range, aoe_radius, projectile_speed, cooldown.
---@param key string
---@return number
function Ability:property(key) end

---Whether property `key` exists.
---@param key string
---@return boolean
---@nodiscard
function Ability:has_property(key) end

---Property keys.
---@return string[]
function Ability:properties() end

---Property `key` scaled by upgrades and items, in property units.
---@param key string
---@return number
function Ability:scaled_property(key) end

---Scaled `AbilityResourceCost`.
---@return number
function Ability:resource_cost() end

---Ammo used per shot.
---@return integer
function Ability:ammo_cost() end

---Projectile speed.
---@return number
function Ability:projectile_speed() end

---Projectile gravity.
---@return number
function Ability:projectile_gravity() end

---Schema view of the projectile vdata, or nil.
---@return any
function Ability:projectile_info() end

---Weapon info.
---@return table?
function Ability:weapon_info() end

---Address of the ability vdata.
---
---Requires capability `schema.raw_read`.
---@return integer?
function Ability:vdata_address() end

---Float field `field` of schema class `class_name` in the ability vdata.
---@param class_name string
---@param field string
---@return number?
function Ability:vdata_float(class_name, field) end

---Where the ability's projectile starts.
---@return Vec3?
function Ability:launch_position() end

---Launch angle of the ability's projectile.
---@return Angle?
function Ability:launch_angle() end

---Whether `target` is within cast range plus `extra` game units.
---@param target Player
---@param extra? number
---@return boolean
---@nodiscard
function Ability:is_in_range(target, extra) end

---Whether a lock-on cast at `target` is ready.
---@param target Player
---@param extra? number
---@return boolean
---@nodiscard
function Ability:is_lock_on_ready(target, extra) end

---Whether `point` is inside the ability cone, and the cone half angle. `options`: `from_origin`, `pitch`, `half_width`, `scale`.
---@param point Vec3
---@param options? table
---@return boolean
---@return number
---@nodiscard
function Ability:is_point_in_cone(point, options) end

---Best target inside the predicted cone.
---@param cmd? UserCmd
---@param angles? Angle
---@param filter? function
---@return Entity?
function Ability:predicted_cone_target(cmd, angles, filter) end

---Whether an execute threshold is present, and whether `target` is low enough.
---@param target Player
---@return boolean
---@return boolean
function Ability:execute_state(target) end

---Damage against `target`: `{damage, headshot, is_bullet}`.
---@param target Player
---@param count_resists? boolean
---@return table?
function Ability:scaled_damage(target, count_resists) end

---Damage, headshot bonus, target health, remaining health, lethal and valid.
---@param target Player
---@param extra? number
---@return number
---@return number
---@return number
---@return number
---@return boolean
---@return boolean
function Ability:lethality(target, extra) end

---Whether the ability would kill `target`.
---@param target Player
---@param extra? number
---@return boolean
---@nodiscard
function Ability:is_lethal(target, extra) end

---Like `lethality`, over `seconds` of follow-up damage.
---@param target Player
---@param seconds? number
---@param extra? number
---@return number
---@return number
---@return number
---@return number
---@return boolean
---@return boolean
function Ability:kill_estimate(target, seconds, extra) end

---A `players.TelepunchState` value for Viscous's telepunch; 0 for any other ability.
---@return integer
function Ability:telepunch_state() end
