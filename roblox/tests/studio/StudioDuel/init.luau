-- Arena-T06 only. F7 with two simulated clients. Second driver joins after the solo start.
-- Never accept a test selector from a player or install this in normal play.
local storage = game:GetService("ReplicatedStorage")
local tags = game:GetService("CollectionService")
local impact = require(storage.Shared.Impact)
local effects = require(script.Effects)

return function(room,drivers)
    local ready = {}
    local observer = script.Observer:Clone()
    observer.Name = "ArenaT06"
    local request = Instance.new("RemoteFunction")
    request.Name,request.Parent = "Request",observer
    local loaded = Instance.new("RemoteEvent")
    loaded.Name,loaded.Parent = "Ready",observer
    loaded.OnServerEvent:Connect(function(p) ready[p] = true end)
    observer.Parent = storage

    local stage,done = "load",false
    local function finish(result)
        if done then return end
        done = true
        print(result)
        observer:SetAttribute("Stage",result)
    end
    task.delay(135,function() finish("T06 TIMEOUT "..stage) end)
    local function untilTrue(label,fn,limit)
        stage = label
        observer:SetAttribute("Stage",label)
        local deadline = time()+(limit or 10)
        repeat
            task.wait(0.04)
            if fn() then return end
        until time() > deadline
        error("timeout "..label)
    end
    local function pilot(index)
        for p,d in drivers do
            if room.roster[index] == d and ready[p] then return p end
        end
        return nil
    end
    local function run()
        untilTrue("first client",function() return pilot(1) end,25)
        local p = pilot(1)
        local a = drivers[p]
        assert(a.session and a.slot == nil)
        request:InvokeClient(p,"start")
        untilTrue("solo start",function() return a.session.started end)
        untilTrue("late client",function() return pilot(2) end,24)
        local q = pilot(2)
        local b = drivers[q]
        local late = request:InvokeClient(q,"start")
        assert(late.Slot == 0 and late.Phase == "live" and b.car.Anchored and not b.car.CanCollide)
        assert(late.hud:find("ESPECTADOR") and #tags:GetTagged("ArenaCar") == 3)
        request:InvokeClient(p,"new")
        untilTrue("duel grid",function() return room.duel end)
        task.wait(0.5)
        local duel = room.duel
        assert(a.slot == 1 and b.slot == 2 and #tags:GetTagged("ArenaCar") == 2)
        assert(not a.car:GetNetworkOwner() and not b.car:GetNetworkOwner())
        stage = "invalid controls"
        request:InvokeClient(q,"invalid")
        task.wait(0.4)
        assert(duel.phase == "grid" and b.gas == 0 and room.duel == duel)
        request:InvokeClient(p,"go")
        request:InvokeClient(q,"go")
        untilTrue("two throttles",function() return a.gas == 1 and b.gas == 1 end,2)
        assert(duel.phase == "countdown" and math.abs(a.car.Position.Z-120) < 0.5)
        untilTrue("frontal",function() return a.stats.life < 200 end)
        request:InvokeClient(p,"stop")
        request:InvokeClient(q,"stop")
        task.wait(0.5)
        local left,right = request:InvokeClient(p,"read"),request:InvokeClient(q,"read")
        local owner = if a.stats.charge then "Orange" else "Blue"
        assert((a.stats.charge==true)~=(b.stats.charge==true),"one central item")
        for i,s in {left,right} do
            assert(s.Slot == i and s.OrangeLife == 190 and s.BlueLife == 190,s.hud)
            assert(s.hud:find("LARANJA") and s.hud:find("AZUL") and s.hud:find("190 / 200"),s.hud)
            assert(s.pad>0 and s[owner.."Charge"] and not (s.OrangeCharge and s.BlueCharge),"central item replication")
            effects.check(s,"front")
        end
        local function pose(d,frame)
            d.car.CFrame = frame
            d.car.AssemblyLinearVelocity,d.car.AssemblyAngularVelocity = Vector3.zero,Vector3.zero
            impact.clear(d.car)
        end
        -- Reposition the shared pair for a real push, keeping the collision latch.
        stage = "push"
        pose(a,CFrame.new(0,1.24,120))
        pose(b,CFrame.new(0,1.24,109.4)*CFrame.Angles(0,math.pi/2,0))
        task.wait(0.55)
        request:InvokeClient(p,"go")
        task.wait(2.5)
        request:InvokeClient(p,"stop")
        local travel = math.round(109.4-b.car.Position.Z)
        assert(travel > 25 and b.stats.life < 190 and b.stats.life >= 184,tostring(travel).." life "..b.stats.life)
        task.wait(0.6)
        -- Both clients drive through a different crate into a lateral pickup.
        pose(a,CFrame.new(-60,1.24,78))
        pose(b,CFrame.new(60,1.24,78))
        task.wait(0.4)
        for _,client in {p,q} do request:InvokeClient(client,"go") end
        -- At 92 studs/s the 42-stud stopping distance reaches row two.
        -- Brake ahead of each pad, independently of the other client's ping.
        local braking = {}
        untilTrue("T07 - aproximação",function()
            for i,d in {a,b} do
                if not braking[i] and d.car.Position.Z<=20 then
                    braking[i] = true
                    request:InvokeClient(if i==1 then p else q,"brake")
                end
            end
            return braking[1] and braking[2]
        end,5)
        untilTrue("T07 - escudos",function() return a.stats.shield==20 and b.stats.shield==20 end,6)
        task.wait(1.3)
        assert(a.car.Position.Z > -37 and b.car.Position.Z > -37,"overshot second row")
        for _,client in {p,q} do
            local info = request:InvokeClient(client,"read")
            assert(info.crates==2,"caixas "..info.crates)
            assert(info.OrangeShield==20 and info.BlueShield==20,"replicated shields")
            assert(info.OrangeGuard==8 and info.BlueGuard==8 and info.hud:find("20 HP"),info.hud)
            request:InvokeClient(client,"stop")
        end
        local driver = if owner=="Orange" then p else q
        local rival = if driver==p then q else p
        request:InvokeClient(rival,"boost")
        request:InvokeClient(driver,"boost")
        task.wait(0.55)
        for _,client in {p,q} do
            local info = request:InvokeClient(client,"read")
            assert(info[owner.."Exhaust"]==2 and info.OrangeExhaust+info.BlueExhaust==2,"exhaust replicated")
        end
        request:InvokeClient(driver,"brake")
        untilTrue("T07 - freio",function() return not a.stats.boostEnd and not b.stats.boostEnd end,1)
        untilTrue("T07 - validade",function() return not a.stats.shield and not b.stats.shield end,11)
        request:InvokeClient(driver,"stop")
        task.wait(0.4)
        for _,client in {p,q} do
            local info = request:InvokeClient(client,"read")
            assert(info.OrangeGuard+info.BlueGuard+info.OrangeExhaust+info.BlueExhaust==0,"stale FX")
        end
        -- Apply equal lateral velocities on a clear stretch. The real tyre solver
        -- handles grip recovery. Each listener must see both cars and hear its own.
        stage = "T08 - pneus e motor"
        observer:SetAttribute("Stage",stage)
        pose(a,CFrame.new(-12,1.24,132))
        pose(b,CFrame.new(12,1.24,132))
        a.stats.life,b.stats.life = 60,61
        duel:publish()
        for _,client in {p,q} do
            request:InvokeClient(client,"brake")
            request:InvokeClient(client,"track")
        end
        task.wait(0.45)
        a.car.AssemblyLinearVelocity = Vector3.new(-32,0,-62)
        b.car.AssemblyLinearVelocity = Vector3.new(32,0,-62)
        task.wait(1.45)
        for _,client in {p,q} do effects.check(request:InvokeClient(client,"stop"),"slide") end
        stage = "T15 - última batida"
        observer:SetAttribute("Stage",stage)
        -- Keep the 60-stud closing test on flat asphalt, clear of the deck.
        pose(a,CFrame.new(0,1.24,121))
        pose(b,CFrame.new(0,1.24,61)*CFrame.Angles(0,math.pi,0))
        a.stats.life,b.stats.life = 1,1
        duel:publish()
        task.wait(0.6)
        for _,client in {p,q} do effects.check(request:InvokeClient(client,"read"),"low") end
        request:InvokeClient(p,"go")
        request:InvokeClient(q,"go")
        untilTrue("draw",function() return duel.phase == "result" end)
        request:InvokeClient(p,"stop")
        request:InvokeClient(q,"stop")
        task.wait(2.2)
        local peaks = {}
        for i,client in {p,q} do
            local result = request:InvokeClient(client,"read")
            assert(result.Winner == 0 and result.Reason == "none" and result.hud:find("EMPATE"),result.hud)
            assert(result.OrangeKills == 1 and result.BlueKills == 1)
            effects.check(result,"draw")
            peaks[i] = result.peak
        end
        untilTrue("rematch",function() return room.duel ~= duel end,11)
        assert(a.stats.life == 200 and b.stats.life == 200 and a.stats.kills == 0 and b.stats.kills == 0)
        task.wait(0.6)
        for _,client in {p,q} do
            local info = request:InvokeClient(client,"finish")
            assert(info.pad==0 and info.crates==4 and not info.OrangeCharge and not info.BlueCharge,"restored yard")
            effects.check(info,"reset")
        end
        request:InvokeClient(p,"start")
        untilTrue("restart",function() return room.duel.phase == "live" end)
        untilTrue("T06 - fechar apenas o cliente AZUL",function() return #room.roster == 1 end,40)
        task.wait(0.5)
        local result = request:InvokeClient(p,"read")
        assert(result.Winner == 1 and result.Reason == "left" and result.hud:find("LARANJA VENCEU"),result.hud)
        untilTrue("solo again",function() return a.session and a.session.bots end,11)
        assert(#tags:GetTagged("ArenaCar") == 3 and a.car:GetAttribute("Life") == 200)
        return "T06 OK | T07 "..owner.." | 190/190 | push "..travel.." | T08 + T15 "..peaks[1].."/"..peaks[2].." | draw 1/1 | restart + leave | solo 3"
    end
    task.spawn(function()
        local ok,result = pcall(run)
        finish(if ok then result else "T06 FAIL "..stage.." "..tostring(result))
    end)
end
