local supply = require("../src/shared/Supplies")
local inv = require("../src/server/SupplyRound")
local combat = require("../src/shared/Combat")
local roll = require("../src/server/Rollover")
local pressure = require("../src/server/Pressure")
local drive = require("../src/shared/Drive")
local rules = require("../src/shared/MatchRules")
assert(require("../src/server/CombatProbe").isRound("T"))
local function object()
    local values = {}
    return {GetAttribute=function(_,name) return values[name] end,
        SetAttribute=function(_,name,value) values[name]=value end}
end
local function driver(x,z)
    local car = object()
    car.Position = {X=x,Y=6.45,Z=z}
    car.CFrame = {LookVector={}}
    car.AssemblyLinearVelocity = {speed=0,Dot=function(self) return self.speed end}
    return {car=car,stats=combat.car(),gas=0}
end
local function step(inventory,t)
    inventory:beforeContacts(t)
    inventory:afterContacts(t)
end
local function shield(s,t)
    local driverWithShield = {stats=s,car={Position={X=62,Y=1.2,Z=0}}}
    assert(supply.collect(supply.new()[3],{driverWithShield},t)==1)
    assert(s.shield==20 and s.shieldEnd==t+10)
end

-- Distance wins within one simulation tick. Exact ties rotate between drivers.
for seed=1,2 do
    local a,b = driver(0,6),driver(0,-6)
    local world = object()
    local room = inv.new(world,{a,b},seed)
    assert(world:GetAttribute("PadCentro")==0)
    step(room,1)
    local pilot = room.drivers[seed]
    local other = if seed==1 then b else a
    assert(pilot.stats.charge and not other.stats.charge)
    assert(world:GetAttribute("PadCentro")==12 and pilot.car:GetAttribute("NitroCharge"))
    assert(not room:activate(other,1,true,1,false))
    assert(not room:activate(pilot,1,false,1,false))
    assert(not room:activate(pilot,1,true,-1,false))
    assert(not room:activate(pilot,1,true,1,true))
    pilot.roll = {}
    assert(not room:activate(pilot,1,true,1,false))
    pilot.roll = nil
    pilot.car.AssemblyLinearVelocity.speed = -15
    assert(not room:activate(pilot,1,true,1,false))
    pilot.car.AssemblyLinearVelocity.speed = 65
    assert(room:activate(pilot,1,true,1,false))
    assert(not pilot.car:GetAttribute("NitroCharge") and pilot.car:GetAttribute("NitroLeft")==20)
    assert(not room:activate(pilot,1.1,true,1,false))
    step(room,2.9)
    assert(pilot.car:GetAttribute("NitroLeft")==1)
    step(room,3)
    assert(not pilot.car:GetAttribute("NitroLeft") and not room:activate(pilot,3,true,1,false))
    step(room,13)
    assert(not pilot.stats.charge and not other.stats.charge,"cannot camp a pad")
    a.car.Position.X,b.car.Position.X=12,12
    step(room,14)
    a.car.Position.X,b.car.Position.X=0,0
    step(room,15)
    assert(not pilot.stats.charge and other.stats.charge)
    assert(room:activate(other,15,true,0,false))
    other.brake = true
    step(room,15.1)
    assert(not other.stats.boostEnd and not other.car:GetAttribute("NitroLeft"))
    room:stop()
    assert(not world:GetAttribute("PadCentro"))
end
local a,b = driver(0,7),driver(0,-5)
local world = object()
local room = inv.new(world,{a,b},1)
step(room,0)
assert(not a.stats.charge and b.stats.charge)
a.car.Position={X=62,Y=1.2,Z=0}
step(room,1)
assert(a.car:GetAttribute("Shield")==20 and a.car:GetAttribute("ShieldLeft")==100)
assert(world:GetAttribute("PadLeste")==15)
local hit = combat.contact({},1.5,true,a.stats,b.stats,40,0,1)
assert(hit.a==0 and hit.blockA==15 and hit.b==5 and a.stats.life==200 and a.stats.shield==5)
local report = combat.message(hit,"A","B")
assert(not report:find("−0") and report:find("BLINDAGEM −15"),report)
a.car.Position.X = -62
step(room,6)
assert(a.stats.shield==20 and a.stats.shieldEnd==16 and a.car:GetAttribute("ShieldLeft")==100)
step(room,15.99)
assert(a.car:GetAttribute("ShieldLeft")==1)
step(room,16)
assert(not a.stats.shield and not a.car:GetAttribute("ShieldLeft"))
assert(supply.damage(a.stats,1,16)==1)
a.car.Position.X = 62
step(room,17)
assert(a.stats.shield==20 and a.stats.life==199)
assert(room:activate(b,17,true,1,false))
room:stop()
assert(not a.stats.shield and not b.stats.boostEnd and not a.car:GetAttribute("Shield"))
assert(not b.car:GetAttribute("NitroLeft") and not world:GetAttribute("PadOeste"))
assert(not room:activate(b,18,true,1,false))
step(room,19)
assert(not world:GetAttribute("PadCentro"))
room = inv.new(world,{a,b},2)
assert(world:GetAttribute("PadCentro")==0 and world:GetAttribute("PadLeste")==0)
assert(not a.stats.shield and not b.stats.charge)

