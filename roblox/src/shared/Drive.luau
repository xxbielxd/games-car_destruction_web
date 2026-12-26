local Drive = {}

function Drive.step(speed, throttle, brake, dt)
    local target = if brake then 0 elseif throttle < 0 then 28 * throttle else 80 * throttle
    local rate = if brake then 95 elseif throttle == 0 then 18 elseif speed * throttle < 0 then 65 else 34
    return speed + math.clamp(target - speed, -rate * dt, rate * dt)
end

return Drive
