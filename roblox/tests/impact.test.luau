local impact = require("../src/shared/Impact")
assert(impact.offset(0, 5.5, 3.3) == 0)
local corner = impact.offset(5, 5.5, 3.3)
assert(corner > 0.5 and impact.offset(-5, 5.5, 3.3) == -corner)
local side, spin, strength = impact.response(80, 40, 0.5, corner)
local slow, opposite = impact.response(30, 15, 0.5, -corner)
assert(side > slow and spin > 0 and opposite < 0)
local rebound, straight = impact.response(160, 0, 0.5, 0)
assert(rebound > 0 and rebound <= 18 and straight == 0)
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
