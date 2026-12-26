-- @name esp_box
-- @version 1.0.0
-- @api 2
-- @permission entities

local events = require('events')
local players = require('players')
local render = require('render')
local color = require('color')

local BOX_COLOR = color.rgba(60, 200, 90, 255)
local DEAD_COLOR = color.rgba(180, 60, 60, 160)

events.present:on(function()
    local me = players.local_player()
    if me == nil then return end

    for _, p in players.list():ipairs() do
        if p ~= me and p:is_valid() then
            local rect = p:screen_rect()
            if rect ~= nil then
                local c = p:is_alive() and BOX_COLOR or DEAD_COLOR
                render.rect(rect.min, rect.max, c, 1.0)
                render.text(p:name(), rect.min + vec2(2, -14), c)
            end
        end
    end
end)
