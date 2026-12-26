local combat = require("../src/shared/Combat")
for _, case in {{-40,0,0,0},{9,0,0,0},{10,1,4,1},{40,5,15,3},{80,10,30,6},{100,10,30,6}} do
    local speed, front, side, rear = table.unpack(case)
    assert(combat.damage(speed,0.701) == front)
    assert(combat.damage(speed,0.7) == side)
    assert(combat.damage(speed,-0.7) == side)
    assert(combat.damage(speed,-0.701) == rear and combat.damage(speed,-1) == rear)
end

local profile = {front=4, rear=6, side=2}
local upgraded, stock = combat.car(profile), combat.car()
profile.front = 100
assert(table.isfrozen(upgraded.armor) and upgraded.armor.front == 4)
assert(stock.armor.front == 3 and stock.armor.rear == 5 and stock.armor.side == 1)
local hitRear = combat.contact({},1,true,upgraded,stock,80,1,-1)
assert(hitRear.a == 8 and hitRear.b == 6 and hitRear.zoneA == "front" and hitRear.zoneB == "rear")
local notice = combat.message(hitRear,"VOCÊ","AZUL")
assert(notice:find("VOCÊ  FRENTE −8") and notice:find("AZUL  TRASEIRA −6"))
local hitSide = combat.contact({},2,true,stock,upgraded,80,0,0)
assert(hitSide.a == 30 and hitSide.b == 15 and hitSide.zoneB == "side")
for _, bad in {{}, {front=2,rear=2,side=1}, {front=3,rear=4,side=3},
    {front=2,rear=4,side=0}, {front=0/0,rear=4,side=1}, {front=2,rear=math.huge,side=1}} do
    assert(not pcall(combat.car,bad))
end

local a, b, pair = combat.car(), combat.car(), {}
local function hit(now, touching)
    return combat.contact(pair,now,touching,a,b,40,1,0)
end
assert(a.life == 200 and b.life == 200)
assert(hit(0,true) and a.life == 195 and b.life == 185)
assert(not hit(0.1,false) and not hit(0.4,true))
assert(not hit(2,true) and b.life == 185)
hit(2.1,false)
assert(hit(2.2,true) and a.life == 190 and b.life == 170)
hit(2.4,false)
a.life,b.life = 3,1
local final = hit(2.7,true)
assert(final.draw and final.a == 3 and final.b == 1)
assert(a.life == 0 and b.life == 0)
hit(3,false)
assert(not hit(4,true) and a.kills == 1 and b.kills == 1)
a,b,pair = combat.car(),combat.car(),{}
for i = 1,7 do
    combat.contact(pair,i,true,a,b,96,1,0)
    hit(i+0.1,false)
end
assert(a.life == 130 and b.life == 0 and a.kills == 1 and b.kills == 0)
print("Combat: T03 and contact rules OK")

-- Two slow samples before replicated contact must not turn 30 damage into 6.
local approach = combat.approach
local samples = {}
approach(samples,0,4,96,false)
approach(samples,0.04,0.4,16,false)
approach(samples,0.06,0.2,12,false)
assert(approach(samples,0.08,0.1,0,true) == 96)
assert(approach(samples,0.1,0,0,true) == 0)
approach(samples,1,1,96,false)
assert(approach(samples,1.2,0,6,true) == 6)
approach(samples,2,1,40,false)
assert(approach(samples,2.05,0,35,true) == 35)
approach(samples,3,1,40,false)
assert(approach(samples,3.04,3,-20,false) == -20)
assert(approach(samples,3.1,0,0,true) == 0)
print("Impact sampling: OK")
