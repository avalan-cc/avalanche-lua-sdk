---@meta

---Source 2 sound events: hash a sound event name, and the events that report sounds the game plays.
---@class soundlib
sound = {}

---Sound channels.
---@enum sound.SoundChannel
sound.SoundChannel = {
    AUTO = 0,
    WEAPON = 1,
    VOICE = 2,
    ITEM = 3,
    BODY = 4,
    STREAM = 5,
    STATIC = 6,
    VOICE_2 = 7,
    VOICE_BASE = 8,
    USER_BASE = 128,
}

---Hash of sound event `name`.
---@param name string
---@return integer?
function sound.hash(name) end

---The game played sound `name` at `pos`.
---@class Event_sound_played : Event
local Event_sound_played = {}

---@param handler fun(name: string, pos: Vec3)
---@param opts? EventOptions
---@return Subscription
function Event_sound_played:on(handler, opts) end

---@type Event_sound_played
events.sound_played = nil

---The game started a sound: `{soundevent_hash, guid, seed, networked, position, name, source}`.
---@class Event_sound_started : Event
local Event_sound_started = {}

---@param handler fun(info: table)
---@param opts? EventOptions
---@return Subscription
function Event_sound_started:on(handler, opts) end

---@type Event_sound_started
events.sound_started = nil
