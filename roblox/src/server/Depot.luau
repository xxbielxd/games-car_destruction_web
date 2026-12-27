-- Pátio 07. Everything is built from local parts, including the scenery outside
-- the playing field. Only the perimeter, deck and roadblocks are solid.
local yard = require(game.ReplicatedStorage.Shared.Yard)
local obstacles = require(game.ReplicatedStorage.Shared.Obstacles)
local v,cf,ang,rgb = Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local yaw = function(a) return ang(0,a,0) end
local pi = math.pi
local mat = Enum.Material
local yellow,amber = rgb(253,178,37),rgb(221,104,26)
local ink,steel,cement,cream = rgb(24,31,42),rgb(66,80,92),rgb(126,134,135),rgb(240,237,210)
local cyan = rgb(54,215,251)
local rust,sea = rgb(172,59,37),rgb(30,102,111)
local palette = {rust,sea,amber,steel,rgb(51,88,129)}
local function part(root,name,size,pose,color,material,solid,shape)
    local p = Instance.new("Part")
    p.Name,p.Size,p.CFrame = name,size,pose
    p.Anchored,p.CanCollide,p.CanTouch = true,solid==true,false
    p.CanQuery = p.CanCollide
    p.CastShadow = size.Y > 0.25 and material ~= mat.Neon
    p.Material,p.Color = material or mat.SmoothPlastic,color
    if shape then p.Shape = shape end
    if solid then p.CustomPhysicalProperties = PhysicalProperties.new(1,0,0,100,100) end
    p.Parent = root
    return p
end

local function stripe(root,frame,w,length,color,lit)
    return part(root,"Faixa",v(w,0.055,length),frame,color,if lit then mat.Neon else mat.SmoothPlastic)
end

local function chevron(root,frame,color,w)
    for _,side in {-1,1} do
        stripe(root,frame*cf(side*w*0.23,0,0)*yaw(-side*1.04),w*0.13,w*0.6,color)
    end
end

local function platform(root)
    local h,t,r = yard.rise,yard.top,yard.run
    local mid = t+r/2
    part(root,"Plataforma",v(2*t,h,2*t),cf(0,h/2,0),steel,mat.DiamondPlate,true)
    for i=0,3 do
        local frame = yaw(i*pi/2)
        -- Wedge rises towards its local +Z. The high corner of a corner
        -- wedge sits at local +X,-Z. The upper vertex meets the deck.
        part(root,"Acesso",v(2*t,h,r),frame*cf(0,h/2,-mid),steel,mat.DiamondPlate,true,Enum.PartType.Wedge)
        part(root,"Quina",v(r,h,r),frame*cf(mid,h/2,-mid)*yaw(pi),cement,mat.Concrete,true,Enum.PartType.CornerWedge)
        local ramp = frame*cf(0,h/2,-mid)*ang(-math.atan(h/r),0,0)
        local length = math.sqrt(r*r+h*h)
        for _,side in {-1,1} do
            stripe(root,ramp*cf(side*(t-0.8),0.055,0),1.45,length,ink)
            stripe(root,ramp*cf(side*(t-0.8),0.095,0),0.38,length,cyan,true)
        end
        for _,z in {-6,1,8} do chevron(root,ramp*cf(0,0.06,z),cyan,12) end
        stripe(root,frame*cf(0,h+0.04,-t+0.55),2*t-2,0.75,cream)
        for _,offset in {-6,6} do
            stripe(root,frame*cf(offset,0.025,-yard.foot-3),8,0.55,cream)
        end
    end
end

local function paintedGrid(root,frame)
    for i=-9,8 do
        for j=0,1 do
            stripe(root,frame*cf(i*2+1,0.018,102+j*2),2,2,if (i+j)%2==0 then ink else cream)
        end
    end
    for _,side in {-1,1} do
        stripe(root,frame*cf(side*6,0.025,121),0.4,16,cream)
        stripe(root,frame*cf(side*4.15,0.025,113),4.1,0.45,cream)
        stripe(root,frame*cf(side*4.15,0.025,129),4.1,0.45,cream)
        for i=0,3 do
            stripe(root,frame*cf(side*12,0.024,51+i*13),0.46,6,cream)
        end
        for i=0,5 do
            local angle = i*pi/12
            local paint = frame*cf(0,0.026,78)*yaw(side*angle)*cf(0,0,69)
            stripe(root,paint,16,0.48,cream)
        end
        for i=0,7 do
            stripe(root,frame*cf(side*78,0.025,9+i*18),0.55,12,yellow)
        end
        for i=0,5 do
            stripe(root,frame*cf(side*(26+5*i),0.025,92-i*2)*yaw(side*0.55),1.55,6,yellow)
        end
        chevron(root,frame*cf(side*52,0.026,70)*yaw(pi-side*0.46),cream,9)
    end
    for _,z in {58,68} do chevron(root,frame*cf(0,0.025,z)*yaw(pi),cream,9) end
