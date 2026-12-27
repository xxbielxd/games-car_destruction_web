local trial=require("../src/server/QuayTrial")
local h=require("../src/shared/Harbor")
local drive=require("../src/shared/Drive")
local routes=trial.routes(h)
assert(routes[2].x==h.pitchX/2 and routes[3].z-250-5.5==39.5)
assert(trial.walkerOk(0.05,100,100,true))
assert(not trial.walkerOk(0.5,100,100,true))
assert(not trial.walkerOk(0,99,100,true))
assert(not trial.walkerOk(0,100,100,false))
assert(not trial.terrace(h,-160,163,0) and not trial.terrace(h,310,163,-1))
for _,z in h.tables do
    for _,dir in {-1,1} do
        local x=-220-dir*59.35
        local route=trial.terrace(h,x,z,dir)
        assert(math.abs(route.x+60*route.dx-x)<0.01 and route.z==z)
        table.insert(routes,route)
    end
end
for i,route in routes do
    assert(trial.step(route,{},0,route.x,route.z,0)=="gas")
    assert(trial.step(route,{},5.5,route.x,route.z,0)=="fail")
    assert(trial.step(route,{},2,route.x+route.dz*2,route.z-route.dx*2,5)=="fail")
    for _,hz in {30,60,120} do
        local function check(block)
            local phase,t={},0
            local speed,travel=0,0
            while t<6 do
                local x,z=route.x+route.dx*travel,route.z+route.dz*travel
                local state=trial.step(route,phase,t,x,z,speed)
                if state=="fail" or state=="pass" then return state end
                assert(h.inBounds(x,z))
                speed=drive.step(speed,if state=="gas" then 1 else 0,state=="brake",1/hz)
                travel+=speed/hz
                if block and travel>=block then travel,speed=block,0 end
                t+=1/hz
            end
        end
        assert(check(if i==3 then 39.5 elseif i>3 then 52.9 else nil)=="pass")
        assert(check(10)=="fail")
        if i>=3 then assert(check(nil)=="fail") end
    end
end
print("T19: plaza, avenue, cafe wall and six terrace seats, obstruction, overshoot, drift and timeout OK")
