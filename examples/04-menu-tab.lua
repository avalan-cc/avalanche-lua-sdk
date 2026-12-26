-- @name my_menu_tab
-- @version 1.0.0
-- @api 2

local menu = require('menu')
local ui = require('ui')
local events = require('events')

local tab = menu.create_tab('My Scripts')
local enabled = menu.bool(tab, 'enabled', true)
local radius = menu.slider_float(tab, 'radius', 0.0, 500.0, 120.0)
local col = menu.color(tab, 'color', color.rgba(255, 200, 80, 255))

events.present:on(function()
    if not enabled:get() then return end
    ui.window('My Scripts HUD', function()
        ui.text(string.format('Radius: %.1f', radius:get()))
        ui.color_square(col:get())
    end)
end)
