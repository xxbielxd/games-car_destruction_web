-- Keep the eye on the track side of scenery, including non-queryable props.
-- Compress the boom along its own direction, so wall contact cannot flip yaw.
local function reach(position,offset,bound)
    if math.abs(offset)<1e-6 then return math.huge end
    return (bound-1.25-math.sign(offset)*position)/math.abs(offset)
end

return function(yard,x,z,dx,dz)
    local limit=math.min(reach(x,dx,yard.x),reach(z,dz,yard.z))
    if limit>=1.28 then return 1,0 end
    -- Smooth minimum of the normal boom length and the available distance.
    local blend=math.max(0,0.28-math.abs(limit-1))
    local t=math.clamp(math.min(1,limit)-blend*blend/1.12,0,1)
    return t,11*(1-t*t)
end
