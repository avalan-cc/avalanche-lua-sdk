-- @api 2
--@name __NAME__
--@version 0.1.0
--@author you
--@description one-line description

local events = require("avalanche.events")
local render = require("avalanche.render")

events.on("tick", function(dt)
    -- per-tick work
    _ = dt
end)

events.on("render", function()
    render.text({
        text = "__NAME__",
        x = 10, y = 10,
        color = { r = 1, g = 1, b = 1, a = 1 },
        size = 14,
    })
end)
