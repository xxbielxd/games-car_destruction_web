local Impact = {}

-- The centre of the overlap projected on the tangent approximates the
-- contact patch. A centred hit has no lever arm.
function Impact.offset(distance, radius, otherRadius)
    local low = math.max(-radius, distance - otherRadius)
    local high = math.min(radius, distance + otherRadius)
    return math.clamp((low + high) / (2 * radius), -1, 1)
end

-- Speeds are measured along the outward normal of the receiving car.
-- Only restore missing separation, since Roblox may have resolved the hit.
function Impact.response(closing, centre, share, offset, eccentricity)
    local strength = math.clamp((closing - 8) / 80, 0, 1)
    -- A centred impact absorbs the normal approach. Allow a small release
    -- at a corner, shared by mass and fading at higher closing speeds.
    local release = (eccentricity or math.abs(offset)) * closing * 0.1 / (1 + (closing / 40)^2)
    local target = centre + release * share
    local spin = math.clamp(offset * strength * share * 9, -3.6, 3.6)
    return target, spin, strength
end

function Impact.delta(current, target)
    return math.clamp(target - current, 0, 95)
end

function Impact.recover(age, strength, spin)
    local duration = 0.22 + 0.52 * strength
    local remaining = math.max(0, 1 - age / duration)
    return remaining * strength, spin * remaining * remaining
end

-- A short suspension compression followed by a much smaller rebound.
function Impact.pulse(age)
    if age <= 0 or age >= 0.85 then return 0 end
    return 1.69 * math.sin(16*age) * math.exp(-6*age)
end

function Impact.tilt(severity, age)
    if age <= 0 or age >= 0.68 then return 0 end
    local amount = math.clamp((severity-26)/17,0,1)
    local phase = math.pi * (age / 0.68)^0.72
    return math.rad(21) * amount^2 * math.sin(phase)^2
end

function Impact.axles(severity, age, side)
    -- The normal points to the striker. Lift that side and pivot on the far tyre.
    local tilt = math.sign(side) * Impact.tilt(severity,age)
    local rise = 2.86*math.abs(math.sin(tilt)) + 1.18*(math.cos(tilt)-1)
    return tilt, rise
end

local active = setmetatable({}, {__mode = "k"})

function Impact.clear(car)
    active[car] = nil
end

function Impact.apply(car, outward, target, spin, strength)
    if car.Anchored then return end
    local delta = Impact.delta(car.AssemblyLinearVelocity:Dot(outward), target)
    car:ApplyImpulse(outward * (delta * car.AssemblyMass))
    active[car] = {age = 0, spin = spin, strength = strength}
end

function Impact.step(car, dt)
    local state = active[car]
    if not state then return 0, 0 end
    local slip, yaw = Impact.recover(state.age, state.strength, state.spin)
    state.age += dt
    if slip == 0 then Impact.clear(car) end
    return slip, yaw
end

return Impact
