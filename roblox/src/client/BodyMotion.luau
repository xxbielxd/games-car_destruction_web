local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local impact = require(storage.Shared.Impact)
local active = {}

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
    active[body] = {age=0, shell=shell, axles=axles, front=front, side=side,
        strength=strength, severity=severity}
end)

run.PreSimulation:Connect(function(dt)
    for body,motion in active do
        if not body.Parent or motion.age >= 0.85 then
            reset(body)
            continue
        end
        local pulse = motion.strength * impact.pulse(motion.age)
        local tilt = -math.sign(motion.side) * impact.tilt(motion.severity,motion.age)
        -- Approximate rotation about the outside tyre, keeping it on the road.
        local rise = 2.86*math.abs(math.sin(tilt)) + 1.18*(math.cos(tilt)-1)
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
