---@meta

---The user command (`UserCmd`) handed to `create_move` handlers: movement, buttons, view and camera fields you can read and change, plus helpers that press abilities, items and innate actions on it.
---Button words hold `InputButton` bits. The hero slice's `cmd.*` innate helpers live here as `usercmd.*`.
---@class usercmdlib
usercmd = {}

---Input button bits (`InputBitMask_t`, `IN_` prefix dropped). The old Source-1 style `Button` table maps by name; `Button.Speed` was 0x20000, `InputButton.SPEED` is the engine's 0x10000.
---@enum usercmd.InputButton
usercmd.InputButton = {
    NONE = 0,
    ATTACK = 0x1,
    JUMP = 0x2,
    DUCK = 0x4,
    FORWARD = 0x8,
    BACK = 0x10,
    USE = 0x20,
    ---Legacy `Button.Left`.
    TURNLEFT = 0x80,
    ---Legacy `Button.Right`.
    TURNRIGHT = 0x100,
    MOVELEFT = 0x200,
    MOVERIGHT = 0x400,
    ATTACK2 = 0x800,
    RELOAD = 0x2000,
    SPEED = 0x10000,
    JOYAUTOSPRINT = 0x20000,
    WEAPON1 = 0x100000000,
    ABILITY1 = 0x200000000,
    ABILITY2 = 0x400000000,
    ABILITY3 = 0x800000000,
    ABILITY4 = 0x1000000000,
    ITEM1 = 0x2000000000,
    ITEM2 = 0x4000000000,
    ITEM3 = 0x8000000000,
    ITEM4 = 0x10000000000,
    ITEM5 = 0x20000000000,
    ABILITY_HELD = 0x40000000000,
    INNATE_1 = 0x100000000000,
    INNATE_2 = 0x200000000000,
    INNATE_3 = 0x400000000000,
    MANTLE = 0x1000000000000,
    SPEC_NEXT = 0x2000000000000,
    SPEC_PREV = 0x4000000000000,
    SPEC_MODE = 0x8000000000000,
    SPEC_TOGGLE_TEAM = 0x10000000000000,
    ALT_CAST = 0x20000000000000,
    REPLAY_DEATH = 0x40000000000000,
    TELEPORT = 0x80000000000000,
    ZIPLINE = 0x100000000000000,
    MOVE_UP = 0x200000000000000,
    MOVE_DOWN = 0x400000000000000,
    DUCK_TOGGLE = 0x800000000000000,
    CANCEL_ABILITY = 0x1000000000000000,
    COSMETIC_1 = 0x2000000000000000,
    DOWN_DASH = 0x4000000000000000,
}

---Innate actions every hero has.
---@enum usercmd.InnateAction
usercmd.InnateAction = {
    LIGHT_MELEE = 0,
    HEAVY_MELEE = 1,
    PARRY = 2,
    SLIDE = 3,
    JUMP = 4,
    MANTLE = 5,
    ZIPLINE = 6,
    DASH_JUMP = 7,
}

