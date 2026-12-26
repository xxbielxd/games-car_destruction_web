local fade = require("../src/client/FadeWalls")
local track = {}
local wall = {Parent = track, CanCollide = true, LocalTransparencyModifier = 0.1}
local cone = {Parent = track, CanCollide = false, LocalTransparencyModifier = 0}
local bot = {Parent = {}, CanCollide = true, LocalTransparencyModifier = 0}
local state = fade({}, {wall, cone, bot}, track)
assert(wall.LocalTransparencyModifier > 0.8 and wall.CanCollide)
assert(cone.LocalTransparencyModifier == 0 and bot.LocalTransparencyModifier == 0)
state = fade(state, {wall}, track)
state = fade(state, {}, track)
assert(wall.LocalTransparencyModifier == 0.1 and next(state) == nil)
print("Camera: local wall fading and restoration OK")
