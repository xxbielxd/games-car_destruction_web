local rules = require("../src/shared/MatchRules")
local drive = require("../src/shared/Drive")
assert(rules.join(1) == "solo")
assert(rules.join(2) == "duel")
assert(rules.join(2,nil,{}) == "watch")
assert(rules.join(3,{}) == "watch")
assert(rules.leaving(1,"grid",1) == "grid")
assert(rules.leaving(0,"live",2) == "watch")
assert(rules.leaving(2,"result",1) == "wait")
assert(rules.leaving(1,"live",0) == "empty")
for _,phase in {"countdown","live"} do
    for slot=1,2 do
        local action,winner = rules.leaving(slot,phase,1)
        assert(action == "award" and winner == 3-slot)
    end
end
local function valid(slot,token,gas,steer,brake,action)
    return rules.intent(drive.axis,slot,7,token,gas,steer,brake,action)
end
assert(valid(1,7,1,-1,false) and valid(2,7,0,0,false,"start") and valid(2,7,-1,0,true,true))
assert(not valid(0,7,1,0,false) and not valid(nil,7,1,0,false))
assert(not valid(1,6,1,0,false) and not valid(2,8,0,0,true))
for _,action in {"mode","new","T01","timer","V",false,3,{}} do
    assert(not valid(1,7,0,0,false,action))
end
for _,value in {2,-10,0/0,math.huge,true,{},"1",0.8} do
    assert(not valid(2,7,value,0,false) and not valid(2,7,0,value,false))
end
assert(not valid(2,7,0,1,1))
local gas,steer,brake = rules.inputs(0.34,0,1,-1,false)
assert(gas==1 and steer==-1 and not brake)
gas,steer,brake = rules.inputs(0.36,0,1,-1,false)
assert(gas==0 and steer==0 and brake)
print("T06: two slots, late spectator, exit, stale input, axis validation and timeout OK")
