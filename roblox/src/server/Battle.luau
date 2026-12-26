local roll = require(script.Parent.Rollover)
local probe = require(script.Parent.CombatProbe)
local shared = game:GetService("ReplicatedStorage").Shared
local combat = require(shared.Combat)
local round = require(shared.Round)
local brain = require(shared.BotBrain)
local yard = require(shared.Yard)
local obstacles = require(shared.Obstacles)
local roadblocks = require(script.Parent.Roadblocks)
local Inventory = require(script.Parent.SupplyRound)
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
    if self.inventory then self.inventory:stop() end
    for _, bot in self.bots or {} do
        if bot.car then bot.car:Destroy() end
    end
    self.bots = nil
    self.round = nil
    for _,name in {"Phase","Seconds","Watching","Reason","Winner","BlueKills","RedKills"} do
        self.car:SetAttribute(name,nil)
    end
end

function Battle:publish()
    vehicle.health(self.car,self.player.stats)
    for _,bot in self.bots do vehicle.health(bot.car,bot.stats) end
    self.car:SetAttribute("Kills",self.player.stats.kills)
    self.car:SetAttribute("BlueLife",self.bots[1].stats.life)
    self.car:SetAttribute("RedLife",self.bots[2].stats.life)
    self.car:SetAttribute("BlueKills",self.bots[1].stats.kills)
    self.car:SetAttribute("RedKills",self.bots[2].stats.kills)
end

function Battle:reset()
    self:destroy()
    roadblocks.reset()
    vehicle.repair(self.car)
    self.player = {car = self.car, stats = combat.car(), name = "VOCÊ"}
    self.bots = {
        spawnBot(1,Vector3.new(-42,1.24,16),"AZUL",Color3.fromRGB(18,145,255)),
        spawnBot(2,Vector3.new(48,1.24,-24),"VERMELHO",Color3.fromRGB(225,24,65)),
    }
    self.demo = nil
    self.effectsTest = nil
    self.practice = false
    self.probe = nil
    self.started = nil
    self.finished = false
    self.rivalPair = {}
    self.entries = {self.player.stats,self.bots[1].stats,self.bots[2].stats}
    self.drivers = {self.player,self.bots[1],self.bots[2]}
    self.inventory = Inventory.new(workspace,self.drivers,self.car:GetAttribute("SessionId"))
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
    self.contactUntil = nil
end

function Battle:start(now)
    if self.started then return end
    self.started = now
    self.car:SetAttribute("Ready",false)
end

-- Only a regular match gets a clock. Contact probes use start() directly.
function Battle:countdown(now,scenario)
    if self.started or self.round then return end
    self.round = round.new(now)
    self.car:SetAttribute("Ready",false)
    if scenario then
        probe.round(self,scenario)
        self:publish()
    end
    self:clock(now)
end

function Battle:clock(now)
    local phase,seconds = round.clock(self.round,now)
    if self.round.phase ~= phase then
        self.round.phase = phase
        self.car:SetAttribute("Phase",phase)
        if phase == "live" then self:start(self.round.start) end
    end
    if self.round.seconds ~= seconds then
        self.round.seconds = seconds
        self.car:SetAttribute("Seconds",seconds)
    end
    return phase
end

function Battle:finish(now,winner,reason)
    self.inventory:stop()
    self.finished = true
    self.round.returnAt = now + round.results
    for _,bot in self.bots do
        if bot.car then bot.car.Anchored = true end
    end
    self.car.Anchored = true
    self.car:SetAttribute("Watching",nil)
    self.car:SetAttribute("Winner",winner)
    self.car:SetAttribute("Reason",reason)
    self.car:SetAttribute("Result",if winner == 0 then "EMPATE" elseif winner == 1 then "VITÓRIA" else "DERROTA")
    self:clock(now)
end

local impact = require(shared.Impact)

