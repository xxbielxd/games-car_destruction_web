-- Cais 07. Local +Z faces the visitors arriving from the south promenade.
local harbor = require(game.ReplicatedStorage.Shared.Harbor)
local maxLife = require(game.ReplicatedStorage.Shared.Combat).maxLife
local rgb,v,at,rot = Color3.fromRGB,Vector3.new,CFrame.new,CFrame.Angles
local steel,ink,slate,glass = rgb(49,65,79),rgb(18,29,43),rgb(83,100,112),rgb(40,81,100)
local paper,aqua,orange,gold = rgb(241,237,214),rgb(43,230,207),rgb(246,81,34),rgb(255,179,65)
local wood,stone,curb = rgb(156,99,65),rgb(134,146,151),rgb(196,202,194)
local light,plank = Enum.Material.Neon,Enum.Material.Wood
local city = at(harbor.origin,0,0)
local origin=city
local red,blue=rgb(217,53,68),rgb(41,96,185)
local lawn,sand,sea=rgb(100,161,123),rgb(224,201,159),rgb(42,159,181)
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
local function sign(x,y,z,w,h,label,color,bg,angle,flat)
    local board = piece(v(w,h,0.28),at(x,y,z)*rot(0,angle or 0,0)*rot(if flat then -math.pi/2 else 0,0,0),bg)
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
    p.RequiresLineOfSight,p.MaxActivationDistance,p.HoldDuration = false,10,0
    p.UIOffset=Vector2.new(0,112)
    p.Parent = part
    p.Triggered:Connect(function(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position-part.Position).Magnitude<=12 then fn(player) end
    end)
    return p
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

local function lamp(x,z)
    box(x,6,z,0.42,12,0.42,ink,true)
    box(x,12,z,2.8,0.48,2.8,ink)
    disk(x,11.46,z,0.74,0.86,paper,false,light)
    disk(x,0.5,z,0.72,1,steel,true)
end

local function bench(x,z)
    box(x,1.5,z,10,0.54,2.5,wood,true,plank)
    box(x,2.8,z-1.14,10,2,0.32,wood,true,plank)
    for _,s in {-1,1} do box(x+s*4,0.75,z,0.52,1.5,2.3,ink,true) end
end

local function avenue(frame,pitch)
    for _,s in {-1,1} do
        for i=-1,1 do
            local center=frame*at(0,0,pitch*i)
            piece(v(0.6,0.04,pitch-49),center*at(s*22,0.03,0),paper)
            piece(v(0.34,0.04,pitch-76),center*at(s*0.6,0.03,0),gold)
            for j=-3,3 do piece(v(0.42,0.04,9),center*at(s*11,0.03,j*17),paper) end
            if math.abs(frame.Position.X)+math.abs(frame.Position.Z)<200 then
                for j=-5,5 do
                    piece(v(2.25,0.04,9),center*at(j*4,0.04,s*(pitch/2-31)),paper)
                end
            end
        end
    end
end

