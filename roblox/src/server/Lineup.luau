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
    if self.check and table.find(self.check.ids,id) then self.check=nil end
    self.entries[id] = nil
    if e.other then
        self.entries[e.other] = nil
        if e.kind=="Offered" then self:enter(e.other,"Host") end
    end
    return true
end

function Lineup:expire(now)
    local expired = {}
    for id,e in self.entries do
        if e.kind=="Offered" and now>=e.expires then
            self:cancel(id)
            expired[id],expired[e.other]="invite","invite"
        end
    end
    local c=self.check
    if c and now>=c.deadline and not self:complete() then
        self.check=nil
        for _,id in c.ids do
            if self.entries[id] and not c.yes[id] then self:cancel(id) end
            expired[id]="confirm"
        end
    end
    return if next(expired) then expired else false
end

function Lineup:accept(id,token,now)
    local e = self.entries[id]
    if not e or e.kind~="Offered" or e.token~=token or now>=e.expires then return false end
    local order = self:ticket()
    self.entries[e.other] = {kind="Pair",order=order,other=id}
    self.entries[id] = {kind="Guest",order=order,other=e.other}
    return true
end

-- Waiting players keep their original entries until the track is actually assigned.
function Lineup:position(id)
    local e=self.entries[id]
    if not e or e.kind~="Public" then return nil end
    local rank=1
    for _,other in self.entries do
        if other.kind=="Public" and other.order<e.order then rank+=1 end
    end
    return rank
end

function Lineup:status(id)
    local c=self.check
    local i=c and table.find(c.ids,id)
    if i then return c.ids[3-i],c.token,c.yes[id]==true,c.deadline end
    local e=self.entries[id]
    if e then return e.other,e.token or e.order,nil,e.expires end
end

function Lineup:complete()
    local c=self.check
    return c and c.yes[c.ids[1]] and c.yes[c.ids[2]]
end

function Lineup:confirm(id,token,now)
    local c=self.check
    if not c or token~=c.token or now>=c.deadline or c.yes[id] or not table.find(c.ids,id) then
        return false
    end
    c.yes[id]=true
    return true
end

local function available(ids,canEnter)
    if canEnter then
        for _,id in ids do
            if not canEnter(id) then return false end
        end
    end
    return true
end

-- Called only when the arena is free, after expiring old offers.
function Lineup:take(now,canEnter)
    if self.check then
        local ids=self.check.ids
        if not self:complete() or not available(ids,canEnter) then return nil end
        self.check=nil
        for _,id in ids do self.entries[id]=nil end
        return ids
    end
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
    if not winner or not available(winner,canEnter) then return nil end
    if #winner==1 then
        self.entries[winner[1]]=nil
        return winner
    end
    self.check={ids=winner,token=self:ticket(),deadline=now+20,yes={}}
    return nil
end

return Lineup
