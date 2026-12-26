local impact = require("../src/shared/Impact")
assert(impact.offset(0, 5.5, 3.3) == 0)
local corner = impact.offset(5, 5.5, 3.3)
assert(corner > 0.5 and impact.offset(-5, 5.5, 3.3) == -corner)
local side, spin, strength = impact.response(80, 40, 0.5, corner)
local slow, opposite = impact.response(30, 15, 0.5, -corner)
assert(side > slow and spin > 0 and opposite < 0)
local rebound, straight = impact.response(160, 0, 0.5, 0)
assert(rebound == 0 and straight == 0, "equal head-on cars must not be ejected")
for _, speed in {10,40,80,160,192} do
    for _, share in {0.25,0.5,0.75} do
        local received = impact.response(speed,17,share,0)
        assert(received == 17)
        local glance = impact.response(speed,17,share,0.8)
        assert(glance >= 17 and glance <= 19)
        local other = impact.response(speed,-17,1-share,-0.8)
        assert(math.abs((glance-17)*(1-share) - (other+17)*share) < 1e-6)
    end
end
assert(impact.delta(side + 2, side) == 0)
assert(impact.delta(0, side) == side and impact.delta(-150, side) == 95)
assert(impact.response(80, 40, 0.25, corner) < side)
for _, hz in {30,60,120} do
    local turn, previous = 0, 1
    for i = 0, hz do
        local slip, yaw = impact.recover(i/hz, strength, spin)
        assert(slip >= 0 and slip <= previous)
        previous = slip
        turn += yaw / hz
        if i == hz then assert(slip == 0 and yaw == 0) end
    end
    assert(math.abs(turn - spin * (0.22 + 0.52 * strength) / 3) < 0.06)
end
print("Impact: offset, mass, separation and recovery OK")
local car = {AssemblyMass = 2, AssemblyLinearVelocity = {Dot = function() return 5 end}}
function car:ApplyImpulse(value) self.force = value end
impact.apply(car, 1, 15, spin, strength)
assert(car.force == 20)
local slip, yaw = impact.step(car, 1/60)
assert(slip == strength and yaw == spin)
impact.clear(car)
assert(impact.step(car, 1/60) == 0)
impact.apply(car, 1, 15, spin, strength)
for _ = 1, 60 do impact.step(car, 1/60) end
assert(impact.step(car, 1/60) == 0)
print("Impact: impulse and reset OK")

local probe = require("../src/server/CombatProbe")
for _, key in {"X","Z"} do
    assert(probe.allowed(key) and probe.allowed("slow"..key))
    assert(probe.speed(key) == 75 and probe.speed("slow"..key) == 35)
end
local targetA = impact.response(60,-23,0.25,0,0.7)
local targetB = impact.response(60,23,0.75,0.7,0.7)
assert(math.abs(3 * (targetA + 23) - (targetB - 23)) < 1e-6)

for _, hz in {30,60,120} do
    local peak, elapsed, rebound = 0, 0, false
    for frame=0,hz do
        local t = frame/hz
        local pulse = impact.pulse(t)
        if frame == 0 or frame == hz then assert(pulse == 0) end
        if pulse > peak then peak,elapsed = pulse,t end
        if pulse < -0.08 then rebound = true end
    end
    assert(peak > 0.95 and peak < 1.05 and elapsed >= 0.06 and elapsed < 0.12 and rebound)
end
assert(impact.tilt(20,0.15) == 0 and impact.tilt(40,0) == 0)
assert(impact.tilt(32,0.15) < impact.tilt(41,0.15) and impact.tilt(41,0.15) > 0.2)
assert(impact.tilt(42,1) == 0)

for _, side in {-1,1} do
    for _, hz in {30,60,120} do
        for i=1,hz do
            local tilt, lift = impact.axles(40,i/hz,side)
            local struck = lift + 2.86*side*math.sin(tilt) + 1.18*(1-math.cos(tilt))
            local opposite = struck - 5.72*side*math.sin(tilt)
            if i/hz < 0.68 then
                assert(struck > 0, "the wheels at the struck door must rise first")
            else
                assert(lift == 0 and struck == 0)
            end
            assert(math.abs(opposite) < 1e-6)
        end
    end
end
