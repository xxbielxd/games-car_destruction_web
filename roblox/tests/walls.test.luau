local fade = require("../src/client/FadeWalls")
local track = {}
local wall = {Parent = track, CanCollide = true, LocalTransparencyModifier = 0.1}
local cone = {Parent = track, CanCollide = false, LocalTransparencyModifier = 0, GetAttribute=function() return nil end}
local bot = {Parent = {}, CanCollide = true, LocalTransparencyModifier = 0}
local state = fade({}, {wall, cone, bot}, track)
assert(wall.LocalTransparencyModifier > 0.8 and wall.CanCollide)
assert(cone.LocalTransparencyModifier == 0 and bot.LocalTransparencyModifier == 0)
state = fade(state, {wall}, track)
state = fade(state, {}, track)
assert(wall.LocalTransparencyModifier == 0.1 and next(state) == nil)
local band = {Parent=wall,IsA=function() return true end,LocalTransparencyModifier=0.03}
wall.Name,wall.GetChildren = "Caixa1",function() return {band} end
state = fade(state,{wall},track)
assert(band.LocalTransparencyModifier > 0.8)
state = fade(state,{},track)
assert(band.LocalTransparencyModifier == 0.03 and next(state)==nil)
local quay={}
local facade={Parent=quay,CanCollide=true,LocalTransparencyModifier=0}
state=fade(state,{wall,facade},quay)
assert(wall.LocalTransparencyModifier==0.1 and facade.LocalTransparencyModifier>0.8)
state=fade(state,{wall,facade},track)
assert(wall.LocalTransparencyModifier>0.8 and facade.LocalTransparencyModifier==0)
print("Camera: arena and plaza occlusion, area change and restoration OK")
