local supplies = if script then require(game.ReplicatedStorage.Shared.Supplies) else require("../shared/Supplies")
local Inventory = {}
Inventory.__index = Inventory

local function write(object,key,value)
    if object:GetAttribute(key) ~= value then object:SetAttribute(key,value) end
end

local function ticks(deadline,now)
    if deadline and deadline > now then return math.ceil((deadline-now)*10-1e-7) end
    return nil
end

local function publish(d,now)
    local s,car = d.stats,d.car
    if not car then return end
    write(car,"NitroCharge",s.charge)
    write(car,"NitroLeft",ticks(s.boostEnd,now))
    write(car,"Shield",s.shield)
    write(car,"ShieldLeft",ticks(s.shieldEnd,now))
end

local function publishPad(world,pad,now)
    write(world,"Pad"..pad.spec.id,math.max(0,math.ceil(pad.ready-now)))
end

function Inventory.new(world,drivers,seed)
    local self = setmetatable({world=world,drivers=drivers,pads=supplies.new(seed)},Inventory)
    for _,d in drivers do
        supplies.clear(d.stats)
        publish(d,0)
    end
    for _,pad in self.pads do publishPad(world,pad,0) end
    return self
end

function Inventory:stop()
    if self.closed then return end
    self.closed = true
    for _,pad in self.pads do write(self.world,"Pad"..pad.spec.id,nil) end
    for _,d in self.drivers do
        supplies.clear(d.stats)
        publish(d,0)
    end
end

function Inventory:activate(d,now,live,gas,brake)
    if self.closed or not live or not d.car or not table.find(self.drivers,d) then return false end
    local speed = d.car.AssemblyLinearVelocity:Dot(d.car.CFrame.LookVector)
    if not supplies.fire(d.stats,now,live,d.roll,gas,brake,speed) then return false end
    publish(d,now)
    return true
end

function Inventory:beforeContacts(now)
    if self.closed then return end
    for _,d in self.drivers do
        local s = d.stats
        supplies.expire(s,now)
        if d.roll or d.brake or (d.gas or 0)<0 then s.boostEnd = nil end
    end
    for _,pad in self.pads do
        supplies.collect(pad,self.drivers,now)
        publishPad(self.world,pad,now)
    end
end

function Inventory:afterContacts(now)
    if self.closed then return end
    for _,d in self.drivers do
        if d.roll then d.stats.boostEnd = nil end
        publish(d,now)
    end
end

return Inventory
