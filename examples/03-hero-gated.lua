-- @name bebop_combo
-- @version 1.0.0
-- @api 2
-- @permission usercmd-write
-- @hero hero_bebop

local events = require('events')
local usercmd = require('usercmd')
local players = require('players')

events.create_move:on(function(cmd)
    local me = players.local_player()
    if me == nil or not me:is_alive() then return end

    local hook = me:ability(1)
    if hook == nil or not hook:is_ready() then return end

    if cmd:button_down('attack2') then
        usercmd.press_ability(cmd, 1)
    end
end, { priority = 100 })
