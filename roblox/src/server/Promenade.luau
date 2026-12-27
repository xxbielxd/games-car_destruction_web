-- Cais 07. Local +Z faces the visitors arriving from the south promenade.
local harbor = require(game.ReplicatedStorage.Shared.Harbor)
local rgb,v,at,rot = Color3.fromRGB,Vector3.new,CFrame.new,CFrame.Angles
local steel,ink,slate,glass = rgb(49,65,79),rgb(18,29,43),rgb(83,100,112),rgb(40,81,100)
local paper,aqua,orange,gold = rgb(241,237,214),rgb(43,230,207),rgb(246,81,34),rgb(255,179,65)
local wood,stone,curb = rgb(156,99,65),rgb(134,146,151),rgb(196,202,194)
local light,plank = Enum.Material.Neon,Enum.Material.Wood
local origin = at(harbor.origin,0,0)
local folder

local function piece(size,frame,color,solid,material,class)
    local part = Instance.new(class or "Part")
    part.Size,part.CFrame,part.Color = size,origin*frame,color
    part.Material,part.Anchored = material or Enum.Material.SmoothPlastic,true
    part.CanCollide,part.CanTouch,part.CanQuery = solid==true,class=="Seat",solid==true
    part.CastShadow = material~=light and size.Magnitude>2
    part.Parent = folder
    return part
end
local function box(x,y,z,w,h,d,color,solid,material)
    return piece(v(w,h,d),at(x,y,z),color,solid,material)
end
local function disk(x,y,z,r,h,color,solid,material)
    local p = piece(v(h,r*2,r*2),at(x,y,z)*rot(0,0,math.pi/2),color,solid,material)
    p.Shape = Enum.PartType.Cylinder
    return p
end
local function bar(a,b,w,color,mat)
    return piece(v(w,w,(a-b).Magnitude),CFrame.lookAt((a+b)/2,b),color,false,mat)
end
local function sign(x,y,z,w,h,label,color,bg,angle)
    local board = piece(v(w,h,0.28),at(x,y,z)*rot(0,angle or 0,0),bg)
    local gui = Instance.new("SurfaceGui")
    gui.Face,gui.LightInfluence,gui.PixelsPerStud = Enum.NormalId.Back,0,24
    gui.SizingMode,gui.Parent = Enum.SurfaceGuiSizingMode.PixelsPerStud,board
    local text = Instance.new("TextLabel")
    text.Position,text.Size = UDim2.fromScale(0.035,0.08),UDim2.fromScale(0.93,0.84)
    text.Text,text.TextColor3,text.BackgroundTransparency = label,color,1
    text.TextScaled,text.Font,text.Parent = true,Enum.Font.GothamBlack,gui
    return text
end

local function prompt(part,caption,object,fn)
    local p = Instance.new("ProximityPrompt")
    p.ObjectText,p.ActionText = object,caption
    p.RequiresLineOfSight,p.MaxActivationDistance,p.HoldDuration = false,10,0.17
    p.Parent = part
    p.Triggered:Connect(function(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position-part.Position).Magnitude<=12 then fn(player) end
    end)
    return p
end

local function sidewalk(frame,length)
    local color=rgb(174,182,181)
    piece(v(length,0.04,10),frame*at(0,0.01,0),color,false,Enum.Material.Concrete)
    for _,s in {-1,1} do
        piece(v(length,0.03,0.48),frame*at(0,0.03,4.76*s),curb)
    end
    for i=-length/2+4,length/2-1,5 do
        piece(v(0.10,0.02,9),frame*at(i,0.032,0),stone)
    end
end