local function streets()
    -- One solid slab. All changes of pavement stay flush and non-colliding.
    local x,z=harbor.outerX,harbor.outerZ
    box(0,-1,0,x*2+2,2,z*2+2,steel,true,Enum.Material.Asphalt)
    box(0,-7,0,1640,8,1720,sea,false,Enum.Material.Glass)
    for i=-1.5,1.5 do
        avenue(at(i*220,0,0),204)
        avenue(at(0,0,i*204)*rot(0,math.pi/2,0),220)
    end
    for i,site in harbor.destinations do
        local a,b=site[2],site[3]
        box(a,-0.47,b,172,1,156,curb,false,Enum.Material.Concrete)
        box(a,-0.45,b,150,1,134,if i==4 then slate elseif i==8 then lawn else stone,false,Enum.Material.Concrete)
        for _,s in {-1,1} do
            box(a+s*85,0.05,b,0.85,0.05,156,paper)
            box(a,0.05,b+s*77,169,0.05,0.85,paper)
            for j=-3,3 do
                box(a+s*80,0.05,b+j*20,10,0.03,0.16,stone)
                box(a+j*23,0.05,b+s*72,0.16,0.03,10,stone)
            end
            lamp(a+s*79,b+s*71)
            palm(a+s*69,b-s*61,17+i%3*3)
        end
    end
    for _,s in {-1,1} do
        for _,q in {0,1} do
            local n=if q==0 then x else z
            local f=rot(0,q*math.pi/2,0)*at(0,0,s*(if q==0 then z else x))
            piece(v(2*n,3.8,1.6),f*at(0,1.5,0),ink,true)
            piece(v(2*n,0.3,2),f*at(0,3.4,0),aqua,false,light)
            for j=-n+12,n-12,24 do
                piece(v(13,1.1,1.8),f*at(j,1.8,0),paper)
            end
        end
        for i=-6,6 do
            local h=48+(i*37+31*s)%99
            local a=s*(x+90+(i%4)*30)
            box(a,h/2-4,i*64,51,h,46,rgb(74+h/2,104+h/2,132+h/2))
            for j=1,4 do box(a-s*25.5,h*j/5,i*64,1,4,41,glass) end
        end
        for i=1,8 do box(s*(50+i*29),-2.9,355+i*19,37+(i*33)%57,0.08,1.9,aqua) end
        local a,b=s*265,-395
        for _,d in {-1,1} do
            bar(v(a+22*d,-4,b),v(a+7*d,76,b),4,orange)
            bar(v(a+7*d,76,b),v(a,112,b),3,orange)
            bar(v(a,112,b),v(a+76*d,77,b),0.9,ink)
        end
        box(a,76,b,160,6,7,orange)
        box(a+s*42,82,b,18,10,12,glass)
        box(a-s*53,54,b,0.8,42,0.8,ink)
        box(a-s*53,30,b,29,9,9,orange)
    end
    for i=-8,8 do
        local h=58+(i*49)%105
        local a,b=i*58,-510-(i%4)*32
        box(a,h/2-5,b,53,h,58,rgb(86+h/2,113+h/2,125+h/2))
        box(a,h-2,b,31,12,34,steel)
        for j=1,5 do box(a,h*j/6,b+29,48,3,0.6,glass) end
    end
end

local function plaza()
    for i=-3,3 do
        box(i*20,0.06,0,0.12,0.02,134,slate)
        box(0,0.06,i*20,150,0.02,0.12,slate)
    end
    for i,c in {ink,paper,ink,aqua,ink} do disk(0,0.08+i*0.016,6,24-i,0.025,c) end
    for _,s in {-1,1} do
        for j=-1,1 do
            piece(v(2,0.025,13),at(s*6+j*4,0.18,6)*rot(0,-0.36,0),if s<0 then orange else aqua)
        end
        for _,b in {-45,49} do
            box(s*50,0.19,b,38,0.25,32,lawn)
            for _,q in {-1,1} do palm(s*50+q*12,b,17+q*3) end
            bench(s*50,b+8)
        end
        for _,j in {-1,1} do
            local a=s*(if j==1 then 25 else 28)
            box(a,11,-25,1.8,22,1.8,ink,true)
            box(a,4,-25,2.15,8,2.15,if s<0 then orange else aqua,true)
        end
        for i=0,8 do box(s*(31+i*5),0.08,1,3,0.04,0.6,paper) end
        local post=v(s*40,16,2)
        box(post.X,8,2,0.64,16,0.64,ink,true)
        local function point(i) return post+v(s*i*3,-math.sin(i*math.pi/10)*3,-i*5.8) end
        for i=0,9 do
            bar(point(i),point(i+1),0.11,ink)
            local bulb=piece(v(0.78,0.78,0.78),at(point(i)-v(0,0.38,0)),gold,false,light)
            bulb.Shape=Enum.PartType.Ball
        end
    end
    box(0,19,-25,58,8,1,ink)
    box(0,14.9,-25,58,0.35,1.2,aqua,false,light)
    sign(0,19.4,-24.2,52,6.8,"C A I S     0 7",paper,ink)
    sign(0,19.4,-25.8,52,6.8,"O R L A     ↓",paper,ink,math.pi)
    sign(-18,13,-24,17,2.9,"←  GARAGEM",ink,aqua)
    sign(0,13,-24,18,2.9,"↑  SOLO",ink,gold)
    sign(18,13,-24,17,2.9,"DUELO  →",paper,red)
    local spawn=piece(v(6,0.2,4),at(0,0.08,24),ink,false,nil,"SpawnLocation")
    spawn.Transparency,spawn.Duration,spawn.Neutral=1,0,true
