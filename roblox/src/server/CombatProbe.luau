-- Studio solo only. Use the same contact and driving steps as a live match.
local Probe = {}
local yard = if script then require(game.ReplicatedStorage.Shared.Yard) else require("../shared/Yard")
local offsets = {G = 0, deckF = 0, F = 0, botF = 0, V = 0, H = 0, localH = 0, P = 0, duel = 6.65, E = 0, Y = 0,
    B = 0, island = 0, pinIsland = 32,
    X = 0, Z = 0, slowX = 0, slowZ = 0,
    J = -5, K = 0, L = 5, slowJ = -5, slowK = 0, slowL = 5}

function Probe.allowed(key)
    return offsets[key] ~= nil
end

function Probe.isRound(key)
    return key == "fragileBots" or key == "fragilePlayer" or key == "timer" or key == "T"
end

-- Change the starting conditions only. Use the full clock and live damage rules.
function Probe.round(session,key)
    if key == "T" then
        require(script.Parent.SupplyProbe).start(session)
    elseif key == "fragileBots" then
        for _,bot in session.bots do bot.stats.life = 1 end
    elseif key == "fragilePlayer" then
        session.player.stats.life = 1
    elseif key == "timer" then
        session.round.idleBots = true
    end
end

function Probe.speed(key)
    if key == "B" or key == "island" or key == "pinIsland" then return 0 end
    if key == "G" or key == "deckF" then return 0 end
    if key == "duel" then return 42 end
    if key == "F" or key == "E" or key == "Y" then return 0 end
    if key == "botF" then return 96 end
    if key == "V" or key == "P" or key == "H" or key == "localH" then return 0 end
    return if key:sub(1,4) == "slow" then 35 else 75
end

-- Check the actual collision mesh including all four corner wedges.
local function sampleDeck()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = {workspace.Circuito,workspace.Pista}
    params.RespectCanCollide = true
    local gap = 0
    for x=-40,40,8 do
        for z=-40,40,8 do
            local hit = workspace:Raycast(Vector3.new(x,20,z),Vector3.new(0,-25,0),params)
            local err = math.abs((if hit then hit.Position.Y else -20)-yard.height(x,z))
            gap = math.max(gap,err)
        end
    end
    return gap
end

function Probe.start(session, key, now)
    local blue = session.bots[1].car
    if key == "B" or key == "island" then
        session:start(now)
        session.car.CFrame = CFrame.new(if key=="B" then 57 else 32,1.24,120)
        session.probe = {start=now,key=key,hits=0}
        session.car:SetAttribute("Test",if key=="B" then "T02  /  CAIXA" else "T02  /  ILHA")
        return
    end
    if key == "G" then
        session:start(now)
        session.probe = {start=now,key=key,hits=0,peak=0,pitch=0,lowest=1,mesh=sampleDeck()}
        session.car:SetAttribute("Test","T02  /  RAMPA")
        return
    end
    local z = if key == "P" or key == "H" or key == "localH" then 109.4 else 100
    local x = offsets[key]
    if key == "V" or key == "pinIsland" then
        z = if key == "V" then -154.7 else 74.3
        session.car.CFrame = CFrame.new(x,1.24,z+8.85)
        key = "V"
    end
    blue.CFrame = CFrame.new(x,1.24,z) * CFrame.Angles(0,math.pi/2,0)
    blue.AssemblyLinearVelocity = Vector3.zero
    local axis = key:sub(-1)
    if axis == "X" or axis == "Z" then
        blue.CFrame = CFrame.new(0,1.24,z)
        if axis == "X" then
            blue.CFrame *= CFrame.Angles(0,math.pi,0)
            blue.AssemblyLinearVelocity = Vector3.new(0,0,Probe.speed(key))
        end
    end
    blue.AssemblyAngularVelocity = Vector3.zero
    session:start(now)
    if key == "Y" then
        session.practice = true
        session.effectsTest = {start=now}
        session.bots[1].stats.life = 30
        session:publish()
        session.car:SetAttribute("Test","T15  /  FUMAÇA")
        return
    end
    if key == "F" or key == "botF" or key == "deckF" then
        local playerHit = key ~= "botF"
        if playerHit then
            if key == "deckF" then session.car.CFrame = CFrame.new(-4,1.24+yard.rise,0) end
            local p = session.car.Position
            blue.CFrame = CFrame.lookAt(p-Vector3.xAxis*(if key == "deckF" then 10 else 20),p)
            blue.AssemblyLinearVelocity = Vector3.new(96,0,0)
        end
        session.practice = true
        session.demo = {target=if playerHit then session.player else session.bots[1],start=now,deck=key=="deckF"}
        session.car:SetAttribute("Test","T13  /  BATIDA LATERAL")
        return
    end
    if key == "H" then
        session.practice = true
        session.car:SetAttribute("Test", "TREINO LIVRE   /   N SAIR")
        return
    end
    session.probe = {key = key, z = z, start = now, pushed = 0, hits = 0}
    if key == "E" then
        session.probe.mass = session.car.AssemblyMass
        session.probe.launchAt = now + 0.35
        blue.CFrame = CFrame.new(0,1.24,150)
        session.car:SetAttribute("Test","T14  /  TRASEIRA ESQUERDA")
        return
    end
    if key == "duel" then
        blue.CFrame = CFrame.new(offsets.duel,1.24,120)
        blue.AssemblyLinearVelocity = Vector3.new(0,0,-Probe.speed(key))
        session.car:SetAttribute("Test","T11  /  DISPUTA")
        return
    end
    if key == "localH" then
        session.car:SetAttribute("LocalPush",true)
        session.car:SetAttribute("Test","T11  /  LOCAL")
        return
    end
    session.car:SetAttribute("Test", if key == "V" then "T12  /  REPOUSO" elseif key == "P" then "T11  /  ACELERANDO" else "T10  /  IMPACTO")
