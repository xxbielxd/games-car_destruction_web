local Drive = {}

function Drive.step(speed, throttle, brake, dt)
    local target = if brake then 0 elseif throttle < 0 then 28 * throttle else 80 * throttle
    local rate = if brake then 95 elseif throttle == 0 then 18 elseif speed * throttle < 0 then 65 else 34
    return speed + math.clamp(target - speed, -rate * dt, rate * dt)
end

function Drive.turn(speed, steer)
    return -steer * math.clamp(speed / 18, -1, 1) * (2.15 - math.min(math.abs(speed), 80) / 100)
end

function Drive.axis(value)
    return value == 1 or value == 0 or value == -1
end

return Drive
