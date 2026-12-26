local tune = require("../experiment/Tune")
local defaults = require("../experiment/Raycer/DefaultConfig")
local drive = require("../src/shared/Drive")

for key in tune do
    assert(defaults[key] ~= nil, "Unknown Raycer key: " .. key)
end
assert(tune.MAX_SPEED == drive.step(0,1,false,10))
assert(tune.REVERSE_SPEED == -drive.step(0,-1,false,10))
assert(tune.ACCELERATION == drive.step(0,1,false,1))
assert(tune.COAST_DECELERATION == 80 - drive.step(80,0,false,1))
assert(tune.BRAKE_DECELERATION == (80 - drive.step(80,0,true,0.5))*2)
assert(tune.HIGH_SPEED_STEER_ANGLE > 0 and tune.HIGH_SPEED_STEER_ANGLE < tune.STEER_ANGLE)
assert(defaults.ENGINE_SOUND_ID == "")
print("Raycer: comparable tuning OK")
