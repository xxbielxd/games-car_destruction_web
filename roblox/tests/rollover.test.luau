local roll = require("../src/server/Rollover")
local probe = require("../src/server/CombatProbe")
assert(roll.qualifies(85,-1,1,1) and roll.qualifies(85,1,1,1))
assert(not roll.qualifies(75,1,1,1))
assert(not roll.qualifies(110,0.2,1,1))
assert(not roll.qualifies(100,1,0.3,1))
assert(not roll.qualifies(100,1,1,0.2))
assert(probe.allowed("F") and probe.allowed("botF"))
assert(probe.speed("F") == 0 and probe.speed("botF") == 96)
for _, hz in {30,60,120} do
    local state = {attacker={stats={kills=0}}}
    local stats = {life=170}
    for frame=0,hz*4 do
        local t=frame/hz
        if t > 0.4 then roll.land(state,stats) end
        assert(roll.ready(t,state.landed == true,false,false) == (t >= 3.5))
        assert(roll.ready(t,state.landed == true,true,false) == (t >= 0.65))
    end
    assert(stats.life == 164 and state.attacker.stats.kills == 0)
    stats.life = 4
    state.landed = nil
    assert(roll.land(state,stats) == 4 and roll.land(state,stats) == 0)
    assert(stats.life == 0 and state.attacker.stats.kills == 1)
end
print("Rollover: impact conditions, landing, recovery and credit OK")
-- A manual request can arrive and complete within a single simulation step.
local result
local demo = {target={stats={life=164},recoveredManually=true,car={CFrame={UpVector={Y=1}}}},
    start=0,life=164,inverted=true}
local session = {demo=demo,car={SetAttribute=function(_,_,text) result=text end}}
probe.checkRoll(session,1)
assert(result:find("MANUAL") and not session.demo)