local function road()
    local px,pz=harbor.halfX,harbor.halfZ
    -- One solid contact plane. Sidewalks, plaza, joints and paint are flush overlays.
    box(0,-1,0,338,2,278,steel,true,Enum.Material.Asphalt)
    box(0,-0.49,0,2*px,1,2*pz,stone,false,Enum.Material.Concrete)
    for i=-5,5 do box(i*16,0.014,0,0.08,0.02,2*pz-20,slate) end
    for i=-3,3 do box(0,0.014,i*16,2*px-20,0.02,0.08,slate) end
    for _,s in {-1,1} do
        sidewalk(at(0,0,s*(pz-5)),2*px)
        sidewalk(at(s*(px-5),0,0)*rot(0,math.pi/2,0),2*pz-20)
        -- Concrete alleys between the three storefronts open into the plaza.
        sidewalk(at(s*27.5,0,-30)*rot(0,math.pi/2,0),56)
        for j=1,11 do
            box(s*(px+5*j),0.025,harbor.crossing,2.4,0.04,12,paper)
            box(s*27.5,0.025,-pz-5*j,11,0.04,2.4,paper)
        end
        for _,m in {0,1} do
            local a,b=harbor.outerX,harbor.outerZ
            if m==1 then a,b=b,a end
            local frame = rot(0,m*math.pi/2,0)*at(0,0,s*b)
            local len = 2*(a-31)
            piece(v(len,3.8,1.6),frame*at(0,1.7,0),ink,true)
            piece(v(len,0.23,1.72),frame*at(0,3.55,0),orange,false,light)
            piece(v(len,0.03,0.56),frame*at(0,0.02,s*-2),paper)
            for i=-a+36,a-35,14 do
                piece(v(6,1.85,1.7),frame*at(i,1.6,0),orange)
            end
        end
        for _,t in {-1,1} do
            local corner=at(s*152.5,1.75,t*122.5)*rot(0,s*t*math.pi/4,0)
            piece(v(45,4,2),corner,orange,true)
            for n=-3,3 do piece(v(1.8,3.3,2.2),corner*at(n*5,0,0)*rot(0,0,0.45),paper) end
            for j=1,5 do
                local angle = j*math.pi/12
                piece(v(2,0.04,7),at(s*(80+52*math.cos(angle)),0.01,t*(50+52*math.sin(angle)))*rot(0,-s*t*angle,0),paper)
            end
        end
        for i=-3,3 do
            if i~=1 and i~=2 then box(132*s,0.01,i*14,1.7,0.04,8,paper) end
        end
        for i=-5,5 do
            if s==1 or math.abs(i)~=2 then box(i*14,0.01,102*s,8,0.04,1.7,paper) end
        end
    end
    for i=0,10 do
        for j=0,1 do box(-164+i*6,0.01,66+j*3,6,0.04,3,if (i+j)%2==0 then ink else paper) end
    end
    for _,x in {-163,-102} do box(x,9,67,1,18,1,steel,true) end
    sign(-132.5,17,67,62,5,"07     /     VOLTA LIVRE",paper,ink)
    sign(-132.5,17,66,62,5,"07     /     VOLTA LIVRE",aqua,ink,math.pi)
    for _,s in {-1,1} do
        for i=-4,4 do
            local x = i*16
            local z = s*(if i%2==0 then 88 else 117)
            box(x,0.14,z,3.1,0.5,3.1,ink)
            for n=1,4 do
                local w = 2.8-n*0.55
                box(x,n*0.65+0.15,z,w,0.65,w,if n==3 then paper else orange)
            end
        end
    end
end

local function skyline()
    -- Harbor water and a distant skyline, confined to this side of the map.
    box(0,-5,0,810,3,890,rgb(48,127,150),false,Enum.Material.Glass)
    for i=-10,10 do
        local h = 26 + (i*49)%53
        box(i*34,h/2-5,-300-(i%4)*18,32,h,46,rgb(95+h,127+h,139+h))
        if i%3==0 then box(i*34,h-1,-300-(i%4)*18,19,9,25,slate) end
    end
    for _,s in {-1,1} do
        for i=1,8 do
            local x,z = s*(202+i%3*11),i*40-176
            local h=35+(i*37)%60
            box(x,h/2-5,z,32,h,32,rgb(60+h,89+h,97+h))
            box(x-s*16,h*0.64,z,0.6,2,31,glass)
        end
        local x,z = s*134,-186
        for _,d in {-1,1} do
            bar(v(x+16*d,-3,z),v(x+6*d,51,z),3,orange)
            bar(v(x+6*d,51,z),v(x,74,z),2,orange)
            bar(v(x,74,z),v(x+48*d,55,z),0.55,steel)
        end
        box(x,52,z,113,4,5,orange)
        box(x+s*29,57,z,15,6,8,steel)
        box(x-s*37,40,z,0.5,23,0.5,ink)
        box(x-s*37,26,z,20,7,7,orange)
        for i=1,5 do box(x-s*37-11+i*3.5,26,z+3.6,0.4,6.8,0.36,gold) end
        for i=1,9 do
            box(s*(32+i*12),-3.36,160+i*8,17+i,0.02,0.4,aqua)
        end
    end