end

-- Local +Z faces the track for the buildings, the signs and the lamps.
local function sign(root,frame,width,height,caption,color)
    local board = part(root,"Placa",v(width,height,0.6),frame,ink,mat.Metal)
    local surface = Instance.new("SurfaceGui")
    surface.Face,surface.CanvasSize = Enum.NormalId.Back,Vector2.new(width*18,height*18)
    surface.LightInfluence,surface.MaxDistance = 0.25,425
    surface.Parent = board
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency,label.Size = 1,UDim2.fromScale(1,0.94)
    label.Text,label.TextColor3,label.Font,label.TextScaled = caption,color,Enum.Font.GothamBlack,true
    label.Parent = surface
end

local function gate(root,frame,id)
    part(root,"Oficina",v(96,23,22),frame*cf(0,11,-13),steel,mat.CorrodedMetal)
    part(root,"Marquise",v(100,1.2,24),frame*cf(0,23,-12),ink,mat.Metal)
    for i=-2,2 do
        part(root,"Portão",v(15,12,1),frame*cf(18*i,7,-1.6),ink,mat.DiamondPlate)
        part(root,"Luz",v(13,0.42,0.55),frame*cf(18*i,13.8,-1),cream,mat.Neon)
        for _,side in {-1,1} do
            part(root,"Coluna",v(0.8,15,1.4),frame*cf(18*i+side*7.6,7.5,-1.1),yellow,mat.Metal)
        end
    end
    sign(root,frame*cf(0,19,-1),49,7,"PÁTIO   /   07",cream)
    for _,side in {-1,1} do
        sign(root,frame*cf(35*side,19,-1),16,6,id,yellow)
    end
end

local function tower(root,frame)
    part(root,"Poste",v(1,37,1),frame*cf(0,18,0),steel,mat.Metal)
    local head = frame*cf(0,36,0)*ang(0.38,0,0)
    part(root,"Refletor",v(12,6,1),head,ink,mat.Metal)
    for i=-1,1 do
        for _,row in {-1,1} do
            part(root,"Lâmpada",v(3.2,2.1,0.4),head*cf(3.8*i,1.35*row,0.7),cream,mat.Neon)
        end
    end
end

local function crane(root,frame)
    local function beam(a,b,width,color)
        local delta = b-a
        part(root,"Treliça",v(width,width,delta.Magnitude),frame*CFrame.lookAt((a+b)/2,b),color,mat.Metal)
    end
    for _,s in {-1,1} do
        beam(v(11*s,-1,0),v(4*s,50,0),3,amber)
        beam(v(4*s,48,0),v(3*s,66,0),1.5,yellow)
        beam(v(0,66,0),v(49*s,48,0),0.5,ink)
        for j=0,3 do
            local x = 13*s*j
            beam(v(x,44,0),v(x+6.5*s,49,0),1.2,amber)
            beam(v(x+6.5*s,49,0),v(x+13*s,44,0),1.2,amber)
        end
    end
    for j=0,3 do
        local w = 10-1.5*j
        beam(v(-w,11*j,0),v(w-1.5,11*j+11,0),1.2,yellow)
        beam(v(w,11*j,0),v(-w+1.5,11*j+11,0),1.2,yellow)
    end
    for _,y in {44,49} do part(root,"Viga",v(108,1.6,4),frame*cf(0,y,0),yellow,mat.Metal) end
    part(root,"Cabine",v(10,6,6),frame*cf(6,41,1),sea,mat.Glass)
    part(root,"Contrapeso",v(14,8,7),frame*cf(-42,41,0),steel,mat.Metal)
    for _,s in {-1,1} do beam(v(32+4*s,44,0),v(32,30,0),0.35,ink) end
    part(root,"Ímã",v(2,7,7),frame*cf(32,29,0)*ang(0,0,pi/2),ink,mat.Metal,false,Enum.PartType.Cylinder)
end

local function fence(root,frame,length)
    part(root,"Barreira",v(length,6,2),frame*cf(0,3,-1),ink,mat.Concrete,true)
    local size = length / math.round(length/10)
    for i=1,math.round(length/10) do
        local x = -length/2 + size*(i-0.5)
        if i%2==1 then
            local warning = part(root,"Sinalização",v(size,5.85,0.12),frame*cf(x,3,0.04),yellow)
            warning.CanQuery = true
            warning:SetAttribute("Fade",true)
        end
    end
    part(root,"Guia",v(length,0.4,2.2),frame*cf(0,6,-1),cement,mat.Metal)
