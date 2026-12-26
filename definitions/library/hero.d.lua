---@meta

---Hero helpers: hero ids and names, the local hero's config, and the local player's action state (what the hero may do right now and why not). The local hero's id is `players.local_player():hero_id()`.
---@class herolib
hero = {}

---Hero ids, filled at boot from the game's hero keys for ids 1..127.
---@enum hero.HeroId
hero.HeroId = {
}

---Display name of hero `hero_id`.
---@param hero_id integer
---@return string?
function hero.name(hero_id) end

---Codename (hero key) of hero `hero_id`, or nil when unknown.
---@param hero_id integer
---@return string?
function hero.codename(hero_id) end

---Whether `hero_id` names a hero.
---@param hero_id integer
---@return boolean
---@nodiscard
function hero.is_valid_id(hero_id) end

---Every hero as `{id, name}`.
---@return table
function hero.list() end

---Ability names of the hero with key `codename`.
---@param codename string
---@return string[]?
function hero.abilities(codename) end

---The local hero as `{id, name}`, or nil.
---@return table?
function hero.current() end

---Cached config view of the local hero.
---@return table?
function hero.config() end

---Version counter of the hero config; changes when the config changes.
---@return integer
function hero.config_version() end

---Config enum tables: MODE, AIM, TARGET, TIMING, COND, STEP, ACTION, FIRES, REPEAT, ORDER, ITEM.
---@return table
function hero.config_enums() end

---Item token names indexed by combo item number.
---@return table
function hero.item_tokens() end

---Effective value of hero config setting `slug`, or nil.
---@param slug string
---@return any
function hero.setting(slug) end

---Effective value of ability setting `slug` for ability `slot`, or nil.
---@param slot integer
---@param slug string
---@return any
function hero.ability_setting(slot, slug) end

---Whether the local player may perform `action` now. Raises on an unknown action name.
---@param action string
---@return boolean
---@nodiscard
function hero.can_act(action) end

---Why `action` is blocked right now.
---@param action string
---@return string
function hero.why_blocked(action) end

---Verdict and reason for performing `action` in `role`.
---@param role string
---@param action string
---@return string
---@return string
function hero.decide_action(role, action) end

---Input button mask for `action`. Raises on an unknown action name.
---@param action string
---@return integer
function hero.action_button(action) end

---Local action state: tick, time, health fraction, respawn time and the context, movement, crowd-control, casting and weapon flags.
---@return table
function hero.action_state() end
