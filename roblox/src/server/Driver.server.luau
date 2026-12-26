local probe = require(script.Parent.CombatProbe)
local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
players.CharacterAutoLoads = false
local drive = require(storage.Shared.Drive)
local round = require(storage.Shared.Round)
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
local room = require(script.Parent.ArenaRoom).new()
-- Only the T06 project maps the fixture into ServerScriptService.
local fixture = run:IsStudio() and script.Parent:FindFirstChild("StudioDuel")
if fixture then require(fixture)(room,drivers) end
local club=if fixture then nil else require(script.Parent.Club).new(room,drivers)

-- Only the solo Studio pilot delegates physics. The server owns resets and T01.
local function updateOwner(player, d)
    local test = d.session.probe
    local solo = run:IsStudio() and #players:GetPlayers() == 1 and not d.testStart and not d.stopping
        and not (d.session.round and d.session.round.supplyTest)
        and (not test or test.key == "localH") and not d.session.demo and not d.session.effectsTest
        and not d.car:GetAttribute("Rolling")
        and time() >= (d.session.contactUntil or 0)
    if time() - d.reset < 0.15 or (d.session.bots and not d.session.started) then solo = false end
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
    if club then
        if not club.people[player.UserId] then club:join(player) end
        return
    end
    if drivers[player] then return end
    if fixture and #room.roster == 1 then
        local deadline = time()+20
        while room.roster[1] and room.roster[1].session and not room.roster[1].session.started
            and time() < deadline do task.wait(0.1) end
        if not player.Parent then return end
    end
    local car = vehicle.create("Car_" .. player.UserId)
    drivers[player] = room:join(car)
end
players.PlayerAdded:Connect(join)
for _, p in players:GetPlayers() do join(p) end
players.PlayerRemoving:Connect(function(p)
    if club then club:leave(p) return end
    if drivers[p] then room:leave(drivers[p],time()) end
    drivers[p] = nil
end)

local function restore(d,now,reset)
    local car = d.car
    local full = reset == "new" or reset == "mode" or d.session.probe or d.session.practice or car:GetAttribute("Result")
    if reset == "mode" then
        local nextMode = if d.session.bots then Training else Battle
        d.session:destroy()
        d.session = nextMode.new(car)
    elseif full then
        d.session:reset()
    else
        d.session:separate()
        if d.session.inventory then d.session.player.stats.boostEnd = nil end
        car:SetAttribute("Impact",nil)
    end
    if full then car:SetAttribute("SessionId",car:GetAttribute("SessionId")+1) end
    d.reset, d.origin, d.stopping = now, nil, false
    d.testStart = if reset == "T01" then now else nil
    d.localDrive, d.wheel = false, 0
    d.gas, d.steer, d.brake = 0,0,false
    car:SetNetworkOwner(nil)
    car:SetAttribute("LocalDrive", false)
    car:SetAttribute("Test", if d.testStart then "T01  /  REPOUSO" else nil)
    for _,name in {"Rolling","LocalPush","PushLoad","Duel"} do car:SetAttribute(name,nil) end
    impact.clear(car)
    car.CFrame = CFrame.new(0,1.24,120)
    car.AssemblyLinearVelocity = Vector3.zero
    car.AssemblyAngularVelocity = Vector3.zero
end

input.OnServerEvent:Connect(function(player, gas, steer, brake, reset, sessionId)
    local d = drivers[player]
    local now = time()
    if club and not d then
        local guest=club.people[player.UserId]
        if guest and guest.mode=="Drive" and sessionId==guest.car:GetAttribute("SessionId") then
            club.pool:input(guest,now,gas,steer,brake,reset)
        end
        return
    end
    if not d or d.slot == 0 then return end
    if room.duel then
        room.duel:input(d,now,sessionId,gas,steer,brake,reset)
        return
    end
    if sessionId ~= d.car:GetAttribute("SessionId") or (now - d.last < 0.01 and reset == nil)
        or not drive.axis(gas) or not drive.axis(steer) or type(brake) ~= "boolean" then return end
    d.last, d.gas, d.steer, d.brake = now, gas, steer, brake
    if reset == "nitro" then
        if d.session.inventory then
            local live = d.session.round and d.session.round.phase == "live"
            d.session.inventory:activate(d.session.player,now,live,gas,brake)
        end
        return
    end
    if d.session.bots and d.car:GetAttribute("Ready") then
        if reset == "start" or (reset == nil and gas > 0) then
            d.session:countdown(now)
            return
        elseif run:IsStudio() and #players:GetPlayers() == 1 and now - d.reset >= 1 then
            if probe.isRound(reset) then
                d.session:countdown(now,reset)
                return
            elseif probe.allowed(reset) then
                d.wheel, d.reset = 0, now
                updateOwner(player,d)
                probe.start(d.session, reset, now)
                d.car.AssemblyLinearVelocity = Vector3.new(0,0,-probe.speed(reset))
                return
            end
        end
    end
    if reset == nil then return end
    if reset == true and d.session.player and not round.recover(d.session.round,now,d.session.player.stats.life) then return end
    if reset == true and d.session.player and d.session.player.roll and not d.session.finished then
        if not d.session.player.roll.returnAt then d.session.player.roll.manual = true end
        return
    end
    local measure = reset == "T01" and run:IsStudio() and not d.session.bots
    if (reset == "mode" or reset == true or reset == "new" or measure) and now - d.reset >= 1 then
        restore(d,now,reset)
    end
end)

run.PreSimulation:Connect(function(dt)
    local now = time()
    if club then club:step(now,dt) end
    if room:step(now,dt) then return end
    for player, d in drivers do
        if d.slot == 0 then continue end
        if d.session.round then
            local phase = d.session:clock(now)
            if phase == "reset" then
                if club then club:finish() return end
                restore(d,now,"new")
            end
            if phase ~= "live" then continue end
        elseif d.car.Anchored or (d.session.bots and not d.session.started) then
            continue
        end
        if time() - d.last > 0.35 then d.gas, d.steer, d.brake = 0, 0, true end
        if d.session.round and d.session.round.supplyTest then
            d.gas,d.steer,d.brake = 0,0,false
        end
        if d.session.demo or d.session.effectsTest then d.gas, d.steer, d.brake = 0, 0, false end
        if d.session.effectsTest and d.session.player.stats.kills > 0 then d.brake = true end
        if d.session.probe and d.session.probe.key ~= "localH" then
            local gas, brake, steer = trialInput(d.session.probe.key,time() - d.session.probe.start)
            d.gas, d.brake, d.steer = gas, brake, steer or 0
        end
        d.session:step(now,dt,d.gas,d.steer,d.brake)
        if d.car.Anchored then
            if d.localDrive ~= false then
                d.car:SetAttribute("LocalDrive",false)
                d.localDrive = false
            end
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