local function offsets(a, b, axis)
    local tangent = Vector3.yAxis:Cross(axis)
    local function radius(body)
        return (math.abs(body.CFrame.RightVector:Dot(tangent)) * body.Size.X
            + math.abs(body.CFrame.LookVector:Dot(tangent)) * body.Size.Z) / 2
    end
    local distance = (b.Position-a.Position):Dot(tangent)
    local ra, rb = radius(a), radius(b)
    return impact.offset(distance,ra,rb), impact.offset(distance,rb,ra)
end

local function respond(car, outward, closing, centre, share, offset, eccentricity)
    local target, spin, strength = impact.response(closing, centre, share, offset, eccentricity)
    local owner = car:GetNetworkOwner()
    if owner then
        game.ReplicatedStorage.DriveInput:FireClient(owner, outward, target, spin, strength)
    else
        impact.apply(car, outward, target, spin, strength)
    end
end

local function separateCars(a, b, normal, closing, left, right)
    local flat = normal * Vector3.new(1,0,1)
    if flat.Magnitude < 0.1 then return end
    local axis = flat.Unit
    local fraction = a.AssemblyMass / (a.AssemblyMass + b.AssemblyMass)
    local centre = a.AssemblyLinearVelocity:Lerp(b.AssemblyLinearVelocity, 1 - fraction):Dot(axis)
    local eccentricity = math.max(math.abs(left),math.abs(right))
    respond(a, -axis, closing, -centre, 1 - fraction, left, eccentricity)
    respond(b, axis, closing, centre, fraction, right, eccentricity)
end

local push = require(shared.Push)

local function effort(driver, axis)
    local body = driver.car
    local front = body.CFrame.LookVector
    return push.effort(driver.gas or 0, driver.steer or 0, driver.brake,
        front:Dot(axis), body.CFrame.RightVector:Dot(axis),
        body.AssemblyLinearVelocity:Dot(front), yard.grounded(body))
end

local pressure = require(script.Parent.Pressure)

local function damageNotice(kind,name,loss,blocked)
    local detail = if blocked and blocked>0 then string.format("   BLIND. −%d",blocked) else ""
    return string.format("%s   •   %s  −%d",kind,name,loss)..detail
end

local function constrain(source, victim, axis, load)
    if load >= 0.45 and load > (victim.pinLoad or 0) and pressure.pinned(victim.car,axis) then
        victim.pinLoad, victim.source = load, source
    end
end

function Battle:press(driver, now)
    local source = driver.source
    local loss,blocked = pressure.step(driver,source,now)
    if driver.pinnedBy then
        driver.warning = "PRENSADO  /  TENTE SAIR"
        if not source.warning then source.warning = "PRENSANDO  /  " .. driver.name end
    end
    if loss > 0 or (blocked and blocked>0) then
        if driver.stats.life > 0 then
            game.ReplicatedStorage.CrashCue:FireAllClients("press",driver.car.Position,0.32)
        end
        self.car:SetAttribute("Impact",damageNotice("PRESSÃO",driver.name,loss,blocked))
        self.car:SetAttribute("HitTime",now)
        self:publish()
        if self.probe then self.probe.damage = (self.probe.damage or 0) + loss end
    end
end

local function publishPush(driver)
    local load = math.round(driver.load * 10) / 10
    local value = if load > 0 then load else nil
    if driver.car:GetAttribute("PushLoad") ~= value then
        driver.car:SetAttribute("PushLoad", value)
    end
    if not driver.ai then
        local label = if driver.warning then driver.warning elseif load > 0 then "SENDO EMPURRADO" elseif driver.pushing then "EMPURRANDO" else nil
        if driver.car:GetAttribute("Duel") ~= label then driver.car:SetAttribute("Duel", label) end
    end
end

