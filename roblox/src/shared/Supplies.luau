-- Server clock in seconds. Car inventory belongs to one round, never to a player.
local yard = if script then require(script.Parent.Yard) else require("./Yard")
local Supply = {duration=2,protection=10,capacity=20,radius=7}
Supply.pads = {
    {id="Centro",kind="nitro",x=0,y=yard.rise,z=0,delay=12},
    {id="Oeste",kind="shield",x=-62,y=0,z=0,delay=15},
    {id="Leste",kind="shield",x=62,y=0,z=0,delay=15},
}

function Supply.clear(s)
    s.charge,s.boostEnd,s.shield,s.shieldEnd = nil,nil,nil,nil
end

function Supply.expire(s,now)
    if s.life <= 0 then Supply.clear(s) return end
    if s.boostEnd and now>=s.boostEnd then s.boostEnd = nil end
    if s.shieldEnd and now>=s.shieldEnd then s.shield,s.shieldEnd = nil,nil end
end

-- A charge produces a single pulse. Braking or reversing explicitly cancels it.
function Supply.fire(s,now,live,rolling,gas,brake,forward)
    Supply.expire(s,now)
    if not live or not s.charge or s.boostEnd or rolling or brake or gas<0 or forward < -3 then return false end
    s.charge,s.boostEnd = nil,now+Supply.duration
    return true
end

-- All damage channels pass through here after permanent resistance. Apply the
-- life cap *after* absorption so a low-life car can still die on a large hit.
function Supply.damage(s,amount,now)
    Supply.expire(s,now)
    local absorbed = math.min(amount,s.shield or 0)
    if absorbed>0 then
        s.shield -= absorbed
        if s.shield==0 then s.shield,s.shieldEnd = nil,nil end
    end
    local loss = math.min(s.life,amount-absorbed)
    s.life -= loss
    if s.life==0 then Supply.clear(s) end
    return loss,absorbed
end

function Supply.new(seed)
    local pads = {}
    for i,p in Supply.pads do
        pads[i] = {spec=p,ready=0,inside={},priority=seed or 1}
    end
    return pads
end

-- Track entry even while the pad is cooling down. A car parked on a pad
-- cannot farm it. Resolve all contenders before assigning a single prize.
function Supply.collect(pad,drivers,now)
    local spec = pad.spec
    local best,winner
    for offset=0,#drivers-1 do
        local i = (pad.priority-1+offset)%#drivers+1
        local d = drivers[i]
        local p = d.car and d.car.Position
        local s = d.stats
        local distance = if p then (p.X-spec.x)^2+(p.Z-spec.z)^2 else math.huge
        local inside = distance<=Supply.radius^2 and p.Y>=spec.y and p.Y<=spec.y+4.5
        local entered = inside and not pad.inside[i]
        pad.inside[i] = inside
        if not entered or now<pad.ready or s.life<=0 or d.roll then continue end
        if spec.kind=="nitro" and (s.charge or s.boostEnd) then continue end
        if not best or distance<best then best,winner = distance,i end
    end
    if not winner then return nil end
    local s = drivers[winner].stats
    if spec.kind=="shield" then
        s.shield,s.shieldEnd = Supply.capacity,now+Supply.protection
    else
        s.charge = true
    end
    pad.ready,pad.priority = now+spec.delay,winner%#drivers+1
    return winner
end

return Supply