end

-- Local storefront coordinates face south. Buildings have solid rear walls.
local function hall(width,height,accent,title)
    box(0,height/2,-23,width,height,46,ink,true)
    for _,s in {-1,1} do
        box(s*(width/2-1),height/2,13,2,height,26,steel,true)
        box(s*(width/2-1),height/2,26,2,height,1,accent)
        for i=-2,1 do
            box(s*width/2,height*0.48,i*12-12,0.3,height*0.6,10,glass)
        end
        box(s*(width/2+0.22),height-2,-10,0.5,1.8,72,accent)
    end
    box(0,height, -9,width+5,2.4,81,slate,true)
    box(0,height+1.4,-9,width+5,0.65,81,accent,false,light)
    for i=-4,4 do
        box(i*width/10,height*0.46,0.2,width/10-0.6,height*0.76,0.5,glass,true,Enum.Material.Glass)
        box(i*width/10,height*0.44,0.6,width/10-0.7,0.48,0.3,steel)
        box(i*width/10,height-1.6,13,0.55,0.3,20,paper,false,light)
    end
    sign(0,height-0.2,32,width+4,7.6,title,ink,accent)
    sign(0,height-5,-46.35,width*0.8,7,title,paper,ink,math.pi)
end

local function garage(action)
    origin=city*at(-220,0,-204)
    hall(88,21,aqua,"GARAGEM    /    07")
    for i,x in {-19,19} do
        box(x,0.09,16,23,0.08,22,ink)
        box(x,0.14,16,21,0.06,20,slate)
        for _,s in {-1,1} do
            box(x+s*9.5,0.21,16,0.48,0.08,20,aqua,false,light)
            box(x+s*9.5,5,8,1.6,10,1.6,orange,true)
            for j=1,5 do disk(x+s*14,j*1.08,6,2,1.05,ink,true) end
        end
        sign(x,10.5,4,24,4.2,harbor.models[i],paper,ink)
        for j=1,5 do box(x,0.09,25+j*6,7,0.04,1.2,paper) end
    end
    origin=city
    for _,spot in harbor.spots do
        local x,z,s=spot.x,spot.z,-spot.dir
        box(x,0.08,z,12.4,0.04,21,steel)
        box(x,0.12,z+10.5*s,12.4,0.03,0.66,aqua)
        box(x+6.5,0.11,z,0.42,0.04,21,paper)
        sign(x,-0.025,z+15*s,9.5,4,spot.id,paper,ink,if s==1 then math.pi else 0,true)
    end
    for _,s in {-1,1} do
        box(-298,0.11,25*s,0.42,0.04,21,paper)
        for _,a in {-1,1} do
            local post=box(-220+60*a,7,55*s,1.6,14,1.6,ink,true)
            if a==1 and s==-1 then
                sign(-160,5,-54,11,3,"RETIRADA",ink,aqua)
                prompt(post,"Retirar o carro","Estacionamento",function(p) action(p,"Drive") end).UIOffset=Vector2.zero
            end
        end
        local copy=if s<0 then "A    /    01  —  12" else "B    /    01  —  12"
        for _,a in {-1,1} do sign(-220,13,55*s+a,121,6,"P      •      "..copy.."      •      GARAGEM",ink,aqua,if a<0 then math.pi else 0) end
    end
    for i=-6,6 do box(-220+i*12,0.08,0,6,0.03,0.5,gold) end
end

