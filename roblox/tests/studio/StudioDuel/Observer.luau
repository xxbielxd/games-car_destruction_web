-- Replicated only for an explicit Studio T06 run. Exercise DriveInput
-- through the regular client, and read what actually reached this HUD.
local function measure(car,gui)
    local bursts = {}
    local sample = {blasts=0,loaded=0,peak=0,sparks=0,dust=0,marked=0,scrub=false}
    local wheels
    local function count()
        local dust,lines = 0,0
        for _,part in wheels do
            if part.Enabled then
                if part:IsA("Trail") then lines += 1 else dust += 1 end
            end
        end
        return dust,lines
    end
    workspace.ChildAdded:Connect(function(part)
        if part.Name=="ArenaBurst" then bursts[part]={} end
    end)
    game:GetService("RunService").Heartbeat:Connect(function()
        for part,seen in bursts do
            if not part.Parent then
                bursts[part] = nil
                continue
            end
            if not seen.spark and part:FindFirstChild("Spark") then
                sample.sparks += 1
                seen.spark = true
            end
            if not seen.light and part:FindFirstChildOfClass("PointLight") then
                sample.blasts += 1
                seen.light = true
            end
            local sound = part:FindFirstChildOfClass("Sound")
            if seen.light and sound and sound.IsLoaded and sound.IsPlaying then
                if not seen.audio then sample.loaded += 1 end
                seen.audio = true
                sample.peak = math.max(sample.peak,math.round(sound.PlaybackLoudness))
            end
        end
        if wheels then
            local dust,lines = count()
            sample.dust,sample.marked = math.max(sample.dust,dust),math.max(sample.marked,lines)
            local s = car:FindFirstChild("scrub")
            if dust>0 and s and s.IsPlaying and s.Volume>0 then sample.scrub=true end
        end
    end)
    return function(op)
        local stats = table.clone(sample)
        stats.bursts,stats.frontMarks,stats.smoke,stats.wheels = 0,0,0,0
        stats.warning = gui.VidaCritica.Visible
        for _ in bursts do stats.bursts += 1 end
        if op=="track" then wheels={} end
        for _,prefix in {"Orange","Blue"} do
            local body = workspace:FindFirstChild(car:GetAttribute(prefix.."Car") or "")
            if not body then continue end
            local smoke = body:FindFirstChild("EngineSmoke")
            local emitter = smoke and smoke:FindFirstChildOfClass("ParticleEmitter")
            if emitter and emitter.Enabled then
                stats.smoke += 1
                if prefix=="Orange" then stats.orangeSmoke=true end
            end
            local front = body:FindFirstChild("Panel_FC")
            if front and (front:GetAttribute("Stage") or 0)>0 then stats.frontMarks += 1 end
            for _,part in body:GetDescendants() do
                if part.Name=="Poeira" then stats.wheels += 1 end
                if op=="track" and (part.Name=="Poeira" or part.Name=="MarcaPneu") then
                    table.insert(wheels,part)
                end
            end
        end
        if wheels then
            local dust,lines = count()
            stats.emitting = dust+lines
            if op=="finish" then wheels=nil end
        end
        return stats
    end
end

return function(car,remote,gui)
    local state = {gas=0,brake=false}
    local readEffects = measure(car,gui)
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
        local stats = readEffects(op)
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
