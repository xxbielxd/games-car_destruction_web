local player = game:GetService("Players").LocalPlayer
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local remote = game:GetService("ReplicatedStorage"):WaitForChild("DriveInput")
local car = workspace:WaitForChild("Car_" .. player.UserId)
local camera = workspace.CurrentCamera
local gui = Instance.new("ScreenGui")
gui.Name = "Cockpit"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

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
local hint = label(0.5,-22,558,40,14,Color3.new(1,1,1))
hint.Text = "WASD   DIRIGIR     /     ESPAÇO   FREAR     /     R   REINICIAR     /     T   TESTE"
local status = label(0.5,-116,300,32,15,orange)
local held, taps = {}, {}
local pending, orbit, yaw = nil, false, 0
local key = Enum.KeyCode
input.InputBegan:Connect(function(event, used)
    if used then return end
    held[event.KeyCode] = true
    taps[event.KeyCode] = true
    if event.KeyCode == key.R then pending = true end
    if event.KeyCode == key.T and run:IsStudio() then pending = "T01" end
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
    table.clear(held)
    table.clear(taps)
    pending = nil
    release()
end)
local function axis(a,b)
    return (if held[a] or taps[a] then 1 else 0) - (if held[b] or taps[b] then 1 else 0)
end
local timer = 0
run.RenderStepped:Connect(function(dt)
    timer += dt
    if timer >= 0.05 then
        remote:FireServer(axis(key.W,key.S), axis(key.D,key.A), (held[key.Space] or taps[key.Space]) == true, pending)
        table.clear(taps)
        timer, pending = 0, nil
    end
    yaw = if orbit then yaw - input:GetMouseDelta().X * 0.009 else yaw * math.exp(-7*dt)
    local center = car.Position + Vector3.yAxis * 1.6
    local heading = car.CFrame.LookVector * Vector3.new(1,0,1)
    if heading.Magnitude < 0.01 then return end
    local view = CFrame.lookAt(center,center + heading) * CFrame.Angles(0,yaw,0)
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = CFrame.lookAt(view * Vector3.new(0,7,19), view * Vector3.new(0,0,-6))
    camera.Focus = CFrame.new(center)
    speed.Text = string.format("%03d   STUDS/S", math.round(car.AssemblyLinearVelocity.Magnitude))
    status.Text = car:GetAttribute("Test") or "ARENA    /    PISTA 01"
end)
print("[Arena] Cliente pronto")
