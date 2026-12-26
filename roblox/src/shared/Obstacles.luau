-- All islands are axis-aligned. hx and hz are half extents, in studs.
local Obstacles = {islands={},crates={},breakSpeed=22}
for _,x in {-1,1} do
    for _,z in {-1,1} do
        table.insert(Obstacles.islands,{x=32*x,z=62*z,hx=4,hz=9})
        table.insert(Obstacles.crates,{x=57*x,z=46*z,hx=3.5,hz=3.5})
    end
end

-- Separating axes of the obstacle and the oriented arcade chassis. The normal
-- points from the car into the obstacle. A tangent scrape has zero closing speed.
function Obstacles.gap(box,x,z,fx,fz)
    local dx,dz = box.x-x,box.z-z
    local ax,az = math.abs(fx),math.abs(fz)
    local gap = math.abs(dx)-box.hx-5.5*ax-3.3*az
    local nx,nz = math.sign(dx),0
    local cross = math.abs(dz)-box.hz-5.5*az-3.3*ax
    if cross > gap then gap,nx,nz = cross,0,math.sign(dz) end
    local along = dx*fx+dz*fz
    local nose = math.abs(along)-5.5-box.hx*ax-box.hz*az
    if nose > gap then gap,nx,nz = nose,math.sign(along)*fx,math.sign(along)*fz end
    local side = dz*fx-dx*fz
    local door = math.abs(side)-3.3-box.hx*az-box.hz*ax
    if door > gap then gap,nx,nz = door,-math.sign(side)*fz,math.sign(side)*fx end
    return gap,nx,nz
end

function Obstacles.breaks(box,x,z,fx,fz,vx,vz,dt)
    local gap,nx,nz = Obstacles.gap(box,x,z,fx,fz)
    local speed = vx*nx+vz*nz
    if speed < Obstacles.breakSpeed or gap > speed*math.min(dt,1/20)+0.15 then return false end
    -- Confirm overlap on the other axes too, before breaking a corner.
    local t = math.max(0,gap/speed)
    return Obstacles.gap(box,x+t*vx,z+t*vz,fx,fz) <= 0.16
end

-- Choose the nearer free side of the first island obstructing the chase.
function Obstacles.detour(x,z,tx,tz)
    local dx,dz = tx-x,tz-z
    local length = math.sqrt(dx*dx+dz*dz)
    if length < 18 then return tx,tz end
    local best,px,pz = math.min(length,58),tx,tz
    for _,box in Obstacles.islands do
        local bx,bz = box.x-x,box.z-z
        local along = (bx*dx+bz*dz)/length
        if along <= 0 or along >= best then continue end
        if math.abs(dz) >= math.abs(dx) then
            local offset = dx*bz/dz-bx
            if math.abs(offset) < box.hx+7 and bz*dz > 0 then
                best = along
                px = box.x + (if offset < 0 then -1 else 1)*(box.hx+11)
                pz = box.z - math.sign(dz)*math.min(box.hz,math.abs(bz)*0.45)
            end
        else
            local offset = dz*bx/dx-bz
            if math.abs(offset) < box.hz+7 and bx*dx > 0 then
                best = along
                pz = box.z + (if offset < 0 then -1 else 1)*(box.hz+11)
                px = box.x - math.sign(dx)*math.min(box.hx,math.abs(bx)*0.45)
            end
        end
    end
    return px,pz
end

-- Reserve enough space for any heading during an assisted recovery.
function Obstacles.clear(x,z,box)
    local dx,dz = x-box.x,z-box.z
    local ox,oz = box.hx+6.6-math.abs(dx),box.hz+6.6-math.abs(dz)
    if ox > 0 and oz > 0 then
        if ox < oz then x += if dx < 0 then -ox else ox
        else z += if dz < 0 then -oz else oz end
    end
    return x,z
end

return Obstacles
