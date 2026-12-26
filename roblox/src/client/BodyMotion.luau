local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local impact = require(storage.Shared.Impact)
local active = {}
local studio = run:IsStudio()

-- Every observer renders the same server-confirmed hit locally. Neither
-- motor connects to the collision geometry, so this never adds a force.
local function reset(body)
    local motion = active[body]
    if not motion then return end
    motion.shell.Transform = CFrame.identity
    motion.axles.Transform = CFrame.identity
    active[body] = nil
end

storage:WaitForChild("BodyPulse").OnClientEvent:Connect(function(body,front,side,strength,severity)
    if not body or not body.Parent then return end
    local shell, axles = body:FindFirstChild("Suspension"),body:FindFirstChild("Axles")
    if not shell or not axles then return end
    active[body] = {age=0, peak=0, shell=shell, axles=axles, front=front, side=side,
        strength=strength, severity=severity}
end)

run.PreSimulation:Connect(function(dt)
    for body,motion in active do
        if not body.Parent or motion.age >= 0.85 then
            reset(body)
            continue
        end
        local pulse = motion.strength * impact.pulse(motion.age)
        local tilt, rise = impact.axles(motion.severity,motion.age,motion.side)
        if studio and motion.severity > 0 and motion.axles.Part1 then
            -- Read back the rendered axle, independently of the requested pose.
            local axis = motion.axles.Part1.CFrame.RightVector
            local angle = math.asin(math.clamp(axis:Dot(body.CFrame.UpVector),-1,1))
            if math.abs(angle) > math.abs(motion.peak) then motion.peak = angle end
            if motion.age < 0.68 and motion.age + dt >= 0.68 then
                body:SetAttribute("PeakTilt",math.round(math.deg(motion.peak)*math.sign(motion.side)))
            end
        end
        local lean = CFrame.new(0,rise,0) * CFrame.Angles(0,0,tilt)
        motion.axles.Transform = lean
        local landing = motion.front == 0 and motion.side == 0
        local compression = if landing and body.CFrame.UpVector.Y < 0 then -0.035 else -0.13
        motion.shell.Transform = lean * CFrame.new(0,compression*pulse,0)
            * CFrame.Angles(-0.085*motion.front*pulse,0,-0.155*motion.side*pulse)
        motion.age += dt
    end
end)

return reset
