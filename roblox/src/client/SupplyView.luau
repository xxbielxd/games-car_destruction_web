-- The server only replicates state. Markers, timers and exhaust are client visuals.
local tags = game:GetService("CollectionService")
local supplies = require(game.ReplicatedStorage.Shared.Supplies)
local cf,v,rgb = CFrame.new,Vector3.new,Color3.fromRGB
local ink,white,muted = rgb(18,22,29),rgb(238,246,255),rgb(150,163,178)
local ice,mint = rgb(54,219,255),rgb(74,247,156)
local function piece(parent,size,frame,color,glow)
    local p = Instance.new("Part")
    p.Size,p.CFrame,p.Color = size,frame,color
    p.Material = if glow then Enum.Material.Neon else Enum.Material.Metal
    p.Anchored,p.CastShadow = true,false
    p.CanCollide,p.CanTouch,p.CanQuery = false,false,false
    p.Parent = parent
    return p
end

local function text(parent,size,y,fontSize,color)
    local label = Instance.new("TextLabel")
    label.Position,label.Size = UDim2.fromOffset(0,y),size
    label.BackgroundTransparency,label.BorderSizePixel=1,0
    label.Font,label.TextSize,label.TextColor3 = Enum.Font.GothamBold,fontSize,color
    label.Text,label.Parent = "",parent
    return label
end

local function emblem(nitro,color)
    local model = Instance.new("Model")
    model.Name = if nitro then "Nitro" else "Blindagem"
    if nitro then
        local function can(y,w,h,c,lit)
            local p = piece(model,v(h,w,w),cf(0,y,0)*CFrame.Angles(0,0,math.pi/2),c,lit)
            p.Shape = Enum.PartType.Cylinder
        end
        can(0,2.3,3.65,ink)
        can(0,2.35,1.85,color,true)
        can(2,1.35,0.55,white)
        can(2.45,0.8,0.5,ink)
        for _,s in {-1,1} do can(s*1.5,2.4,0.25,color,true) end
    else
        piece(model,v(4.3,2.9,0.9),cf(0,0.65,0),color,true)
        for i=1,5 do
            piece(model,v(4.3-0.72*i,0.34,0.9),cf(0,-0.63-i*0.33,0),color,true)
        end
        for _,s in {-1,1} do
            piece(model,v(2.35,0.66,0.16),cf(0,0.46,0.47*s),ink)
            piece(model,v(0.66,2.35,0.16),cf(0,0.46,0.47*s),ink)
        end
    end
    model.WorldPivot = CFrame.identity
    return model
end

local function marker(spec)
    local nitro = spec.kind=="nitro"
    local color = if nitro then ice else mint
    local name = if nitro then "NITRO" else "BLINDAGEM"
    local base = cf(spec.x,spec.y+0.09,spec.z)
    local ring = Instance.new("Folder")
    ring.Name = spec.id
    local rim = {}
    for i=1,16 do
        local frame = base*CFrame.Angles(0,i*math.pi/8,0)*cf(0,0,6.4)
        rim[i] = piece(ring,v(2.05,0.09,0.47),frame,color,true)
    end
    local anchor = piece(ring,v(0.1,0.1,0.1),base*cf(0,8,0),ink)
    anchor.Transparency = 1
    local tag = Instance.new("BillboardGui")
    tag.Size,tag.MaxDistance,tag.LightInfluence = UDim2.new(4,65,0.9,16),205,0
    tag.Adornee,tag.Parent = anchor,anchor
    local label = text(tag,UDim2.fromScale(1,1),0,14,color)
    label.TextScaled,label.BackgroundColor3,label.BackgroundTransparency = true,ink,0.06
    local cap = Instance.new("UITextSizeConstraint")
    cap.MaxTextSize,cap.Parent = 16,label
    local token = emblem(nitro,color)
    local previous = false
    return function(t,visible)
        local left = if visible then workspace:GetAttribute("Pad"..spec.id) else nil
        if left ~= previous then
            previous = left
            ring.Parent = if left then workspace else nil
            token.Parent = if left==0 then ring else nil
            label.Text = if left==0 then name else tostring(left or "").." s"
            label.TextColor3 = if left==0 then color else muted
            for _,p in rim do p.Transparency = if left==0 then 0 else 0.79 end
        end
        if left==0 then
            token:PivotTo(base*cf(0,3.8+math.sin(t*2.6)*0.38,0)*CFrame.Angles(0,t*1.65,if nitro then 0.26 else 0))
        end
    end
