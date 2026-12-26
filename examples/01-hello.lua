-- @name hello_overlay
-- @version 1.0.0
-- @api 2

local events = require('events')
local render = require('render')
local color = require('color')

local on_present = events.present:on(function()
    render.text('Hello from Avalanche v2', vec2(16, 16), color.white())
end)

events.unload:on(function()
    on_present:off()
end)
