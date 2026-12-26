local shared = game:GetService("ReplicatedStorage").Shared
local combat = require(shared.Combat)
local brain = require(shared.BotBrain)
local simulate = require(shared.Simulate)
local contact = require(script.Parent.Contact)
local vehicle = require(script.Parent.Vehicle)
local Battle = {}
Battle.__index = Battle

local function spawnBot(index, position, name, color)
    local car = vehicle.create(name, color)
    car.CFrame = CFrame.lookAt(position,Vector3.new(0,position.Y,120))
    return {car = car, name = name, stats = combat.car(), ai = brain.new(index), wheel = 0}
end

function Battle.new(car)
    local self = setmetatable({car = car}, Battle)
    self:reset()
    return self
end

function Battle:destroy()
    for _, bot in self.bots or {} do
        if bot.car then bot.car:Destroy() end
    end
    self.bots = nil
end

function Battle:publish()
    self.car:SetAttribute("Life",self.player.stats.life)
    self.car:SetAttribute("Kills",self.player.stats.kills)
    self.car:SetAttribute("BlueLife",self.bots[1].stats.life)
    self.car:SetAttribute("RedLife",self.bots[2].stats.life)
end

function Battle:reset()
    self:destroy()
    self.player = {car = self.car, stats = combat.car(), name = "VOCÊ"}
    self.bots = {
        spawnBot(1,Vector3.new(-42,1.24,16),"AZUL",Color3.fromRGB(18,145,255)),
        spawnBot(2,Vector3.new(48,1.24,-24),"VERMELHO",Color3.fromRGB(225,24,65)),
    }
    self.started = nil
    self.finished = false
    self.rivalPair = {}
    self:separate()
    self.car.Anchored = false
    self.car.CanCollide = true
    self.car:SetAttribute("Bots",true)
    self.car:SetAttribute("Ready",true)
    self.car:SetAttribute("Result",nil)
    self.car:SetAttribute("Impact",nil)
    self:publish()
end

function Battle:separate()
    self.pairs = {{},{}}
end

function Battle:start(now)
    if self.started then return end
    self.started = now
    self.car:SetAttribute("Ready",false)
end

local impact = require(shared.Impact)

local function respond(car, other, outward, closing, centre, share)
    local tangent = outward:Cross(Vector3.yAxis)
    local function radius(body)
        return (math.abs(body.CFrame.RightVector:Dot(tangent)) * body.Size.X
            + math.abs(body.CFrame.LookVector:Dot(tangent)) * body.Size.Z) / 2
    end
    local offset = impact.offset((other.Position-car.Position):Dot(tangent), radius(car), radius(other))
    local target, spin, strength = impact.response(closing, centre, share, offset)
    local owner = car:GetNetworkOwner()
    if owner then
        game.ReplicatedStorage.DriveInput:FireClient(owner, outward, target, spin, strength)
    else
        impact.apply(car, outward, target, spin, strength)
    end
end

local function separateCars(a, b, normal, closing)
    local flat = normal * Vector3.new(1,0,1)
    if flat.Magnitude < 0.1 then return end
    local axis = flat.Unit
    local fraction = a.AssemblyMass / (a.AssemblyMass + b.AssemblyMass)
    local centre = a.AssemblyLinearVelocity:Lerp(b.AssemblyLinearVelocity, 1 - fraction):Dot(axis)
    respond(a, b, -axis, closing, -centre, 1 - fraction)
    respond(b, a, axis, closing, centre, fraction)
end

function Battle:collide(now, pair, a, b)
    if a.stats.life == 0 or b.stats.life == 0 then return end
    local hit, closing, normal = contact(pair,now,a.car,b.car,a.stats,b.stats)
    if not hit then return end
    separateCars(a.car, b.car, normal, closing)
    for _, driver in {a,b} do
        if driver.ai then brain.backOut(driver.ai) end
    end
    self.car:SetAttribute("Impact",string.format("%s  −%d     •     %s  −%d",a.name,hit.a,b.name,hit.b))
    self.car:SetAttribute("HitTime",now)
    self:publish()
end

local function chase(bot, rival, playerCar, elapsed, dt)
    local car = bot.car
    local position = car.Position
    local playerDistance = (playerCar.Position-position).Magnitude
    local rivalDistance = if rival.car then (rival.car.Position-position).Magnitude else nil
    if not bot.nextChoice or elapsed >= bot.nextChoice or not rival.car then
        bot.choice = brain.target(bot.ai,playerDistance,rivalDistance,elapsed)
        bot.nextChoice = elapsed + 1.35
    end
    local target = if bot.choice == 2 then rival.car else playerCar
    local distance = (target.Position-position).Magnitude
    local lead = math.min(distance/95, if bot.ai.index == 1 then 0.12 else 0.55)
    local aim = target.Position + target.AssemblyLinearVelocity*lead
    local delta = car.CFrame:PointToObjectSpace(aim)
    local angle = math.atan2(delta.X,-delta.Z)
    local speed = car.AssemblyLinearVelocity:Dot(car.CFrame.LookVector)
    local gas, steer, brake = brain.controls(bot.ai,dt,angle,speed,distance)
    bot.wheel = simulate(car,bot.wheel,gas,steer,brake,dt)
end

function Battle:step(now,dt)
    if self.finished then return end
    if not self.started then
        if (self.car.AssemblyLinearVelocity * Vector3.new(1,0,1)).Magnitude < 3 then return end
        self:start(now)
    end
    for i, bot in self.bots do
        self:collide(now,self.pairs[i],self.player,bot)
    end
    self:collide(now,self.rivalPair,self.bots[1],self.bots[2])

    local alive = 0
    for _, bot in self.bots do
        if bot.stats.life > 0 then
            alive += 1
        elseif bot.car then
            bot.car:Destroy()
            bot.car = nil
        end
    end
    local dead = self.player.stats.life == 0
    if dead or alive == 0 then
        self.finished = true
        for _, bot in self.bots do
            if bot.car then bot.car.Anchored = true end
        end
        if dead then
            self.car.Anchored = true
            self.car.CanCollide = false
        end
        self.car:SetAttribute("Result", if not dead then "VITÓRIA" elseif alive == 0 then "EMPATE" else "DERROTA")
        return
    end
    for i, bot in self.bots do
        if bot.car then chase(bot,self.bots[3-i],self.car,now-self.started,dt) end
    end
end

return Battle
