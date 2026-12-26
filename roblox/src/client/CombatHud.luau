local combat = require(game:GetService("ReplicatedStorage").Shared.Combat)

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
        local label = text(x,12,172)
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
    end
    meter("VOCÊ","Life",-89,Color3.fromRGB(255,132,46))
    meter("ALVO","TargetLife",89,Color3.fromRGB(35,165,255))
    local notice = text(0,54,350)
    local function message()
        local result = car:GetAttribute("Result")
        notice.Text = if result then result .. "   /   N   NOVO TREINO"
            else car:GetAttribute("Impact") or "ACERTE A LATERAL DO CARRO AZUL"
    end
    car:GetAttributeChangedSignal("Result"):Connect(message)
    car:GetAttributeChangedSignal("Impact"):Connect(message)
    message()
    car:GetAttributeChangedSignal("HitTime"):Connect(function()
        notice.BackgroundColor3 = Color3.fromRGB(177,60,19)
        game:GetService("TweenService"):Create(notice,TweenInfo.new(0.5),{
            BackgroundColor3 = Color3.fromRGB(18,22,29)
        }):Play()
    end)
end