end

function Probe.effects(session,now)
    local test = session.effectsTest
    local elapsed = now-test.start
    if elapsed >= 1.65 and not test.launched then
        test.launched = true
        session.car.AssemblyLinearVelocity = Vector3.new(0,0,-96)
        session.car:SetAttribute("Test","T15  /  IMPACTO")
    end
    if elapsed < 4.2 then return end
    local blue = session.bots[1]
    local ok = blue.stats.destroyed and not blue.car and session.player.stats.kills == 1
        and session.player.stats.life == 190 and session.bots[2].stats.life == 200
    session.car:SetAttribute("Test",if ok then "T15 OK" else "T15 FALHA")
    session.effectsTest = nil
end

function Probe.localTime(test, now, localDrive, gas)
    if not test.launched then
        if localDrive and gas == 1 then
            test.launched = now
        elseif now - test.start < 2 then
            return nil
        else
            test.invalid = true
            return 4.3
        end
    end
    if not localDrive then test.serverContact = true end
    if localDrive and test.serverContact and test.reversed then test.returned = true end
    if gas == -1 then test.reversed = true end
    return now-test.launched
end

function Probe.checkRoll(session, now)
    local demo = session.demo
    local target = demo.target
    if target.roll then
        local up = target.car.CFrame.UpVector.Y
        local side = math.abs(up) < 0.6
        if target.roll.returnAt then
            demo.back = demo.back or side
            demo.returnAt = target.roll.returnAt
        else
            demo.tilt = demo.tilt or side
            demo.inverted = demo.inverted or up < -0.9
            if target.roll.landedAt then demo.turn = target.roll.landedAt - target.roll.at end
        end
        demo.life = target.stats.life
        if target.ai then session.car:SetAttribute("Test","AZUL CAPOTOU") end
    elseif demo.life or now - demo.start > 6 then
        local elapsed = if demo.returnAt then now - demo.returnAt else 0
        local ok = demo.tilt and demo.inverted and demo.back and elapsed >= 0.8 and elapsed < 1.4
            and demo.turn and demo.turn > 0.8 and demo.turn < 1.5
            and demo.life == 164 and target.stats.life == demo.life
            and target.car.CFrame.UpVector.Y > 0.95
        if demo.deck then
            local p = target.car.Position
            ok = ok and p.Y > yard.rise and math.abs(p.Y-yard.ground(p)-1.2) < 0.3
        end
        local mode = if target.recoveredManually then "MANUAL" else "AUTO"
        print("T13",mode,"roll",demo.turn,"return",elapsed,"tilt",demo.tilt,demo.inverted,demo.back)
        session.car:SetAttribute("Test",string.format("T13 %s   /   %s   %d",if ok then "OK" else "FALHA",mode,target.stats.life))
        session.demo = nil
    end
