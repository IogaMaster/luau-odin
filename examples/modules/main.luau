--!strict
local config = require("game/config")
local config_again = require("game/config")
local Vec2 = require("math/vec2")

assert(config == config_again, "Module cache failed!")

local v = Vec2.new(3, 4)
print(`[{config.title}] |v| = {Vec2.length(v)}, max_players = {config.max_players}`)

