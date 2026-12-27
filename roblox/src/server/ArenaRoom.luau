-- One track, one roster. The first two connected players drive. Others
-- receive a read-only mirror until the next grid, without a car on the track.
local shared = game:GetService("ReplicatedStorage").Shared
local combat = require(shared.Combat)
local rules = require(shared.MatchRules)
local impact = require(shared.Impact)
local vehicle = require(script.Parent.Vehicle)
local Battle = require(script.Parent.Battle)
local Duel = require(script.Parent.Duel)
local Room = {}
Room.__index = Room

local function disconnect(d)
    if d.mirror then d.mirror:Disconnect() d.mirror = nil end
    if d.session then d.session:destroy() d.session = nil end
end

local function prepare(d,slot)
    disconnect(d)
    local car = d.car
    d.slot,d.localDrive,d.wheel,d.gas,d.steer,d.brake = slot,false,0,0,0,false
    d.reset,d.last,d.testStart,d.stopping = -2,-1,nil,nil
    d.stats,d.roll,d.canRoll,d.pinnedBy,d.nextDamage = nil,nil,nil,nil,nil
    d.load,d.pushing,d.warning,d.source = nil,nil,nil,nil
    car:SetAttribute("SessionId",(car:GetAttribute("SessionId") or 0)+1)
    for _,key in {"Result","Winner","Reason","Ready","Phase","Seconds","Test","Watching","Kills",
        "OrangeLife","OrangeKills","BlueLife","BlueKills","RedLife","RedKills","TargetLife",
        "Impact","HitTime","LocalPush","PushLoad","Duel","Rolling","OrangeCar","BlueCar","Versus"} do
        car:SetAttribute(key,nil)
    end
    car:SetAttribute("Slot",slot)
    car:SetAttribute("LocalDrive",false)
    car:SetAttribute("Life",combat.maxLife)
    impact.clear(car)
    vehicle.color(car,slot == 2)
    vehicle.repair(car)
    car.Anchored = false
    car.CanCollide = slot ~= 0
    car:SetNetworkOwner(nil)
    car.AssemblyLinearVelocity,car.AssemblyAngularVelocity = Vector3.zero,Vector3.zero
    if slot == 0 then
        car.Anchored = true
        car.RoofCollider.CanCollide = false
        car.CFrame = CFrame.new(0,-55,0)
        car:RemoveTag("ArenaCar")
    else
        car.CFrame = if slot == 2 then CFrame.new(0,1.24,-120)*CFrame.Angles(0,math.pi,0) else CFrame.new(0,1.24,120)
        car:AddTag("ArenaCar")
    end
end

local mirrorKeys = {Phase=true,Seconds=true,Winner=true,Reason=true,Result=true,
    BlueLife=true,RedLife=true,OrangeLife=true,BlueKills=true,RedKills=true,OrangeKills=true,Impact=true}

local function watch(d,source)
    prepare(d,0)
    local car = d.car
    local versus = source:GetAttribute("Versus")
    car:SetAttribute("Bots",true)
    car:SetAttribute("Versus",versus)
    car:SetAttribute("OrangeCar",source:GetAttribute("OrangeCar") or source.Name)
    car:SetAttribute("BlueCar",source:GetAttribute("BlueCar") or "AZUL")
    local function sync(key)
        if mirrorKeys[key] then car:SetAttribute(key,source:GetAttribute(key)) end
        if not versus and (key == "Life" or key == "Kills") then
            car:SetAttribute("Orange"..key,source:GetAttribute(key))
        end
    end
    for key in mirrorKeys do sync(key) end
    sync("Life")
    sync("Kills")
    d.mirror = source.AttributeChanged:Connect(sync)
end

function Room.new()
    return setmetatable({roster={}},Room)
end

function Room:grid()
    if self.duel then self.duel.inventory:stop() end
    self.duel = nil
    local first,second = self.roster[1],self.roster[2]
    if not first then return end
    if not second then
        prepare(first,nil)
        first.session = Battle.new(first.car)
        return
    end
    for _,d in self.roster do disconnect(d) end
    prepare(first,1)
    prepare(second,2)
    self.duel = Duel.new(first,second)
    for i = 3,#self.roster do watch(self.roster[i],first.car) end
end

-- A confirmed pair enters a free arena together, without spawning a solo grid first.
function Room:joinPair(orange,blue)
    assert(#self.roster==0 and orange~=blue,"A dupla precisa de uma arena livre")
    local first,second={car=orange},{car=blue}
    self.roster={first,second}
    self:grid()
    return first,second
end

function Room:join(car)
    local d = {car=car}
    table.insert(self.roster,d)
    local lead = self.roster[1]
    local action = rules.join(#self.roster,self.duel,lead.session and lead.session.round)
    if action == "watch" then
        watch(d,lead.car)
    else
        self:grid()
    end
    return d
end

function Room:clear()
    if self.duel then self.duel.inventory:stop() end
    for _,d in self.roster do disconnect(d) end
    self.roster,self.duel={},nil
end

function Room:leave(d,now)
    local index = table.find(self.roster,d)
    if not index then return end
    table.remove(self.roster,index)
    disconnect(d)
    local remaining = #self.roster
    local action,winner = rules.leaving(d.slot,self.duel and self.duel.phase,remaining)
    if action == "award" then self.duel:finish(now,winner,"left") end
    if self.onComplete then
        if action=="empty" or action=="grid" or self.roster[1].slot==0 then
            self.onComplete()
        elseif action=="award" or action=="wait" then
            for i=2,remaining do watch(self.roster[i],self.roster[1].car) end
        end
        return
    end
    d.car:Destroy()
    if action == "empty" or action == "grid" then
        self:grid()
    elseif action == "award" or action == "wait" then
        local lead = self.roster[1]
        if lead.slot == 0 then
            self:grid()
        else
            for i=2,remaining do watch(self.roster[i],lead.car) end
        end
    end
end

-- A second player joining an ongoing solo round watches until the reset.
function Room:step(now,dt)
    if self.duel then
        if self.duel:step(now,dt) then
            if self.onComplete then self.onComplete() else self:grid() end
        end
        return true
    end
    local leader = self.roster[1]
    if #self.roster > 1 and not leader.session.round then
        if self.onComplete then self.onComplete() else self:grid() end
        return true
    end
    return false
end

return Room
