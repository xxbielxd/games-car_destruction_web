-- Inner faces of the rectangular pilot track, shared with its builder.
local yard = if script then require(game.ReplicatedStorage.Shared.Yard) else require("../shared/Yard")
local obstacles = if script then require(game.ReplicatedStorage.Shared.Obstacles) else require("../shared/Obstacles")
local supplies = if script then require(game.ReplicatedStorage.Shared.Supplies) else require("../shared/Supplies")
local Pressure = {x = yard.x, z = yard.z}

function Pressure.against(position, radius, limit, direction)
    local gap = limit - math.abs(position) - radius
    return gap >= -0.6 and gap <= 0.18 and direction * math.sign(position) > 0.65
end

function Pressure.pinned(body, direction)
    if body.Position.Y > 1.8 or body.CFrame.UpVector.Y < 0.9 then return false end
    local right, front = body.CFrame.RightVector, body.CFrame.LookVector
    local function radius(r, f)
        return (math.abs(r)*body.Size.X + math.abs(f)*body.Size.Z) / 2
    end
    local p = body.Position
    if Pressure.against(p.X,radius(right.X,front.X),Pressure.x,direction.X)
        or Pressure.against(p.Z,radius(right.Z,front.Z),Pressure.z,direction.Z) then return true end
    for _,box in obstacles.islands do
        local gap,nx,nz = obstacles.gap(box,p.X,p.Z,front.X,front.Z)
        if gap >= -0.6 and gap <= 0.18 and nx*direction.X+nz*direction.Z > 0.65 then return true end
    end
    return false
end

-- One clock per victim, even if both opponents push into a corner.
function Pressure.step(victim, source, now)
    if victim.stats.life <= 0 or not source or source.stats.life <= 0 then
        victim.pinnedBy = nil
        victim.nextDamage = nil
        return 0
    end
    if victim.pinnedBy ~= source then
        victim.pinnedBy = source
        victim.nextDamage = now + 0.75
    end
    if now < victim.nextDamage then return 0 end
    victim.nextDamage = now + 0.5
    local loss,blocked = supplies.damage(victim.stats,4,now)
    if victim.stats.life == 0 then source.stats.kills += 1 end
    return loss,blocked
end

return Pressure