local function club(action,site,accent,title,caption)
    local kind=harbor.entries[site].action
    local location=harbor.destinations[site]
    origin=city*at(location[2],0,location[3]-20)
    local top=if kind=="Solo" then 31 elseif kind=="Host" then 23 else 36
    hall(90,top,accent,title)
    local pad=box(0,1.7,24,8,3.4,4,ink,true)
    box(0,3.5,24,8.2,0.36,4.3,accent,false,light)
    sign(0,2,26.2,7,2,"ENTRAR",accent,ink)
    prompt(pad,caption,title,function(p) action(p,kind) end)
    for s=-1,1,2 do
        for j=0,6 do
            box(s*20,0.11,32+j*4,19,0.08,1.8,accent)
        end
        local x=s*32
        box(x,top/2,18,7,top,8,steel,true)
        box(x,top/2,22.1,4,top,0.24,accent,false,light)
        if kind=="Solo" then
            for i=0,3 do
                for j=0,3 do box(x-6+i*4,top+4+j*4,15,4,4,2,if (i+j)%2==0 then ink else paper) end
            end
        elseif kind=="Public" then
            box(x,top+9,-17,16,21,23,ink,true)
            for j=0,3 do box(x,top+3+j*5,-17,17,1.2,24,if s==1 then blue else red,false,light) end
        else
            for j=0,3 do disk(x,top+3+j*2.7,-12,9-j,2,if j%2==0 then accent else ink) end
            bench(20*s,14)
        end
    end
    for _,s in {-1,1} do
        box(21.35*s,11.7,5,0.45,4.5,0.5,accent,false,light)
        for i=1,3 do
            piece(v(1.2,4.5,0.28),at((22+i*2)*s,11.7,5)*rot(0,0,0.34),if i==1 then accent else slate)
        end
        box(s*5.5,0.12,24,0.24,0.12,8,accent)
    end
    local status=sign(0,11.7,5,42,4.5,caption,paper,ink)
    local facade=sign(0,top-7.5,32,60,5,"PÁTIO  07",paper,ink)
    return function(label)
        status.Text,facade.Text=label,label
    end
end

local function cafe(action)
    origin=city*at(-220,0,204)*rot(0,math.pi,0)
    hall(94,16,gold,"CAFÉ    DO    CAIS")
    for i=-7,7 do
        local color=if i%2==0 then paper else orange
        piece(v(6,0.65,11),at(i*6,11,35)*rot(0.24,0,0),color)
        box(i*6,9,40,6,2.5,0.75,color)
    end
    local counter=box(0,2,6,70,4,5,wood,true,plank)
    prompt(counter,"Sentar na varanda","Café do Cais",function(p) action(p,"Cafe") end)
    box(0,4.3,6,71,0.65,6,paper,true)
    for i=-4,4 do
        disk(i*7,5.2,6,0.8,1.2,paper)
        disk(i*7,5.85,6,0.83,0.12,ink)
    end
    origin=city
    for _,x in {-274,-166} do
        for _,z in harbor.tables do
            disk(x,1.5,z,0.6,3,steel,true)
            disk(x,3,z,3.55,0.45,wood,true,plank)
            disk(x,3.57,z,0.6,0.7,gold)
            for i=1,4 do
                local frame=at(x,0,z)*rot(0,i*math.pi/2,0)*at(0,0,5.35)
                local seat=piece(v(3.25,0.65,3),frame*at(0,1.55,0),wood,true,plank,"Seat")
                if i==3 and x==-274 or i==1 and x==-166 then seat:AddTag("CafeSeat") end
                piece(v(3.25,2.3,0.5),frame*at(0,2.7,1.4),gold,true)
                piece(v(2.4,1.25,2.4),frame*at(0,0.62,0),steel,true)
            end
            disk(x,6,z,0.12,6,ink)
            for j=0,3 do disk(x,9+j*0.45,z,7-j*1.6,0.5,if j%2==0 then gold else paper) end
        end
    end
end

