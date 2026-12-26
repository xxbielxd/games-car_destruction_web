local objects = require("../src/shared/Obstacles")
local pressure = require("../src/server/Pressure")
local probe = require("../src/server/CombatProbe")
local input = require("../src/shared/TrialInput")
local key = require("../src/shared/ProbeKey")
local drive = require("../src/shared/Drive")
assert(key("P",true)==nil and key("P",false)=="P")
assert(key("Q",true)=="pinIsland" and key("Q",false)=="duel")
assert(key("K",true)=="slowK" and key("V",true)=="timer" and key("B",true)=="island")
assert(probe.allowed("pinIsland") and probe.speed("pinIsland")==0)
assert(#objects.islands==4 and #objects.crates==4)
for _,box in objects.islands do
    local x,z = box.x,box.z
    local body = {Position={X=x,Z=z+box.hz+5.5,Y=1.2},Size={X=6.6,Z=11},
        CFrame={RightVector={X=1,Z=0},LookVector={X=0,Z=-1},UpVector={Y=1}}}
    assert(pressure.pinned(body,{X=0,Z=-1}))
    assert(not pressure.pinned(body,{X=0,Z=1}))
    assert(not pressure.pinned(body,{X=1,Z=0}))
    body.Position.Y = 4
    assert(not pressure.pinned(body,{X=0,Z=-1}))
    for _,sign in {-1,1} do
        local px,pz = objects.detour(x,z+sign*40,x,z-sign*45)
        assert(math.abs(px-x)>box.hx+6.6 and (pz-z)*sign>0)
        px,pz = objects.detour(x+sign*40,z,x-sign*35,z)
        assert(math.abs(pz-z)>box.hz+6.6 and (px-x)*sign>0)
        px,pz = objects.clear(x+sign*5,z,box)
        assert(math.abs(px-x) >= box.hx+6.59 and pz==z)
    end
    assert(objects.gap(box,0,z,0,-1)>20)
end
local x,z = objects.detour(0,100,0,-120)
assert(x==0 and z==-120)
for _,box in objects.crates do
    local x,z = box.x,box.z
    for _,sign in {-1,1} do
        local gap,dx,dz = objects.gap(box,x,z+sign*9,0,-sign)
        assert(gap==0 and dx==0 and dz==-sign)
        assert(not objects.breaks(box,x,z+sign*9,0,-sign,96,0,1/60),"tangent")
        assert(not objects.breaks(box,x,z+sign*9,0,-sign,0,sign*60,1/60),"retreat")
        assert(not objects.breaks(box,x,z+sign*9,0,-sign,0,-sign*21.9,1/60),"too slow")
        for _,hz in {30,60,120} do
            for _,v in {22,96,135} do
                assert(objects.breaks(box,x,z+sign*(9+0.99*v/hz),0,-sign,0,-sign*v,1/hz))
                assert(not objects.breaks(box,x+10,z+sign*10,0,-sign,0,-sign*v,1/hz),"clearance")
                assert(not objects.breaks(box,x,z+sign*20,0,-sign,0,-sign*v,1/hz))
            end
        end
    end
    local u = math.sqrt(0.5)
    assert(objects.breaks(box,x+7.5,z+7.5,-u,-u,-60,-60,1/60),"diagonal")
end
for _,name in {"B","island"} do
    assert(probe.allowed(name) and probe.speed(name)==0)
    assert(input(name,1.5)==1)
    local gas,brake = input(name,2)
    assert(gas==0 and brake)
end
-- T07: two clients must pass one row of boxes and stop before the other.
local function stopAt(start,signal,hz,delay)
    local z,speed,wait = start,0,nil
    for frame=1,5*hz do
        if z<=signal and not wait then wait=frame+math.ceil(delay*hz) end
        local brake = wait and frame>=wait
        speed = drive.step(speed,if brake then 0 else 1,brake,1/hz)
        z -= speed/hz
        if speed==0 then return z end
    end
    error("no stop")
end
for _,hz in {30,60,120} do
    -- Even 80 ms between server detection and client braking spoils the old run.
    assert(stopAt(108,6.7,hz,0.08)<-37,"old run fails to stop before second row")
    for _,delay in {0,0.08,0.15,0.2} do
        local z = stopAt(78,20,hz,delay)
        assert(z<=6.7 and z > -37,tostring(z))
    end
end
print("Roadblocks: separating axes, glancing blows, break speed, pin, recovery and detour OK")
