-- Studio solo only. Use the same contact and driving steps as a live match.
local Probe = {}
local offsets = {V = 0, H = 0, P = 0, J = -5, K = 0, L = 5, slowJ = -5, slowK = 0, slowL = 5}

function Probe.allowed(key)
    return offsets[key] ~= nil
end

function Probe.speed(key)
    if key == "V" or key == "P" or key == "H" then return 0 end
    return if key:sub(1,4) == "slow" then 35 else 75
end

function Probe.start(session, key, now)
    local blue = session.bots[1].car
    local z = if key == "P" or key == "H" then 109.4 else 100
    if key == "V" then
        z = -154.7
        session.car.CFrame = CFrame.new(0,1.24,z+8.85)
    end
    blue.CFrame = CFrame.new(offsets[key],1.24,z) * CFrame.Angles(0,math.pi/2,0)
    blue.AssemblyLinearVelocity = Vector3.zero
    blue.AssemblyAngularVelocity = Vector3.zero
    session:start(now)
    if key == "H" then
        session.practice = true
        session.car:SetAttribute("Test", "TREINO LIVRE   /   N SAIR")
        return
    end
    session.probe = {key = key, z = z, start = now, pushed = 0, hits = 0}
    session.car:SetAttribute("Test", if key == "V" then "T12  /  REPOUSO" elseif key == "P" then "T11  /  ACELERANDO" else "T10  /  IMPACTO")
end

function Probe.controls(test, elapsed)
    if test.key == "V" then
        if elapsed < 1 then return 0, false end
        if elapsed < 3.8 then return 1, false end
        if elapsed < 4.6 then return -1, false end
        return 0, true
    end
    if test.key ~= "P" then return 0, false end
    if elapsed < 2.5 then return 1, false end
    if elapsed < 3.65 then return -1, false end
    return 0, true
end

function Probe.measure(session, now, dt)
    local test = session.probe
    local t = now - test.start
    local blue = session.bots[1]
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
    local pushing = test.key == "P"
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
        result = string.format("T11 %s   %.1f studs   %.1fs   %d hit", if ok then "OK" else "FALHA",
            distance, test.pushed, test.hits)
    else
        local heading = blue.car.CFrame.LookVector
        local angle = math.deg(math.atan2(heading.Z,-heading.X))
        result = string.format("T10 %s   %.1f studs   %+.1f°", test.key, distance, angle)
    end
    session.car:SetAttribute("Test",result)
    print(result)
    session.finished = true
end

return Probe