---A user command (`CUserCmd` with Deadlock's camera, ability and psilent extensions). Valid only inside the handler it was passed to.
---@class UserCmd
---@field command_number integer Command number.
---@field tick_count integer Tick count.
---@field random_seed integer Random seed.
---@field cmd_flags integer Command flags.
---@field impulse integer Impulse.
---@field weapon_select integer Weapon select.
---@field prediction_offset_ticks integer Prediction offset in ticks.
---@field consumed_server_angle_changes integer Consumed server angle changes.
---@field move_crc string Move CRC.
---@field pawn_handle integer Raw handle of the pawn the command drives.
---@field enemy_hero_aimed_at integer Enemy hero aimed at.
---@field forward_move number Forward movement, -1..1.
---@field left_move number Sideways movement, -1..1.
---@field up_move number Vertical movement, -1..1.
---@field mouse_dx integer Mouse delta x.
---@field mouse_dy integer Mouse delta y.
---@field buttons_down integer Held buttons (`InputButton` bits, button state word 1).
---@field buttons_changed integer Buttons changed this command (button state word 2).
---@field buttons_scroll integer Scroll buttons (button state word 3).
---@field orig_buttons_down integer Held buttons as captured when the hook was entered.
---@field orig_buttons_changed integer Changed buttons as captured when the hook was entered.
---@field orig_buttons_scroll integer Scroll buttons as captured when the hook was entered.
---@field view_angles Angle View angles; the setter also accepts a Vec3 or a {pitch, yaw, roll} table.
---@field camera_angles Angle Camera angles.
---@field orig_camera_angles Angle Camera angles as captured when the hook was entered.
---@field camera_pos Vec3 Camera position.
---@field orig_camera_pos Vec3 Camera position as captured when the hook was entered.
---@field camera_roaming_speed number Camera roaming speed.
---@field is_in_shop boolean Whether the shop is open.
---@field is_third_person boolean Whether the third-person view is on.
---@field is_using_free_cursor boolean Whether the free cursor is on.
local UserCmd = {}

---ORs `mask` into the held buttons and records an injected press.
---@param mask integer
function UserCmd:add_buttons_down(mask) end

---ORs `mask` into the changed buttons and records an injected press.
---@param mask integer
function UserCmd:add_buttons_changed(mask) end

---ORs `mask` into the scroll buttons.
---@param mask integer
function UserCmd:add_buttons_scroll(mask) end

---Clears `mask` from the held buttons.
---@param mask integer
function UserCmd:clear_buttons_down(mask) end

---Clears `mask` from the changed buttons.
---@param mask integer
function UserCmd:clear_buttons_changed(mask) end

---Clears `mask` from the scroll buttons.
---@param mask integer
function UserCmd:clear_buttons_scroll(mask) end

---Clears a button mask, an ability's cast button or a slot's button from all three button words.
---@param target any
function UserCmd:clear_buttons(target) end

---Keeps `mask` held across commands.
---@param mask integer
function UserCmd:maintain_hold(mask) end

---Presses `mask` for one command; nil when it cannot.
---@param mask integer
---@return boolean?
function UserCmd:pulse(mask) end

---Whether `mask` was held in the previous command; nil when unknown.
---@param mask integer
---@return boolean?
function UserCmd:was_button_down(mask) end

---ORs the ability execute mask; bits 0..3 are the signature slots.
---@param mask integer
function UserCmd:execute_abilities(mask) end

---Sets the view roll in degrees.
---@param roll number
function UserCmd:set_view_roll(roll) end

---Sets the camera position, or blends toward it by `alpha`.
---@param pos Vec3
---@param alpha? number
function UserCmd:set_camera_pos(pos, alpha) end

---Restores the camera angles captured at hook entry.
function UserCmd:reset_camera_angles() end

---Restores the camera position captured at hook entry.
function UserCmd:reset_camera_pos() end

---Requests a silent aim at `pos`.
---@param pos Vec3
---@param reach? number
---@return boolean
function UserCmd:set_psilent_at_pos(pos, reach) end

---Whether a silent aim at `pos` is possible.
---@param pos Vec3
---@param reach? number
---@return boolean
---@nodiscard
function UserCmd:can_psilent_at_pos(pos, reach) end

---Requests a silent aim at `entity`.
---@param entity Entity
---@param reach? number
---@return boolean
function UserCmd:set_psilent_at_entity(entity, reach) end

---Whether a silent aim at `entity` is possible.
---@param entity Entity
---@param reach? number
---@return boolean
---@nodiscard
function UserCmd:can_psilent_at_entity(entity, reach) end

---Predicted camera aim point on `target`.
---@param target Entity
---@return Vec3?
function UserCmd:predict_aim_camera(target) end

---Predicted magic-bullet origin toward `target`.
---@param target Entity
---@param ability? Ability
---@return Vec3?
function UserCmd:predict_magic_bullets_origin(target, ability) end

---Runs an aim request; returns an `aim` status value. This is the `HERO_LIB.aim` superset: self-area detection, smoothing and a psilent hold on READY on top of the bare call.
---@param request table
---@return integer?
function UserCmd:aim(request) end

---Aims at a point and fires; true when it fired. Arguments in order: smooth?, pos, target?, an unused slot, psilent (boolean, or 2 to drive the visible camera), slot?, then cancel and fire callbacks and an ability in any order.
---@param ... any
---@return boolean
function UserCmd:aim_psilent(...) end

---Presses `ability` by its cast mode.
---@param ability Ability
---@param alt? boolean
---@param attack? boolean
---@param slot_override? integer
---@return boolean
function UserCmd:cast(ability, alt, attack, slot_override) end

---Presses `item` by its cast mode; a target position requests a psilent cast first.
---@param item Ability
---@param target_pos? Vec3
---@return boolean
function UserCmd:use_item(item, target_pos) end

---Presses an innate action; the calling script owns the hold.
---@param action usercmd.InnateAction
---@return boolean
function UserCmd:press_innate(action) end

---Steers movement: `options` forward, backward, exclusive, only_yaw and related keys.
---@param options table
---@return boolean
function UserCmd:steer(options) end

---The hitbox under the crosshair for this command: `{hit, bone, hitgroup, entity}`.
---@return table
function UserCmd:trace_hitbox() end

---Alt-cast hold and double-tap window in seconds, from convars.
---@return number
function usercmd.self_cast_delay() end

---Input button mask for a signature slot.
---@param slot integer
---@return integer
function usercmd.slot_input_mask(slot) end

---The innate action for a melee kind.
---@param kind integer
---@return usercmd.InnateAction
function usercmd.innate_for_melee_kind(kind) end

---Whether the innate action is held.
---@param action usercmd.InnateAction
---@return boolean
---@nodiscard
function usercmd.is_innate_held(action) end

---Whether the innate action can be used now.
---@param action usercmd.InnateAction
---@return boolean
---@nodiscard
function usercmd.is_innate_ready(action) end

---Innate details: `{name, mechanism, bits, slot, charged, hold_seconds, delegated}`.
---@param action usercmd.InnateAction
---@return table?
function usercmd.innate_info(action) end

---Releases every held innate action.
function usercmd.release_innates() end
