-- One server, one combat arena. Only complete parties compete for the next start.
local Lineup = {}
Lineup.__index = Lineup

function Lineup.new()
    return setmetatable({entries={},serial=0},Lineup)
end

function Lineup:ticket()
    self.serial += 1
    return self.serial
end

function Lineup:enter(id,mode)
    if self.entries[id] or (mode~="Public" and mode~="Solo" and mode~="Host") then return false end
    self.entries[id] = {kind=mode,order=self:ticket()}
    return true
end

function Lineup:invite(id,target,now)
    local host = self.entries[id]
    if not host or host.kind~="Host" or not target or target==id or self.entries[target] then return false end
    local token = self:ticket()
    self.entries[id] = {kind="Sent",other=target,token=token,expires=now+30}
    self.entries[target] = {kind="Offered",other=id,token=token,expires=now+30}
    return true
end

function Lineup:cancel(id)
    local e = self.entries[id]
    if not e then return false end
    self.entries[id] = nil
    if e.other then
        self.entries[e.other] = nil
        if e.kind=="Offered" then self:enter(e.other,"Host") end
    end
    return true
end

function Lineup:expire(now)
    local changed = false
    for id,e in self.entries do
        if e.kind=="Offered" and now>=e.expires then
            self:cancel(id)
            changed = true
        end
    end
    return changed
end

function Lineup:accept(id,token,now)
    local e = self.entries[id]
    if not e or e.kind~="Offered" or e.token~=token or now>=e.expires then return false end
    local order = self:ticket()
    self.entries[e.other] = {kind="Pair",order=order,other=id}
    self.entries[id] = {kind="Guest",order=order,other=e.other}
    return true
end

function Lineup:take()
    local first,second
    local winner,order = nil,math.huge
    for id,e in self.entries do
        if e.kind=="Public" then
            if not first or e.order<self.entries[first].order then
                second,first = first,id
            elseif not second or e.order<self.entries[second].order then
                second = id
            end
        elseif (e.kind=="Solo" or e.kind=="Pair") and e.order<order then
            winner,order = {id,e.other},e.order
        end
    end
    if second and self.entries[second].order<order then winner={first,second} end
    if winner then
        for _,id in winner do self.entries[id]=nil end
    end
    return winner
end

return Lineup
