local arm=require("../src/client/CameraArm")
local yard=require("../src/shared/Yard")

-- D55: the unadjusted eye crossed the south gate or the stack of containers.
for _,radius in {19,21} do
    for _,s in {-1,1} do
        local t,up=arm(yard,0,(yard.z-6)*s,0,radius*s)
        assert(t>0 and t*radius<=5 and up>7)
        assert(arm(yard,0,(yard.z-6)*s,0,-radius*s)==1)
        t,up=arm(yard,(yard.x-5)*s,0,radius*s,0)
        assert(t>0 and t*radius<=4 and up>7)
        assert(arm(yard,(yard.x-5)*s,0,0,radius)==1)
    end
    for i=0,359 do
        local dx,dz=math.sin(math.rad(i))*radius,math.cos(math.rad(i))*radius
        local full,up=arm(yard,0,0,dx,dz)
        assert(full==1 and up==0)
        for _,x in {-85,85} do
            for _,z in {-155,155} do
                local t,rise=arm(yard,x,z,dx,dz)
                assert(t>0 and t<=1 and rise>=0 and rise<=11)
                assert(math.abs(x+t*dx)<=yard.x-1.24 and math.abs(z+t*dz)<=yard.z-1.24)
            end
        end
    end
end
local previous=1
for i=0,850 do
    local t=arm(yard,i/10,0,21,0)
    assert(t<=previous and previous-t<0.005)
    previous=t
end
print("T06: chase camera clears gates and containers at walls and corners OK")
