local roll = require("../src/server/Rollover")
local probe = require("../src/server/CombatProbe")
assert(not roll.qualifies(85,1,1,1), "the old speed gate flips a moderate hit")
assert(roll.qualifies(93,-1,1,1) and roll.qualifies(93,1,1,1))
assert(not roll.qualifies(75,1,1,1))
assert(not roll.qualifies(110,0.2,1,1))
assert(not roll.qualifies(100,1,0.3,1))
assert(not roll.qualifies(100,1,1,0.2))
assert(not roll.qualifies(96,1,1,1,0.5,0.7,false))
assert(not roll.qualifies(96,1,1,1,0.5,0,true))
assert(not roll.qualifies(96,1,1,1,0.3,0,false))
assert(not roll.qualifies(93,1,0.72,1))
assert(roll.qualifies(80,1,1,1,0.6,0,false))
assert(roll.severity(93,1,1,1) > roll.severity(90,1,1,1))
assert(roll.duration(46) > roll.duration(55))
assert(roll.duration(46) > 0.85 and roll.duration(55) >= 0.8)
assert(roll.height(0,1,0) == 1.2 and roll.height(1,0,0) == 3.3)
assert(math.abs(roll.height(0,-1,0)-2.53) < 0.001)
assert(probe.allowed("F") and probe.allowed("botF"))
assert(probe.speed("F") == 0 and probe.speed("botF") == 96)
for _, hz in {30,60,120} do
    local previous = 0
    for frame=0,hz do
        local t = frame/hz
        local fraction = roll.ease(t)
        assert(fraction >= previous and fraction - previous <= 1.51/hz)
        if frame == 1 or frame == hz then assert(fraction-previous < 0.12/hz) end
        previous = fraction
    end
    assert(roll.ease(-1) == 0 and roll.ease(2) == 1 and previous == 1)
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
-- Keep the manual flag through the final frame, but reject a snapped return.
local result
local demo = {target={stats={life=164},recoveredManually=true,car={CFrame={UpVector={Y=1}}}},
    start=0,life=164,inverted=true,tilt=true,turn=1,returnAt=1,back=true}
local session = {demo=demo,car={SetAttribute=function(_,_,text) result=text end}}
probe.checkRoll(session,1.94)
assert(result:find("OK") and result:find("MANUAL") and not session.demo)
session.demo = demo
probe.checkRoll(session,1.02)
assert(result:find("FALHA"))
