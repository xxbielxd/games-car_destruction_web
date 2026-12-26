local Combat = {maxLife = 200}
local supplies = if script then require(script.Parent.Supplies) else require("./Supplies")

-- Resistance divides the raw damage. Only the server chooses a car's profile.
local standard = table.freeze({front = 3, rear = 5, side = 1})
local names = {front = "FRENTE", rear = "TRASEIRA", side = "LATERAL"}

function Combat.zone(facing)
    return if facing > 0.7 then "front" elseif facing < -0.7 then "rear" else "side"
end

function Combat.damage(closing, facing, armor)
    if closing < 10 then return 0 end
    local base = 15 / (armor or standard)[Combat.zone(facing)]
    return math.round(base * math.min(closing / 40, 2))
end

function Combat.lossText(damage,blocked)
    local hp = if damage>0 then "−"..damage else ""
    if not blocked or blocked<=0 then return hp end
    return hp..(if damage>0 then "  " else "").."BLINDAGEM −"..blocked
end

function Combat.message(hit, first, second)
    local function side(name,zone,damage,blocked)
        return string.format("%s  %s %s",name,names[zone],Combat.lossText(damage,blocked))
    end
    return side(first,hit.zoneA,hit.a,hit.blockA).."    •    "..side(second,hit.zoneB,hit.b,hit.blockB)
end

-- A replicated collision can report reduced velocity before the hull reaches
-- the contact tolerance. Keep the last plausible approach for up to 120 ms.
function Combat.approach(pair, now, gap, closing, touching)
    local sample = pair.approach
    if sample and (now - sample.at > 0.12 or gap > sample.gap + 0.4) then
        sample = nil
    end
    if sample and closing < sample.speed - (now - sample.at)*110 - 2 then
        closing = sample.speed
    elseif closing >= 10 and gap <= closing * 0.12 + 0.12 then
        sample = {speed = closing, at = now, gap = gap}
    else
        sample = nil
    end
    pair.approach = if touching then nil else sample
    return closing
end

function Combat.car(profile)
    local armor = standard
    if profile then
        local front, rear, side = profile.front, profile.rear, profile.side
        assert(type(front) == "number" and type(rear) == "number" and type(side) == "number"
            and side >= 1 and side < front and front < rear and rear < math.huge, "invalid armor")
        armor = table.freeze({front = front, rear = rear, side = side})
    end
    return {life = Combat.maxLife, kills = 0, armor = armor}
end

-- Keep one contact latch per pair, including gentle touches and blocked retries.
function Combat.contact(pair, now, touching, a, b, closing, faceA, faceB)
    local entered = touching and not pair.touching
    pair.touching = touching
    if not entered or a.life <= 0 or b.life <= 0 then return nil end
    if pair.last and now - pair.last < 0.5 then return nil end
    local da = Combat.damage(closing, faceA, a.armor)
    local db = Combat.damage(closing, faceB, b.armor)
    if da + db == 0 then return nil end
    pair.last = now
    local paidA,blockedA = supplies.damage(a,da,now)
    local paidB,blockedB = supplies.damage(b,db,now)
    if a.life == 0 then b.kills += 1 end
    if b.life == 0 then a.kills += 1 end
    return {a = paidA, b = paidB, blockA=blockedA, blockB=blockedB, zoneA = Combat.zone(faceA), zoneB = Combat.zone(faceB),
        draw = a.life == 0 and b.life == 0}
end

return Combat
