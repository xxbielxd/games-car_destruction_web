local push = require("../src/shared/Push")
local brain = require("../src/shared/BotBrain")
local combat = require("../src/shared/Combat")
local drive = require("../src/shared/Drive")
assert(push.near(1,10,false,0) and push.near(0.4,-4,true,0))
assert(not push.near(1.8,0,false,0) and not push.near(0.25,-2,false,0))
assert(not push.near(14.5,195,false,0) and not push.near(0.05,100,true,3))
assert(push.near(1.8,0,false,0,true) and not push.near(1.8,-3,false,0,true))
assert(push.near(1.8,8,false,0,false) and not push.near(1.8,0,false,0,false))
assert(push.effort(1,0,false,1,0,0,true) == 1)
assert(push.effort(-1,0,false,1,0,0,true) == 0)
assert(push.effort(1,0,true,1,0,0,true) == 0)
assert(push.effort(1,0,false,1,0,0,false) == 0)
assert(push.effort(1,1,false,0,1,30,true) > 0)
assert(push.load({},1,0,0,1,1,1,1) == 0)
assert(push.load({},1,0,0,1,1,1,2) < 0)
for _, hz in {30,60,120} do
    local dt = 1/hz
    local pair, a, b = {}, combat.car(), combat.car()
    local hits, speed, distance = 0, 0, 0
    for i = 1, hz*2 do
        if combat.contact(pair,i*dt,true,a,b,20,1,0) then hits += 1 end
        local load = push.load(pair,dt,0,0,1,0,1,1)
        local lateral = push.lateral(speed,drive.grip(speed,false,dt,0),load,false,dt)
        -- Equal masses sharing normal velocity through a sustained contact.
        speed = (lateral + drive.step(speed,1,false,dt))/2
        distance += speed*dt
    end
    assert(distance > 28 and hits == 1 and pair.load == 1)
    assert(push.load(pair,dt,0,0,0,0,1,1) == 0)
    assert(push.load(pair,dt,0.3,0,1,0,1,1) == 0)
    assert(push.load(pair,dt,0,-5,1,0,1,1) == 0)
    assert(push.lateral(-10,-9,0,false,dt) == -9)
    assert(push.lateral(10,8,1,true,dt) < push.lateral(10,8,1,false,dt))
    local bot = brain.new(1)
    brain.engage(bot,1,0)
    assert(brain.controls(bot,dt,0,0,9) == 1)
    for _ = 1,hz do brain.controls(bot,dt,0,0,9) end
    assert(brain.controls(bot,0.1,0,0,9) < 0)
    brain.engage(bot,0,1)
    assert(brain.controls(bot,dt,0,0,9) < 0)
end
print("Push: sustained contact, brake, release, bots and single damage OK")
local probe = require("../src/server/CombatProbe")
assert(probe.allowed("P") and not probe.allowed(nil) and not probe.allowed("new"))
local controls = require("../src/shared/TrialInput")
assert(controls("P",1) == 1 and controls("P",3) == -1)
local gas, brake = controls("P",4)
assert(gas == 0 and brake)
assert(probe.allowed("localH") and probe.speed("localH") == 0)
assert(probe.allowed("duel") and probe.speed("duel") == 42)
local gasIn, brakeIn, turnIn = controls("duel",0.5)
local gasOut, brakeOut, turnOut = controls("duel",1.1)
assert(gasIn > 0 and not brakeIn and turnIn > 0)
assert(gasOut == 0 and brakeOut and turnOut < 0)
assert(controls("V",0) == 0 and controls("V",1) == 1 and controls("V",3.8) == -1)
local stopped, hold = controls("V",4.6)
assert(stopped == 0 and hold)
for _, hz in {30,60,120} do
    local test = {start=0}
    assert(probe.localTime(test,0.1,false,0) == nil)
    for i=0,hz*5 do
        local t = i/hz
        local input, brakeLocal = controls("localH",t)
        local reference, brakeServer = controls("P",t)
        assert(reference == input and brakeLocal == brakeServer)
        local localDrive = t < 0.2 or t > 3.4
        assert(math.abs(probe.localTime(test,0.5+t,localDrive,input)-t)<1e-6)
    end
    assert(test.reversed and test.serverContact and test.returned and not test.invalid)
end
local timeout = {start=0}
assert(probe.localTime(timeout,2,false,0) == 4.3 and timeout.invalid)

local function measured(key,hits,stuck)
    local result
    local test = {key=key, start=0, z=110, pushed=2.1, hits=hits, reversed=true,
        serverContact=true, launched=0.2}
    local session = {
        probe=test, pairs={{touching=stuck}}, player={gas=0,load=0},
        bots={{load=0,car={Position={X=15,Z=75},AssemblyLinearVelocity={Magnitude=0}}}},
        car={GetAttribute=function() return true end, SetAttribute=function(_,attr,value)
            if attr == "Test" then result=value end
        end},
    }
    probe.measure(session,5,0.02)
    return result
end
for _, key in {"P","duel","localH"} do
    assert(measured(key,1,false):find("OK"))
    assert(measured(key,1,true):find("FALHA"))
    assert(measured(key,2,false):find("FALHA"))
end
assert(measured("localH",0,false):find("FALHA"))
assert(probe.allowed("H") and probe.speed("H") == 0)
for _, key in {"J","K","L"} do
    assert(probe.allowed("slow"..key) and probe.speed("slow"..key) < probe.speed(key))
end