end

local function palm(x,z,height)
    disk(x,0.88,z,4,1.75,ink,true)
    disk(x,1.82,z,4.1,0.22,curb,true)
    disk(x,2,z,3.6,0.32,rgb(43,104,76))
    local peak = v(x+1.6,height,z)
    bar(v(x,1,z),peak,1.15,wood,plank)
    for j=0,6 do
        local d = rot(0,j*math.pi*2/7,0).LookVector
        local edge = peak+d*4+v(0,1.3+j%2,0)
        local tip = peak+d*(7.6+j%2)+v(0,-1,0)
        local c = if j%2==0 then rgb(48,136,95) else rgb(30,100,84)
        piece(v(2.15,0.6,(edge-peak).Magnitude),CFrame.lookAt((peak+edge)/2,edge),c)
        piece(v(1.5,0.52,(tip-edge).Magnitude),CFrame.lookAt((tip+edge)/2,tip),c)
    end
end

local function buildings(action)
    local span=harbor.frontage
    for _,x in harbor.centers do
        local color = if x==0 then orange elseif x<0 then aqua else gold
        local top = if x==0 then 19 else 13
        box(x,top/2,-42,span,top,14,ink,true)
        -- Service entrances are visible from the alleys. The facade remains solid.
        for _,s in {-1,1} do
            box(x+s*14,5.3,-49.06,10,9,0.11,glass)
            box(x+s*14,5.4,-49.15,10,0.24,0.12,steel)
            box(x+s*14,5.3,-49.16,0.25,9,0.15,steel)
            box(x+s*21.05,4.8,-42,0.14,8.8,10,glass)
            box(x+s*21.13,2,-42,0.08,0.42,10,color)
        end
        box(x,4.5,-49.06,12,9,0.11,steel)
        for j=1,8 do box(x,j,-49.14,12,0.12,0.1,slate) end
        box(x,9.1,-49.32,12,0.23,0.7,color,false,light)
        sign(x,10.9,-49.22,22,2.85,if x==0 then "CAIS  07" elseif x<0 then "OFICINA" else "CAFÉ",color,ink,math.pi)
        for i=-2,2 do
            box(x+i*8,top/2,-34.75,7.4,top-2,0.5,glass,true,Enum.Material.Glass)
            box(x+i*8,top*0.52,-34.42,7.4,0.5,0.3,steel)
        end
        box(x,top,-29,span+2,1.5,42,steel,true)
        box(x,top+1,-29,span+2,0.65,42,color)
        box(x,top-0.7,-8,span+2,0.36,0.36,color,false,light)
        for _,s in {-1,1} do
            box(x+s*20,top/2,-12,1.5,top,1.5,steel,true)
            box(x+s*20,2.4,-12,1.7,4.8,1.7,color,true)
            bar(v(x+s*20,top-6,-12),v(x+s*14,top-0.4,-12),0.9,steel)
        end
        for i=-2,2 do box(x+9*i,top-0.86,-21,0.52,0.2,16,paper,false,light) end
    end
    sign(-55,13.7,-7.6,span,5,"OFICINA    /    03",ink,aqua)
    sign(55,13.7,-7.6,span,5,"CAFÉ     DO     CAIS",ink,gold)
    box(0,20,-7.6,span,8,0.3,ink)
    for i=-2,2 do
        piece(v(1.75,5.7,0.4),at(-18+(i+2)*2.1,19.8,-7.3)*rot(0,0,-0.27),orange)
    end
    sign(5,20,-7.15,33,7.5,"CAIS   07",paper,ink)
    for i=-1,1 do
        local x,c = i*15,({gold,orange,aqua})[i+2]
        box(x,4.5,-22,13,9,2,ink,true)
        box(x,9.2,-22,13,0.45,2,c,false,light)
        sign(x,6.25,-20.8,12.9,3.7,({"SOLO","DUELO","AMIGOS"})[i+2],c,ink)
        local pad=box(x,1.4,-16,5,2.8,2.3,slate,true)
        box(x,2.86,-16,5.1,0.2,2.4,c,false,light)
        local kind=({"Solo","Public","Host"})[i+2]
        prompt(pad,({"Jogar com bots","Entrar na fila","Criar sala"})[i+2],"Pátio 07",function(p) action(p,kind) end)
        for j=0,5 do box(x,0.05,-12+j*2.4,4-j*0.35,0.05,0.4,c) end
    end
    local status=sign(0,12,-21,38,3.2,"PÁTIO  07",paper,ink)
    -- The coffee bar and seated conversation circles.
    box(55,2,-29,39,4,4,wood,true,plank)
    box(55,4.2,-29,40,0.45,5,paper,true)
    for i=-3,3 do
        disk(55+4*i,4.85,-29,0.48,1,if i%2==0 then paper else gold)
        disk(55+4*i,5.39,-29,0.53,0.12,ink)
    end
    for _,x in {44,65} do
        for _,z in harbor.tables do
            disk(x,1.5,z,0.6,3,steel,true)
            disk(x,3,z,3.55,0.45,wood,true,plank)
            disk(x,3.57,z,0.6,0.7,gold)
            for i=1,4 do
                local frame=at(x,0,z)*rot(0,i*math.pi/2,0)*at(0,0,5.35)
                local seat=piece(v(3.25,0.65,3),frame*at(0,1.55,0),wood,true,plank,"Seat")
                if i==3 and x==44 then seat:AddTag("CafeSeat") end
                piece(v(3.25,2.3,0.5),frame*at(0,2.7,1.4),gold,true)
                piece(v(2.4,1.25,2.4),frame*at(0,0.62,0),steel,true)
            end
            if z>0 then
                disk(x,6,z,0.12,6,ink)
                disk(x,9,z,7,0.32,if x==44 then gold else orange)
                disk(x,9.28,z,4.8,0.3,paper)
            end
        end
    end
    return status