end

-- Six physical strikes from behind. Park the striker out of view between
-- shots, keeping both health pools and the original collision latches.
local function park(player,blue)
    player.CFrame = CFrame.new(0,1.24,120)
    blue.CFrame = CFrame.new(0,1.24,150)
    for _, car in {player,blue} do
        car.AssemblyLinearVelocity,car.AssemblyAngularVelocity = Vector3.zero,Vector3.zero
    end
end

function Probe.panelStep(session,now)
    local test = session.probe
    local player, blue = session.car, session.bots[1].car
    -- Allow the solver to finish the hit before restoring the two poses.
    if test.parkAt and now >= test.parkAt then
        park(player,blue)
        test.parkAt = nil
    end
    if test.launchAt and now >= test.launchAt then
        park(player,blue)
        local x = if test.hits == 5 then 3.6 else -3.6
        blue.CFrame = CFrame.new(x,1.24,140)
        blue.AssemblyLinearVelocity = Vector3.new(0,0,-96)
        test.launchAt, test.deadline = nil,now+0.7
    end
    if test.hits > (test.checked or 0) then
        test.checked = test.hits
        local left = player.Panel_BL:GetAttribute("Stage")
        local right = player.Panel_BR:GetAttribute("Stage")
        local expected = ({1,2,2,2,3,3})[test.hits]
        if left ~= expected or right ~= (if test.hits == 6 then 1 else 0) then test.invalid = true end
        if math.abs(player.AssemblyMass-test.mass) > 0.001 then test.invalid = true end
        test.parkAt = now+0.08
        player:SetAttribute("Test",string.format("T14  /  ESQ %d   DIR %d   ·   %d/6",left,right,test.hits))
        test.deadline = nil
        if test.hits < 6 then test.launchAt = now+1.05 else test.finishAt = now+0.45 end
    end
    if (test.deadline and now > test.deadline) or (test.finishAt and now >= test.finishAt) then
        local ok = test.hits == 6 and not test.invalid and session.player.stats.life == 164
            and session.bots[1].stats.life == 140
        player:SetAttribute("Test",if ok then "T14 OK   /   ESQ 3   DIR 1" else "T14 FALHA   /   "..test.hits)
        session.finished = true
    end
end

