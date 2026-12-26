local effects = require("./studio/StudioDuel/Effects")
local function verify(s,stage,bad)
    effects.check(s,stage)
    for key,value in bad do
        local broken = table.clone(s)
        broken[key] = value
        assert(not pcall(effects.check,broken,stage),key)
    end
end
for slot=1,2 do
    verify({Slot=slot,frontMarks=2,sparks=8},"front",{frontMarks=1,sparks=0})
    verify({Slot=slot,dust=4,marked=4,emitting=0,scrub=true,smoke=1,orangeSmoke=true,
        warning=slot==1,hud=if slot==1 then "VIDA CRÍTICA   /   60 HP" else ""},"slide",
        {dust=2,marked=3,emitting=1,scrub=false,smoke=2,orangeSmoke=false,warning=slot~=1})
    verify({Slot=slot,smoke=2,warning=true,hud="VIDA CRÍTICA   /   1 HP"},"low",
        {warning=false,smoke=1,hud="VIDA CRÍTICA"})
    local sample = {Slot=slot,warning=false,smoke=0,blasts=2,loaded=2,peak=300,
        wheels=4,emitting=0,frontMarks=0,bursts=0}
    verify(sample,"draw",{blasts=1,loaded=1,peak=0,smoke=1,warning=true})
    verify(sample,"reset",{blasts=3,frontMarks=1,bursts=1,wheels=6,emitting=1})
end
print("T08/T15: reject local-only effects, duplicated wrecks, silent audio and stale objects OK")
