local player = game:GetService("Players").LocalPlayer
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local car = workspace:WaitForChild("Car_" .. player.UserId)
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local drive = require(shared:WaitForChild("Drive"))
local yard = require(shared:WaitForChild("Yard"))
local simulate = require(shared:WaitForChild("Simulate"))
local impact = require(shared:WaitForChild("Impact"))
local trialInput = require(shared:WaitForChild("TrialInput"))
local rayStep, remote, resetMotion, clearFragments
if car:IsA("Model") then
    rayStep = require(storage:WaitForChild("Raycer")).bindSolo(car)
    car = car:WaitForChild("DriveSeat")
else
    resetMotion = require(script.Parent:WaitForChild("BodyMotion"))
    clearFragments = require(script.Parent:WaitForChild("PanelView"))
    remote = storage:WaitForChild("DriveInput")
    remote.OnClientEvent:Connect(function(outward, target, spin, strength)
        if car:GetAttribute("LocalDrive") and car:GetAttribute("Bots") then
            impact.apply(car, outward, target, spin, strength)
        end
    end)
    car:GetAttributeChangedSignal("LocalDrive"):Connect(function()
        impact.clear(car)
    end)
end
local marks = if not rayStep then require(script.Parent:WaitForChild("SkidMarks"))(car) else nil
local feedback = if not rayStep then require(script.Parent:WaitForChild("CrashView"))(car) else nil
local fadeWalls = require(script.Parent:WaitForChild("FadeWalls"))
local cameraArm = require(script.Parent:WaitForChild("CameraArm"))
local faded = {}
local camera = workspace.CurrentCamera
local gui = Instance.new("ScreenGui")
gui.Name = "Cockpit"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
if not rayStep then
    require(script.Parent:WaitForChild("CombatHud"))(gui,car)
end

local function label(x, y, w, h, size, color)
    local text = Instance.new("TextLabel")
    text.AnchorPoint = Vector2.new(0.5, 1)
    text.Position = UDim2.new(x,0,1,y)
    text.Size = UDim2.fromOffset(w,h)
    text.BackgroundColor3 = Color3.fromRGB(18,22,29)
    text.BackgroundTransparency = 0.1
    text.BorderSizePixel = 0
    text.TextColor3 = color
    text.Font = Enum.Font.GothamBold
    text.TextSize = size
    text.Text = ""
    text.Parent = gui
    return text
end

local orange = Color3.fromRGB(255,161,61)
local speed = label(0.5,-65,240,48,24,orange)
local showItems = if not rayStep then require(script.Parent:WaitForChild("SupplyView"))(gui,car) else nil
local hint = label(0.5,-22,640,40,14,Color3.new(1,1,1))
hint.Text = "WASD   DIRIGIR     /     ESPAÇO   FREAR     /     R   REINICIAR     /     C   CÂMERA     /     T   TESTE"
if not rayStep then
    local function refreshHint()
        hint.Text = if car:GetAttribute("Versus")
            then "WASD   DIRIGIR    /    ESPAÇO   FREIO DE MÃO    /    R   DESVIRAR    /    C   CÂMERA"
            elseif car:GetAttribute("Bots")
            then "WASD   DIRIGIR   /   ESPAÇO   FREIO DE MÃO   /   R   LARGADA   /   N   REINICIAR   /   M   TREINO"
            else "WASD   DIRIGIR   /   R   LARGADA   /   N   NOVO TREINO   /   B   BATIDA   /   M   BOTS"
    end
    car:GetAttributeChangedSignal("Bots"):Connect(refreshHint)
    car:GetAttributeChangedSignal("Versus"):Connect(refreshHint)
    refreshHint()