end

return function(action)
    folder=Instance.new("Folder")
    folder.Name,folder.Parent="Cais07",workspace
    road()
    skyline()
    local status = buildings(action)
    for i,x in harbor.bays do
        sign(x,8.7,-34,10,3.5,"BOX   0"..i,aqua,ink)
        box(x,1.7,-32.4,10,3.4,3,slate,true)
        box(x,3.47,-32.4,10.4,0.25,3.3,ink,true)
        for j=1,3 do
            box(x-1.8,j-0.45,-30.85,5.8,0.87,0.13,steel)
            box(x-1.8,j-0.26,-30.74,3.6,0.12,0.16,curb)
            disk(x+3,3.3+j*0.72,-32.4,1.43,0.69,ink)
        end
        disk(x+3,5.83,-32.4,0.83,0.07,slate)
        for j=1,4 do disk(x-5+j*1.05,4.27,-32.3,0.39,1.4,if j==i then orange else aqua) end
    end
    for _,s in {-1,1} do
        for _,z in {-9,6,54} do palm(s*82,z,17+z%5) end
        for _,z in {4,43} do palm(s*19,z,15+z%6) end
        for _,x in harbor.bays do
            if s==1 then box(x,0.04,-22,11,0.06,17,ink) end
            box(x+5.5*s,0.09,-22,0.18,0.06,17,aqua)
        end
        for i=0,7 do
            box(-68+i*4,0.06,19+s*10,2.8,0.08,0.8,paper)
        end
        local post=v(s*34,16,11)
        box(post.X,8,11,0.6,16,0.6,ink,true)
        for i=0,7 do
            local function point(n) return post+v(s*n*7,-math.sin(n*math.pi/8)*3,0) end
            bar(point(i),point(i+1),0.11,ink)
            local bulb=piece(v(0.58,0.75,0.58),at(point(i)-v(0,0.38,0)),gold,false,light)
            bulb.Shape=Enum.PartType.Ball
        end
    end
    for i,c in {ink,aqua,ink} do disk(0,i*0.028,9,14-i*0.55,0.04,c) end
    for _,s in {-1,1} do
        piece(v(1.4,0.09,12),at(s*2.2,0.1,9)*rot(0,-0.45,0),if s==1 then orange else paper)
    end
    local spawn=piece(v(6,0.2,4),at(0,0.08,24),ink,false,nil,"SpawnLocation")
    spawn.Transparency,spawn.Duration,spawn.Neutral=1,0,true
    return status,prompt
end
