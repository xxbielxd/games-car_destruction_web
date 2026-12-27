-- Local X grows east, Z south. The HUD, world, parking checks and routes use this plan.
local H={origin=1050,outerX=360,outerZ=336,pitchX=220,pitchZ=204,crossing=22,
    bays={-239,-201},models={"BRASA GT","MARÉ SUV"},tables={163,185,215},
    destinations={
        {"Garagem",-220,-204},{"Solo",0,-204},{"Duelo",220,-204},
        {"Vagas",-220,0},{"Praça",0,0},{"Amigos",220,0},
        {"Café",-220,204},{"Mirante",0,204},{"Cine 07",220,204},
    },spots={}}
for col=12,1,-1 do
    for _,s in {-1,1} do
        table.insert(H.spots,{id=string.format("%s%02d",if s<0 then "A" else "B",col),
            x=-220+(col-6.5)*13,z=s*25,dir=-s})
    end
end

function H.inBounds(x,z)
    return math.abs(x)<H.outerX and math.abs(z)<H.outerZ
end

function H.district(x,z)
    return 5+math.clamp(math.round(x/H.pitchX),-1,1)+3*math.clamp(math.round(z/H.pitchZ),-1,1)
end

function H.distance(target,x,z)
    local site=H.destinations[target]
    if site then return math.round(math.sqrt((x-site[2])^2+(z-site[3])^2)) end
end

function H.exitSide(left,right)
    if left then return -1 end
    if right then return 1 end
end

function H.inLot(x,z)
    return math.abs(x+220)<84 and math.abs(z)<75
end

function H.selection(index)
    return type(index)=="number" and H.models[index]~=nil
end

function H.controls(age,gas,steer,brake)
    if age>0.35 then return 0,0,true end
    if (gas~=0 and gas~=1 and gas~=-1) or (steer~=0 and steer~=1 and steer~=-1)
        or type(brake)~="boolean" then return nil end
    return gas,steer,brake
end

function H.near(x,y,z,tx,tz)
    return y>-2 and y<10 and (tx-x)^2+(tz-z)^2<=12^2
end

-- Prefer the back of the chair. Step sideways when a parked car blocks it.
function H.stand(x,z,frontX,frontZ,clear)
    local px,pz=x-frontX*4.15,z-frontZ*4.15
    for _,offset in {0,6.5,-6.5,10,-10} do
        local sx,sz=px-frontZ*offset,pz+frontX*offset
        if H.inBounds(sx,sz) and (not clear or clear(sx,sz)) then return sx,sz end
    end
end

-- The R6 root rests three studs above the pavement when both feet are down.
function H.standing(dx,y,dz)
    return dx*dx+dz*dz<1 and math.abs(y-3)<0.35
end

function H.lap(t)
    return if t<1.6 then 1 else 0,0,t>=1.6
end

return H