function Battle:collide(now, pair, a, b, dt)
    if a.stats.life == 0 or b.stats.life == 0 or a.roll or b.roll then return end
    local hit, closing, normal, gap, actual = contact(pair,now,a.car,b.car,a.stats,b.stats)
    if self.probe and self.probe.key == "localH" and a == self.player and b == self.bots[1] then
        local test = self.probe
        test.peak = math.max(test.peak or 0,actual)
        if pair.touching and not test.closing then test.closing = closing end
    end
    if a == self.player and push.near(gap,actual,pair.touching,math.abs(a.car.Position.Y-b.car.Position.Y),
        gap <= 2 and effort(a,normal) > 0) then
        self.contactUntil = now + 0.18
    end
    if pair.touching then
        local load = push.load(pair, dt, gap, actual, effort(a,normal), effort(b,-normal),
            a.car.AssemblyMass, b.car.AssemblyMass)
        if load > 0 then
            constrain(a,b,normal,load)
            b.load, a.pushing = math.max(b.load, load), true
        elseif load < 0 then
            constrain(b,a,-normal,-load)
            a.load, b.pushing = math.max(a.load, -load), true
        end
    else
        pair.load = 0
    end
    if not hit then return end
    if self.probe then self.probe.hits += 1 end
    local left, right = offsets(a.car,b.car,normal)
    local severityA = roll.begin(a,b,-normal,closing,now,left)
    local severityB = roll.begin(b,a,normal,closing,now,right)
    local fa, fb = a.car.CFrame.LookVector:Dot(normal), b.car.CFrame.LookVector:Dot(-normal)
    local strength = math.clamp(closing/80,0,1)
    local pulse = game.ReplicatedStorage.BodyPulse
    pulse:FireAllClients(a.car,fa,a.car.CFrame.RightVector:Dot(normal),strength,if a.roll then 0 else severityA)
    pulse:FireAllClients(b.car,fb,-b.car.CFrame.RightVector:Dot(normal),strength,if b.roll then 0 else severityB)
    if a.roll or b.roll then
        -- Decelerate the striking car so it cannot wedge under the turning roof.
        local body = if a.roll then b.car else a.car
        local outward = if a.roll then normal else -normal
        local owner = body:GetNetworkOwner()
        if owner then
            game.ReplicatedStorage.DriveInput:FireClient(owner,outward,-6,0,0.6)
        else
            impact.apply(body,outward,-6,0,0.6)
        end
    else
        separateCars(a.car,b.car,normal,closing,left,right)
    end
    if a.ai then brain.engage(a.ai, fa, fb) end
    if b.ai then brain.engage(b.ai, fb, fa) end
    self.car:SetAttribute("Impact",combat.message(hit,a.name,b.name))
    self.car:SetAttribute("HitTime",now)
    self:publish()
end

local function chase(bot, rival, playerCar, elapsed, dt, inventory,now)
    local car = bot.car
    local position = car.Position
    if not playerCar then
        bot.choice = 2
    elseif not bot.nextChoice or elapsed >= bot.nextChoice or not rival.car then
        local playerDistance = (playerCar.Position-position).Magnitude
        local rivalDistance = if rival.car then (rival.car.Position-position).Magnitude else nil
        bot.choice = brain.target(bot.ai,playerDistance,rivalDistance,elapsed)
        bot.nextChoice = elapsed + 1.35
    end
    local target = if bot.choice == 2 then rival.car else playerCar
    local distance = (target.Position-position).Magnitude
    local lead = math.min(distance/95, if bot.ai.index == 1 then 0.12 else 0.55)
    local aim = target.Position + target.AssemblyLinearVelocity*lead
    local x,z = obstacles.detour(position.X,position.Z,aim.X,aim.Z)
    aim = Vector3.new(x,aim.Y,z)
    local delta = car.CFrame:PointToObjectSpace(aim)
    local angle = math.atan2(delta.X,-delta.Z)
    local speed = car.AssemblyLinearVelocity:Dot(car.CFrame.LookVector)
    local gas, steer, brake = brain.controls(bot.ai,dt,angle,speed,distance)
    bot.gas, bot.steer, bot.brake = gas, steer, brake
    if bot.stats.charge and distance>42 and gas>0.5 and math.abs(angle)<0.16 then
        inventory:activate(bot,now,true,gas,brake)
    end
    bot.wheel = simulate(car,bot.wheel,gas,steer,brake,dt)
