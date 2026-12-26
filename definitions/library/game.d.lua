---@meta

---The running game: clocks and ticks, map and match state, the local view, vdata lookups, localisation and console commands, and the game's events (create_move, frame stages, entities, modifiers, damage, match flow).
---Clocks: `game.time` is raw server curtime, `game.unpaused_time` is curtime with pauses taken out, `game.match_time` is the pause-adjusted time since the match started. All in seconds.
---@class gamelib
game = {}

---Client frame stages passed to the frame stage events.
---@enum game.FrameStage
game.FrameStage = {
    UNDEFINED = -1,
    START = 0,
    NET_UPDATE_START = 1,
    NET_UPDATE_POSTDATAUPDATE_START = 2,
    NET_UPDATE_POSTDATAUPDATE_END = 3,
    NET_UPDATE_END = 4,
    RENDER_START = 5,
    RENDER_END = 6,
}

---Modes for `game.set_midboss_panel`.
---@enum game.MidbossPanel
game.MidbossPanel = {
    DEFAULT = 0,
    SHOW = 1,
    HIDE = 2,
}

---Raw server curtime in seconds.
---@return number
function game.time() end

---Server curtime with paused time taken out.
---@return number
function game.unpaused_time() end

---Pause-adjusted seconds since the match started.
---@return number
function game.match_time() end

---Real time in seconds.
---@return number
function game.real_time() end

---Absolute frame time in seconds.
---@return number
function game.frame_time() end

---Frame count.
---@return integer
function game.frame_count() end

---Server tick count.
---@return integer
function game.tick_count() end

---Seconds per tick; 1/64 when the globals are not ready.
---@return number
function game.tick_interval() end

---Converts ticks to seconds; nil without a tick interval.
---@param ticks integer
---@return number?
function game.ticks_to_time(ticks) end

---Converts seconds to ticks; nil without a tick interval.
---@param seconds number
---@return integer?
function game.time_to_ticks(seconds) end

---Seconds since the session started, minus paused time.
---@return number
function game.session_time() end

---Session epoch.
---@return integer
function game.session_epoch() end

---Whether the game is paused.
---@return boolean
---@nodiscard
function game.is_paused() end

---Whether the client is in a game.
---@return boolean
---@nodiscard
function game.is_in_game() end

---Match id.
---@return integer
function game.match_id() end

---Maximum clients.
---@return integer?
function game.max_clients() end

---Server summary: map_name, map_group, max_players, tick_interval, tick_count, current_time, match_time, is_in_game, player_count, game_state and more.
---@return table
function game.server_info() end

---The game rules object (schema fields readable by `m_` name), or nil.
---@return any
function game.rules() end

---Current map name.
---@return string
function game.map_name() end

---Current map group.
---@return string
function game.map_group() end

---Map snapshot: map section.
---@return table?
function game.map_info() end

---Map snapshot: bell section.
---@return table?
function game.map_bell() end

---Map snapshot: neutral camps section.
---@return table?
function game.map_camps() end

---Map snapshot: crates section.
---@return table?
function game.map_crates() end

---Map snapshot: mid boss section.
---@return table?
function game.map_midboss() end

---Map snapshot: power-ups section.
---@return table?
function game.map_powerups() end

---Map snapshot: rift section.
---@return table?
function game.map_rift() end

---Map snapshot: sinners section.
---@return table?
function game.map_sinners() end

---Map snapshot: urn section.
---@return table?
function game.map_urn() end

---Map snapshot generation and revision.
---@return integer
---@return integer
function game.map_stamp() end

---Whether the minimap is visible.
---@return boolean
---@nodiscard
function game.is_minimap_visible() end

---Sets the mid boss panel mode. Raises on a bad mode.
---@param mode game.MidbossPanel
function game.set_midboss_panel(mode) end

---Local camera angles (roll 0).
---@return Angle
function game.view_angles() end

---Local view origin (the frame eye position, not the pawn eye).
---@return Vec3?
function game.view_origin() end

---Local view direction.
---@return Vec3?
function game.view_dir() end

---Schema view of the vdata for a subclass token, and its '#name'; nil when unknown.
---@param subclass any
---@return any
---@return string?
function game.vdata(subclass) end

---Property `key` of a subclass's vdata.
---@param subclass any
---@param key string
---@return number?
function game.vdata_property(subclass, key) end

---Token of subclass `name`.
---@param name string
---@return integer
function game.subclass_id(name) end

