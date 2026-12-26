-- Separate Studio-only place. No arena driver or avatar should push this assembly.
local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
assert(game:GetService("RunService"):IsStudio(), "Raycer solo requires Studio")
players.CharacterAutoLoads = false
local vehicle = require(script.Parent.Vehicle)
local raycer = require(storage.Raycer)

local function folder(parent, name)
    local result = Instance.new("Folder")
    result.Name = name
    result.Parent = parent
    return result
end

local function create(player)
    local model = Instance.new("Model")
    model.Name = "Car_" .. player.UserId
    local wheels = folder(model, "Wheels")
    local panels = folder(model, "Body")
    local seat = Instance.new("VehicleSeat")
    seat.Name = "DriveSeat"
    seat.CanCollide = false
    seat.Transparency = 1
    seat.HeadsUpDisplay = false
    seat.Size = Vector3.new(2, 1, 2)
    seat.CFrame = CFrame.new(0, 1.24, 120)
    seat:SetAttribute("LocalDrive", true)
    seat.Parent = model
    model.PrimaryPart = seat

    -- Use the exact same bodywork. Raycer supplies the hull and wheel motors.
    local hubs = {}
    vehicle.panels(seat.CFrame, function(part, wheelName, hub)
        if not wheelName then
            part.Parent = panels
        elseif hub then
            hubs[wheelName] = part
        else
            part.Name = wheelName
            part.Parent = wheels
        end
    end)
    local chassis = raycer.new(model, storage.Tune)
    chassis:Init()
    for name, hub in hubs do
        local wheel = wheels[name]
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1 = wheel, hub
        weld.Parent = hub
        hub.Parent = wheel
    end
    model.Parent = workspace
    seat:SetNetworkOwner(player)
    player.AncestryChanged:Connect(function()
        if not player.Parent then
            chassis:Destroy()
            model:Destroy()
        end
    end)
end

players.PlayerAdded:Connect(create)
for _, player in players:GetPlayers() do create(player) end
