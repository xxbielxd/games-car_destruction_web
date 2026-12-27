-- Walkers and drivers share the whole dock. Pavement edges only change the surface.
local H = {origin=720,halfX=97,halfZ=68,outerX=168,outerZ=138,bays={-41,-55,-69},
    centers={-55,0,55},frontage=42,tables={-16,6,36},crossing=22}

function H.inside(x,z)
    return math.abs(x)<H.halfX and math.abs(z)<H.halfZ
end

function H.inBounds(x,z)
    return math.abs(x)<H.outerX and math.abs(z)<H.outerZ
        and math.abs(x)+math.abs(z)<H.outerX+H.outerZ-31
end

function H.start(index)
    return -119-(index-1)*13,48-(index-1)*28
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

-- Move behind the chair, clear of both the backrest and automatic reseating.
function H.stand(x,z,frontX,frontZ)
    local px,pz=x-frontX*4.15,z-frontZ*4.15
    if H.inside(px,pz) then return px,pz end
end

-- The R6 root rests three studs above the pavement when both feet are down.
function H.standing(dx,y,dz)
    return dx*dx+dz*dz<1 and math.abs(y-3)<0.35
end

function H.lap(t)
    return if t<1.6 then 1 else 0,0,t>=1.6
end

return H
