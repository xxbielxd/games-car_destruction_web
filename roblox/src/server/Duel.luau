-- A single authoritative simulation for two human drivers. Only the controls
-- arrive from clients. No local physics, damage, spawn or clock commands.
local shared = game:GetService("ReplicatedStorage").Shared
local round = require(shared.Round)
local rules = require(shared.MatchRules)
local combat = require(shared.Combat)
local drive = require(shared.Drive)
local simulate = require(shared.Simulate)
local battle = require(script.Parent.Battle)
local roadblocks = require(script.Parent.Roadblocks)
local Inventory = require(script.Parent.SupplyRound)
local vehicle = require(script.Parent.Vehicle)

local Duel = {collide=battle.collide,press=battle.press}
Duel.__index = Duel

function Duel.new(first,second)
    roadblocks.reset()
    first.name,second.name = "LARANJA","AZUL"
    first.stats,second.stats = combat.car(),combat.car()
    local self = setmetatable({drivers={first,second},entries={first.stats,second.stats},
        pairs={{}},car=first.car,player=first,phase="grid"},Duel)
    for i,d in self.drivers do
        d.car:SetAttribute("Slot",i)
        d.car:SetAttribute("Bots",true)
        d.car:SetAttribute("Versus",true)
        d.car:SetAttribute("Ready",true)
        d.car:SetAttribute("OrangeCar",first.car.Name)
        d.car:SetAttribute("BlueCar",second.car.Name)
    end
    self.inventory = Inventory.new(workspace,self.drivers,self.car:GetAttribute("SessionId"))
    self:publish()
    return self
end

function Duel:set(key,value)
    for _,d in self.drivers do
        if d.car.Parent and d.car:GetAttribute("Hub")~="Walk" and d.car:GetAttribute("Versus") then
            d.car:SetAttribute(key,value)
        end
    end
end

function Duel:publish()
    for _,d in self.drivers do
        vehicle.health(d.car,d.stats)
        d.car:SetAttribute("Kills",d.stats.kills)
    end
    self:set("OrangeLife",self.entries[1].life)
    self:set("BlueLife",self.entries[2].life)
    self:set("OrangeKills",self.entries[1].kills)
    self:set("BlueKills",self.entries[2].kills)
    self:set("Impact",self.car:GetAttribute("Impact"))
    self:set("HitTime",self.car:GetAttribute("HitTime"))
end

function Duel:input(d,now,id,gas,steer,brake,action)
    if self.phase == "result" or not rules.intent(drive.axis,d.slot,d.car:GetAttribute("SessionId"),
        id,gas,steer,brake,action) then return false end
    if now-d.last < 0.01 and action == nil then return false end
    d.last,d.gas,d.steer,d.brake = now,gas,steer,brake
    if action == "nitro" then
        return self.inventory:activate(d,now,self.phase=="live",gas,brake)
    end
    if self.phase == "grid" and (action == "start" or gas > 0) then
        self.round = round.new(now)
        self.phase = "countdown"
        self:set("Ready",false)
        self:set("Phase",self.phase)
        self:set("Seconds",round.countdown)
    elseif action == true and self.phase == "live" and d.roll and not d.roll.returnAt then
        d.roll.manual = true
    end
    return true
end

function Duel:finish(now,winner,reason)
    if self.phase == "result" then return end
    self.inventory:stop()
    self.phase = "result"
    self.round.returnAt = now+round.results
    for _,d in self.drivers do
        d.car.Anchored = true
        d.car:SetAttribute("Result",if winner == 0 then "EMPATE" elseif winner == d.slot then "VITÓRIA" else "DERROTA")
    end
    self:set("Winner",winner)
    self:set("Reason",reason)
    self:set("Seconds",round.results)
    self:set("Phase","result")
end

function Duel:step(now,dt)
    if not self.round then return false end
    local phase,seconds = round.clock(self.round,now)
    if phase == "reset" then return true end
    if self.phase ~= phase then
        self.phase = phase
        self:set("Phase",phase)
    end
    if self.seconds ~= seconds then
        self.seconds = seconds
        self:set("Seconds",seconds)
    end
    if phase ~= "live" then return false end
    for _,d in self.drivers do
        d.gas,d.steer,d.brake = rules.inputs(now,d.last,d.gas,d.steer,d.brake)
    end
    battle.contacts(self,self.drivers,now,dt)
    local winner,reason = round.decide(self.entries,now >= self.round.deadline)
    if winner then
        self:finish(now,winner,reason)
    else
        for _,d in self.drivers do
            d.wheel = simulate(d.car,d.wheel,d.gas,d.steer,d.brake,dt)
        end
    end
    return false
end

return Duel