-- The center of the drive-in screen stays clear of the status bar above it.
local function cinema(action)
    box(0,13.8,3,76,22,3,ink,true)
    box(0,13.8,4.58,74,20,0.4,gold)
    box(0,13.8,5,73,19,0.55,ink)
    sign(-27,20.6,5.45,14,3.3,"CINE  07",ink,gold)
    local signal=sign(27,20.6,5.45,14,3.3,"AO VIVO",paper,red)
    local headline=sign(0,13.95,5.45,61,4.1,"",paper,ink)
    local detail=sign(0,6.5,5.45,58,2.7,"",paper,ink)
    local colors={orange,rgb(57,161,255),red}
    local cells={}
    for i=1,3 do
        local label=sign((i-2)*22,10,5.45,20,2.6,"",paper,ink)
        local line=box(0,8.35,5.45,20,0.34,0.2,colors[i])
        cells[i]={label=label,line=line}
    end
    local base=origin
    local booth=box(0,1.7,24,7,3.4,3,ink,true)
    box(0,3.5,24,7.3,0.28,3.3,red,false,light)
    sign(0,2,25.7,6.5,2,"ASSISTIR",paper,red)
    local tickets=prompt(booth,"Assistir à arena","Cine 07",function(p) action(p,"Cinema") end)
    tickets.UIOffset=Vector2.zero
    return function(show)
        signal.Text=show.state
        signal.Parent.Parent.Color=if show.watch then red else slate
        headline.Text,detail.Text=show.title,show.detail
        tickets.ActionText=if show.watch then "Assistir à arena" else "Ver programação"
        for i,cell in cells do
            local life=show.life[i]
            local x=(i-(#show.life+1)*0.5)*22
            local width=if life then math.clamp(20*life.value/maxLife,0,20) else 0
            cell.label.Text=if life then life.name.."    "..life.value else ""
            cell.label.Parent.Parent.Transparency=if life then 0 else 1
            if life then cell.label.Parent.Parent.CFrame=base*at(x,10,5.45) end
            cell.line.Transparency=if width>0 then 0 else 1
            if width>0 then
                cell.line.Size=v(width,0.34,0.2)
                cell.line.CFrame=base*at(x-10+width/2,8.35,5.45)
            end
        end
    end
end

local function waterfront(action)
    origin=city*at(0,0,204)
    box(0,0.08,0,38,0.04,150,sand,false,plank)
    for _,s in {-1,1} do
        for j=-1,1 do
            palm(s*42,j*42,20+j*4)
            bench(s*32,j*42+6)
        end
        box(s*23,7,-51,1,14,1,ink,true)
        bar(v(0,4,0),v(s*12,20,0),2.6,paper)
        bar(v(s*12,20,0),v(0,34,0),2.6,aqua,light)
    end
    sign(0,14,-51,47,5,"M I R A N T E",ink,gold,math.pi)
    disk(0,1,0,19,2,paper,true)
    disk(0,2,0,17,0.12,sea)
    disk(0,3,0,3.8,3,ink,true)
    bar(v(0,4,0),v(0,41,0),1.7,orange)
    for j=0,12 do box(0,0.13,17+j*4,23,0.05,3.6,wood,false,plank) end

    origin=city*at(220,0,204)
    hall(106,34,red,"★     C I N E     0 7     ★")
    local screen=cinema(action)
    for s=-1,1,2 do
        box(s*46,15,8,3,30,3,red,true)
        for j=1,7 do disk(s*46,j*4,8,2.7,1,gold,false,light) end
        for j=1,5 do
            local x=s*(j*13-6.5)
            box(x,0.1,51,12.2,0.04,21,steel)
            box(x+s*6.5,0.12,51,0.34,0.04,21,paper)
        end
        for i=-9,9 do
            local bulb=box(i*5,34+s*3.4,32.32,1,1,0.6,gold,false,light)
            bulb.Shape=Enum.PartType.Ball
        end
    end
    sign(0,39,-18,73,11,"CINE    07",paper,red,math.pi)
    return screen
end

return function(action)
    folder=Instance.new("Folder")
    folder.Name,folder.Parent="Cais07",workspace
    origin=city
    streets()
    plaza()
    garage(action)
    local solo=club(action,2,gold,"SOLO    /    PÁTIO  07","Treinar com bots")
    local duel=club(action,3,orange,"DUELO    /    1  ×  1","Entrar na fila")
    local friends=club(action,6,aqua,"CLUBE    /    AMIGOS","Criar sala")
    cafe(action)
    local screen=waterfront(action)
    origin=city
    local function update(show,public,available)
        solo("PÁTIO 07    /    "..show.state)
        duel("DUELO    /    FILA  "..public.."    •    "..show.state)
        friends("CLUBE    /    "..available..(if available==1 then " DISPONÍVEL" else " DISPONÍVEIS"))
        screen(show)
    end
    return update,prompt
end
