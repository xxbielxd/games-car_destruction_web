local tour=require("../src/server/CityTour")
local drive=require("../src/shared/Drive")
local h=require("../src/shared/Harbor")
for _,coast in {false,true} do
    local _,_,_,out=tour.step(tour.new(coast,0),37,-110,-172,0,1,0)
    assert(out=="FALHA")
    for _,hz in {30,60,120} do
        local t=tour.new(coast,0)
        local dt=1/hz
        local x,z,angle,speed,wheel,slip=-110,-172,math.pi/2,0,0,0
        local result,center=nil,false
        for i=1,37*hz do
            local fx,fz=math.cos(angle),math.sin(angle)
            local g,s,b,done=tour.step(t,i*dt,x,z,fx,fz,speed)
            if done then result=done break end
            wheel=drive.steering(wheel,s,dt)
            local a,l,yaw=drive.corner(speed,slip,g,wheel,b,dt)
            x+=(a*fx-l*fz)*dt
            z+=(a*fz+l*fx)*dt
            local delta=-yaw*dt
            angle+=delta
            speed,slip=a*math.cos(delta)+l*math.sin(delta),l*math.cos(delta)-a*math.sin(delta)
            assert(h.inBounds(x,z))
            if math.abs(x)<10 and math.abs(z-22)<6 then center=true end
            assert(not (z>235 and z<285 and math.abs(x)<80),"crossed mirante")
        end
        assert(result=="OK" and center~=coast,string.format("T19 %s, %d Hz, %.1f %.1f",t.name,hz,x,z))
    end
end
print("T19: arcade steering and braking to the Cine 07 via plaza and coast at 30/60/120 Hz OK")
