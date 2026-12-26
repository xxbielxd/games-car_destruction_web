local Vehicle = {}
local panels = require(game.ReplicatedStorage.Shared.PanelDamage)
local feedback = require(game.ReplicatedStorage.Shared.Feedback)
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

function Vehicle.repair(body)
    body.RoofCollider.CanCollide = true
    for _, code in panels.codes do
        body["Panel_"..code]:SetAttribute("Stage",0)
    end
end

function Vehicle.color(body,blue,override)
    local color = override or (if blue then rgb(18,145,255) else paint)
    for _,part in body:GetDescendants() do
        if part:GetAttribute("Paint") then part.Color = color end
    end
    body:SetAttribute("PaintColor",color)
end

function Vehicle.health(body,stats)
    if not body then return end
    body:SetAttribute("Life",stats.life)
    if feedback.eliminated(stats) then
        body.CanCollide,body.RoofCollider.CanCollide = false,false
        game.ReplicatedStorage.CrashCue:FireAllClients("wreck",body.Position,1)
    end
end

function Vehicle.create(name, color, display)
    local body = Instance.new("Part")
    body.Name = name
    body.Size = v(6.6, 2.4, 11)
    body.Transparency = 1
    body.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100)
    -- WeldConstraint offsets are captured while the shell is assembled.
    body.CFrame = display or CFrame.new(0, 1.24, 120)

    local shell = pivot(body,"Suspension")
    local axles = pivot(body,"Axles")
    local roots = {}
    Vehicle.panels(body.CFrame, function(p,wheel,_,code)
        if p.Color == paint then
            p:SetAttribute("Paint",true)
            if color then p.Color = color end
        end
        if code and not roots[code] then
            roots[code] = p
            p.Name, p.Parent = code, body
            local joint = Instance.new("Motor6D")
            joint.Name = "Panel_" .. code
            joint.C0 = shell.CFrame:ToObjectSpace(p.CFrame)
            joint.Part0, joint.Part1 = shell, p
            joint:SetAttribute("Stage",0)
            joint.Parent = body
            joint:AddTag("ArenaPanel")
            return
        end
        p.Parent = roots[code] or body
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = roots[code] or (if wheel then axles else shell)
        weld.Part1 = p
        weld.Parent = p
    end)
    for _, code in panels.codes do assert(roots[code],code) end
    -- A massless roof keeps the visible cabin above the ground when inverted.
    local roof = Instance.new("Part")
    roof.Name = "RoofCollider"
    roof.Transparency, roof.Massless = 1, true
    roof.Size = v(4.9,1.3,4.25)
    roof.CFrame = body.CFrame * CFrame.new(0,1.88,0.35)
    roof.Parent = body
    local joint = Instance.new("WeldConstraint")
    joint.Part0, joint.Part1, joint.Parent = body, roof, roof
    if display then
        body.Anchored = true
        body.CanCollide,roof.CanCollide = true,true
        body.Parent = workspace.Cais07
        return body
    end
    body.Parent = workspace
    body:AddTag("ArenaCar")
    body:SetNetworkOwner(nil)
    return body
end

function Vehicle.panels(frame, attach)
    local function panel(size, x, y, z, color, shape, angle, lit, code, role)
        local p = Instance.new("Part")
        p.Name = role or "Bodywork"
        p.Size = size
        p.Color = color
        p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
        if shape then p.Shape = shape end
        p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
        p.Massless = true
        p.CFrame = frame * CFrame.new(x,y,z) * CFrame.Angles(angle or 0,0,0)
        local wheelName = if shape then (if z < 0 then "F" else "R") .. (if x < 0 then "L" else "R") else nil
        attach(p, wheelName, size.X < 0.5, code)
    end

    local steel, rubber = rgb(97,107,118), rgb(12,15,21)
    -- An inset frame shows through when a panel is pushed in or torn away.
    panel(v(5,1.12,9.25),0,0.35,0,steel)
    panel(v(5.65,0.5,9.8),0,-0.35,0,rubber)
    panel(v(4.48,1.2,7.0),0,0.35,0,paint)
    panel(v(1.1,0.16,7.7),0,-0.63,0,steel)
    for _, z in {-3.5,3.5} do panel(v(5.2,0.22,0.56),0,-0.66,z,ink) end
    panel(v(5,1.55,4.3),0,1.58,0.35,glass)
    panel(v(5.1,0.25,4.4),0,2.4,0.35,paint)
    panel(v(4.95,1.8,0.15),0,1.6,-2.2,glass,nil,0.5)
    panel(v(4.95,1.75,0.15),0,1.6,2.9,glass,nil,-0.5)
    panel(v(6.2,0.18,0.95),0,1.65,4.8,ink)
    for _, endSign in {-1,1} do
        local back = endSign == 1
        local prefix = if back then "B" else "F"
        for i=-1,1 do
            local code = prefix .. (if i < 0 then "L" elseif i > 0 then "R" else "C")
            local x = i*2
            panel(v(1.98,1.2,1.84),x,0.35,endSign*4.435,paint,nil,nil,nil,code)
            panel(v(1.98,0.7,0.16),x,0.4,endSign*5.39,ink,nil,nil,nil,code)
            panel(v(1.99,0.5,0.58),x,-0.34,endSign*5.18,rubber,nil,nil,nil,code,"Trim")
            if i == 0 then
                for _, sign in {-1,1} do
                    panel(v(0.48,0.04,1.84),sign*0.42,0.96,endSign*4.435,ink,nil,nil,nil,code)
                end
                panel(v(1.26,0.31,0.06),0,0.34,endSign*5.49,if back then steel else rubber,nil,nil,nil,code)
            else
                local lamp = if back then rgb(255,38,32) else rgb(255,235,188)
                panel(v(1.65,0.34,0.12),x,0.45,endSign*5.49,lamp,nil,nil,true,code,"Lamp")
                panel(v(0.1,0.37,0.04),x+i*0.29,0.45,endSign*5.56,ink,nil,nil,nil,code)
            end
        end
    end
    for _, side in {-1,1} do
        panel(v(0.23,0.8,0.3),side*2,1.3,4.8,ink)
        panel(v(0.48,0.04,4.4),side*0.42,2.54,0.35,ink)
        panel(v(0.48,0.04,7),side*0.42,0.96,0,ink)
        panel(v(0.11,1.39,0.22),side*2.51,1.6,0.5,ink)
        for _, sign in {-1,1} do
            local code = (if side < 0 then "L" else "R") .. (if sign < 0 then "F" else "B")
            panel(v(0.76,1.2,3.475),side*2.62,0.35,sign*1.75,paint,nil,nil,nil,code)
            panel(v(0.4,0.48,3.46),side*2.83,-0.34,sign*1.75,ink,nil,nil,nil,code,"Trim")
            panel(v(0.07,0.1,0.46),side*3.01,0.68,sign*1.15+0.55,ink,nil,nil,nil,code)
        end
        for _, axle in {-3.5,3.5} do
            panel(v(1,2.35,2.35),side*2.86,0,axle,rubber,Enum.PartType.Cylinder)
            panel(v(0.12,1.38,1.38),side*3.38,0,axle,rgb(133,149,159),Enum.PartType.Cylinder)
        end
    end
end

return Vehicle
