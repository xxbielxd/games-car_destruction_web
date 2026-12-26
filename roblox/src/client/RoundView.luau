local round = require(game:GetService("ReplicatedStorage").Shared.Round)
local rgb = Color3.fromRGB
local ink,white,muted = rgb(16,21,29),rgb(250,251,254),rgb(175,188,205)
local tints = {rgb(255,156,55),rgb(64,181,255),rgb(255,78,104)}
local reasons = {
    none = "Os últimos carros caíram juntos",
    survivor = "Último sobrevivente",
    life = "Fim do tempo  /  Mais vida",
    kills = "Fim do tempo  /  Mais abates",
    tie = "Fim do tempo  /  Vida e abates iguais",
    left = "O adversário saiu da partida",
}

local function panel(gui,name,w,h,x,y)
    local frame = Instance.new("Frame")
    frame.Name,frame.AnchorPoint = name,Vector2.new(0.5,0.5)
    frame.Position,frame.Size = UDim2.new(0.5,x,0.5,y),UDim2.fromOffset(w,h)
    frame.BackgroundColor3,frame.BackgroundTransparency = ink,0.045
    frame.Visible,frame.BorderSizePixel,frame.Parent = false,0,gui
    return frame
end

local function text(parent,x,y,w,h,size,color,align)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency,label.Text = 1,""
    label.Font,label.TextColor3,label.TextSize = Enum.Font.GothamBold,color,size
    label.TextXAlignment = align or Enum.TextXAlignment.Center
    label.Position,label.Size = UDim2.fromOffset(x,y),UDim2.fromOffset(w,h)
    label.Parent = parent
    return label
end

return function(gui,car)
    local launch = panel(gui,"Grid",116,88,0,-82)
    local numeral = text(launch,0,0,116,88,54,tints[1])
    local board = panel(gui,"Standings",428,288,0,-8)
    local title = text(board,0,9,428,43,29,white)
    local reason = text(board,0,52,428,24,14,muted)
    local function row(y,size,color)
        return {
            text(board,32,y,185,30,size,color,Enum.TextXAlignment.Left),
            text(board,226,y,70,30,size,color),
            text(board,315,y,85,30,size,color),
        }
    end
    local legend = row(85,12,muted)
    legend[1].Text,legend[2].Text,legend[3].Text = "PILOTO","VIDA","ABATES"
    local rows = {row(115,17,white),row(151,17,white),row(187,17,white)}
    local back = text(board,0,236,428,52,14,ink)
    back.BackgroundTransparency,back.BackgroundColor3 = 0,tints[1]
    local fit = Instance.new("UIScale")
    fit.Parent = board
    local function size()
        fit.Scale = math.min(1,gui.AbsoluteSize.X/460,gui.AbsoluteSize.Y/390)
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
    size()

    return function(phase,seconds)
        launch.Visible = phase == "countdown" or (phase == "live" and seconds == round.duration)
        if launch.Visible then
            numeral.Text = if phase == "live" then "VAI" else tostring(seconds)
            numeral.TextColor3 = if phase == "live" then rgb(110,245,146) else tints[1]
        end
        board.Visible = phase == "result"
        if not board.Visible then return end
        local winner = car:GetAttribute("Winner") or 0
        local versus = car:GetAttribute("Versus")
        local slot = car:GetAttribute("Slot")
        local names = {if slot == nil then "VOCÊ" else "LARANJA","AZUL","VERMELHO"}
        title.Text = if winner == 0 then "EMPATE" elseif winner == 1 and slot == nil then "VITÓRIA" else names[winner].." VENCEU"
        title.TextColor3 = tints[winner] or white
        reason.Text = reasons[car:GetAttribute("Reason")] or ""
        local entries = {}
        for _,label in rows[3] do label.Visible = not versus end
        for i,prefix in {if slot == nil then "" else "Orange","Blue","Red"} do
            if versus and i == 3 then break end
            entries[i] = {life=car:GetAttribute(prefix.."Life") or 0,kills=car:GetAttribute(prefix.."Kills") or 0}
        end
        for i,index in round.standings(entries,winner) do
            local labels,stats = rows[i],entries[index]
            labels[1].Text,labels[1].TextColor3 = names[index],tints[index]
            if car:GetAttribute("Reason") == "left" and index ~= winner then
                labels[1].Text ..= "   /   SAIU"
            end
            labels[2].Text,labels[3].Text = tostring(stats.life),tostring(stats.kills)
        end
        back.Text = string.format("VOLTANDO EM %d s",seconds) .. (if slot == nil then "       /       N   VOLTAR AGORA" else "")
    end
end
