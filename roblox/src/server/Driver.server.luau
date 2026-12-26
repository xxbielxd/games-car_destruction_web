local probe = require(script.Parent.CombatProbe)
local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
players.CharacterAutoLoads = false
local drive = require(storage.Shared.Drive)
local trialInput = require(storage.Shared.TrialInput)
local vehicle = require(script.Parent.Vehicle)
local input = Instance.new("RemoteEvent")
input.Name = "DriveInput"
input.Parent = storage
local pulse = Instance.new("RemoteEvent")
pulse.Name = "BodyPulse"
pulse.Parent = storage
local cue = Instance.new("RemoteEvent")
cue.Name = "CrashCue"
cue.Parent = storage
local simulate = require(storage.Shared.Simulate)
local Training = require(script.Parent.Training)
local Battle = require(script.Parent.Battle)
local impact = require(storage.Shared.Impact)
local drivers = {}

-- Only the solo Studio pilot delegates physics. The server owns resets and T01.
local function updateOwner(player, d)
    local test = d.session.probe
    local solo = run:IsStudio() and #players:GetPlayers() == 1 and not d.testStart and not d.stopping
        and (not test or test.key == "localH") and not d.session.demo and not d.session.effectsTest
        and not d.car:GetAttribute("Rolling")
        and time() >= (d.session.contactUntil or 0)
    if time() - d.reset < 0.15 then solo = false end
    if d.localDrive == solo then return end
    local takingContact = d.localDrive and not solo and d.session.contactUntil
        and time() < d.session.contactUntil and not d.car:GetAttribute("Rolling")
    local velocity, angular = d.car.AssemblyLinearVelocity, d.car.AssemblyAngularVelocity
    d.localDrive, d.wheel = solo, 0
    d.car:SetNetworkOwner(if solo then player else nil)
    if takingContact then
        d.car.AssemblyLinearVelocity, d.car.AssemblyAngularVelocity = velocity, angular
    end
    d.car:SetAttribute("LocalDrive", solo)
end

local function join(player)
    if drivers[player] then return end
    local car = vehicle.create("Car_" .. player.UserId)
    drivers[player] = {car = car, session = Battle.new(car), last = -1, wheel = 0, reset = -2, gas = 0, steer = 0, brake = false}
end
players.PlayerAdded:Connect(join)
for _, p in players:GetPlayers() do join(p) end
players.PlayerRemoving:Connect(function(p)
    if drivers[p] then
        drivers[p].session:destroy()
        drivers[p].car:Destroy()
    end
    drivers[p] = nil
end)

input.OnServerEvent:Connect(function(player, gas, steer, brake, reset)
    local d = drivers[player]
    local now = time()
    if not d or (now - d.last < 0.01 and reset == nil) or not drive.axis(gas) or not drive.axis(steer) or type(brake) ~= "boolean" then return end
    d.last, d.gas, d.steer, d.brake = now, gas, steer, brake
    if reset == "start" and d.car:GetAttribute("Bots") then
        d.session:start(now)
        return
    end
    if run:IsStudio() and #players:GetPlayers() == 1 and probe.allowed(reset)
        and d.car:GetAttribute("Bots") and d.car:GetAttribute("Ready") and now - d.reset >= 1 then
        d.wheel, d.reset = 0, now
        updateOwner(player,d)
        probe.start(d.session, reset, now)
        d.car.AssemblyLinearVelocity = Vector3.new(0,0,-probe.speed(reset))
        return
    end
    if reset == true and d.session.player and d.session.player.roll and not d.session.finished then
        if not d.session.player.roll.returnAt then d.session.player.roll.manual = true end
        return
    end
    local switch = reset == "mode"
    if (switch or reset == true or reset == "new" or (reset == "T01" and run:IsStudio())) and now - d.reset >= 1 then
        if switch then
            local nextMode = if d.car:GetAttribute("Bots") then Training else Battle
            d.session:destroy()
            d.session = nextMode.new(d.car)
            d.localDrive = nil
        elseif reset == "new" or d.session.probe or d.session.practice or d.car:GetAttribute("Result") then
            d.session:reset()
            d.localDrive = nil
        else
            d.session:separate()
            d.car:SetAttribute("Impact", nil)
        end
        d.reset, d.origin, d.stopping = now, nil, false
        d.testStart = if reset == "T01" then now else nil
        if d.localDrive then
            d.localDrive = false
            d.car:SetNetworkOwner(nil)
            d.car:SetAttribute("LocalDrive", false)
        end
        d.wheel = 0
        d.car:SetAttribute("Test", if d.testStart then "T01  /  REPOUSO" else nil)
        d.car:SetAttribute("Rolling", nil)
        d.car:SetAttribute("LocalPush",nil)
        d.car:SetAttribute("PushLoad", nil)
        d.car:SetAttribute("Duel", nil)
        impact.clear(d.car)
        d.car.CFrame = CFrame.new(0,1.24,120)
        d.car.AssemblyLinearVelocity = Vector3.zero
        d.car.AssemblyAngularVelocity = Vector3.zero
    end
end)

run.PreSimulation:Connect(function(dt)
    for player, d in drivers do
        if d.car.Anchored then continue end
        if time() - d.last > 0.35 then d.gas, d.steer, d.brake = 0, 0, true end
        if d.session.demo or d.session.effectsTest then d.gas, d.steer, d.brake = 0, 0, false end
        if d.session.effectsTest and d.session.player.stats.kills > 0 then d.brake = true end
        if d.session.probe and d.session.probe.key ~= "localH" then
            local gas, brake, steer = trialInput(d.session.probe.key,time() - d.session.probe.start)
            d.gas, d.brake, d.steer = gas, brake, steer or 0
        end
        d.session:step(time(),dt,d.gas,d.steer,d.brake)
        if d.car.Anchored then
            d.car:SetAttribute("LocalDrive",false)
            d.localDrive = nil
            continue
        end
        updateOwner(player, d)
        if d.localDrive then continue end
        local car = d.car
        if d.testStart then
            local t = time() - d.testStart
            d.steer, d.brake, d.gas = 0, false, 0
            if t >= 5 and d.origin then
                local distance = d.origin.Z - car.Position.Z
                local ok = d.drift < 1 and distance > 10
                local result = string.format("T01  /  %s   %.2f + %.1f studs", if ok then "OK" else "FALHA", d.drift, distance)
                car:SetAttribute("Test", result)
                print(result)
                d.testStart, d.stopping = nil, true
            elseif t >= 2 then
                if not d.origin then
                    d.origin = car.Position
                    d.drift = (d.origin * Vector3.new(1,0,1) - Vector3.new(0,0,120)).Magnitude
                    car:SetAttribute("Test", "T01  /  ACELERANDO")
                end
                d.gas = 1
            end
        end
        local velocity = car.AssemblyLinearVelocity
        if d.stopping then
            d.gas, d.steer, d.brake = 0, 0, true
            d.stopping = velocity.Magnitude > 0.5
        end
        d.wheel = simulate(car, d.wheel, d.gas, d.steer, d.brake, dt)
    end
end)
