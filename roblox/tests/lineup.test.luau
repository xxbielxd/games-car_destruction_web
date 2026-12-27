local Lineup = require("../src/server/Lineup")
local q = Lineup.new()
assert(q:enter(-1,"Public") and not q:enter(-1,"Solo") and not q:take(0))
assert(q:enter(2,"Solo") and q:enter(3,"Public"))
assert(q:take(0)[1]==2)
local function confirmed()
    assert(not q:take(200))
    local c=q.check
    for _,id in c.ids do assert(q:confirm(id,c.token,201)) end
    return q:take(201)
end
local pair = confirmed()
assert(pair[1]==-1 and pair[2]==3 and not q:take(0))
assert(not q:enter(1,"Guest") and not q:invite(1,2,0))
assert(q:enter(1,"Host") and not q:invite(1,1,0))
assert(q:invite(1,2,0) and not q:invite(1,3,0))
local old = q.entries[2].token
assert(not q:take(0) and not q:accept(3,old,1) and not q:accept(1,old,1))
assert(not q:accept(2,old,30) and q:expire(30))
assert(not q.entries[2] and q.entries[1].kind=="Host")
assert(q:invite(1,2,31) and not q:accept(2,old,32))
assert(q:cancel(2) and q:invite(1,2,33))
assert(q:cancel(1) and not q.entries[2] and not q:take(0))
assert(q:enter(1,"Host") and q:invite(1,2,40))
assert(q:enter(3,"Public") and q:accept(2,q.entries[2].token,41) and q:enter(4,"Public"))
assert(not q:expire(200))
pair=confirmed()
assert(pair[1]==1 and pair[2]==2 and confirmed()[1]==3)
assert(q:enter(1,"Host") and q:invite(1,2,50))
assert(q:accept(2,q.entries[2].token,51) and q:cancel(2) and not q:take(0))
for i=1,100 do assert(q:enter(i,"Public")) end
for i=1,100,3 do q:cancel(i) end
local last = 0
for i=1,33 do
    local p = confirmed()
    assert(p[1]>last and p[2]>p[1])
    last=p[2]
end
assert(not next(q.entries))
print("T17: pending rival, FIFO, solo, private seat, expiry, stale consent, departure OK")
