local combat = require(game:GetService("ReplicatedStorage").Shared.Combat)
local round = require(game:GetService("ReplicatedStorage").Shared.Round)
local feedback = require(game:GetService("ReplicatedStorage").Shared.Feedback)

return function(gui, car)
    local function text(x,y,width)
        local label = Instance.new("TextLabel")
        label.AnchorPoint = Vector2.new(0.5,0)
        label.Position = UDim2.new(0.5,x,0,y)
        label.Size = UDim2.fromOffset(width,30)
        label.BackgroundColor3 = Color3.fromRGB(18,22,29)
        label.BackgroundTransparency = 0.12
        label.BorderSizePixel = 0
        label.TextColor3 = Color3.new(1,1,1)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.Parent = gui
        return label
    end
    local function meter(name,attr,x,color)
        local label = text(x,12,150)
        local bar = Instance.new("Frame")
        bar.BorderSizePixel = 0
        bar.Position = UDim2.fromScale(0,1)
        bar.Parent = label
        local function refresh()
            local life = car:GetAttribute(attr) or combat.maxLife
            label.Text = string.format("%s    %d / %d",name,life,combat.maxLife)
            bar.BackgroundColor3 = if life <= combat.maxLife*0.3 then Color3.fromRGB(255,55,50) else color
            bar.Size = UDim2.new(life/combat.maxLife,0,0,5)
        end
        car:GetAttributeChangedSignal(attr):Connect(refresh)
        refresh()
        return label
    end
    local player = meter("VOCÊ","Life",-78,Color3.fromRGB(255,132,46))
    local orange = meter("LARANJA","OrangeLife",-78,Color3.fromRGB(255,132,46))
    local target = meter("ALVO","TargetLife",78,Color3.fromRGB(35,165,255))
    local blue = meter("AZUL","BlueLife",0,Color3.fromRGB(35,165,255))
    local red = meter("VERMELHO","RedLife",156,Color3.fromRGB(255,48,91))
    local notice = text(0,54,500)
    notice.TextScaled = true
    local fitNotice = Instance.new("UITextSizeConstraint")
    fitNotice.MaxTextSize,fitNotice.Parent = 14,notice
    local timer = text(-252,54,82)
    timer.TextSize = 18
    local showRound = require(script.Parent:WaitForChild("RoundView"))(gui,car)
    local warning = text(0,90,230)
    warning.Name,warning.BackgroundColor3 = "VidaCritica",Color3.fromRGB(147,28,20)
    for _,edge in {0,1} do
        local stripe = Instance.new("Frame")
        stripe.AnchorPoint,stripe.Position = Vector2.new(edge,0),UDim2.fromScale(edge,0)
        stripe.Size,stripe.BorderSizePixel = UDim2.new(0,5,1,0),0
        stripe.BackgroundColor3,stripe.Parent = Color3.fromRGB(255,136,64),warning
    end
    local function message()
        local bots = car:GetAttribute("Bots")
        local phase = car:GetAttribute("Phase")
        local seconds = car:GetAttribute("Seconds") or 0
        showRound(phase,seconds)
        local resultBoard = phase == "result"
        local versus = car:GetAttribute("Versus")
        local slot = car:GetAttribute("Slot")
        timer.Visible = phase == "live"
        timer.Text = round.time(seconds)
        timer.TextColor3 = if seconds <= 15 then Color3.fromRGB(255,112,63) else Color3.new(1,1,1)
        notice.Position = UDim2.new(0.5,if timer.Visible then 44 else 0,0,54)
        notice.Visible,player.Visible = not resultBoard,not resultBoard and slot == nil
        orange.Visible = not resultBoard and slot ~= nil
        orange.Position = UDim2.new(0.5,if versus then -78 else -156,0,12)
        blue.Position = UDim2.new(0.5,if versus then 78 else 0,0,12)
        target.Visible = not bots
        blue.Visible, red.Visible = bots == true and not resultBoard, bots == true and not resultBoard and not versus
        player.Position = UDim2.new(0.5,if bots then -156 else -78,0,12)
        local result = car:GetAttribute("Result")
        local life = car:GetAttribute("Life") or combat.maxLife
        local alert = feedback.warning(life,combat.maxLife,slot,resultBoard or result or car:GetAttribute("Watching"))
        warning.Visible,warning.Text = alert ~= nil,alert or ""
        local action = if bots then "N   REVANCHE" else "N   NOVO TREINO"
        notice.Text = if result then result .. "   /   " .. action
            elseif slot == 0 then "ESPECTADOR    /    A   LARANJA    /    D   AZUL" .. (if versus then "" else "    /    S   VERMELHO")
            elseif car:GetAttribute("Watching") then "ELIMINADO      /      A   AZUL      /      D   VERMELHO      /      N   REINICIAR"
            elseif phase == "countdown" then "PREPARE-SE    /    SEGURE W PARA LARGAR"
            elseif versus and car:GetAttribute("Ready") then "DUELO    /    W OU ENTER PARA COMEÇAR"
            elseif car:GetAttribute("Ready") then "ACELERE OU PRESSIONE ENTER PARA COMEÇAR"
            elseif car:GetAttribute("Impact") then car:GetAttribute("Impact")
            elseif bots then "ÚLTIMO CARRO COM VIDA VENCE"
            else "ACERTE A LATERAL DO CARRO AZUL"
    end
    for _, attr in {"Bots","Ready","Result","Impact","Life","Phase","Seconds","Watching","Reason","Winner",
        "BlueLife","RedLife","BlueKills","RedKills","Kills","Slot","Versus","OrangeLife","OrangeKills"} do
        car:GetAttributeChangedSignal(attr):Connect(message)
    end
    message()
    car:GetAttributeChangedSignal("HitTime"):Connect(function()
        notice.BackgroundColor3 = Color3.fromRGB(177,60,19)
        game:GetService("TweenService"):Create(notice,TweenInfo.new(0.5),{
            BackgroundColor3 = Color3.fromRGB(18,22,29)
        }):Play()
    end)
end
