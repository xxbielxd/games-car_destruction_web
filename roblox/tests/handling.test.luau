local d = require("../src/shared/Drive")
local function close(a,b)
    assert(math.abs(a-b) < 0.00001)
end

local first = d.steering(0,1,1/60)
assert(first > 0 and first < 0.2)
assert(d.steering(first,-1,1/60) < 0)
assert(d.steering(1,0,0.15) < 0.1)
assert(d.turn(40,1) == -d.turn(40,-1))
assert(math.abs(d.turn(80,1)) < math.abs(d.turn(40,1)))
assert(math.abs(d.turn(40,1)) < 1)
assert(d.grip(10,false,0.1,40) > 0 and d.grip(10,false,0.1,40) < 5)
assert(d.grip(10,true,0.1,40) > d.grip(10,false,0.1,40))
local crossing = d.follow(math.rad(179),math.rad(-179),0.1)
assert(crossing > math.rad(179) and crossing < math.rad(181))

for _, hz in {30,60,120} do
    local wheel, camera, slip = 0, 0, 10
    local angle = 0
    for i = 1, hz do
        wheel = d.steering(wheel, if i <= hz/10 then 1 else 0, 1/hz)
        angle += d.turn(40,wheel)/hz
        camera = d.follow(camera,1,1/hz)
        slip = d.grip(slip,false,1/hz,40)
    end
    close(camera,d.follow(0,1,1))
    close(slip,d.grip(10,false,1,40))
    assert(math.deg(-angle) > 3 and math.deg(-angle) < 5)
    print(hz, "Hz / 100 ms tap (degrees)", math.deg(-angle))
end
print("Handling: OK")
