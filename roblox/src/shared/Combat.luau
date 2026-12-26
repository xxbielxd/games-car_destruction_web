local Combat = {maxLife = 200}

function Combat.damage(closing, facing)
    if closing < 10 then return 0 end
    local base = if facing > 0.7 then 5 else 15
    return math.round(base * math.min(closing / 40, 2))
end

function Combat.car()
    return {life = Combat.maxLife, kills = 0}
end

-- Keep one contact latch per pair, including gentle touches and blocked retries.
function Combat.contact(pair, now, touching, a, b, closing, faceA, faceB)
    local entered = touching and not pair.touching
    pair.touching = touching
    if not entered or a.life <= 0 or b.life <= 0 then return nil end
    if pair.last and now - pair.last < 0.5 then return nil end
    local da = math.min(a.life, Combat.damage(closing, faceA))
    local db = math.min(b.life, Combat.damage(closing, faceB))
    if da + db == 0 then return nil end
    pair.last = now
    a.life -= da
    b.life -= db
    if a.life == 0 then b.kills += 1 end
    if b.life == 0 then a.kills += 1 end
    return {a = da, b = db, draw = a.life == 0 and b.life == 0}
end

return Combat
