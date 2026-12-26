-- Assertions shared by the Studio fixture and the local malformed-sample tests.
local Effects = {}

function Effects.check(s,step)
    local function demand(ok,key)
        assert(ok,step.." slot "..tostring(s.Slot).." "..key.."="..tostring(s[key]))
    end
    if step=="front" then
        demand(s.frontMarks==2,"frontMarks")
        demand(s.sparks>0,"sparks")
    elseif step=="slide" then
        demand(s.dust==4,"dust")
        demand(s.marked==4,"marked")
        demand(s.emitting==0,"emitting")
        demand(s.scrub,"scrub")
        demand(s.smoke==1 and s.orangeSmoke,"smoke")
        demand(s.warning==(s.Slot==1),"warning")
        if s.Slot==1 then demand(s.hud:find("60 HP",1,true),"hud") end
    elseif step=="low" then
        demand(s.smoke==2,"smoke")
        demand(s.warning and s.hud:find("1 HP",1,true),"warning")
    elseif step=="draw" or step=="reset" then
        demand(not s.warning,"warning")
        demand(s.smoke==0,"smoke")
        demand(s.blasts==2,"blasts")
        demand(s.loaded==2,"loaded")
        demand(s.peak>0,"peak")
        if step=="reset" then
            demand(s.bursts==0,"bursts")
            demand(s.emitting==0 and s.wheels==4,"wheels")
            demand(s.frontMarks==0,"frontMarks")
        end
    else
        error("unknown effect check")
    end
end

return Effects
