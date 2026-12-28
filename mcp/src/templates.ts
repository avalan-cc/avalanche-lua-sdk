export const TEMPLATE_NAMES = ['basic', 'aimbot', 'visual', 'menu-heavy', 'library'] as const;
export type TemplateName = (typeof TEMPLATE_NAMES)[number];

export interface TemplateContext {
    name: string;
    author: string;
}

function header(ctx: TemplateContext, extra: string[] = []): string {
    return [
        `--@name ${ctx.name}`,
        '--@version 0.1.0',
        '--@api 2',
        `--@author ${ctx.author}`,
        ...extra,
        '',
        '',
    ].join('\n');
}

function basic(ctx: TemplateContext): string {
    return header(ctx) + `local events = require('events')
local game = require('game')
local render = require('render')
local color = require('color')

events.draw:on(function()
    render.text(Vec2.new(10, 10), '${ctx.name}', color.white())
end)

game.create_move:on(function(cmd)
    -- Runs once per command tick. \`cmd\` is only valid inside this handler.
end)
`;
}

function aimbot(ctx: TemplateContext): string {
    return header(ctx, ['--@permission usercmd-write']) + `local game = require('game')
local menu = require('menu')
local players = require('players')

local AIM_TYPES = { 'Legit', 'Silent', 'Rage' }

local group = menu.create('Lua/${ctx.name}/Aim')
local enabled = group:add_switch('Enabled', false)
local aim_type = group:add_combo('Aim type', AIM_TYPES)
local aim_key = group:add_bind('Aim key')

local function can_fire(cmd, target, mode)
    -- Fire gate: return true only when this tick may shoot at \`target\`
    -- (line of sight, weapon ready, \`mode\` rules). Closed until you fill it in.
    return false
end

game.create_move:on(function(cmd)
    if not enabled:value() or not aim_key:is_down() then return end

    local target = players.nearest_enemy()
    if target == nil then return end

    local mode = aim_type:value()
    if not can_fire(cmd, target, mode) then return end

    -- Aim \`cmd\` at \`target\` according to \`mode\`, then press fire.
end)
`;
}

function visual(ctx: TemplateContext): string {
    return header(ctx, ['--@permission entities']) + `local events = require('events')
local entities = require('entities')
local menu = require('menu')
local render = require('render')
local color = require('color')

local PAWN_CLASS = 'C_CitadelPlayerPawn'
local BOX_COLOR = color.green()

local group = menu.create('Lua/${ctx.name}/ESP')
local enabled = group:add_switch('Boxes', true)

events.draw:on(function()
    if not enabled:value() then return end

    for _, ent in ipairs(entities.by_class(PAWN_CLASS)) do
        if ent:is_valid() and ent:is_alive() and not ent:is_dormant() then
            local rect = ent:screen_rect()
            if rect ~= nil then
                local top_left = Vec2.new(rect.x, rect.y)
                local bottom_right = Vec2.new(rect.x + rect.w, rect.y + rect.h)
                render.rect(top_left, bottom_right, BOX_COLOR, 0, 1)
            end
        end
    end
end)
`;
}

function menuHeavy(ctx: TemplateContext): string {
    return header(ctx) + `local menu = require('menu')
local color = require('color')
local log = require('log')

local tab = menu.tab('${ctx.name}')

local general = tab:add_section('General', 0)
local enabled = general:add_switch('Enabled', false)
local mode = general:add_combo('Mode', { 'Off', 'On key', 'Always' })
local hotkey = general:add_bind('Hotkey')
general:add_separator()
general:add_label('Changes apply on the next tick.')

local tuning = tab:add_section('Tuning', 0)
local range = tuning:add_slider_float('Range', 0.0, 5000.0, 1500.0)
local count = tuning:add_slider_int('Max targets', 1, 12, 3)
local filters = tuning:add_multi_combo('Filters', { 'Heroes', 'Creeps', 'Neutrals' }, { 'Heroes' })

local look = tab:add_section('Appearance', 1)
local accent = look:add_color_picker('Accent', color.yellow())
local label = look:add_text_input('Label', '${ctx.name}')

local actions = tab:add_section('Actions', 1)
actions:add_button('Print settings', function()
    log.info('enabled', enabled:value(), 'mode', mode:value(), 'bound', hotkey:is_bound())
    log.info('range', range:value(), 'count', count:value(), 'label', label:value())
    for _, item in ipairs(filters:enabled_items()) do
        log.info('filter', item)
    end
    log.info('accent', accent:value())
end)
`;
}

function library(ctx: TemplateContext): string {
    return header(ctx) + `local function clamp(value, lo, hi)
    if value < lo then return lo end
    if value > hi then return hi end
    return value
end

local function lerp(a, b, t)
    return a + (b - a) * clamp(t, 0, 1)
end

return {
    clamp = clamp,
    lerp = lerp,
}
`;
}

const TEMPLATES: Record<TemplateName, (ctx: TemplateContext) => string> = {
    basic,
    aimbot,
    visual,
    'menu-heavy': menuHeavy,
    library,
};

export function renderTemplate(template: TemplateName, ctx: TemplateContext): string {
    return TEMPLATES[template](ctx);
}

export function renderExtensionManifest(ctx: TemplateContext): string {
    return JSON.stringify({ name: ctx.name, version: '0.1.0', author: ctx.author, api: 2, entry: `${ctx.name}.lua` }, null, 2) + '\n';
}
