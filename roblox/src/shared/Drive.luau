local Drive = {}

function Drive.step(speed, throttle, brake, dt, boost)
    if boost and not brake and throttle >= 0 and speed >= -3 then
        return speed + math.clamp(132-speed,-42*dt,85*dt)
    end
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

-- Blend from parking speed to a fast corner without a sudden grip change.
local function speedFactor(speed)
    local x = math.clamp((speed - 12) / 72, 0, 1)
    return x*x*(3 - 2*x)
end

function Drive.grip(lateral, brake, dt, speed)
    local fast = speedFactor(speed)
    local rate = 11 / (1 + fast * (if brake then 10 else 1.25))
    return lateral * math.exp(-rate * dt)
end

function Drive.corner(speed, lateral, gas, wheel, brake, dt, boost)
    local fast = speedFactor(speed)
    -- With the rear sliding, preserve momentum instead of stopping all four wheels.
    local pull = if brake then math.min(1, math.abs(wheel)*2) * math.sqrt(fast) else 0
    local nextSpeed = Drive.step(speed, gas, brake, dt, boost)
    if pull > 0 then
        local rolling = math.max(0, speed - (if gas > 0 then 15 else 30) * dt)
        nextSpeed += (rolling - nextSpeed) * pull
    end
    local yaw = Drive.turn(nextSpeed, wheel) - wheel * pull * 0.95
    return nextSpeed, Drive.grip(lateral, brake, dt, speed), yaw
end

function Drive.sliding(speed, lateral)
    return speed > 12 and math.abs(lateral) > math.max(5, speed * 0.15)
end

function Drive.follow(current, target, dt)
    local delta = (target - current + math.pi) % (2 * math.pi) - math.pi
    return current + delta * (1 - math.exp(-6.5 * dt))
end

function Drive.axis(value)
    return value == 1 or value == 0 or value == -1
end

return Drive
