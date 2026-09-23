local mp = require "mp"

local MIN_SPEED = 0.5
local STEP = 0.5

local function change_speed(delta)
    local speed = mp.get_property_number("speed", 1)
    speed = math.max(MIN_SPEED, speed + delta)
    mp.set_property_number("speed", speed)
    mp.osd_message(string.format("Speed: %.1fx", speed))
end

mp.add_key_binding(nil, "speed-up", function()
    change_speed(STEP)
end)

mp.add_key_binding(nil, "speed-down", function()
    change_speed(-STEP)
end)
