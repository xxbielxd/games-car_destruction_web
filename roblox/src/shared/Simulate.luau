local drive = require(script.Parent.Drive)

return function(car, wheel, gas, steer, brake, dt)
    local forward = car.CFrame.LookVector * Vector3.new(1,0,1)
    if forward.Magnitude < 0.1 then return 0 end
    forward = forward.Unit
    local right = forward:Cross(Vector3.yAxis)
    local velocity = car.AssemblyLinearVelocity
    wheel = drive.steering(wheel, steer, dt)
    local speed = drive.step(velocity:Dot(forward), gas, brake, dt)
    local lateral = drive.grip(velocity:Dot(right), brake, dt)
    car.AssemblyLinearVelocity = forward * speed + right * lateral + Vector3.yAxis * velocity.Y
    car.AssemblyAngularVelocity = Vector3.yAxis * drive.turn(speed, wheel)
    return wheel
end