end

local function surroundings(root)
    -- Backdrop below the playing surface, visible when the camera rises by a wall.
    part(root,"Piso externo",v(540,0.2,680),cf(0,-0.34,0),steel,mat.Asphalt)
    local light = game:GetService("Lighting")
    light.ClockTime,light.Brightness = 15.7,2.4
    light.OutdoorAmbient,light.Ambient = rgb(144,151,166),rgb(95,97,111)
    light.FogColor, light.FogStart, light.FogEnd = rgb(208,211,210),120,540
    local rng = Random.new(71)
    for i=0,3 do
        local spin = yaw(i*pi/2)
        local along = i%2==0
        local bound,length = if along then yard.z else yard.x, if along then 180 else 316
        local frame = spin*cf(0,0,-bound)
        fence(root,frame,length)
        if along then gate(root,frame*cf(0,0,-11),if i==0 then "N" else "S") end
        for _,side in {-1,1} do
            tower(root,frame*cf(side*length*0.4,0,-5))
        end
        if not along then
            crane(root,frame*cf(-17,0,-61))
            for j=-4,4 do
                local x = j*33
                for k=0,rng:NextInteger(0,2) do
                    local pose = frame*cf(x+rng:NextNumber(-1,1),5+k*10,-13)
                    local color = palette[rng:NextInteger(1,#palette)]
                    part(root,"Contêiner",v(32,9.95,12),pose,color,mat.Metal)
                    for s=-2,2 do part(root,"Nervura",v(0.55,9.8,0.6),pose*cf(s*7,0,6),color,mat.Metal) end
                end
            end
            sign(root,frame*cf(0,17,-5),42,7,if i==1 then "«   OESTE" else "LESTE   »",yellow)
        end
        for j=-4,4 do
            local h = rng:NextInteger(19,54)
            local pose = frame*cf(j*48,h/2,-rng:NextInteger(98,145))
            part(root,"Galpão",v(46,h,57),pose,steel,mat.Concrete)
            if j%3==0 then
                part(root,"Chaminé",v(43,9,9),pose*cf(0,h/2+17,0)*ang(0,0,pi/2),rust,mat.Brick,false,Enum.PartType.Cylinder)
                part(root,"Anel",v(6,9.2,9.2),pose*cf(0,h/2+30,0)*ang(0,0,pi/2),cream,mat.Concrete,false,Enum.PartType.Cylinder)
            end
        end
    end
end

local function roadblocks(root)
    for _,box in obstacles.islands do
        local pose = cf(box.x,0,box.z)
        part(root,"Ilha",v(2*box.hx,5,2*box.hz),pose*cf(0,2.5,0),cement,mat.Concrete,true)
        for _,s in {-1,1} do
            local face = pose*cf(0,2.6,s*(box.hz+0.05))
            part(root,"Alerta",v(7.9,3.2,0.1),face,ink)
            for j=-1,1 do
                part(root,"Alerta",v(1.15,3.3,0.15),face*cf(j*2.4,0,s*0.08)*ang(0,0,-0.4),yellow)
            end
            stripe(root,pose*cf(s*(box.hx+0.7),0.02,0),0.5,2*box.hz+2,yellow)
            part(root,"Baliza",v(0.9,0.52,0.9),pose*cf(0,5.3,s*(box.hz-1)),amber,mat.Neon)
        end
        stripe(root,pose*cf(0,5.04,0),7,17,ink)
        stripe(root,pose*cf(0,5.1,0),0.5,16,yellow)
    end
    for i,box in obstacles.crates do
        local frame = cf(box.x,2.75,box.z)
        local wood = rgb(173,105,49)
        local crate = part(root,"Caixa"..i,v(box.hx*2,5.5,box.hz*2),frame,wood,mat.WoodPlanks,true)
        for j=0,3 do
            local pose = frame*yaw(j*pi/2)*cf(0,0,3.53)
            part(crate,"Sarrafo",v(0.62,7.65,0.18),pose*ang(0,0,0.86),cream,mat.Wood)
            for _,s in {-1,1} do
                part(crate,"Aro",v(7.12,0.42,0.22),pose*cf(0,2.45*s,0),ink,mat.Metal)
            end
        end
    end
end

return function(root)
    surroundings(root)
    paintedGrid(root,CFrame.identity)
    paintedGrid(root,yaw(pi))
    platform(root)
    roadblocks(root)
end