end

local function meter(gui,x,color)
    local box = Instance.new("Frame")
    box.AnchorPoint,box.Position = Vector2.new(0.5,1),UDim2.new(0.5,x,1,-65)
    box.Size,box.BackgroundColor3 = UDim2.fromOffset(186,48),ink
    box.BorderSizePixel,box.BackgroundTransparency,box.Parent = 0,0.1,gui
    local caption = text(box,UDim2.new(1,0,0,19),3,12,color)
    local detail = text(box,UDim2.new(1,0,0,20),21,14,white)
    local fill = Instance.new("Frame")
    fill.BackgroundColor3,fill.BorderSizePixel = color,0
    fill.Position,fill.Parent = UDim2.new(0,0,1,-4),box
    local last
    return function(show,title,description,fraction)
        box.Visible = show
        if not show or last==description then return end
        last = description
        caption.Text,detail.Text = title,description
        detail.TextColor3 = if fraction>0 then white else muted
        fill.Size = UDim2.new(math.clamp(fraction,0,1),0,0,4)
    end
end

local function vehicleFX(car)
    local glow = Instance.new("Highlight")
    glow.DepthMode = Enum.HighlightDepthMode.Occluded
    glow.FillColor,glow.OutlineColor = mint,mint
    glow.FillTransparency,glow.OutlineTransparency = 0.86,0.12
    glow.Enabled,glow.Adornee,glow.Parent = false,car,car
    local trails,parts = {},{glow}
    for _,s in {-1,1} do
        local function outlet(y)
            local a = Instance.new("Attachment")
            a.Position,a.Parent = v(1.98*s,y,5.35),car
            table.insert(parts,a)
            return a
        end
        local trail = Instance.new("Trail")
        trail.Attachment0,trail.Attachment1 = outlet(-0.82),outlet(-0.34)
        trail.Color,trail.Transparency = ColorSequence.new(white,ice),NumberSequence.new(0,1)
        trail.FaceCamera,trail.LightEmission,trail.Lifetime = true,1,0.145
        trail.Enabled,trail.Parent = false,car
        table.insert(trails,trail)
        table.insert(parts,trail)
    end
    local function update()
        glow.Enabled = (car:GetAttribute("Shield") or 0)>0
        for _,trail in trails do
            trail.Enabled = car:GetAttribute("NitroLeft") ~= nil
            if not trail.Enabled then trail:Clear() end
        end
    end
    local shield = car:GetAttributeChangedSignal("Shield"):Connect(update)
    local boost = car:GetAttributeChangedSignal("NitroLeft"):Connect(update)
    update()
    return function()
        shield:Disconnect()
        boost:Disconnect()
        for _,p in parts do p:Destroy() end
    end
end

return function(gui,car)
    local marks,watched = {},{}
    for _,spec in supplies.pads do table.insert(marks,marker(spec)) end
    local function add(body)
        if not watched[body] then watched[body] = vehicleFX(body) end
    end
    tags:GetInstanceAddedSignal("ArenaCar"):Connect(add)
    tags:GetInstanceRemovedSignal("ArenaCar"):Connect(function(body)
        if watched[body] then watched[body]() watched[body]=nil end
    end)
    for _,body in tags:GetTagged("ArenaCar") do add(body) end
    local nitro,shield = meter(gui,-217,ice),meter(gui,217,mint)
    return function(focus)
        local phase = car:GetAttribute("Phase")
        local visible = car:GetAttribute("Bots") and (not car:GetAttribute("Test") or phase=="live") and phase~="result"
        local t = time()
        for _,update in marks do update(t,visible) end
        local pulse = focus:GetAttribute("NitroLeft")
        local charge = focus:GetAttribute("NitroCharge")
        local points = focus:GetAttribute("Shield")
        local remaining = focus:GetAttribute("ShieldLeft") or 0
        local prompt = if focus==car then "SHIFT   /   USAR" else "CARREGADO"
        nitro(visible,"NITRO",if pulse then string.format("ATIVO   %.1f s",pulse/10)
            elseif charge then prompt else "RAMPA CENTRAL",if pulse then pulse/(10*supplies.duration) elseif charge then 1 else 0)
        shield(visible,"BLINDAGEM",if points then string.format("%d HP    /    %.1f s",points,remaining/10)
            else "ROTAS LATERAIS",(points or 0)/supplies.capacity)
    end
end
