local combat = require(game:GetService("ReplicatedStorage").Shared.Combat)
local vehicle = require(script.Parent.Vehicle)
local Training = {}
Training.__index = Training

local function publish(car, stats)
    car:SetAttribute("Life", stats.life)
    car:SetAttribute("Kills", stats.kills)
end

function Training.new(car)
    local self = setmetatable({car = car}, Training)
    self:reset()
    return self
end

function Training:reset()
    if self.target then self.target:Destroy() end
    self.a, self.b = combat.car(), combat.car()
    self.target = vehicle.create("Alvo", Color3.fromRGB(18,145,255))
    self.target.Anchored = true
    self.target.CFrame = CFrame.new(0,1.2,-130) * CFrame.Angles(0,math.pi/2,0)
    self.car.Anchored = false
    self.car.CanCollide = true
    self.car:SetAttribute("Result", nil)
    self.car:SetAttribute("Impact", nil)
    self.car:SetAttribute("TargetLife", self.b.life)
    publish(self.car,self.a)
    self:separate()
end

function Training:separate()
    self.pair = {}
end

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

function Training:step(now)
    if self.b.life == 0 or self.a.life == 0 then return end
    local car, target = self.car, self.target
    local velocity = car.AssemblyLinearVelocity - target.AssemblyLinearVelocity
    local gap, normal = gapAndNormal(car,target)
    -- Keep contact latched through small solver corrections. Use the velocity
    -- sampled before impact if replication already shows a stopped car.
    local touching = gap <= (if self.pair.touching then 0.8 else 0.12)
        and math.abs(car.Position.Y-target.Position.Y) < 2.4
    local speed = combat.approach(self.pair,now,gap,velocity:Dot(normal),touching)

    local hit = combat.contact(self.pair,now,touching,self.a,self.b,speed,
        car.CFrame.LookVector:Dot(normal), -target.CFrame.LookVector:Dot(normal))
    if not hit then return end

    publish(car,self.a)
    car:SetAttribute("TargetLife", self.b.life)
    car:SetAttribute("Impact",string.format("IMPACTO   %d studs/s     •     VOCÊ  −%d     ALVO  −%d", math.round(speed), hit.a, hit.b))
    car:SetAttribute("HitTime",now)
    if self.a.life == 0 then
        car.Anchored = true
        car.CanCollide = false
    end
    if self.b.life == 0 then
        target:Destroy()
        self.target = nil
    end
    if self.a.life == 0 or self.b.life == 0 then
        car:SetAttribute("Result", if hit.draw then "EMPATE" elseif self.a.life == 0 then "CARRO DESTRUÍDO" else "ALVO DESTRUÍDO")
    end
end

function Training:destroy()
    if self.target then self.target:Destroy() end
end

return Training
