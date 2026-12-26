-- Server timestamps only. An absent round is the grid or an isolated Studio probe.
local Round = {countdown = 3, duration = 180, results = 8}

function Round.new(now)
    local start = now + Round.countdown
    return {start=start, deadline=start+Round.duration}
end

function Round.clock(round, now)
    if round.returnAt then
        if now >= round.returnAt then return "reset",0 end
        return "result",math.ceil(round.returnAt-now)
    end
    if now < round.start then return "countdown",math.ceil(round.start-now) end
    return "live",math.max(0,math.ceil(round.deadline-now))
end

function Round.time(seconds)
    return string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
end

-- The order is stable for the HUD. An index never decides a tied game.
function Round.standings(entries,winner)
    local order = table.create(#entries)
    for i = 1,#entries do order[i] = i end
    table.sort(order,function(i,j)
        if i == winner or j == winner then return i == winner and i ~= j end
        local a,b = entries[i],entries[j]
        if a.life ~= b.life then return a.life > b.life end
        if a.kills ~= b.kills then return a.kills > b.kills end
        return i < j
    end)
    return order
end

-- Resolve once after the entire contact/pressure/landing step. Zero is a draw.
function Round.decide(entries,expired)
    local alive,last = 0,0
    for i,stats in entries do
        if stats.life > 0 then alive,last = alive+1,i end
    end
    if alive == 0 then return 0,"none" end
    if alive == 1 then return last,"survivor" end
    if not expired then return nil end
    local order = Round.standings(entries)
    local first,second = entries[order[1]],entries[order[2]]
    if first.life ~= second.life then return order[1],"life" end
    if first.kills ~= second.kills then return order[1],"kills" end
    return 0,"tie"
end

function Round.recover(round,now,life)
    return life > 0 and (not round or (not round.returnAt and now >= round.start and now < round.deadline))
end

return Round