---Localised text for `token`: script-registered text first, then game text.
---@param token string
---@return string?
function game.localize(token) end

---Registers text for `token`; nil text removes it.
---@param token string
---@param text? string
function game.register_localization(token, text) end

---Runs a client console command.
---@param command string
---@return boolean
function game.execute_command(command) end

---Whether the game window has focus.
---@return boolean
---@nodiscard
function game.is_focused() end

---Whether features should run now.
---@return boolean
---@nodiscard
function game.can_run_features() end

---Why features are not running: 0 ok, 1 unfocused, 2 menu open, 3 no local pawn, 4 dead, 5 panic latched, 6 paused.
---@return integer
function game.run_block_reason() end

---Before the user command is built.
---@class Event_pre_create_move : Event
local Event_pre_create_move = {}

---@param handler fun(cmd: UserCmd)
---@param opts? EventOptions
---@return Subscription
function Event_pre_create_move:on(handler, opts) end

---@type Event_pre_create_move
events.pre_create_move = nil

---The user command is being built; handlers may change it.
---@class Event_create_move : Event
local Event_create_move = {}

---@param handler fun(cmd: UserCmd)
---@param opts? EventOptions
---@return Subscription
function Event_create_move:on(handler, opts) end

---@type Event_create_move
events.create_move = nil

---After the user command was built.
---@class Event_post_create_move : Event
local Event_post_create_move = {}

---@param handler fun(cmd: UserCmd)
---@param opts? EventOptions
---@return Subscription
function Event_post_create_move:on(handler, opts) end

---@type Event_post_create_move
events.post_create_move = nil

---The finished user command is being recorded.
---@class Event_record_create_move : Event
local Event_record_create_move = {}

---@param handler fun(cmd: UserCmd)
---@param opts? EventOptions
---@return Subscription
function Event_record_create_move:on(handler, opts) end

---@type Event_record_create_move
events.record_create_move = nil

---Before a client frame.
---@class Event_pre_frame : Event
local Event_pre_frame = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_pre_frame:on(handler, opts) end

---@type Event_pre_frame
events.pre_frame = nil

---After a client frame.
---@class Event_post_frame : Event
local Event_post_frame = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_post_frame:on(handler, opts) end

---@type Event_post_frame
events.post_frame = nil

---Before a frame stage.
---@class Event_pre_frame_stage : Event
local Event_pre_frame_stage = {}

---@param handler fun(stage: game.FrameStage)
---@param opts? EventOptions
---@return Subscription
function Event_pre_frame_stage:on(handler, opts) end

---@type Event_pre_frame_stage
events.pre_frame_stage = nil

---After a frame stage.
---@class Event_post_frame_stage : Event
local Event_post_frame_stage = {}

---@param handler fun(stage: game.FrameStage)
---@param opts? EventOptions
---@return Subscription
function Event_post_frame_stage:on(handler, opts) end

---@type Event_post_frame_stage
events.post_frame_stage = nil

---An entity was created; `entity` is nil when the index has no entity object, `index` is always set.
---@class Event_entity_created : Event
local Event_entity_created = {}

---@param handler fun(entity: Entity?, index: integer?)
---@param opts? EventOptions
---@return Subscription
function Event_entity_created:on(handler, opts) end

---@type Event_entity_created
events.entity_created = nil

---An entity was added after its first update.
---@class Event_late_entity_added : Event
local Event_late_entity_added = {}

---@param handler fun(entity: Entity)
---@param opts? EventOptions
---@return Subscription
function Event_late_entity_added:on(handler, opts) end

---@type Event_late_entity_added
events.late_entity_added = nil

---An entity was deleted; `entity` is nil when the index has no entity object, `index` is always set.
---@class Event_entity_deleted : Event
local Event_entity_deleted = {}

---@param handler fun(entity: Entity?, index: integer?)
---@param opts? EventOptions
---@return Subscription
function Event_entity_deleted:on(handler, opts) end

---@type Event_entity_deleted
events.entity_deleted = nil

---A modifier was added to `holder`.
---@class Event_modifier_added : Event
local Event_modifier_added = {}

---@param handler fun(modifier: Modifier, holder: Entity, caster: Entity?)
---@param opts? EventOptions
---@return Subscription
function Event_modifier_added:on(handler, opts) end

---@type Event_modifier_added
events.modifier_added = nil

---A modifier was removed from `holder`; `name` is nil when it could not be read.
---@class Event_modifier_removed : Event
local Event_modifier_removed = {}

