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
        local result,center,peak=nil,false,0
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
            peak=math.max(peak,speed)
            assert(h.inBounds(x,z))
            if math.abs(x)<10 and math.abs(z-22)<6 then center=true end
            assert(not (z>235 and z<285 and math.abs(x)<80),"crossed mirante")
        end
        assert(result=="OK" and center~=coast,string.format("T19 %s, %d Hz, %.1f %.1f",t.name,hz,x,z))
        if coast then assert(peak>=95 and peak<=96.1,"velocidade de cruzeiro") end
    end
end
for _,hz in {30,60,120} do
    for _,gap in {8,107,260} do
        local t=tour.new(true,0)
        local dt,speed,z,result=1/hz,0,-172,nil
        for i=1,8*hz do
            local blocked=gap<=tour.sight(t,speed)
            local gas,steer,brake,done=tour.step(t,i*dt,-110,z,0,1,speed,blocked)
            if blocked then assert(brake and gas==0 and steer==0) end
            if done then result=done break end
            speed=drive.step(speed,gas,brake,dt)
            gap-=speed*dt
            z+=speed*dt
            assert(gap>1,"bateu no carro parado")
        end
        assert(result=="VIA OCUPADA" and speed<1 and t.point==1)
    end
end
local short=tour.new(false,0)
tour.step(short,1,-110,-100,0,1,32,true)
local g,_,b,done=tour.step(short,3,-110,-95,0,1,0,false)
assert(g==1 and not b and not done and not short.waiting)
print("T19: stop before parked car, wait, resume and return control OK")
print("T19: arcade steering and braking to the Cine 07 via plaza and coast at 30/60/120 Hz OK")
