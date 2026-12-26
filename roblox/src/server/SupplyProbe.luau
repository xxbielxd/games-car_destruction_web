-- T07 in Studio solo. The only injected actions are the poses and the second
-- request. The first boost must come from the driver's real Shift key.
local shared = game.ReplicatedStorage.Shared
local yard = require(shared.Yard)
local impact = require(shared.Impact)
local Probe = {}

local function park(d,x,z,speed)
    local car = d.car
    car.CFrame = CFrame.new(x,1.24+yard.height(x,z),z)
    car.AssemblyLinearVelocity = Vector3.new(0,0,-(speed or 0))
    car.AssemblyAngularVelocity = Vector3.zero
    impact.clear(car)
end

function Probe.start(session)
    local race = session.round
    race.idleBots = true
    race.supplyTest = {phase="grid",peak=0}
    park(session.player,-4,0)
    park(session.bots[1],6,0)
    session.car:SetAttribute("Test","T07   /   DISPUTA")
end

function Probe.check(session,now)
    local test = session.round.supplyTest
    local car,a,b = session.car,session.player,session.bots[1]
    local s = a.stats
    local function phase(name,message)
        test.phase,test.at = name,now
        car:SetAttribute("Test","T07   /   "..message)
    end
    local function fail(reason)
        phase("done","FALHA   "..reason)
    end
    local elapsed = now-(test.at or now)
    if test.phase=="grid" then
        if not s.charge or b.stats.charge or not car:GetAttribute("NitroCharge") then return fail("COLETA") end
        phase("armed","PRESSIONE SHIFT")
    elseif test.phase=="armed" then
        if not s.boostEnd then return end
        if session.inventory:activate(a,now,true,0,false) then return fail("DUPLO") end
        test.deadline = s.boostEnd
        phase("run","NITRO")
    elseif test.phase=="run" then
        test.peak = math.max(test.peak,-car.AssemblyLinearVelocity.Z)
        if s.boostEnd and now < test.deadline then return end
        if now < test.deadline or now > test.deadline+0.25 or test.peak<100 or s.charge or s.boostEnd then
            return fail("IMPULSO "..math.round(test.peak))
        end
        park(a,-62,0)
        phase("west","BLINDAGEM OESTE")
    elseif test.phase=="west" then
        if s.shield~=20 then return fail("OESTE") end
        if elapsed < 0.75 then return end
        park(b,-62,20,75)
        phase("impact","BATIDA")
    elseif test.phase=="impact" then
        if elapsed < 1.1 then return end
        if s.life~=200 or not s.shield or s.shield>=20 or b.stats.life==200 then return fail("DANO") end
        test.blocked = 20-s.shield
        park(b,0,95)
        park(a,62,0)
        phase("east","RENOVANDO")
    elseif test.phase=="east" then
        if s.shield~=20 or car:GetAttribute("Shield")~=20 or math.abs(s.shieldEnd-now-10)>0.01 then
            return fail("RENOVAÇÃO")
        end
        test.deadline = s.shieldEnd
        phase("wait","BLINDAGEM LESTE")
    elseif test.phase=="wait" then
        if now<test.deadline then
            if s.shield~=20 then fail("ANTES DE 10 s") end
            return
        end
        if s.shield or car:GetAttribute("ShieldLeft") or workspace:GetAttribute("PadCentro")~=0 then
            return fail("PRAZO")
        end
        phase("done",string.format("OK   %d   BL. −%d   10 s",math.round(test.peak),test.blocked))
    end
end

return Probe
