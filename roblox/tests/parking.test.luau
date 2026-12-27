local Parking=require("../src/server/Parking")
local p=Parking.new({"A01","A02"})
local occupied={A01=true}
local function free(s) return not occupied[s] end
local function put(s) assert(free(s)) occupied[s]=true end
local a=p:reserve(1,0,free)
assert(a.spot=="A02" and not p:reserve(1,0,free) and not p:reserve(2,0,free))
assert(not p:place(2,a,0,free,put))
occupied.A02=true -- someone walked in
assert(not p:place(1,a,0,free,put) and not p:reserve(1,0,free))
occupied.A02=nil
local old=p:reserve(1,1,free)
local newer=p:reserve(2,3,free)
p:cancel(old)
assert(not p:place(1,old,3,free,put) and not p:reserve(3,3,free))
assert(p:place(2,newer,3,free,put))
assert(not p:place(2,newer,3,free,put) and not p:reserve(1,4,free))
occupied.A02=nil
local bad=p:reserve(3,4,free)
assert(not pcall(function() p:place(3,bad,4,free,function() error("failed assembly") end) end))
local nextTicket=p:reserve(3,4,free)
assert(nextTicket and not p:place(3,nextTicket,6,free,put))
local first=p:reserve(2,7,free)
p:cancel(first)
local second=p:reserve(2,7,free)
assert(not p:place(2,first,7,free,put) and p:place(2,second,7,free,put))
print("T18: contention, idempotence, obstruction, owner, timeout, stale callback and rollback OK")
