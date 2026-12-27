local h = require("../src/shared/Harbor")
local yard = require("../src/shared/Yard")
assert(h.origin-h.outerX>yard.x+250 and h.inBounds(0,22))
assert(#h.destinations==9 and #h.spots==24)
assert(not h.distance(nil,0,0) and h.distance(9,0,0)==300)
for i,site in h.destinations do
    assert(h.distance(i,site[2],site[3])==0 and h.distance(i,site[2]+3,site[3]-4)==5)
    assert(h.district(site[2],site[3])==i)
    for _,sign in {-1,1} do
        assert(h.inBounds(site[2]+sign*109,site[3]+sign*101))
    end
end
for x=-330,330 do assert(h.inBounds(x,h.crossing) and h.inBounds(x,306)) end
for z=-306,306 do assert(h.inBounds(110,z) and h.inBounds(-110,z)) end
for _,s in {-1,1} do
    assert(not h.inBounds(360*s,0) and not h.inBounds(0,336*s))
    assert(h.inBounds(352*s,328*s))
end
for i,bay in h.bays do
    assert(h.inBounds(bay,-188) and h.near(bay+6,3,-188,bay,-188) and not h.near(0,3,22,bay,-188))
    assert(h.selection(i))
end
assert(not h.selection(3) and not h.selection(-1) and not h.selection("1"))
assert(h.exitSide(true,true)==-1 and h.exitSide(false,true)==1 and not h.exitSide(false,false))
for i,spot in h.spots do
    assert(h.inLot(spot.x,spot.z) and h.district(spot.x,spot.z)==4)
    assert(spot.dir*spot.z<0)
    for j=1,i-1 do
        local b=h.spots[j]
        assert(spot.id~=b.id and (math.abs(spot.x-b.x)>=13 or math.abs(spot.z-b.z)>15))
    end
end
assert(not h.near(0,100,0,0,0) and not h.near(0,2,13,0,0))
for _,x in {-274,-166} do
    for _,z in h.tables do
        for _,dir in {{1,0},{-1,0},{0,1},{0,-1}} do
            local dx,dz=dir[1],dir[2]
            local sx,sz=x-5.35*dx,z-5.35*dz
            local px,pz=h.stand(sx,sz,dx,dz)
            assert(h.inBounds(px,pz) and (px-sx)*dx+(pz-sz)*dz < -4)
            assert((px-x)^2+(pz-z)^2>9^2)
            for _,side in {1,-1} do
                local function open(cx,cz)
                    local lateral=(cz-pz)*dx-(cx-px)*dz
                    return lateral*side>6
                end
                local ax,az=h.stand(sx,sz,dx,dz,open)
                assert(open(ax,az) and math.abs((ax-px)^2+(az-pz)^2-6.5^2)<0.01)
            end
            assert(not h.stand(sx,sz,dx,dz,function() return false end))
            assert(not h.standing(sx-px,4.88,sz-pz)) -- on top of the seat
            assert(not h.standing(sx-px,3,sz-pz))
        end
    end
end
assert(not h.stand(358,1,-1,0))
assert(h.standing(0,3.03,0))
assert(not h.standing(0,4.88,0))
assert(h.controls(0,1,-1,false)==1 and not h.controls(0,2,1,false))
assert(not h.controls(0,1,0/0,true) and not h.controls(0,1,0,1))
local gas,steer,brake=h.controls(0.36,1,1,false)
assert(gas==0 and steer==0 and brake)
local drive = require("../src/shared/Drive")
for _,hz in {30,60,120} do
    for _,x in {-110,110,-330} do
        local z=22
        local start,speed = z,0
        for j=1,3*hz do
            local g,s,b=h.lap(j/hz)
            speed=drive.step(speed,g,b,1/hz)
            z-=speed/hz
            assert(s==0 and h.inBounds(x,z))
        end
        assert(speed==0 and start-z>68 and start-z<80)
    end
end
print("T16/T18/T19: nine blocks, 24 spots, aisles, doors, cafe exit, proximity and braking OK")
