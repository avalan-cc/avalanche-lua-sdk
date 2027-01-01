---@meta

---The running game: clocks and ticks, map and match state, the local view, vdata lookups, localisation and console commands, and the game's events (create_move, frame stages, entities, modifiers, damage, match flow).
---
---Clocks: `game.time` is raw server curtime, `game.unpaused_time` is curtime with pauses taken out, `game.match_time` is the pause-adjusted time since the match started. All in seconds.
---@class gamelib
game = {}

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

---Seconds per tick; nil when the globals are not ready.
---@return number?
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
function game.is_paused() end

---Whether the client is in a game.
---@return boolean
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
function game.is_minimap_visible() end

---Sets the mid boss panel mode. Raises on a bad mode.
---@param mode MidbossPanel
function game.set_midboss_panel(mode) end

---Local camera angles (roll 0); nil when there is no local player.
---@return Angle?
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
---@param text string?
function game.register_localization(token, text) end

---Runs a client console command.
---@param command string
---@return boolean
function game.execute_command(command) end

---Whether the game window has focus.
---@return boolean
function game.is_focused() end

---Whether features should run now.
---@return boolean
function game.can_run_features() end

---Why features are not running: 0 ok, 1 unfocused, 2 menu open, 3 no local pawn, 4 dead, 5 panic latched, 6 paused.
---@return integer
function game.run_block_reason() end

---Before the user command is built.
---@type Event
---@field on fun(self: Event, handler: fun(cmd: UserCmd))
game.pre_create_move = nil

---The user command is being built; handlers may change it.
---@type Event
---@field on fun(self: Event, handler: fun(cmd: UserCmd))
game.create_move = nil

---After the user command was built.
---@type Event
---@field on fun(self: Event, handler: fun(cmd: UserCmd))
game.post_create_move = nil

---The finished user command is being recorded.
---@type Event
---@field on fun(self: Event, handler: fun(cmd: UserCmd))
game.record_create_move = nil

---Before a client frame.
---@type Event
---@field on fun(self: Event, handler: fun())
game.pre_frame = nil

---After a client frame.
---@type Event
---@field on fun(self: Event, handler: fun())
game.post_frame = nil

---Before a frame stage.
---@type Event
---@field on fun(self: Event, handler: fun(stage: FrameStage))
game.pre_frame_stage = nil

---After a frame stage.
---@type Event
---@field on fun(self: Event, handler: fun(stage: FrameStage))
game.post_frame_stage = nil

---An entity was created; `entity` is nil when the index has no entity object, `index` is always set.
---@type Event
---@field on fun(self: Event, handler: fun(entity: Entity, index: integer))
game.entity_created = nil

---An entity was added after its first update.
---@type Event
---@field on fun(self: Event, handler: fun(entity: Entity))
game.late_entity_added = nil

---An entity was deleted; `entity` is nil when the index has no entity object, `index` is always set.
---@type Event
---@field on fun(self: Event, handler: fun(entity: Entity, index: integer))
game.entity_deleted = nil

---A modifier was added to `holder`.
---@type Event
---@field on fun(self: Event, handler: fun(modifier: Modifier, holder: Entity, caster: Entity))
game.modifier_added = nil

---A modifier was removed from `holder`; `name` is nil when it could not be read.
---@type Event
---@field on fun(self: Event, handler: fun(name: string, holder: Entity, caster: Entity))
game.modifier_removed = nil

---A bullet was fired; the table includes weapon_name.
---@type Event
---@field on fun(self: Event, handler: fun(bullet: table))
game.bullet_created = nil

---Damage was dealt: `{attacker, victim, hitgroup, damage, ability_id}`.
---@type Event
---@field on fun(self: Event, handler: fun(info: table))
game.damage_taken = nil

---A hero died; `detail` holds inflictor, scorer and assisters.
---@type Event
---@field on fun(self: Event, handler: fun(killer: integer, victim: integer, ability_id: integer, detail: table))
game.hero_killed = nil

---The game fired game event `name`.
---@type Event
---@field on fun(self: Event, handler: fun(event: any, name: string))
game.game_event_fired = nil

---The local pawn changed.
---@type Event
---@field on fun(self: Event, handler: fun(player: Player, previous: Player))
game.local_pawn_changed = nil

---The local pawn spawned.
---@type Event
---@field on fun(self: Event, handler: fun(player: Player))
game.local_pawn_spawned = nil

---The local pawn died.
---@type Event
---@field on fun(self: Event, handler: fun(player: Player))
game.local_pawn_died = nil

---A game started.
---@type Event
---@field on fun(self: Event, handler: fun())
game.game_started = nil

---A game ended; `winner` is the winning team.
---@type Event
---@field on fun(self: Event, handler: fun(winner: integer))
game.game_ended = nil

---A round started.
---@type Event
---@field on fun(self: Event, handler: fun())
game.round_started = nil

---A round ended; `winner` is the winning team.
---@type Event
---@field on fun(self: Event, handler: fun(winner: integer))
game.round_ended = nil

---A map started loading.
---@type Event
---@field on fun(self: Event, handler: fun())
game.map_load_started = nil

---A map finished loading.
---@type Event
---@field on fun(self: Event, handler: fun())
game.map_loaded = nil

---The map changed.
---@type Event
---@field on fun(self: Event, handler: fun())
game.map_changed = nil

---The client connected to a server.
---@type Event
---@field on fun(self: Event, handler: fun())
game.connected = nil

---The client disconnected.
---@type Event
---@field on fun(self: Event, handler: fun())
game.disconnected = nil
