---@meta

---Modifiers (buffs, debuffs, states) on entities. Find one with `Entity:modifier(name)` or list them with `Entity:modifiers()`; this namespace holds the `Modifier` class and the modifier enums.
---@class modifierslib
modifiers = {}

---Modifier states (`EModifierState`, `MODIFIER_STATE_` prefix dropped), filled from the game schema at boot.
---
---Renamed members: `HERO_LIB.MOD_STATE.DAMAGE_MOVE_PENALTY_IMMUNE` is `DAMAGE_MOVEMENT_PENALTY_IMMUNE`, `MOVEMENT_ABILITY_RESTRICTED` is `MOVEMENT_ABILITY_ACTIVATION_RESTRICTED`, `NPC_TARGETABLE_WHILE_INVUL` is `NPC_TARGETABLE_WHILE_INVULNERABLE`, `SILENCE_MOVEMENT` is `SILENCE_MOVEMENT_ABILITES`, `UNTARGETABLE` is `TECH_UNTARGETABLE_BY_ENEMIES`, `ETHEREAL` is `INVULNERABLE`, and the friendly aliases `Charging`, `ParryActive`, `SlideChargedMelee`, `Stunned` are `CHARGING`, `PARRY_ACTIVE`, `IN_SLIDE_CHARGED_MELEE_ATTACK`, `STUNNED`.
---@enum modifiers.ModifierState
modifiers.ModifierState = {
}

---Modifier values (`EModifierValue`, `MODIFIER_VALUE_` prefix dropped), filled from the game schema at boot. Read with `Player:modifier_value`.
---@enum modifiers.ModifierValue
modifiers.ModifierValue = {
}

---Why a modifier was destroyed.
---@enum modifiers.ModifierDestroyReason
modifiers.ModifierDestroyReason = {
    NONE = 0,
    MANUAL = 1,
    EXPIRED = 2,
    PURGED = 3,
    KILLED = 4,
}

---A modifier on an entity (`CBaseModifier`). Unknown fields read schema fields by `m_` name.
---
---Old `HERO_LIB.modifier_*(pawn, name)` functions are methods on the modifier: `pawn:modifier(name):remaining()`.
---@class Modifier
local Modifier = {}

---Whether the modifier is still alive.
---@return boolean
---@nodiscard
function Modifier:is_valid() end

---Modifier name.
---@return string
function Modifier:name() end

---Modifier id (serial number).
---@return integer
function Modifier:id() end

---Ability subclass token hash.
---@return integer
function Modifier:subclass_id() end

---Duration in seconds; 0 when the modifier is gone.
---@return number
function Modifier:duration() end

---Seconds left, counted from the last applied time; -1 when permanent.
---@return number
function Modifier:remaining() end

---Seconds since the modifier started.
---@return number
function Modifier:elapsed() end

---Game time the modifier started.
---@return number
function Modifier:start_time() end

---Game time the modifier was last applied.
---@return number
function Modifier:last_applied_time() end

---Think interval in seconds.
---@return number
function Modifier:think_interval() end

---Time scale; 1 when the modifier is gone.
---@return number
function Modifier:time_scale() end

---Stack count.
---@return integer
function Modifier:stacks() end

---Maximum stack count.
---@return integer
function Modifier:max_stacks() end

---Whether the maximum stack count is above 1.
---@return boolean
---@nodiscard
function Modifier:is_stackable() end

---Whether this is a buildup modifier.
---@return boolean
---@nodiscard
function Modifier:is_buildup() end

---Buildup fraction (stacks / 100) for a buildup modifier, 0 otherwise.
---@return number
function Modifier:buildup() end

---Team number (`players.Team`).
---@return integer
function Modifier:team() end

---Attribute bits.
---@return integer
function Modifier:attributes() end

---Why the modifier was destroyed.
---@return modifiers.ModifierDestroyReason
function Modifier:destroy_reason() end

---One 32-bit word of the modifier's vdata state mask.
---@param word? integer
---@return integer
function Modifier:state_mask(word) end

---Whether the modifier is disabled; true when it is gone.
---@return boolean
---@nodiscard
function Modifier:is_disabled() end

---Whether the holder is inside the aura.
---@return boolean
---@nodiscard
function Modifier:is_in_aura_range() end

---Whether the modifier is an aura.
---@return boolean
---@nodiscard
function Modifier:is_aura() end

---Whether the modifier is a buff; false when the debuff type is unknown.
---@return boolean
---@nodiscard
function Modifier:is_buff() end

---Whether the modifier is a debuff (team-relative for enemy-team-only modifiers).
---@return boolean
---@nodiscard
function Modifier:is_debuff() end

---Whether the modifier is hidden.
---@return boolean
---@nodiscard
function Modifier:is_hidden() end

---Whether the modifier can be purged.
---@return boolean
---@nodiscard
function Modifier:is_purgeable() end

---The entity holding the modifier.
---@return Entity?
function Modifier:parent() end

---The entity that applied the modifier.
---@return Entity?
function Modifier:caster() end

---The ability that applied the modifier.
---@return Ability?
function Modifier:ability() end

---Address of the modifier.
---
---Requires capability `schema.raw_read`.
---@return integer?
function Modifier:address() end
