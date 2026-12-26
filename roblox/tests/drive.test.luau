local drive = require("../src/shared/Drive")
assert(drive.step(0, 0, false, 1) == 0)
assert(drive.step(0, 1, false, 1) == 42)
assert(drive.step(75, 1, false, 1) == 96)
assert(drive.step(60, -1, false, 0.5) == 27.5)
assert(drive.step(0, -1, false, 1) == -28)
assert(drive.step(60, 1, true, 1) == 0)
assert(drive.step(-5, 0, false, 1) == 0)
print("Drive: 7 OK")
assert(drive.turn(0, 1) == 0)
assert(drive.turn(40, 1) < 0 and drive.turn(40, -1) > 0)
assert(drive.turn(-20, 1) > 0)
assert(drive.axis(-1) and drive.axis(0) and drive.axis(1))
assert(not drive.axis(2) and not drive.axis(0/0) and not drive.axis("1"))
print("Steering and input: 5 OK")
for _, hz in {30, 60, 120} do
    local speed, distance = 0, 0
    for _ = 1, hz * 3 do
        speed = drive.step(speed, 1, false, 1 / hz)
        distance += speed / hz
    end
    assert(speed == 96)
    assert(distance > 177 and distance < 181)
    for _ = 1, hz do
        speed = drive.step(speed, 0, true, 1 / hz)
    end
    assert(speed == 0)
end
print("T01 acceleration and braking: 6 OK")