end
local status = label(0.5,-116,300,32,15,orange)
local observer = run:IsStudio() and storage:FindFirstChild("ArenaT06")
local testInput = if observer then require(observer)(car,remote,gui) else nil
local club=if not rayStep and storage:FindFirstChild("Club") then require(script.Parent:WaitForChild("ClubView"))(car,gui) else nil
local held, taps = {}, {}
local pending, orbit, yaw = nil, false, 0
local smooth, cameraAngle = true, nil
local cityMetrics=if club and run:IsStudio() then require(script.Parent:WaitForChild("CityMetrics")).attach(car) else nil
local frontal=club and run:IsStudio() and require(shared:WaitForChild("StudioFrontal"))
local cancelledAt
local trial, trialResult
local waitPush = false
car:GetAttributeChangedSignal("LocalPush"):Connect(function()
    waitPush = run:IsStudio() and car:GetAttribute("LocalPush") == true
    if not waitPush and trial and trial.push then trial = nil end
end)
local key = Enum.KeyCode
local watching = "AZUL"
local viewSlot = 1
local tests = {T=true, B=true, G=true, E=true, F=true, V=true, H=true, P=true, Q=true, J=true, K=true, L=true, X=true, Y=true, Z=true}
local probeKey = require(shared:WaitForChild("ProbeKey"))
input.InputBegan:Connect(function(event, used)
    if used then return end
    if club and club.command(event.KeyCode) then return end
    held[event.KeyCode] = true
    taps[event.KeyCode] = true
    local slot = car:GetAttribute("Slot")
    if slot == 0 then
        if event.KeyCode == key.A then viewSlot = 1 end
        if event.KeyCode == key.D then viewSlot = 2 end
        if event.KeyCode == key.S and not car:GetAttribute("Versus") then viewSlot = 3 end
        if event.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
    end
    if event.KeyCode == key.N and not rayStep and not slot then pending = "new" end
    if event.KeyCode == key.C then smooth = not smooth end
    if event.KeyCode == key.M and not rayStep and not slot then pending = "mode" end
    if car:GetAttribute("Bots") then
        if car:GetAttribute("Watching") or car:GetAttribute("Result") then
            if event.KeyCode == key.A then watching = "AZUL" end
            if event.KeyCode == key.D then watching = "VERMELHO" end
            if event.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
        end
        if run:IsStudio() and not slot and car:GetAttribute("Ready") and tests[event.KeyCode.Name] then
            pending = probeKey(event.KeyCode.Name,held[key.LeftShift] or held[key.RightShift])
        end
        if event.KeyCode == key.Return and car:GetAttribute("Ready") then
            remote:FireServer(0,0,false,"start",car:GetAttribute("SessionId"))
        end
        if event.KeyCode == key.R and car:GetAttribute("Phase") ~= "countdown"
            and (not slot or car:GetAttribute("Rolling")) then pending = true end
        if event.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
    end
    if event.KeyCode == key.B and run:IsStudio() and not rayStep and car:GetAttribute("LocalDrive")
        and car.AssemblyLinearVelocity.Magnitude < 1 and not car:GetAttribute("Result") then
        trial = {impact = true, elapsed = 0, before = car:GetAttribute("TargetLife")}
        trialResult = "TESTE  /  IMPACTO"
    end
    if event.KeyCode == key.G and not rayStep and run:IsStudio() and car:GetAttribute("LocalDrive") and car.AssemblyLinearVelocity.Magnitude < 1 then
        trial = {drift = true, elapsed = 0, peak = 0}
        trialResult = "TESTE  /  DERRAPAGEM"
    end
    if event.KeyCode == key.U and run:IsStudio() and car:GetAttribute("LocalDrive") and car.AssemblyLinearVelocity.Magnitude < 1 then
        trial = {start = car.CFrame, elapsed = 0}
        trialResult = "T02  /  CURVA LOCAL"
    end

    if event.KeyCode == key.R then pending = true end
    if event.KeyCode == key.T and run:IsStudio() then
        if rayStep then
            pending = true
            trial = {straight = true, elapsed = 0}
            trialResult = "T01  /  RAYCER"
        else
            pending = "T01"
        end
    end
    if event.UserInputType == Enum.UserInputType.MouseButton2 then
        orbit = true
        input.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
    end
end)
local function release()
    orbit = false
    input.MouseBehavior = Enum.MouseBehavior.Default
end
input.InputEnded:Connect(function(event)
    held[event.KeyCode] = nil
    if event.UserInputType == Enum.UserInputType.MouseButton2 then release() end
end)
input.WindowFocusReleased:Connect(function()
    waitPush = false
    table.clear(held)
    table.clear(taps)
    pending, trial, trialResult = nil, nil, nil
    release()
end)
local function axis(a,b)
    return (if held[a] or taps[a] then 1 else 0) - (if held[b] or taps[b] then 1 else 0)
