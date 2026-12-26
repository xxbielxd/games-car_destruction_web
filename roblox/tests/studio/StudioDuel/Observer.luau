-- Replicated only for an explicit Studio T06 run. Exercise DriveInput
-- through the regular client, and read what actually reached this HUD.
return function(car,remote,gui)
    local state = {gas=0,brake=false}
    local label = Instance.new("TextLabel")
    label.Name,label.TextWrapped,label.TextSize = "T06",true,15
    label.TextColor3,label.BackgroundColor3 = Color3.new(1,1,1),Color3.fromRGB(21,53,81)
    label.Size,label.Position = UDim2.new(0.94,0,0,48),UDim2.new(0.03,0,1,-54)
    label.ZIndex = 10
    label.BackgroundTransparency,label.Parent = 0.18,gui
    local function stage() label.Text = script:GetAttribute("Stage") or "T06" end
    script:GetAttributeChangedSignal("Stage"):Connect(stage)
    stage()
    local request = script:WaitForChild("Request")
    local function send(axis,action,id)
        remote:FireServer(axis,0,false,action,id or car:GetAttribute("SessionId"))
    end
    request.OnClientInvoke = function(op)
        if op == "start" or op == "new" then send(0,op) end
        if op == "go" then state.gas,state.brake = 1,false end
        if op == "stop" then state.gas,state.brake = 0,false end
        if op == "brake" then state.gas,state.brake = 0,true end
        if op == "boost" then send(0,"nitro") end
        if op == "invalid" then
            send(2,"start")
            send(1,"start",car:GetAttribute("SessionId")-1)
            send(1,"mode")
            send(1,"new")
        end
        local stats = {}
        stats.pad = workspace:GetAttribute("PadCentro")
        stats.crates = 0
        if workspace:FindFirstChild("Circuito") then
            for i=1,4 do
                local box = workspace.Circuito:FindFirstChild("Caixa"..i)
                if box and box.CanCollide then stats.crates += 1 end
            end
        end
        for _,prefix in {"Orange","Blue"} do
            local body = workspace:FindFirstChild(car:GetAttribute(prefix.."Car") or "")
            if body then
                stats[prefix.."Charge"] = body:GetAttribute("NitroCharge")
                stats[prefix.."Shield"] = body:GetAttribute("Shield")
                local guard,exhaust = 0,0
                for _,part in body:GetChildren() do
                    if part:IsA("Beam") and part.Name=="Blindagem" and part.Enabled then guard += 1 end
                    if part:IsA("Trail") and part.Name=="RastroNitro" and part.Enabled then exhaust += 1 end
                end
                stats[prefix.."Guard"],stats[prefix.."Exhaust"] = guard,exhaust
            end
        end
        for _,key in {"Slot","Phase","Winner","Reason","OrangeLife","BlueLife","OrangeKills","BlueKills","SessionId"} do
            stats[key] = car:GetAttribute(key)
        end
        local rows = {}
        for _,object in gui:GetDescendants() do
            if object ~= label and object:IsA("TextLabel") and object.Visible and (object.Parent == gui or object.Parent.Visible) then
                table.insert(rows,object.Text)
            end
        end
        stats.hud = table.concat(rows," | ")
        return stats
    end
    script.Ready:FireServer()
    return state
end
