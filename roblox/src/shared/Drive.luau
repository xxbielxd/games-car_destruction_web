local Drive = {}

function Drive.step(speed, throttle, brake, dt)
    local target = if brake then 0 elseif throttle < 0 then 28 * throttle else 96 * throttle
    local rate = if brake then 100 elseif throttle == 0 then 18 elseif speed * throttle < 0 then 65 else 42
    return speed + math.clamp(target - speed, -rate * dt, rate * dt)
end

function Drive.turn(speed, steer)
    -- Bicycle model with a seven-stud wheelbase and smaller angles at speed.
    local angle = math.rad(24) / (1 + (speed / 31)^2)
    return -speed * math.tan(angle * steer) / 7
end

function Drive.steering(current, target, dt)
    -- Respond on the first physics step, unwind quicker than we turn in.
    local rate = if target == 0 then 16 elseif target * current < 0 then 19 else 9
    return target + (current - target) * math.exp(-rate * dt)
end

function Drive.grip(lateral, brake, dt)
    return lateral * math.exp(-(if brake then 4.5 else 11) * dt)
end

function Drive.follow(current, target, dt)
    local delta = (target - current + math.pi) % (2 * math.pi) - math.pi
    return current + delta * (1 - math.exp(-6.5 * dt))
end

function Drive.axis(value)
    return value == 1 or value == 0 or value == -1
end

return Drive
