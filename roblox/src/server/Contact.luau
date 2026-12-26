local shared = game:GetService("ReplicatedStorage").Shared
local combat = require(shared.Combat)
local panels = require(shared.PanelDamage)
local impact = require(shared.Impact)

-- The largest signed gap on the four rectangle axes gives the contact normal.
local function radius(part, axis)
    return (math.abs(part.CFrame.RightVector:Dot(axis))*part.Size.X
        + math.abs(part.CFrame.LookVector:Dot(axis))*part.Size.Z) / 2
end

local function gapAndNormal(a,b)
    local offset = b.Position - a.Position
    local gap, normal = -math.huge, Vector3.zero
    for _, axis in {a.CFrame.LookVector,a.CFrame.RightVector,b.CFrame.LookVector,b.CFrame.RightVector} do
        local along = offset:Dot(axis)
        local distance = math.abs(along) - radius(a,axis) - radius(b,axis)
        if distance > gap then
            gap = distance
            normal = if along < 0 then -axis else axis
        end
    end
    return gap,normal
end

-- Use the centre of the overlapped surface in the victim's local frame.
local function dent(car, other, stats, normal, zone, loss)
    local right = car.CFrame.RightVector
    local tangent = if zone == "side" then car.CFrame.LookVector else right
    local distance = (other.Position-car.Position):Dot(tangent)
    local offset = impact.offset(distance,radius(car,tangent),radius(other,tangent))
    local code = panels.locate(zone,right:Dot(normal),offset)
    local stage = panels.add(stats,code,loss)
    if stage then car["Panel_"..code]:SetAttribute("Stage",stage) end
end

return function(pair,now,car,target,a,b)
    local velocity = car.AssemblyLinearVelocity - target.AssemblyLinearVelocity
    local gap, normal = gapAndNormal(car,target)
    -- Keep contact latched through small solver corrections. Use the velocity
    -- sampled before impact if replication already shows a stopped car.
    local touching = gap <= (if pair.touching then 0.8 else 0.12)
        and math.abs(car.Position.Y-target.Position.Y) < 2.4
    local speed = combat.approach(pair,now,gap,velocity:Dot(normal),touching)

    local hit = combat.contact(pair,now,touching,a,b,speed,
        car.CFrame.LookVector:Dot(normal), -target.CFrame.LookVector:Dot(normal))
    if hit then
        dent(car,target,a,normal,hit.zoneA,hit.a)
        dent(target,car,b,-normal,hit.zoneB,hit.b)
        if a.life > 0 and b.life > 0 then
            local tangent = normal:Cross(Vector3.yAxis)
            local r = radius(car,tangent)
            local lateral = impact.offset((target.Position-car.Position):Dot(tangent),r,radius(target,tangent))
            local point = car.Position + normal*radius(car,normal) + tangent*lateral*r
            game.ReplicatedStorage.CrashCue:FireAllClients("hit",point,math.min(1,speed/80))
        end
    end
    return hit,speed,normal,gap,velocity:Dot(normal)
end
