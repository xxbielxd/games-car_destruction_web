-- Only used by the standard Arena's local Studio sessions.
-- Two drivers at rest agree to press the gas at the same server time.
local trial={}

function trial.vote(state,slot,now,atGrid)
    if state.start or (slot~=1 and slot~=2) then return "blocked" end
    if not atGrid then state.first=nil return "moved" end
    if not state.first or now>=state.expires then
        state.first,state.expires=slot,now+20
        return "waiting"
    elseif state.first==slot then
        state.first=nil
        return "cancel"
    end
    state.start=now+1
    return "start"
end

function trial.control(start,now,full,manual)
    if not start or manual or now<start then return end
    local t=now-start
    if t<3 and full then return 1,false end
    if t<3.6 then return 0,true end
end

-- This schedules a client input only. No position, speed or damage writes.
function trial.request(duel,driver,session,now)
    if not duel or duel.phase~="live" or not driver or not table.find(duel.drivers,driver)
        or driver.car:GetAttribute("SessionId")~=session then return end
    local parked=true
    for i,d in duel.drivers do
        local car=d.car
        local direction=if i==1 then 1 else -1
        if d.stats.life<200 or math.abs(car.Position.X)>0.5 or math.abs(car.Position.Z-120*direction)>0.5
            or car.CFrame.LookVector.Z*direction> -0.9999 or car.AssemblyLinearVelocity.Magnitude>1 then
            parked=false
        end
    end
    duel.frontal=duel.frontal or {}
    local result=trial.vote(duel.frontal,driver.slot,now,parked)
    if result=="start" then
        for _,d in duel.drivers do d.car:SetAttribute("FrontalAt",duel.frontal.start) end
        return "T06   /   Acelerando em 1 s"
    elseif result=="waiting" then return "T06   /   T no rival em até 20 s. T aqui cancela."
    elseif result=="cancel" then return "T06   /   Ensaio cancelado."
    else return "T06   /   Use os dois carros parados na largada." end
end

return trial
