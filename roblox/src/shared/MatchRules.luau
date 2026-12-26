local Rules = {}

-- Keep a race in progress intact, including its result screen.
function Rules.join(count,duel,soloRound)
    if count == 1 then return "solo" end
    if duel or soloRound then return "watch" end
    return "duel"
end

function Rules.leaving(slot,phase,remaining)
    if remaining == 0 then return "empty" end
    if slot == 0 then return "watch" end
    if phase == "result" then return "wait" end
    if phase == "live" or phase == "countdown" then return "award",3-slot end
    return "grid"
end

function Rules.intent(axis,slot,session,id,gas,steer,brake,action)
    if slot == 0 or not slot or session ~= id or not axis(gas) or not axis(steer)
        or type(brake) ~= "boolean" then return false end
    return action == nil or action == "start" or action == "nitro" or action == true
end

function Rules.inputs(now,last,gas,steer,brake)
    if now-last > 0.35 then return 0,0,true end
    return gas,steer,brake
end

return Rules
