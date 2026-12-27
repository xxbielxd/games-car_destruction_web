-- Pending tickets protect a spot until the car itself is visible to the next query.
-- All callbacks are synchronous. Never clear a newer ticket on timeout or failure.
local Parking={}
Parking.__index=Parking

function Parking.new(spots)
    return setmetatable({spots=spots,bySpot={},byOwner={}},Parking)
end

function Parking:cancel(ticket)
    if ticket and self.byOwner[ticket.owner]==ticket then
        self.byOwner[ticket.owner],self.bySpot[ticket.spot]=nil,nil
    end
end

function Parking:reserve(owner,now,clear)
    local current=self.byOwner[owner]
    if current and current.expires>now then return nil end
    self:cancel(current)
    for _,spot in self.spots do
        local other=self.bySpot[spot]
        if other and now>=other.expires then self:cancel(other) end
        if not self.bySpot[spot] and clear(spot) then
            local ticket={spot=spot,owner=owner,expires=now+2}
            self.byOwner[owner],self.bySpot[spot]=ticket,ticket
            return ticket
        end
    end
end

function Parking:place(owner,ticket,now,clear,put)
    if not ticket or self.byOwner[owner]~=ticket then return false end
    local ok,placed=pcall(function()
        if now>=ticket.expires or not clear(ticket.spot) then return false end
        put(ticket.spot)
        return true
    end)
    self:cancel(ticket)
    if not ok then error(placed,0) end
    return placed
end

return Parking
