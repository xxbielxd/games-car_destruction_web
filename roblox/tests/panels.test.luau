local panels = require("../src/shared/PanelDamage")
local combat = require("../src/shared/Combat")
local impact = require("../src/shared/Impact")
local probe = require("../src/server/CombatProbe")
assert(probe.allowed("E") and probe.speed("E") == 0)
local zones = {}
for _, zone in {"front","rear"} do
    for _, point in {-0.7,0,0.7} do
        zones[panels.locate(zone,0,point)] = true
    end
end
for _, side in {-1,1} do
    for _, point in {-0.6,0.6} do
        zones[panels.locate("side",side,point)] = true
    end
end
assert(#panels.codes == 10)
for _, key in panels.codes do
    assert(zones[key])
    local x,z,twist = panels.direction(key)
    assert(x*x+z*z == 1 and math.abs(twist)==1)
    zones[key] = nil
end
local last = -1
for stage=0,3 do
    local depth,angle,shade = panels.pose(stage)
    assert(depth > last and depth < 0.65 and shade >= 0 and shade <= 0.6)
    assert(angle >= 0 and angle < math.rad(20))
    last = depth
end
assert(not next(zones))
assert(panels.locate("side",-1,0) == "LF" and panels.locate("side",1,-0.6) == "RB")
assert(panels.locate("front",-1,1/3) == "FC")
assert(panels.locate("rear",0,impact.offset(-3.6,3.3,3.3)) == "BL")
assert(panels.locate("rear",0,impact.offset(3.6,3.3,3.3)) == "BR")
local a, b = combat.car(), combat.car()
assert(not panels.add(a,"BL",0) and not a.wear)
for i, expected in {1,2,0,0,3,0} do
    local loss = combat.damage(96,-1,a.armor)
    local change = panels.add(a,"BL",loss)
    assert((change or 0) == expected)
    assert(not a.wear.BR and not b.wear)
end
assert(a.wear.BL == 26 and panels.add(a,"BR",6) == 1)
assert(panels.add(b,"LF",30) == 2 and panels.stage(b.wear.LF) == 2)
assert(panels.add(b,"LF",30) == nil and panels.add(b,"LF",30) == 3)
assert(a.life == 200 and b.life == 200 and not combat.car().wear)
local upgraded = combat.car({side=2,front=4,rear=8})
for _ = 1,5 do panels.add(upgraded,"BL",combat.damage(96,-1,upgraded.armor)) end
assert(panels.stage(upgraded.wear.BL) == 2)
local function finish(hits,invalid)
    local status
    local session = {car={SetAttribute=function(_,_,value) status=value end},
        player={stats={life=164}},bots={{stats={life=140}}},
        probe={hits=hits,checked=hits,finishAt=4,invalid=invalid}}
    probe.panelStep(session,5)
    assert(session.finished)
    return status
end
assert(finish(6,false):find("OK") and finish(6,true):find("FALHA") and finish(5,false):find("FALHA"))
local trial = {key="E", hits=1, checked=0, mass=20, deadline=3}
local car = {AssemblyMass=20,Panel_BL={GetAttribute=function() return 1 end},
    Panel_BR={GetAttribute=function() return 0 end},SetAttribute=function() end}
probe.panelStep({probe=trial,car=car,bots={{car={}}}},2)
assert(trial.parkAt > 2 and trial.parkAt < trial.launchAt and not trial.deadline)
assert(not car.CFrame and not trial.invalid)
print("T14: ten independent regions, stages, damage cap, armor and reset OK")
