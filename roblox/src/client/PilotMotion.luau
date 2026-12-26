local run=game:GetService("RunService")
local tags=game:GetService("CollectionService")
local pose=require(game.ReplicatedStorage.Shared.Stride)
local rot=CFrame.Angles
local pilots={}

local function animate(model,dt)
    local root=model:FindFirstChild("HumanoidRootPart")
    local torso=model:FindFirstChild("Torso")
    local hum=model:FindFirstChildOfClass("Humanoid")
    if not root or not hum or not torso or root.Position.Y< -5 or hum.Health<=0 then return end
    local p=pilots[model]
    if not p then
        p={phase=0}
        for i,name in {"Left Hip","Right Hip","Left Shoulder","Right Shoulder","RootJoint"} do
            p[i]=(if i==5 then root else torso):FindFirstChild(name)
            if not p[i] then return end
        end
        pilots[model]=p
    end
    local velocity=root.AssemblyLinearVelocity
    local speed=if root.Anchored then 0 else Vector3.new(velocity.X,0,velocity.Z).Magnitude
    p.phase=(p.phase+math.min(speed,20)*dt*0.72)%(2*math.pi)
    local a,b,c,d,lean=pose(p.phase,speed,hum.Sit,not root.Anchored and hum.FloorMaterial==Enum.Material.Air)
    local alpha=1-math.exp(-22*dt)
    for i,angle in {a,b,c,d,lean} do
        p[i].Transform=p[i].Transform:Lerp(rot(angle,0,0),alpha)
    end
end
tags:GetInstanceRemovedSignal("CaisPilot"):Connect(function(model) pilots[model]=nil end)
run.PreSimulation:Connect(function(dt)
    for _,model in tags:GetTagged("CaisPilot") do animate(model,dt) end
end)
return true
