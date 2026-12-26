local contact = require(script.Parent.Contact)
local combat = require(game:GetService("ReplicatedStorage").Shared.Combat)
local vehicle = require(script.Parent.Vehicle)
local Training = {}
Training.__index = Training

local function publish(car, stats)
    vehicle.health(car,stats)
    car:SetAttribute("Kills", stats.kills)
end

function Training.new(car)
    workspace:SetAttribute("FlatCourse",true)
    local self = setmetatable({car = car}, Training)
    self:reset()
    return self
end

function Training:reset()
    if self.target then self.target:Destroy() end
    vehicle.repair(self.car)
    self.car:SetAttribute("Bots",false)
    self.car:SetAttribute("Ready",false)
    self.a, self.b = combat.car(), combat.car()
    self.target = vehicle.create("Alvo", Color3.fromRGB(18,145,255))
    self.target.Anchored = true
    self.target.CFrame = CFrame.new(0,1.2,-130) * CFrame.Angles(0,math.pi/2,0)
    self.car.Anchored = false
    self.car.CanCollide = true
    self.car:SetAttribute("Result", nil)
    self.car:SetAttribute("Impact", nil)
    self.car:SetAttribute("TargetLife", self.b.life)
    vehicle.health(self.target,self.b)
    publish(self.car,self.a)
    self:separate()
end

function Training:separate()
    self.pair = {}
end

function Training:step(now)
    if self.b.life == 0 or self.a.life == 0 then return end
    local car, target = self.car, self.target
    local hit,speed,normal = contact(self.pair,now,car,target,self.a,self.b)
    if not hit then return end

    local pulse = game.ReplicatedStorage.BodyPulse
    local strength = math.clamp(speed/80,0,1)
    pulse:FireAllClients(car,car.CFrame.LookVector:Dot(normal),car.CFrame.RightVector:Dot(normal),strength,0)
    pulse:FireAllClients(target,-target.CFrame.LookVector:Dot(normal),-target.CFrame.RightVector:Dot(normal),strength,0)

    publish(car,self.a)
    vehicle.health(target,self.b)
    car:SetAttribute("TargetLife", self.b.life)
    car:SetAttribute("Impact",string.format("%d studs/s    •    %s", math.round(speed), combat.message(hit,"VOCÊ","ALVO")))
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
    workspace:SetAttribute("FlatCourse",nil)
    if self.target then self.target:Destroy() end
end

return Training
