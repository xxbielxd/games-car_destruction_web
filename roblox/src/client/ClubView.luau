local players = game:GetService("Players")
local player = players.LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local social = game:GetService("SocialService")
local run = game:GetService("RunService")
local h = require(storage.Shared.Harbor)
local rgb = Color3.fromRGB
local ink,panel,steel=rgb(15,24,36),rgb(25,39,55),rgb(46,64,80)
local aqua,orange,white,soft=rgb(64,230,201),rgb(255,121,54),rgb(244,247,242),rgb(185,202,212)
local key=Enum.KeyCode
local function text(parent,x,y,w,height,label,size,color,bg,click)
    local t=Instance.new(if click then "TextButton" else "TextLabel")
    t.Position,t.Size=UDim2.fromOffset(x,y),UDim2.fromOffset(w,height)
    t.BackgroundColor3,t.BorderSizePixel=bg or ink,0
    t.BackgroundTransparency=if bg then 0 else 1
    t.Text,t.Font,t.TextSize,t.TextColor3=label,Enum.Font.GothamBold,size,color
    if click then t.Activated:Connect(click) end
    t.Parent=parent
    return t
end

return function(car,cockpit)
    require(script.Parent:WaitForChild("PilotMotion"))
    local remote=storage:WaitForChild("Club")
    local gui=Instance.new("ScreenGui")
    gui.Name,gui.ResetOnSpawn,gui.DisplayOrder="Cais07",false,3
    gui.Parent=cockpit.Parent
    local root=Instance.new("Frame")
    root.Size,root.BackgroundTransparency,root.Parent=UDim2.fromScale(1,1),1,gui
    local function block(w,height,y,top)
        local b=Instance.new("Frame")
        b.AnchorPoint=Vector2.new(0.5,if top then 0 else 1)
        b.Position=UDim2.new(0.5,0,if top then 0 else 1,y)
        b.Size=UDim2.fromOffset(w,height)
        b.BorderSizePixel,b.BackgroundColor3,b.BackgroundTransparency=0,ink,0.05
        b.Parent=root
        local scale=Instance.new("UIScale")
        scale.Parent=b
        local function fit() scale.Scale=math.min(1,(root.AbsoluteSize.X-20)/w,root.AbsoluteSize.Y/440) end
        root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
        fit()
        return b
    end
    local function send(action,arg) remote:FireServer(action,arg) end
    local updateMap,toggleMap=require(script.Parent:WaitForChild("CityMap"))(root,car,text,send)
    local header=block(396,34,12,true)
    text(header,0,0,96,34,"CAIS   07",15,ink,aqua)
    local activity=text(header,96,0,300,34,"",13,white)
    local foot=block(664,99,-15)
    local hint=text(foot,10,5,644,27,"",14,soft)
    local controls=Instance.new("Frame")
    controls.Size,controls.BackgroundTransparency,controls.Parent=UDim2.fromScale(1,1),1,foot
    local queue=block(664,72,-121)
    local stripe=text(queue,0,0,5,72,"",1,ink,aqua)
    local title=text(queue,18,7,283,26,"",16,aqua)
    local detail=text(queue,18,32,358,28,"",14,soft)
    title.TextXAlignment,detail.TextXAlignment=Enum.TextXAlignment.Left,Enum.TextXAlignment.Left
    local timer=text(queue,312,7,58,26,"",16,orange)
    local bar=text(queue,0,69,664,3,"",1,ink,orange)
    local choices=Instance.new("Frame")
    choices.Size,choices.BackgroundTransparency,choices.Parent=UDim2.fromScale(1,1),1,queue
    local deadline,duration
    local invite=block(376,208,-201)
    local function alignInvite()
        if root.AbsoluteSize.X>=1040 then
            invite.AnchorPoint,invite.Position=Vector2.new(1,1),UDim2.new(1,-14,1,-201)
        else
            invite.AnchorPoint,invite.Position=Vector2.new(0.5,1),UDim2.new(0.5,0,1,-201)
        end
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(alignInvite)
    alignInvite()
    text(invite,14,5,348,35,"CONVIDAR PARA UM DUELO",16,white)
    local list=Instance.new("ScrollingFrame")
    list.Size,list.Position=UDim2.fromOffset(348,111),UDim2.fromOffset(14,41)
    list.BackgroundColor3,list.BorderSizePixel,list.ScrollBarThickness=panel,0,4
    list.Parent=invite
    local toast=block(410,36,52,true)
    local msg=text(toast,4,0,402,36,"",14,white)
    toast.Visible=false
    local lastMessage=0
    local arrival
    local function notify(message,direction)
        if direction then arrival=direction end
        lastMessage+=1
        if not message then toast.Visible=false return end
        local serial=lastMessage
        msg.Text,toast.Visible=message,true
        task.delay(4,function() if serial==lastMessage then toast.Visible=false end end)
    end
    remote.OnClientEvent:Connect(notify)
    local function inviteFriends()
        if game.GameId==0 or run:IsStudio() then
            notify("No Studio, escolha um piloto deste servidor.")
            return
        end
        local ok,can=pcall(function() return social:CanSendGameInviteAsync(player) end)
        if player:GetAttribute("Queue")~="Host" then return end
        if not ok or not can then notify("Convites indisponíveis para esta conta.") return end
        local options=Instance.new("ExperienceInviteOptions")
        options.PromptMessage="Convide alguém para o Cais 07"
        options.LaunchData="Cais07:"..player.UserId
        if not pcall(function() social:PromptGameInvite(player,options) end) then
            notify("O Roblox não conseguiu abrir os convites.")
        end
    end
    text(invite,14,160,348,35,"CONVIDAR PELO ROBLOX",13,ink,aqua,inviteFriends)
    local exit=text(root,12,98,127,32,"VOLTAR AO CAIS",13,white,panel,function() send("Back") end)
    local function candidates()
        list:ClearAllChildren()
        local n=0
        for _,p in players:GetPlayers() do
            if p~=player and p:GetAttribute("AtClub") and not p:GetAttribute("Queue") then
                local id=p.UserId
                text(list,4,n*37+2,338,33,p.Name.."     /     CONVIDAR",14,white,steel,function() send("Invite",id) end)
                n+=1
            end
        end
        if n==0 then text(list,0,26,348,48,"Aguardando outro piloto no cais",14,soft) end
        list.CanvasSize=UDim2.fromOffset(0,n*37)
    end
    local function watch(p)
        p:GetAttributeChangedSignal("AtClub"):Connect(candidates)
        p:GetAttributeChangedSignal("Queue"):Connect(candidates)
    end
    for _,p in players:GetPlayers() do watch(p) end
    players.PlayerAdded:Connect(function(p) watch(p) candidates() end)
    players.PlayerRemoving:Connect(function() task.defer(candidates) end)
    local active={}
    local function update()
        local mode=car:GetAttribute("Hub")
        local state=player:GetAttribute("Queue")
        local partner=player:GetAttribute("Partner") or "piloto"
        local offer=player:GetAttribute("Offer")
        local busy=remote:GetAttribute("Busy")
        local public=remote:GetAttribute("Public") or 0
        cockpit.Enabled=mode=="Match"
        header.Visible=mode=="Walk" or mode=="Drive"
        foot.Visible=mode~="Match"
        exit.Visible=mode=="Match"
        queue.Visible=state~=nil and header.Visible
        invite.Visible=queue.Visible and state=="Host"
        local ready=player:GetAttribute("Confirm")
        local checking=remote:GetAttribute("Checking")
        activity.Text=string.format("%d NO CAIS    /    FILA %d    /    %s",remote:GetAttribute("Count") or 1,public,
            if busy then "EM JOGO" elseif checking then "RESERVADO" else "LIVRE")
        controls:ClearAllChildren()
        choices:ClearAllChildren()
        active={}
        local actions={}
        local function button(shortcut,title,action,arg,color)
            local fn=function() send(action,arg) end
            active[shortcut]=fn
            table.insert(actions,{title,fn,color})
        end
        if queue.Visible then
            local rank=player:GetAttribute("PositionInLine") or 1
            deadline=player:GetAttribute("Deadline")
            duration=if ready~=nil then 20 else 30
            bar.Visible=deadline~=nil
            timer.Text=""
            local reply,cancel=nil,"CANCELAR"
            if ready~=nil then
                title.Text=if ready then "VOCÊ CONFIRMOU" else "DUELO ENCONTRADO"
                detail.Text=if ready then "Aguardando "..partner else "Contra "..partner.."   •   Pátio 07"
                if not ready then reply="Confirm" end
                cancel=if ready then "DESISTIR" else "RECUSAR"
            elseif state=="Host" then
                title.Text,detail.Text="SALA DE AMIGOS","Escolha um piloto para o duelo"
                candidates()
                cancel="FECHAR SALA"
            elseif state=="Sent" then
                title.Text,detail.Text="CONVITE ENVIADO","Aguardando "..partner
            elseif state=="Offered" then
                title.Text,detail.Text="CONVITE PARA DUELO",partner.." quer jogar com você"
                reply,cancel="Accept","RECUSAR"
            elseif state=="Public" then
                title.Text="DUELO  1 × 1    /    FILA  #"..rank
                detail.Text=if public<2 then "Procurando rival neste servidor…" else "Aguardando a liberação da pista"
                cancel="SAIR DA FILA"
            elseif state=="Solo" then
                title.Text,detail.Text="TREINO SOLO","Aguardando a liberação da pista"
            else
                title.Text,detail.Text="DUPLA RESERVADA",partner.."   •   Aguardando a pista"
            end
            local accent=if reply then orange else aqua
            stripe.BackgroundColor3,title.TextColor3=accent,accent
            if reply then
                active[key.F]=function() send(reply,offer) end
                text(choices,380,13,142,44,if reply=="Confirm" then "F   CONFIRMAR" else "F   ACEITAR",14,ink,aqua,active[key.F])
            end
            active[key.Backspace]=function() send("Cancel",offer) end
            text(choices,528,13,125,44,cancel,13,white,steel,active[key.Backspace])
        end
        local function cafe()
            if player:GetAttribute("CafeSeat") then
                button(key.Six,"6   LEVANTAR","Stand",nil,aqua)
            else
                button(key.Six,"6     CAFÉ","Cafe")
            end
        end
        if mode=="Drive" then
            hint.Text="WASD   DIRIGIR     /     ESPAÇO   FREIO DE MÃO     /     R   REPOSICIONAR"
            button(key.E,"E     DESCER","Back",nil,aqua)
            if not state then
                button(key.Two,"2    DUELO  1×1","Public",nil,orange)
                button(key.Three,"3    AMIGOS","Host")
            end
            if run:IsStudio() then
                if state then
                    button(key.T,"T    RETA","Lap")
                    button(key.U,"U    PRAÇA","Cross")
                else
                    active[key.T]=function() send("Lap") end
                    active[key.U]=function() send("Cross") end
                end
                button(key.P,"P   CINE · PRAÇA","Tour",1)
                button(key.L,"L   CINE · ORLA","Tour",2)
            end
        elseif mode=="Walk" then
            local parked=car:GetAttribute("Urban")
            local model=h.models[car:GetAttribute("ModelIndex") or 1]
            hint.Text=if parked then model.."     /     4 volta ao carro estacionado     •     M mapa"
                else model.."     /     G troca o modelo     •     4 retira o carro     •     M mapa"
            if not state then
                button(key.One,"1     SOLO","Solo",nil,orange)
                button(key.Two,"2     DUELO  1×1","Public",nil,aqua)
                button(key.Three,"3     AMIGOS","Host")
                if remote:GetAttribute("Watch") then button(key.Five,"5     ASSISTIR","Watch") end
            end
            button(key.Four,if parked then "4   VOLTAR" else "4   DIRIGIR","Drive",nil,aqua)
            if parked then button(key.G,"G   GUARDAR","Store") else button(key.G,"G   TROCAR","Model") end
            cafe()
        else
            hint.Text="OFICINA    /    CAIS 07"
            text(controls,4,36,656,48,if mode=="In" then "ENTRANDO NO CARRO" elseif mode=="Out" then "SAINDO DO CARRO" else "CHEGANDO AO CAIS",18,aqua)
        end
        if #actions>0 then
            local width=math.floor(648/#actions)
            for i,action in actions do
                text(controls,10+(i-1)*width,37,width-4,50,action[1],if #actions>4 then 12 else 14,
                    if action[3] then ink else white,action[3] or steel,action[2])
            end
        end
    end
    for _,attr in {"Queue","Partner","Offer","CafeSeat","Confirm","Deadline","PositionInLine"} do player:GetAttributeChangedSignal(attr):Connect(update) end
    remote.AttributeChanged:Connect(update)
    local prev
    for _,attr in {"Hub","Urban","ModelIndex"} do car:GetAttributeChangedSignal(attr):Connect(update) end
    update()
    local function command(code)
        local mode=car:GetAttribute("Hub")
        if (mode=="Walk" or mode=="Drive") and code==key.M then toggleMap() return true end
        if mode=="Match" and run:IsStudio() and code==key.T and car:GetAttribute("Versus") then
            if car:GetAttribute("Phase")=="live" and car:GetAttribute("Slot")~=0 then
                send("Frontal",car:GetAttribute("SessionId"))
            end
            return true
        end
        if mode=="Walk" and run:IsStudio() and code==key.U then send("Cross") return true end
        if mode=="Walk" and run:IsStudio() and code==key.J then send("LastBay") return true end
        if mode=="Walk" and (code==key.Space or code==key.Six) and player:GetAttribute("CafeSeat") then
            send("Stand")
            return true
        end
        if mode=="Match" and code==key.N and car:GetAttribute("Phase")=="result" then
            send("Back")
            return true
        end
        if active[code] then active[code]() return true end
        if code==key.Backspace and (mode=="Match" or mode=="Drive") then send("Back") return true end
        return mode~="Match" and mode~="Drive"
    end
    local function step(camera)
        if queue.Visible and deadline then
            local left=math.clamp(deadline-workspace:GetServerTimeNow(),0,duration)
            timer.Text=math.ceil(left).." s"
            bar.Size=UDim2.new(left/duration,0,0,3)
        end
        updateMap(camera,car:GetAttribute("Hub"),player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
        local mode=car:GetAttribute("Hub")
        if mode=="Walk" then
            local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum and (prev~=mode or camera.CameraSubject~=hum or arrival) then
                camera.CameraType,camera.CameraSubject=Enum.CameraType.Custom,hum
                local rootPart=hum.RootPart
                if rootPart then
                    local p=rootPart.Position
                    local dir=if arrival then Vector3.zAxis*arrival
                        elseif prev=="Out" then Vector3.new(0.72,0,0.7) else -Vector3.zAxis
                    camera.CFrame=CFrame.lookAt(p-dir*14+Vector3.yAxis*6.4,p+dir*6+Vector3.yAxis)
                end
            end
        elseif mode=="In" or mode=="Out" then
            local side=car:GetAttribute("Side") or -1
            local target=car.CFrame:PointToWorldSpace(Vector3.new(side*1.7,1.2,0))
            camera.CameraType=Enum.CameraType.Scriptable
            camera.CFrame=CFrame.lookAt(target+car.CFrame:VectorToWorldSpace(Vector3.new(side*8,4.9,10)),target)
            camera.Focus=CFrame.new(target)
        elseif mode=="Drive" then
            activity.Text=car:GetAttribute("Lap") or string.format("CIDADE    /    "..h.models[car:GetAttribute("ModelIndex") or 1].."    /    %03d STUDS/S",math.round(car.AssemblyLinearVelocity.Magnitude))
        end
        prev,arrival=mode,nil
        return mode~="Drive" and mode~="Match"
    end
    return {command=command,step=step}
end