for _,mode in {"dead","roll","high","below","full","active","far"} do
    local d = driver(0,0)
    if mode=="dead" then d.stats.life=0
    elseif mode=="roll" then d.roll={}
    elseif mode=="high" then d.car.Position.Y=12
    elseif mode=="below" then d.car.Position.Y=1.2
    elseif mode=="full" then d.stats.charge=true
    elseif mode=="active" then d.stats.boostEnd=1
    elseif mode=="far" then d.car.Position.X=7.1 end
    local pad = supply.new()[1]
    assert(not supply.collect(pad,{d},0) and pad.ready==0,mode)
end

-- Shield applies after armor, survives an absorbed hit and never negates the
-- physical collision event. Lethal overflow keeps exactly one kill credit.
local first,second,pair = combat.car(),combat.car(),{}
shield(first,0)
shield(second,0)
hit = combat.contact(pair,1,true,first,second,80,1,1)
assert(hit.a==0 and hit.b==0 and first.shield==10 and second.shield==10)
assert(not combat.contact(pair,2,true,first,second,80,1,1) and first.shield==10)
first.life,first.charge = 4,true
hit = combat.contact({},3,true,first,second,80,0,1)
assert(hit.a==4 and hit.blockA==10 and not first.charge and second.kills==1 and second.life==200)
assert(combat.message(hit,"A","B"):find("−4  BLINDAGEM −10"))
assert(not combat.contact({},4,true,first,second,80,0,1) and second.kills==1)
local upgraded = combat.car({front=4,rear=6,side=2})
shield(upgraded,0)
assert(supply.damage(upgraded,combat.damage(80,1,upgraded.armor),2)==0 and upgraded.shield==12)
assert(supply.damage(upgraded,8,10)==8 and not upgraded.shield)

local source,victim = driver(0,0),driver(0,0)
shield(victim.stats,0)
assert(pressure.step(victim,source,0)==0)
local loss,blocked = pressure.step(victim,source,0.75)
assert(loss==0 and blocked==4 and victim.stats.shield==16)
local state = {attacker=source}
loss,blocked = roll.land(state,victim.stats,1)
assert(loss==0 and blocked==6 and victim.stats.shield==10)
assert(roll.land(state,victim.stats,1.1)==0 and victim.stats.shield==10)
assert(pressure.step(victim,source,10)==4 and not victim.stats.shield)
assert(rules.intent(drive.axis,1,2,2,1,0,false,"nitro"))
assert(not rules.intent(drive.axis,0,2,2,1,0,false,"nitro"))
assert(not rules.intent(drive.axis,1,2,1,1,0,false,"nitro"))

for _,hz in {30,60,120} do
    local speed = 0
    local s = combat.car()
    s.charge = true
    assert(supply.fire(s,0,true,false,0,false,0))
    for i=0,2*hz-1 do
        supply.expire(s,i/hz)
        assert(s.boostEnd and not supply.fire(s,i/hz,true,false,0,false,speed))
        speed = drive.corner(speed,0,0,0,false,1/hz,s.boostEnd)
    end
    assert(speed==132)
    supply.expire(s,2)
    assert(not s.boostEnd and drive.step(speed,1,false,1/hz)<speed)
    for i=1,hz do speed=drive.step(speed,1,false,1/hz) end
    assert(speed==96)
    assert(drive.step(70,1,true,1/hz,true)<70 and drive.step(70,-1,false,1/hz,true)<70)
end
local fx = require("../src/client/SupplyEffects")
local guard,trails = {},{}
for i,p in fx.corners do
    assert(math.abs(p[1])>3.4 or math.abs(p[2])>5.5,"guard hidden in shell")
    guard[i] = {}
end
for i=1,2 do
    trails[i]={clears=0,Clear=function(self) self.clears+=1 end}
end
for _,status in {{20,20},{1,1},{0,0},{}} do
    fx.apply(guard,trails,status[1],status[2])
    for _,beam in guard do assert(beam.Enabled==((status[1] or 0)>0)) end
    for _,trail in trails do assert(trail.Enabled==((status[2] or 0)>0)) end
end
assert(trails[1].clears==1 and trails[2].clears==1)
print("T07: contention, charges, turbo, absorption, renewal, expiry, authority and reset OK")