function Probe.measure(session, now, dt)
    local test = session.probe
    local t = now - test.start
    local blue = session.bots[1]
    if test.key == "B" or test.key == "island" then
        if t < 3.3 then return end
        local car = session.car
        local crates = 0
        for i=1,4 do
            if workspace.Circuito["Caixa"..i].CanCollide then crates += 1 end
        end
        local z = car.Position.Z
        local ok = if test.key=="B" then crates==3 and z < 37 else crates==4 and z >= 76 and z < 78
        ok = ok and session.player.stats.life==200 and car.AssemblyLinearVelocity.Magnitude < 1
        car:SetAttribute("Test",string.format("T02 %s   %d/4   Z%.1f",if ok then "OK" else "FALHA",crates,z))
        session.finished = true
        return
    end
    if test.key == "G" then
        local car = session.car
        test.peak = math.max(test.peak,car.Position.Y)
        test.pitch = math.max(test.pitch,math.deg(math.asin(math.clamp(car.CFrame.LookVector.Y,-1,1))))
        test.lowest = math.min(test.lowest,car.CFrame.UpVector.Y)
        if t < 4.6 then return end
        local ok = test.mesh < 0.06 and test.peak > yard.rise+1 and test.peak < yard.rise+5
            and test.lowest > 0.86 and test.pitch > 6 and car.Position.Z < -60 and car.Position.Y < 1.35
            and car.AssemblyLinearVelocity.Magnitude < 1 and test.hits == 0
        local label = string.format("T02 %s  %.1f ↑  %d°  Δ%.2f  Z%d",if ok then "OK" else "FALHA",
            test.peak,test.pitch,test.mesh,car.Position.Z)
        car:SetAttribute("Test",label)
        print(label)
        session.finished = true
        return
    end
    if test.key == "E" then
        Probe.panelStep(session,now)
        return
    end
    if test.key == "duel" then
        if blue.load > 0 then test.pushed += dt end
        if t < 2.2 then return end
        local side = blue.car.Position.X-offsets.duel
        local released = not session.pairs[1].touching and blue.load == 0 and session.player.load == 0
        local ok = test.pushed > 0.15 and side > 1 and released and test.hits <= 1
            and blue.car.AssemblyLinearVelocity.Magnitude < 1
        local label = string.format("T11 %s  /  %.1f lateral  %.2f s",if ok then "OK" else "FALHA",side,test.pushed)
        if script then print(label,"separados",released,"impactos",test.hits) end
        session.car:SetAttribute("Test",label)
        session.finished = true
        return
    end
    if test.key == "V" then
        if t < 1 then test.rest = blue.stats.life end
        if t >= 3.8 and not test.releaseLife then
            test.releaseLife = blue.stats.life
            session.car:SetAttribute("Test","T12  /  RÉ")
        end
        if t < 5.2 then return end
        local ok = test.rest == 200 and test.hits == 0 and test.releaseLife == blue.stats.life
            and test.damage == 200 - blue.stats.life and test.damage >= 12 and test.damage <= 20
            and not blue.pinnedBy and not session.pairs[1].touching
        session.car:SetAttribute("Test",string.format("T12 %s   /   PRESSÃO −%d",if ok then "OK" else "FALHA",test.damage or 0))
        session.finished = true
        return
    end
    local distance = test.z - blue.car.Position.Z
    local axis = test.key:sub(-1)
    if axis == "X" or axis == "Z" then
        local front = axis == "X"
        if test.hits > 0 and front then
            test.recoil = math.max(test.recoil or 0,session.car.AssemblyLinearVelocity.Z,
                -blue.car.AssemblyLinearVelocity.Z)
        end
        if t < 1.4 then return end
        local a, b = 200 - session.player.stats.life, 200 - blue.stats.life
        local ok = test.hits == 1 and b > 0 and (if front then a == b and test.recoil < 3
            and math.abs(distance) < 5.5 else a > b and distance > 2)
        local measurement = if front then string.format("ré %.1f",test.recoil or 0)
            else string.format("%.1f studs",distance)
        local result = string.format("T10 %s %s   /   %s",axis,if ok then "OK" else "FALHA",measurement)
        session.car:SetAttribute("Test",result)
        print(result,a,b)
        session.finished = true
        return
    end
    local client = test.key == "localH"
    if client then
        t = Probe.localTime(test,now,session.car:GetAttribute("LocalDrive"),session.player.gas)
        if not t then return end
    end
    local pushing = test.key == "P" or client
    if blue.load > 0 then test.pushed += dt end
    if pushing and t >= 2.5 and not test.released then
        test.released = true
        session.car:SetAttribute("Test","T11  /  RÉ")
    end
    if t < (if pushing then 4.3 else 1.4) then return end
    local result
    if pushing then
        local ok = test.pushed > 1 and distance > 12 and test.hits == 1
            and not session.pairs[1].touching and blue.load == 0
        if client then
            ok = ok and not test.invalid and test.reversed and test.serverContact and test.returned
                and session.car:GetAttribute("LocalDrive") == true
            session.car:SetAttribute("LocalPush",nil)
        end
        result = string.format("T11 %s%s  %.1f studs   %.1fs   %d hit",if client then "L " else "",
            if ok then "OK" else "FALHA",distance,test.pushed,test.hits)
        if client and not ok then
            result = string.format("T11 L FALHA  %.1f → %.1f   %d hit",test.peak or 0,test.closing or 0,test.hits)
        end
    else
        local heading = blue.car.CFrame.LookVector
        local angle = math.deg(math.atan2(heading.Z,-heading.X))
        result = string.format("T10 %s   %.1f studs   %+.1f°", test.key, distance, angle)
    end
    session.car:SetAttribute("Test",result)
    if script then print(result) end
    session.finished = true
end

return Probe
