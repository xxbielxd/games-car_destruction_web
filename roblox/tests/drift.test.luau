local drive = require("../src/shared/Drive")

-- Rotate the velocity into the next body frame after each steering step.
local function maneuver(speed, hz, steer, handbrake)
    local dt, side, wheel, peak = 1/hz, 0, 0, 0
    for i = 1, hz do
        local turning = i <= hz/2
        wheel = drive.steering(wheel, if turning then steer else 0, dt)
        local yaw
        speed, side, yaw = drive.corner(speed, side, 0, wheel, handbrake and turning, dt)
        local a = yaw * dt
        speed, side = speed*math.cos(a) - side*math.sin(a), side*math.cos(a) + speed*math.sin(a)
        if math.abs(side) > math.abs(peak) then peak = side end
    end
    return math.abs(peak), side, speed, peak
end

for _, hz in {30,60,120} do
    local low = maneuver(20,hz,1,true)
    local medium = maneuver(50,hz,1,true)
    local fast, recovered, forward, signed = maneuver(85,hz,1,true)
    local normal = maneuver(85,hz,1,false)
    local left, _, _, opposite = maneuver(85,hz,-1,true)
    assert(low < 2 and medium > low and fast > medium)
    assert(normal > maneuver(40,hz,1,false) and fast > normal*2)
    assert(fast == left and signed == -opposite)
    assert(not drive.sliding(forward,recovered) and math.abs(recovered) < fast*0.15)
    assert(drive.sliding(85,fast) and not drive.sliding(20,low))
    local straight, _, stopped = maneuver(96,hz,0,true)
    assert(straight == 0 and stopped < 40)
    assert(drive.corner(-20,0,1,1,true,1) == 0)
    print(hz, "Hz / peak lateral 20, 50, 85 / normal / recovered",low,medium,fast,normal,recovered)
end
