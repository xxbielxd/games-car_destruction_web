-- Studio. Follow a straight line under the same throttle and brakes as a driver.
-- x,z are local starts. The endpoint is measured in the direction of travel.
local Q = {}

function Q.routes(h)
    return {
        {name="PRAÇA",x=-117,z=h.crossing,dx=1,dz=0,brake=181,min=211,max=242,limit=5},
        {name="BECO",x=110,z=99,dx=0,dz=-1,brake=135,min=165,max=195,limit=5},
        {name="FACHADA",x=-220,z=295,dx=0,dz=-1,brake=44,min=38,max=41,limit=3},
    }
end

-- Drive in from the street towards the back of the occupied chair.
function Q.terrace(h,x,z,front)
    local start=x-front*60
    if math.abs(front)~=1 or not h.inBounds(start,z) then return nil end
    return {name="VARANDA",x=start,z=z,dx=front,dz=0,brake=42,min=51.5,max=54,limit=4}
end

function Q.step(route,trial,age,x,z,speed)
    local a,b=x-route.x,z-route.z
    local dist=a*route.dx+b*route.dz
    local side=math.abs(a*route.dz-b*route.dx)
    if side>1.5 or dist>route.max or dist< -1 or age>route.limit then return "fail",dist end
    if dist>=route.brake or age>=route.limit-1 then trial.stopping=true end
    if trial.stopping and speed<1 then
        return if dist>=route.min then "pass" else "fail",dist
    end
    return if trial.stopping then "brake" else "gas",dist
end

function Q.walkerOk(peak,health,initial,crossed)
    return crossed and peak<0.5 and health==initial
end

return Q
