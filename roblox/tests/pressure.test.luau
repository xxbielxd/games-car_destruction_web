local pressure = require("../src/server/Pressure")
local probe = require("../src/server/CombatProbe")
local function car(life) return {stats={life=life,kills=0}} end
for _, sign in {-1,1} do
    assert(pressure.against(sign*154.7,3.3,158,sign))
    assert(not pressure.against(sign*154.7,3.3,158,-sign))
    assert(not pressure.against(sign*154.7,3.3,158,0.5))
    assert(not pressure.against(sign*80,3.3,88,sign))
end
for _, hz in {30,60,120} do
    local a,b,c = car(200),car(200),car(200)
    for i=0,hz*3 do pressure.step(b,a,i/hz) end
    assert(b.stats.life == 180)
    assert(pressure.step(b,nil,3.1) == 0 and not b.pinnedBy)
    assert(pressure.step(b,a,4) == 0 and pressure.step(b,c,4.74) == 0)
    assert(pressure.step(b,c,5) == 0)
    b.stats.life = 2
    assert(pressure.step(b,c,6) == 2 and pressure.step(b,c,7) == 0)
    assert(c.stats.kills == 1 and a.stats.kills == 0)
end
assert(probe.allowed("V") and probe.speed("V")==0)
print("Pressure: wall direction, delay, release, limits and credit OK")
