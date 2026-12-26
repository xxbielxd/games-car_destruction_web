local push = require(script.Parent.Push)
local impact = require(script.Parent.Impact)
local drive = require(script.Parent.Drive)
local yard = require(script.Parent.Yard)

return function(car, wheel, gas, steer, brake, dt)
    if car:GetAttribute("Rolling") then impact.clear(car) return 0 end
    local forward = car.CFrame.LookVector * Vector3.new(1,0,1)
    if forward.Magnitude < 0.1 then return 0 end
    forward = forward.Unit
    local right = forward:Cross(Vector3.yAxis)
    local velocity = car.AssemblyLinearVelocity
    local supported = yard.grounded(car)
    wheel = drive.steering(wheel, steer, dt)
    local speed, lateral, yaw = drive.corner(
        velocity:Dot(forward), velocity:Dot(right), gas, wheel, brake, dt, car:GetAttribute("NitroLeft")
    )
    local slip, spin = impact.step(car, dt)
    if slip > 0 then
        -- Reduce tyre correction briefly while retaining steering input.
        lateral += (velocity:Dot(right) - lateral) * slip
        speed += (velocity:Dot(forward) - speed) * slip * 0.7
        yaw = yaw * (1 - 0.65 * slip) + spin
    end
    lateral = push.lateral(velocity:Dot(right), lateral, car:GetAttribute("PushLoad") or 0, brake, dt)
    -- Keep ballistic motion beyond a crest. Tyres cannot turn or accelerate
    -- the car in free flight. Roblox resolves the actual wedge contacts.
    local up = if supported then yard.normal(car.Position) else Vector3.yAxis
    local errorAxis = car.CFrame.UpVector:Cross(up)
    local pitch = errorAxis * math.min(if supported then 18 else 5,1/dt)
    if supported then
        local motion = forward * speed + right * lateral
        local vertical = velocity.Y
        if up.Y < 0.9999 and car.Position.Y-yard.ground(car.Position) < 1.4 then
            -- Offset the downhill component of gravity on the contact plane.
            local tangent = -motion:Dot(up)/up.Y
            vertical = math.max(vertical,tangent + workspace.Gravity*dt*0.5)
        end
        car.AssemblyLinearVelocity = motion + Vector3.yAxis * vertical
    end
    car.AssemblyAngularVelocity = pitch + Vector3.yAxis * (if supported then yaw else 0)
    return wheel
end
