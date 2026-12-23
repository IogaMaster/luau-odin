--!strict
local config = require("game/config")
local config_again = require("game/config")
local Vec2 = require("math/vec2")

local greeting = require("@greeting")

assert(config == config_again, "Module cache failed!")

local v = Vec2.new(3, 4)
print(`{greeting.prefix}: {greeting.format(config.title, Vec2.length(v), config.max_players)}`)
