local push = require(script.Parent.Push)
local impact = require(script.Parent.Impact)
local drive = require(script.Parent.Drive)

return function(car, wheel, gas, steer, brake, dt)
    if car:GetAttribute("Rolling") then impact.clear(car) return 0 end
    local forward = car.CFrame.LookVector * Vector3.new(1,0,1)
    if forward.Magnitude < 0.1 then return 0 end
    forward = forward.Unit
    local right = forward:Cross(Vector3.yAxis)
    local velocity = car.AssemblyLinearVelocity
    wheel = drive.steering(wheel, steer, dt)
    local speed, lateral, yaw = drive.corner(
        velocity:Dot(forward), velocity:Dot(right), gas, wheel, brake, dt
    )
    local slip, spin = impact.step(car, dt)
    if slip > 0 then
        -- Reduce tyre correction briefly while retaining steering input.
        lateral += (velocity:Dot(right) - lateral) * slip
        speed += (velocity:Dot(forward) - speed) * slip * 0.7
        yaw = yaw * (1 - 0.65 * slip) + spin
    end
    lateral = push.lateral(velocity:Dot(right), lateral, car:GetAttribute("PushLoad") or 0, brake, dt)
    car.AssemblyLinearVelocity = forward * speed + right * lateral + Vector3.yAxis * velocity.Y
    car.AssemblyAngularVelocity = Vector3.yAxis * yaw
    return wheel
end