---@param handler fun(name: string?, holder: Entity?, caster: Entity?)
---@param opts? EventOptions
---@return Subscription
function Event_modifier_removed:on(handler, opts) end

---@type Event_modifier_removed
events.modifier_removed = nil

---A bullet was fired; the table includes weapon_name.
---@class Event_bullet_created : Event
local Event_bullet_created = {}

---@param handler fun(bullet: table)
---@param opts? EventOptions
---@return Subscription
function Event_bullet_created:on(handler, opts) end

---@type Event_bullet_created
events.bullet_created = nil

---Damage was dealt: `{attacker, victim, hitgroup, damage, ability_id}`.
---@class Event_damage_taken : Event
local Event_damage_taken = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_damage_taken:on(handler, opts) end

---@type Event_damage_taken
events.damage_taken = nil

---A hero died; `detail` holds inflictor, scorer and assisters.
---@class Event_hero_killed : Event
local Event_hero_killed = {}

---@param handler fun(killer: integer, victim: integer, ability_id: integer, detail: table)
---@param opts? EventOptions
---@return Subscription
function Event_hero_killed:on(handler, opts) end

---@type Event_hero_killed
events.hero_killed = nil

---The game fired game event `name`.
---@class Event_game_event_fired : Event
local Event_game_event_fired = {}

---@param handler fun(event: any, name: string)
---@param opts? EventOptions
---@return Subscription
function Event_game_event_fired:on(handler, opts) end

---@type Event_game_event_fired
events.game_event_fired = nil

---The local pawn changed.
---@class Event_local_pawn_changed : Event
local Event_local_pawn_changed = {}

---@param handler fun(player: Player?, previous: Player?)
---@param opts? EventOptions
---@return Subscription
function Event_local_pawn_changed:on(handler, opts) end

---@type Event_local_pawn_changed
events.local_pawn_changed = nil

---The local pawn spawned.
---@class Event_local_pawn_spawned : Event
local Event_local_pawn_spawned = {}

---@param handler fun(player: Player)
---@param opts? EventOptions
---@return Subscription
function Event_local_pawn_spawned:on(handler, opts) end

---@type Event_local_pawn_spawned
events.local_pawn_spawned = nil

---The local pawn died.
---@class Event_local_pawn_died : Event
local Event_local_pawn_died = {}

---@param handler fun(player: Player)
---@param opts? EventOptions
---@return Subscription
function Event_local_pawn_died:on(handler, opts) end

---@type Event_local_pawn_died
events.local_pawn_died = nil

---A game started.
---@class Event_game_started : Event
local Event_game_started = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_game_started:on(handler, opts) end

---@type Event_game_started
events.game_started = nil

---A game ended; `winner` is the winning team.
---@class Event_game_ended : Event
local Event_game_ended = {}

---@param handler fun(winner: integer)
---@param opts? EventOptions
---@return Subscription
function Event_game_ended:on(handler, opts) end

---@type Event_game_ended
events.game_ended = nil

---A round started.
---@class Event_round_started : Event
local Event_round_started = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_round_started:on(handler, opts) end

---@type Event_round_started
events.round_started = nil

---A round ended; `winner` is the winning team.
---@class Event_round_ended : Event
local Event_round_ended = {}

---@param handler fun(winner: integer)
---@param opts? EventOptions
---@return Subscription
function Event_round_ended:on(handler, opts) end

---@type Event_round_ended
events.round_ended = nil

---A map started loading.
---@class Event_map_load_started : Event
local Event_map_load_started = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_map_load_started:on(handler, opts) end

---@type Event_map_load_started
events.map_load_started = nil

---A map finished loading.
---@class Event_map_loaded : Event
local Event_map_loaded = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_map_loaded:on(handler, opts) end

---@type Event_map_loaded
events.map_loaded = nil

---The map changed.
---@class Event_map_changed : Event
local Event_map_changed = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_map_changed:on(handler, opts) end

---@type Event_map_changed
events.map_changed = nil

---The client connected to a server.
---@class Event_connected : Event
local Event_connected = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_connected:on(handler, opts) end

---@type Event_connected
events.connected = nil

---The client disconnected.
---@class Event_disconnected : Event
local Event_disconnected = {}

---@param handler fun()
---@param opts? EventOptions
---@return Subscription
function Event_disconnected:on(handler, opts) end

---@type Event_disconnected
events.disconnected = nil