end

-- Both solo and versus resolve every pair once, before deciding the outcome.
function Battle:contacts(drivers,now,dt)
    if self.round then self.inventory:beforeContacts(now) end
    roadblocks.step(self,drivers,now,dt)
    for _, driver in drivers do
        driver.source, driver.pinLoad, driver.warning = nil, nil, nil
        driver.load, driver.pushing = 0, false
        local loss,blocked = roll.step(driver,now,pressure,dt)
        if loss > 0 or (blocked and blocked>0) then
            game.ReplicatedStorage.BodyPulse:FireAllClients(driver.car,0,0,1,0)
            if driver.stats.life > 0 then
                game.ReplicatedStorage.CrashCue:FireAllClients("roof",driver.car.Position,0.72)
            end
            self.car:SetAttribute("Impact",damageNotice("QUEDA",driver.name,loss,blocked))
            self.car:SetAttribute("HitTime",now)
            self:publish()
        end
        if driver.roll then
            driver.gas, driver.steer, driver.brake = 0, 0, false
            if not driver.ai then
                driver.warning = if driver.roll.returnAt then "DESVIRANDO"
                    elseif driver.roll.manual then "RECUPERAÇÃO SOLICITADA"
                    elseif driver.roll.landed then "CAPOTOU   /   R DESVIRAR"
                    else "CAPOTANDO"
            end
        end
    end
    self:collide(now,self.pairs[1],drivers[1],drivers[2],dt)
    if drivers[3] then
        self:collide(now,self.pairs[2],drivers[1],drivers[3],dt)
        self:collide(now,self.rivalPair,drivers[2],drivers[3],dt)
    end
    for _, driver in drivers do self:press(driver,now) end
    if self.round then self.inventory:afterContacts(now) end
    for _,driver in drivers do
        if driver.car then publishPush(driver) end
    end
end

function Battle:step(now,dt,gas,steer,brake)
    if self.finished or not self.started then return end
    self.player.gas, self.player.steer, self.player.brake = gas, steer, brake
    if self.effectsTest then probe.effects(self,now) end
    self:contacts(self.drivers,now,dt)
    if self.round and self.round.supplyTest then
        require(script.Parent.SupplyProbe).check(self,now)
    end

    if self.probe then
        local blue = self.bots[1]
        local duel = self.probe.key == "duel"
        blue.gas = if duel and now - self.probe.start < 1.45 then 0.55 else 0
        blue.brake = duel and blue.gas == 0
        blue.wheel = simulate(blue.car,blue.wheel,blue.gas,0,blue.brake,dt)
        local parking = self.probe.parkAt and now >= self.probe.parkAt
        probe.measure(self,now,dt)
        if parking then
            impact.clear(self.car)
            impact.clear(blue.car)
        end
        return
    end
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
    if self.round then
        local winner,reason = round.decide(self.entries,now >= self.round.deadline)
        if winner then
            self:finish(now,winner,reason)
            return
        end
        if dead and not self.car.Anchored then
            self.car.Anchored = true
            self.car:SetAttribute("Watching",true)
        end
    elseif dead or alive == 0 then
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
    if self.demo then probe.checkRoll(self, now) end
    if self.practice or (self.round and self.round.idleBots) then
        for _, bot in self.bots do
            if bot.car then bot.wheel = simulate(bot.car,bot.wheel,0,0,false,dt) end
        end
        return
    end
    for i, bot in self.bots do
        if bot.car and not bot.roll then
            chase(bot,self.bots[3-i],if dead then nil else self.car,now-self.started,dt,self.inventory,now)
        end
    end
end

return Battle
