---@meta

---Source 2 sound events: hash a sound event name, and the events that report sounds the game plays.
---@class soundlib
sound = {}

---Hash of sound event `name`.
---@param name string
---@return integer?
function sound.hash(name) end

---The game played sound `name` at `pos`.
---@type Event
---@field on fun(self: Event, handler: fun(name: string, pos: Vec3))
sound.sound_played = nil

---The game started a sound: `{soundevent_hash, guid, seed, networked, position, name, source}`.
---@type Event
---@field on fun(self: Event, handler: fun(info: table))
sound.sound_started = nil
