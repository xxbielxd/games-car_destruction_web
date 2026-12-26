local h = require("../src/shared/Harbor")
local yard = require("../src/shared/Yard")
assert(h.origin-h.outerX > yard.x+250 and h.inside(0,22) and not h.onTrack(0,22))
for i,bay in h.bays do
    assert(h.inside(bay,-22) and h.inside(bay+6,-22))
    assert(h.near(bay+6,3,-22,bay,-22) and not h.near(0,3,22,bay,-22))
    local x,z = h.start(i)
    for _,d in {-7,7} do assert(h.onTrack(x+d,z+d)) end
    if i>1 then
        local a,b=h.start(i-1)
        assert((x-a)^2+(z-b)^2>14^2)
    end
end
for _,s in {-1,1} do
    assert(not h.onTrack(s*170,0) and not h.onTrack(0,140*s) and not h.onTrack(160*s,130*s))
    assert(h.onTrack(132*s,0) and h.onTrack(0,102*s))
end
assert(not h.near(0,100,0,0,0) and not h.near(0,2,13,0,0))
for _,x in {44,65} do
    for _,z in {-16,10,32} do
        for _,dir in {{1,0},{-1,0},{0,1},{0,-1}} do
            local dx,dz=dir[1],dir[2]
            local sx,sz=x-5.35*dx,z-5.35*dz
            local px,pz=h.stand(sx,sz,dx,dz)
            assert(h.inside(px,pz) and (px-sx)*dx+(pz-sz)*dz < -4)
            assert((px-x)^2+(pz-z)^2>9^2)
        end
    end
end
assert(not h.stand(96,1,-1,0))
assert(h.controls(0,1,-1,false)==1 and not h.controls(0,2,1,false))
assert(not h.controls(0,1,0/0,true) and not h.controls(0,1,0,1))
local gas,steer,brake=h.controls(0.36,1,1,false)
assert(gas==0 and steer==0 and brake)
local drive = require("../src/shared/Drive")
for _,hz in {30,60,120} do
    for i=1,3 do
        local x,z = h.start(i)
        local start,speed = z,0
        for j=1,3*hz do
            local g,s,b=h.lap(j/hz)
            speed=drive.step(speed,g,b,1/hz)
            z-=speed/hz
            assert(s==0 and h.onTrack(x,z))
        end
        assert(speed==0 and start-z>68 and start-z<80)
    end
end
print("T16: pedestrian limits, bays, driving lane separation, proximity and idle brake OK")
