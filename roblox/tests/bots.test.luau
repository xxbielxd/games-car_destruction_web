local brain = require("../src/shared/BotBrain")
local combat = require("../src/shared/Combat")
local drive = require("../src/shared/Drive")
for _, hz in {30,60,120} do
    for index = 1,2 do
        local bot = brain.new(index)
        assert(brain.target(bot,100,10,0) == 1)
        assert(brain.target(bot,100,10,4) == 2)
        assert(brain.target(bot,10,nil,5) == 1)
        local speed, distance = 0, 0
        for _ = 1,hz*2 do
            local gas, steer, brake = brain.controls(bot,1/hz,0,speed,150-distance)
            assert(steer == 0 and not brake)
            speed = drive.step(speed,gas,brake,1/hz)
            distance += speed/hz
        end
        assert(speed > 70 and distance > 70)
        local _, right, brake = brain.controls(bot,1/hz,2,speed,40)
        assert(right == 1 and brake)
        local _, left = brain.controls(bot,1/hz,-1,30,40)
        assert(left == -1)
        for _ = 1,hz do brain.controls(bot,1/hz,0,0,30) end
        assert(brain.controls(bot,1/hz,0,0,30) == -1)
        for _ = 1,hz*2 do brain.controls(bot,1/hz,0,20,30) end
        assert(brain.controls(bot,1/hz,0,20,30) > 0)
    end
end

local player, blue, red = combat.car(), combat.car(), combat.car()
local p1,p2,p3 = {},{},{}
assert(combat.contact(p1,1,true,player,blue,80,1,0))
assert(combat.contact(p2,1,true,player,red,80,0,1))
assert(combat.contact(p3,1,true,blue,red,80,1,1))
assert(not combat.contact(p3,3,true,blue,red,80,1,1))
assert(player.life == 160 and blue.life == 160 and red.life == 180)
print("Bots: pursuit, steering, recovery and three contact pairs OK")

-- A moving car can orbit a stationary opponent without detecting a stall.
for _, hz in {30,60,120} do
    local bot = brain.new(1)
    for _ = 1,hz do brain.controls(bot,1/hz,math.pi/2,24,26) end
    local gas, steering = brain.controls(bot,1/hz,1,-16,29)
    assert(gas == -1 and steering < 0)
    brain.controls(bot,1/hz,0,-18,32)
    assert(brain.controls(bot,1/hz,0,-18,32) > 0)
end
print("Bots: orbit recovery OK")

for _, hz in {30,60,120} do
    for index = 1,2 do
        local bot = brain.new(index)
        brain.engage(bot,1,1)
        for _ = 1,hz/4 do
            local gas, steer = brain.controls(bot,1/hz,0,0,11)
            assert(gas == 0 and steer == 0, "no immediate reverse after head-on collision")
        end
        for _ = 1,hz/2 do brain.controls(bot,1/hz,0,0,11) end
        assert(brain.controls(bot,1/hz,0,0,11) == -1)
        brain.engage(bot,1,0)
        assert(brain.controls(bot,1/hz,0,0,9) == 1)
    end
end