end
local timer, wheel = 0, 0
local lastGas, lastSteer, lastBrake
local cameraY,previousSubject,transition
local function resetSession()
    table.clear(held)
    table.clear(taps)
    pending,trial,trialResult,waitPush = nil,nil,nil,false
    wheel,yaw,cameraY,cameraAngle,transition,previousSubject = 0,0,nil,nil,nil,nil
    lastGas,lastSteer,lastBrake = nil,nil,nil
    watching,viewSlot = "AZUL",1
    release()
    impact.clear(car)
    if clearFragments then clearFragments() end
    if feedback then feedback.reset() end
    if marks then marks(true) end
    if resetMotion then resetMotion(car) end
    faded=fadeWalls(faded,{},workspace:FindFirstChild("Circuito"))
end
car:GetAttributeChangedSignal("SessionId"):Connect(resetSession)
if club then
    car:GetAttributeChangedSignal("Hub"):Connect(function()
        resetSession()
        if car:GetAttribute("Hub")~="Match" then showItems(car) end
    end)
end
run.PreSimulation:Connect(function(dt)
    if club and car:GetAttribute("Hub")~="Drive" and car:GetAttribute("Hub")~="Match" then return end
    if car:GetAttribute("Slot") == 0 then return end
    local gas = axis(key.W, key.S)
    local steer = axis(key.D, key.A)
    local brake = (held[key.Space] or taps[key.Space]) == true
    local boost = not rayStep and (taps[key.LeftShift] or taps[key.RightShift])
        and car:GetAttribute("Phase")=="live" and car:GetAttribute("NitroCharge")
    if testInput then gas,steer,brake = testInput.gas,0,testInput.brake end
    local start=frontal and car:GetAttribute("FrontalAt")
    if start and start~=cancelledAt and car:GetAttribute("Phase")=="live" then
        local now=workspace:GetServerTimeNow()
        local manual=gas~=0 or steer~=0 or brake or pending~=nil or boost
        local full=car:GetAttribute("OrangeLife")==200 and car:GetAttribute("BlueLife")==200
        local throttle,slow=frontal.control(start,now,full,manual)
        if manual or now>=start+3.6 then cancelledAt=start end
        if throttle then gas,brake=throttle,slow end
    end
    table.clear(taps)
    timer += dt
    local localDrive = car:GetAttribute("LocalDrive")
    if waitPush and localDrive then
        waitPush = false
        trial = {push=true,elapsed=0}
    end
    if (pending and not (trial and trial.straight)) or (not localDrive and not (trial and trial.push))
        or gas ~= 0 or steer ~= 0 or brake then
        trial, trialResult = nil, nil
    end
    if trial and trial.push then
        gas, brake = trialInput("localH",trial.elapsed)
        trial.elapsed += dt
        if trial.elapsed > 4.6 then trial = nil end
    elseif trial and trial.straight then
        trial.elapsed += dt
        if trial.elapsed >= 2 and not trial.start then trial.start = car.Position end
        gas = if trial.elapsed >= 2 and trial.elapsed < 5 then 1 else 0
        brake = trial.elapsed >= 5
        if brake and not trial.distance then trial.distance = trial.start.Z - car.Position.Z end
        if trial.elapsed >= 6.2 then
            local drift = (trial.start * Vector3.new(1,0,1) - Vector3.new(0,0,120)).Magnitude
            local ok = drift < 1 and trial.distance > 10 and car.AssemblyLinearVelocity.Magnitude < 1
            trialResult = string.format("T01  /  %s   %.2f + %.1f studs", if ok then "OK" else "FALHA", drift, trial.distance)
            print(trialResult)
            trial = nil
        end
    elseif trial and trial.impact then
        trial.elapsed += dt
        gas = if trial.elapsed < 4.6 then 1 else 0
        brake = gas == 0
        if trial.elapsed >= 5.2 then
            local lost = trial.before - car:GetAttribute("TargetLife")
            local ok = lost == math.min(30, trial.before)
            trialResult = if ok then "IMPACTO  /  OK" else "REPETIR DA LARGADA"
            trial = nil
        end
    elseif trial and trial.drift then
        trial.elapsed += dt
        local t = trial.elapsed
        local side = math.abs(car.AssemblyLinearVelocity:Dot(car.CFrame.RightVector))
        gas = if t < 1.95 then 1 else 0
        steer = if t >= 1.95 and t < 2.45 then 1 else 0
        brake = steer == 1 or t >= 3
        if t < 2.55 then trial.peak = math.max(trial.peak,side) end
        if t >= 3 and not trial.recovered then trial.recovered = side end
        if t >= 4 then
            local ok = trial.peak > 15 and trial.recovered < 5 and car.AssemblyLinearVelocity.Magnitude < 1
                and trial.dust and trial.dustStopped
            trialResult = string.format("DRIFT + PÓ  /  %s    %.1f  →  %.1f", if ok then "OK" else "FALHA",trial.peak,trial.recovered)
            print(trialResult)
            trial = nil
        end
    elseif trial then
        trial.elapsed += dt
        local t = trial.elapsed
        gas = if t < 1.8 then 1 else 0
        steer = if t >= 1 and t < 1.5 then 1 else 0
        brake = t >= 1.8
        if t >= 2.8 then
            local delta = trial.start:PointToObjectSpace(car.Position)
            local ok = delta.X > 3 and -delta.Z > 20 and car.AssemblyLinearVelocity.Magnitude < 1
            trialResult = string.format("T02  /  %s   X %.1f   Z %.1f", if ok then "OK" else "FALHA", delta.X, -delta.Z)
            print(trialResult)
            trial = nil
        end
    end
    if pending then
        if clearFragments and (pending == "new" or pending == "mode") then clearFragments() end
        if feedback and (pending == "new" or pending == "mode" or (pending == true and not car:GetAttribute("Rolling"))) then
            feedback.reset()
        end
        impact.clear(car)
        if resetMotion and not car:GetAttribute("Rolling") then resetMotion(car) end
        wheel, yaw = 0, 0
        if not car:GetAttribute("Rolling") then cameraAngle = nil end
        if marks then marks(true) end
    end
    if rayStep then
        rayStep(gas, steer, brake, dt, pending == true)
        pending = nil
        return
    elseif not pending and localDrive then
        wheel = simulate(car, wheel, gas, steer, brake, dt)
    else
        wheel = 0
    end
    local changed = gas ~= lastGas or steer ~= lastSteer or brake ~= lastBrake
    if pending or boost or ((not localDrive or car:GetAttribute("Bots")) and (changed or timer >= 0.1)) then
        remote:FireServer(gas, steer, brake, pending or (if boost then "nitro" else nil), car:GetAttribute("SessionId"))
        lastGas, lastSteer, lastBrake = gas, steer, brake
        timer, pending = 0, nil
    end
end)

