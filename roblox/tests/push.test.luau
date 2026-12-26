local push = require("../src/shared/Push")
local brain = require("../src/shared/BotBrain")
local combat = require("../src/shared/Combat")
local drive = require("../src/shared/Drive")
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
assert(probe.controls({key="P"},1) == 1 and probe.controls({key="P"},3) == -1)
local gas, brake = probe.controls({key="P"},4)
assert(gas == 0 and brake)
assert(probe.allowed("H") and probe.speed("H") == 0)
for _, key in {"J","K","L"} do
    assert(probe.allowed("slow"..key) and probe.speed("slow"..key) < probe.speed(key))
end
