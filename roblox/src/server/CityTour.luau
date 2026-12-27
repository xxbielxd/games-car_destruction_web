-- Studio tour from the garage street. Steer and brake the live chassis to the cinema.
local Tour={}
function Tour.new(coast,now)
    local path=if coast then {{-110,306},{226,306},{226,255}}
        else {{-110,22},{110,22},{110,306},{226,306},{226,255}}
    return {name=if coast then "ORLA" else "PRAÇA",path=path,point=1,start=now}
end

function Tour.step(t,now,x,z,fx,fz,speed)
    local point=t.path[t.point]
    local dx,dz=point[1]-x,point[2]-z
    local distance=math.sqrt(dx*dx+dz*dz)
    local last=t.point==#t.path
    if now-t.start>36 then return 0,0,true,"FALHA" end
    if last and (t.done or distance<2+speed^2/200) then
        t.done=true
        local result
        if speed<1 then result=if distance<9 then "OK" else "FALHA" end
        return 0,0,true,result
    end
    if not last and distance<34 then
        t.point+=1
        return Tour.step(t,now,x,z,fx,fz,speed)
    end
    local angle=math.atan2(fx*dz-fz*dx,fx*dx+fz*dz)
    local steer=math.clamp(angle*1.7,-1,1)
    local goal=if last then 21 elseif math.abs(angle)>0.27 then 23 else math.clamp(17+(distance-32)*0.47,23,64)
    return if speed<goal then 1 else 0,steer,speed>goal+6
end

return Tour