local function subject()
    local winner = car:GetAttribute("Winner")
    if car:GetAttribute("Slot") == 0 or (winner and car:GetAttribute("Versus")) then
        local names = {car:GetAttribute("OrangeCar"),car:GetAttribute("BlueCar"),"VERMELHO"}
        local wanted = if winner and winner > 0 then winner else viewSlot
        for n=0,2 do
            local name = names[(wanted-1+n)%3+1]
            local rival = name and workspace:FindFirstChild(name)
            if rival and (rival:GetAttribute("Life") or 0) > 0 then return rival end
        end
        return workspace:FindFirstChild(names[1] or "") or car
    end
    if car:GetAttribute("Watching") then return workspace:FindFirstChild(watching) or car end
    if winner == 2 or winner == 3 then
        return workspace:FindFirstChild(if winner == 2 then "AZUL" else "VERMELHO") or car
    end
    return car
end

run.RenderStepped:Connect(function(dt)
    if cityMetrics then cityMetrics(dt,smooth) end
    if club and club.step(camera) then
        marks(false)
        feedback.step(dt,false,0,car)
        return
    end
    local focus = subject()
    if showItems then showItems(focus) end
    if focus ~= previousSubject then
        if previousSubject then transition = {from=camera.CFrame,t=0} end
        previousSubject,cameraY,cameraAngle,yaw = focus,nil,nil,0
    end
    yaw = if orbit then yaw - input:GetMouseDelta().X * 0.009 else yaw * math.exp(-7*dt)
    local rolling = focus:GetAttribute("Rolling")
    local ground = yard.ground(focus.Position)+1.2
    local height = if rolling then ground + (focus.Position.Y-ground)*0.36 else focus.Position.Y
    cameraY = if cameraY then height + (cameraY-height)*math.exp(-8*dt) else height
    local center = focus.Position + Vector3.yAxis * (1.6 + cameraY-focus.Position.Y)
    local heading = focus.CFrame.LookVector * Vector3.new(1,0,1)
    if heading.Magnitude > 0.01 then heading = heading.Unit end
    if rolling and cameraAngle then
        heading = CFrame.Angles(0,cameraAngle,0).LookVector
    end
    local target = math.atan2(-heading.X, -heading.Z)
    cameraAngle = if smooth and cameraAngle then drive.follow(cameraAngle, target, dt) else target
    local view = CFrame.new(center) * CFrame.Angles(0, cameraAngle + yaw, 0)
    local eye = view * (if smooth then Vector3.new(0,8,21) else Vector3.new(0,7,19))
    local aim = view * Vector3.new(0,0,-6)
    if smooth then
        aim = aim:Lerp(center + heading * 7, math.exp(-math.abs(yaw) * 3))
    end
    if not rayStep and car:GetAttribute("Hub")~="Drive" then
        local offset=eye-center
        local distance,lift=cameraArm(yard,center.X,center.Z,offset.X,offset.Z)
        if distance<1 then
            eye=center+Vector3.new(offset.X*distance,offset.Y+lift,offset.Z*distance)
            aim=center:Lerp(aim,distance)
        end
    end
    camera.CameraType = Enum.CameraType.Scriptable
    local frame = CFrame.lookAt(eye, aim)
    if transition then
        local t = math.min(1,transition.t + dt/0.4)
        transition.t = t
        frame = transition.from:Lerp(frame,t*t*(3-2*t))
        if t == 1 then transition = nil end
    end
    camera.CFrame = frame
    camera.Focus = CFrame.new(center)
    if not rayStep then
        local rear = focus.Position - heading * 5
        local side = focus.CFrame.RightVector * 3
        local blockers = camera:GetPartsObscuringTarget({center, focus.Position, rear + side, rear - side}, {focus})
        local area=if car:GetAttribute("Hub")=="Drive" then "Cais07" else "Circuito"
        faded = fadeWalls(faded,blockers,workspace:FindFirstChild(area))
    end
    local results = car:GetAttribute("Phase") == "result"
    speed.Visible,status.Visible,hint.Visible = not results,not results,not results and focus == car
    speed.Text = string.format("%03d   STUDS/S", math.round(focus.AssemblyLinearVelocity.Magnitude))
    local velocity = car.AssemblyLinearVelocity
    local tyres = if marks then marks(false) else 0
    local sliding = tyres > 0
    if trial and trial.drift then
        if tyres == 2 then trial.dust = true end
        if trial.elapsed >= 3 then trial.dustStopped = tyres == 0 end
    end
    if feedback then camera.CFrame *= feedback.step(dt,sliding,velocity:Dot(car.CFrame.RightVector),focus) end
    if car:GetAttribute("Bots") then
        if focus ~= car then
            local name = if focus.Name == car:GetAttribute("OrangeCar") then "LARANJA"
                elseif focus.Name == car:GetAttribute("BlueCar") then "AZUL" else focus.Name
            status.Text = "ASSISTINDO    /    " .. name
            return
        end
        local test = car:GetAttribute("Test")
        if test == "T15 OK" then test = feedback.report() end
        if run:IsStudio() and test and (test:match("^T10 K ") or test:match("^T10 slowK ")) then
            local blue = workspace:FindFirstChild("AZUL")
            local tilt = blue and blue:GetAttribute("PeakTilt")
            if tilt then test ..= string.format("  /  rodas %d°",tilt) end
        end
        local duel = car:GetAttribute("Duel")
        local slot = car:GetAttribute("Slot")
        local driver = if slot == 1 then "VOCÊ  /  LARANJA" elseif slot == 2 then "VOCÊ  /  AZUL" else nil
        status.Text = duel or test or (if sliding then "DERRAPANDO" else driver or string.format("ARENA    /    ABATES   %d",car:GetAttribute("Kills") or 0))
        return
    end
    local mode = if smooth then "SUAVE" else "FIXA"
    status.Text = (if sliding then "DERRAPANDO" else nil) or trialResult or car:GetAttribute("Test") or ((if rayStep then "RAYCER  /  " else "PISTA 01  /  ") .. mode .. (if car:GetAttribute("LocalDrive") then "  /  LOCAL" else "  /  SERVIDOR"))
end)
print("[Arena] Cliente pronto")
