local yard = require("../src/shared/Yard")
local probe = require("../src/server/CombatProbe")
local controls = require("../src/shared/TrialInput")
assert(yard.x == 88 and yard.z == 158)
assert(yard.height(0,120) == 0 and yard.height(0,-120) == 0)
assert(yard.height(-42,16)==0 and yard.height(48,-24)==0)
assert(yard.height(0,0) == 5.25 and yard.height(12,-12) == 5.25)
for s=-50,50 do
    local h = yard.height(0,s)
    assert(h >= 0 and h <= yard.rise and yard.height(s,s)==h)
    assert(yard.height(-s,0)==h and yard.height(s,-s)==h)
    assert(math.abs(h-yard.height(0,s+1)) <= yard.rise/yard.run)
    local x,z = yard.slope(0,s)
    local a,b = yard.slope(s,0)
    assert(x==0 and b==0 and a==z and z*s<=0)
    assert(math.abs(z)<=yard.rise/yard.run)
end
for _,hz in {30,60,120} do
    local last = 0
    for i=-hz,hz do
        local _,z = yard.slope(0,i*96/hz)
        assert(math.abs(z-last) <= yard.rise/yard.run*96/hz/8+1e-6)
        last = z
    end
end
assert(probe.allowed("G") and probe.speed("G")==0)
assert(probe.allowed("deckF") and probe.speed("deckF")==0)
local gas,brake = controls("G",3.1)
assert(controls("G",2)==1 and gas==0 and brake)
print("Yard: limits, spawns, deck and continuous four-way approach OK")
