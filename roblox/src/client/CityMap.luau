-- A north-up view with the same block coordinates as the physical city.
local h=require(game.ReplicatedStorage.Shared.Harbor)
local rgb=Color3.fromRGB
local ink,road,lot=rgb(14,23,32),rgb(61,79,89),rgb(30,47,59)
local white,aqua,gold=rgb(248,246,226),rgb(74,232,207),rgb(255,190,66)
local w,depth=240,224
local function px(x,z)
    return 8+w/2+x*w/(2*h.outerX),36+depth/2+z*depth/(2*h.outerZ)
end

return function(root,car,text)
    local frame=Instance.new("Frame")
    frame.BackgroundColor3,frame.BorderSizePixel=ink,0
    frame.AnchorPoint,frame.Size=Vector2.new(0,1),UDim2.fromOffset(256,296)
    frame.Parent=root
    local zoom=Instance.new("UIScale",frame)
    local folded=false
    local function layout()
        local size=root.AbsoluteSize
        zoom.Scale=math.clamp(math.min((size.Y-170)/296,math.max(0.74,(size.X-688)/512)),0.48,1)
        local lift=if size.X>=700+zoom.Scale*512 then 17 else 124
        frame.Position=UDim2.new(0,14,1,-lift)
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    local title=text(frame,8,0,189,36,"CIDADE   /   CAIS 07",14,white)
    local reopen=text(root,14,0,78,32,"M  MAPA",13,ink,aqua,function() folded=false end)
    reopen.Position=UDim2.new(0,14,1,-157)
    local function toggle() folded=not folded end
    text(frame,209,5,39,24,"M",13,ink,aqua,toggle)
    text(frame,8,36,w,depth,"",1,white,road)
    local target=nil
    local cards={}
    for i,site in h.destinations do
        local x,z=px(site[2],site[3])
        local c=text(frame,x-31,z-27,62,54,site[1]:upper(),11,white,lot,function()
            target=if target==i then nil else i
        end)
        c.TextYAlignment=Enum.TextYAlignment.Top
        local pad=Instance.new("UIPadding",c)
        pad.PaddingTop=UDim.new(0,4)
        cards[i]=c
    end
    local marker=text(frame,0,0,26,26,"▲",19,gold,ink)
    marker.AnchorPoint,marker.ZIndex=Vector2.new(0.5,0.5),4
    Instance.new("UICorner",marker).CornerRadius=UDim.new(1,0)
    local parked=text(frame,0,0,22,22,"P",16,ink,aqua)
    parked.AnchorPoint,parked.ZIndex=Vector2.new(0.5,0.5),3
    local guidance=text(frame,6,261,244,33,"",13,white)
    local function update(camera,mode,rootPart)
        local show=(mode=="Drive" or mode=="Walk") and rootPart~=nil
        frame.Visible=not folded and show
        reopen.Visible=folded and show
        if not frame.Visible then return end
        local p=if mode=="Drive" then car.Position else rootPart.Position
        local x,z=p.X-h.origin,p.Z
        local dir=if mode=="Drive" then car.CFrame.LookVector else camera.CFrame.LookVector
        marker.Position=UDim2.fromOffset(px(x,z))
        marker.Rotation=math.deg(math.atan2(dir.X,-dir.Z))
        parked.Visible=mode=="Walk" and car:GetAttribute("Urban")==true
        if parked.Visible then parked.Position=UDim2.fromOffset(px(car.Position.X-h.origin,car.Position.Z)) end
        local current=h.district(x,z)
        for i,c in cards do
            c.BackgroundColor3=if target==i then gold elseif current==i then aqua else lot
            c.TextColor3=if target==i or current==i then ink else white
        end
        title.Text="CAIS 07    /    "..h.destinations[current][1]:upper()
        local site=h.destinations[target]
        if site then
            local distance=h.distance(target,x,z)
            guidance.Text=site[1].."    /    "..distance.." studs"
        else
            guidance.Text=if parked.Visible then "P     /     Seu carro" else "N ↑     Escolha um destino"
        end
    end
    return update,toggle
end
