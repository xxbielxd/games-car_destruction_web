local Vehicle = {}
local v = Vector3.new
local rgb = Color3.fromRGB
local ink, paint, glass = rgb(22,25,33), rgb(255,78,21), rgb(35,58,75)

-- The visible shell can flex independently of the axles and both colliders.
local function pivot(body,name)
    local root = Instance.new("Part")
    root.Name = name .. "Pivot"
    root.Size = v(0.2,0.2,0.2)
    root.CFrame = body.CFrame
    root.Transparency, root.Massless = 1, true
    root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
    root.Parent = body
    local joint = Instance.new("Motor6D")
    joint.Name = name
    joint.Part0, joint.Part1, joint.Parent = body, root, body
    return root
end

function Vehicle.create(name, color)
    local body = Instance.new("Part")
    body.Name = name
    body.Size = v(6.6, 2.4, 11)
    body.Transparency = 1
    body.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100)
    body.CFrame = CFrame.new(0, 1.24, 120)

    local shell = pivot(body,"Suspension")
    local axles = pivot(body,"Axles")
    Vehicle.panels(body.CFrame, function(p,wheel)
        if color and p.Color == paint then p.Color = color end
        p.Parent = body
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = if wheel then axles else shell
        weld.Part1 = p
        weld.Parent = p
    end)
    -- A massless roof keeps the visible cabin above the ground when inverted.
    local roof = Instance.new("Part")
    roof.Name = "RoofCollider"
    roof.Transparency, roof.Massless = 1, true
    roof.Size = v(4.9,1.3,4.25)
    roof.CFrame = body.CFrame * CFrame.new(0,1.88,0.35)
    roof.Parent = body
    local joint = Instance.new("WeldConstraint")
    joint.Part0, joint.Part1, joint.Parent = body, roof, roof
    body.Parent = workspace
    body:SetNetworkOwner(nil)
    return body
end

function Vehicle.panels(frame, attach)
    local function panel(size, x, y, z, color, shape, angle, lit)
        local p = Instance.new("Part")
        p.Size = size
        p.Color = color
        p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
        if shape then p.Shape = shape end
        p.CanCollide = false
        p.Massless = true
        p.CFrame = frame * CFrame.new(x,y,z) * CFrame.Angles(angle or 0,0,0)
        local wheelName = if shape then (if z < 0 then "F" else "R") .. (if x < 0 then "L" else "R") else nil
        attach(p, wheelName, size.X < 0.5)
    end

    panel(v(6,1.2,10.7),0,0.35,0,paint)
    panel(v(5.9,0.55,10.9),0,-0.33,0,ink)
    panel(v(5,1.55,4.3),0,1.58,0.35,glass)
    panel(v(5.1,0.25,4.4),0,2.4,0.35,paint)
    panel(v(4.95,1.8,0.15),0,1.6,-2.2,glass,nil,0.5)
    panel(v(4.95,1.75,0.15),0,1.6,2.9,glass,nil,-0.5)
    panel(v(6.2,0.18,0.95),0,1.65,4.8,ink)
    panel(v(5.9,0.7,0.2),0,0.41,5.37,ink)
    for _, side in {-1,1} do
        panel(v(0.23,0.8,0.3),side*2,1.3,4.8,ink)
        panel(v(1.9,0.34,0.2),side*1.85,0.43,5.48,rgb(255,38,32),nil,nil,true)
        panel(v(1.75,0.4,0.2),side*1.9,0.47,-5.38,rgb(255,235,188),nil,nil,true)
        panel(v(0.48,0.04,4.4),side*0.42,2.54,0.35,ink)
        panel(v(0.48,0.04,10.6),side*0.42,0.96,0,ink)
        for _, axle in {-3.5,3.5} do
            panel(v(1,2.35,2.35),side*2.86,0,axle,ink,Enum.PartType.Cylinder)
            panel(v(0.12,1.38,1.38),side*3.38,0,axle,rgb(133,149,159),Enum.PartType.Cylinder)
        end
    end
end

return Vehicle
