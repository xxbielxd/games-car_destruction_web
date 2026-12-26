local Push = {}

-- Put both assemblies on the same solver just before contact. A short
-- release delay avoids handing the wheel back on the first separating frame.
function Push.near(gap, closing, touching, height, drivingIn)
    if height >= 2.4 then return false end
    if touching then return true end
    if drivingIn and closing >= -0.5 and gap <= 2 then return true end
    return closing > 0.5 and gap <= math.min(14,0.8 + 0.13*closing)
end

-- Only effort directed into the contact patch can break the other tyres' grip.
function Push.effort(gas, steer, brake, front, side, speed, grounded)
    if brake or not grounded then return 0 end
    local turn = math.clamp(speed / 22, -1, 1) * steer * side * 0.42
    return math.clamp(gas * front + turn, 0, 1)
end

function Push.load(pair, dt, gap, closing, effortA, effortB, massA, massB)
    local net = (effortA * massA - effortB * massB) * 2 / (massA + massB)
    if gap > 0.22 or closing < -2 or math.abs(net) < 0.08 then
        pair.load = 0
    else
        local last = pair.load or 0
        if last * net < 0 then last = 0 end
        pair.load = math.sign(net) * math.min(1, math.abs(net), math.abs(last) + dt * 6)
    end
    return pair.load
end

-- Keep the collision solver responsible for moving both cars. Reduce only
-- lateral scrub while under pressure, so reversing and steering still work.
function Push.lateral(before, after, load, brake, dt)
    if load <= 0 then return after end
    local rate = if brake then 3.8 else 0.85
    local sliding = before * math.exp(-rate * dt)
    if math.abs(sliding) <= math.abs(after) then return after end
    return after + (sliding - after) * math.sqrt(load)
end

return Push
