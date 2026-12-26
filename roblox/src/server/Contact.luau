local combat = require(game:GetService("ReplicatedStorage").Shared.Combat)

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
    return hit,speed,normal,gap,velocity:Dot(normal)
end
