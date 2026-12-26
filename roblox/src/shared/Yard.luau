-- Geometry shared by the builder, both simulation owners and the roll controller.
-- All coordinates refer to the asphalt surface, including the inner wall faces.
local Yard = {x=88,z=158,top=12,run=24,rise=5.25}
Yard.foot = Yard.top + Yard.run

function Yard.height(x,z)
    local distance = math.max(math.abs(x),math.abs(z))
    return Yard.rise * math.clamp((Yard.foot-distance)/Yard.run,0,1)
end

-- Average the slope over the wheel contacts. A single point normal jumps
-- abruptly at the foot, on diagonal seams and at the lip of the platform.
function Yard.slope(x,z)
    if math.max(math.abs(x),math.abs(z)) > Yard.foot+4 then return 0,0 end
    return (Yard.height(x+4,z)-Yard.height(x-4,z))/8,
        (Yard.height(x,z+4)-Yard.height(x,z-4))/8
end

function Yard.ground(p)
    if workspace:GetAttribute("FlatCourse") then return 0 end
    return Yard.height(p.X,p.Z)
end

function Yard.normal(p)
    if workspace:GetAttribute("FlatCourse") then return Vector3.yAxis end
    local dx,dz = Yard.slope(p.X,p.Z)
    return Vector3.new(-dx,1,-dz).Unit
end

function Yard.grounded(car)
    return car.Position.Y <= Yard.ground(car.Position)+1.72 and car.CFrame.UpVector.Y > 0.8
end

return Yard
