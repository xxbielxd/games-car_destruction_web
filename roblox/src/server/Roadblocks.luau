local obstacles = require(game.ReplicatedStorage.Shared.Obstacles)
local Roadblocks = {}

local function show(crate,visible)
    crate.Transparency = if visible then 0 else 1
    crate.CanCollide = visible
    crate.CanQuery = visible
    for _,piece in crate:GetChildren() do
        if piece:IsA("BasePart") then piece.Transparency = crate.Transparency end
    end
end

function Roadblocks.reset()
    local track = workspace:FindFirstChild("Circuito")
    if not track then return end
    for i in obstacles.crates do
        local crate = track:FindFirstChild("Caixa"..i)
        if crate and not crate.CanCollide then show(crate,true) end
    end
end

function Roadblocks.step(session,drivers,now,dt)
    local track = workspace:FindFirstChild("Circuito")
    if not track then return end
    for i,box in obstacles.crates do
        local crate = track:FindFirstChild("Caixa"..i)
        if not crate or not crate.CanCollide then continue end
        for _,d in drivers do
            if not d.car or d.stats.life <= 0 or d.roll then continue end
            local p = d.car.Position
            if p.Y > 6.6 or math.abs(p.X-box.x)>19 or math.abs(p.Z-box.z)>19 then continue end
            local f,v = d.car.CFrame.LookVector,d.car.AssemblyLinearVelocity
            -- Transfer the last part of a fast solo approach before the client
            -- solver can stop the car and hide its pre-impact speed.
            if d==session.player and d.car:GetAttribute("LocalDrive") then
                local gap,nx,nz = obstacles.gap(box,p.X,p.Z,f.X,f.Z)
                local closing = nx*v.X+nz*v.Z
                if closing >= obstacles.breakSpeed and gap < closing*0.1 then
                    session.contactUntil = now+0.18
                end
            end
            if obstacles.breaks(box,p.X,p.Z,f.X,f.Z,v.X,v.Z,dt) then
                show(crate,false)
                game.ReplicatedStorage.CrashCue:FireAllClients("crate",crate.Position,0.42)
                break
            end
        end
    end
end

return Roadblocks
