local limits = require(game.ReplicatedStorage.Shared.Yard)
local floor = workspace:WaitForChild("Pista")
floor.CFrame = CFrame.new(0, -1, 0)
floor.Material = Enum.Material.Asphalt
local track = Instance.new("Folder")
track.Name = "Circuito"
track.Parent = workspace

local function buildCourse()
    local function block(size, x, y, z, color, solid)
        local part = Instance.new("Part")
        part.Anchored = true
        part.Size = size
        part.Position = Vector3.new(x, y, z)
        part.Color = color
        part.CanCollide = solid
        part.Material = Enum.Material.SmoothPlastic
        part.Parent = track
        return part
    end

    local gold = Color3.fromRGB(255, 163, 28)
    local white = Color3.fromRGB(230, 235, 231)
    local dark = Color3.fromRGB(31, 38, 48)
    for _, side in {-1, 1} do
        block(Vector3.new(180, 5, 2), 0, 2.5, side*(limits.z+1), gold, true)
        block(Vector3.new(0.35, 0.06, 316), side*82, 0, 0, white, false)
        for i = 0, 31 do
            block(Vector3.new(2, 5, 10), side*(limits.x+1), 2.5, -155 + i*10, if i%2 == 0 then gold else dark, true)
        end
        for z = -120, 120, 20 do
            block(Vector3.new(6, 0.05, 0.45), side*9, 0, z, white, false)
        end
        for z = -80, 80, 40 do
            local x = side*25
            block(Vector3.new(3, 0.3, 3), x, 0.15, z, dark, false)
            for i = 1, 4 do
                local width = 2.5 - i*0.45
                block(Vector3.new(width, 0.7, width), x, i*0.7, z, if i == 3 then white else gold, false)
            end
        end
    end
    for i = -10, 9 do
        for j = 0, 1 do
            block(Vector3.new(2, 0.05, 2), i*2+1, 0, 100+j*2, if (i+j)%2 == 0 then dark else white, false)
        end
    end
end

if game.ReplicatedStorage:FindFirstChild("Raycer") then
    workspace:SetAttribute("FlatCourse",true)
    buildCourse()
else
    local depot = require(script.Parent.Depot)
    local function rebuild()
        track:ClearAllChildren()
        if workspace:GetAttribute("FlatCourse") then
            buildCourse()
        else
            depot(track)
        end
    end
    workspace:GetAttributeChangedSignal("FlatCourse"):Connect(rebuild)
    rebuild()
end
print("[Arena] Circuito pronto")
