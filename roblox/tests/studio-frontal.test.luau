local trial=require("../src/shared/StudioFrontal")

local function pilot(slot,session)
    local s=if slot==1 then 1 else -1
    local car={Position={X=0,Z=s*120},CFrame={LookVector={Z=-s}},AssemblyLinearVelocity={Magnitude=0},
        SessionId=session}
    function car:GetAttribute(k) return self[k] end
    function car:SetAttribute(k,v) assert(k=="FrontalAt") self[k]=v end
    return {slot=slot,car=car,stats={life=200}}
end
local a,b=pilot(1,10),pilot(2,27)
local duel={drivers={a,b},phase="countdown"}
local function request(driver,t) return trial.request(duel,driver,driver.car.SessionId,t) end
assert(not request(a,1))
duel.phase="live"
assert(not request(pilot(0,17),2) and not request(pilot(2,27),2))
assert(not trial.request(duel,a,9,2) and not duel.frontal)
assert(request(a,3) and not a.car.FrontalAt)
assert(request(a,4) and not duel.frontal.first)
request(a,5)
request(b,25)
assert(duel.frontal.first==2 and not b.car.FrontalAt)
a.car.Position.X=2
request(a,27)
assert(not duel.frontal.first and not b.car.FrontalAt)
a.car.Position.X=0
b.car.AssemblyLinearVelocity.Magnitude=3
request(b,28)
assert(not duel.frontal.first)
b.car.AssemblyLinearVelocity.Magnitude=0
request(a,30)
request(b,32)
assert(a.car.FrontalAt==33 and b.car.FrontalAt==33)
request(a,34)
assert(a.car.FrontalAt==33)
assert(not trial.control(33,32,true,false))
local gas,brake=trial.control(33,34,true,false)
assert(gas==1 and not brake)
gas,brake=trial.control(33,34,false,false)
assert(gas==0 and brake)
gas,brake=trial.control(33,36,true,false)
assert(gas==0 and brake)
assert(not trial.control(33,34,true,true) and not trial.control(33,37,true,false))
print("T06: two local drivers, expiry, cancellation, time window and braking OK")
