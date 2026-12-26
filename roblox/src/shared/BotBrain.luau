-- Continuous steering and throttle use the same [-1,1] axes as the player.
local Brain = {}

function Brain.new(index)
    return {index = index, circling = 0, stalled = 0, reverse = 0, escape = 0, side = if index == 1 then 1 else -1}
end

function Brain.target(state, playerDistance, rivalDistance, elapsed)
    -- One pursuer and one interceptor. Reconsider a nearby rival after the opening.
    if elapsed < 3 or not rivalDistance then return 1 end
    local bias = if state.index == 1 then 0.65 else 1.15
    if rivalDistance < playerDistance * bias and rivalDistance < 95 then return 2 end
    return 1
end

function Brain.backOut(state)
    state.push = 0
    state.reverse = if state.index == 1 then 1.15 else 1.45
    state.align = 0
    state.circling = 0
    state.stalled = 0
    state.side = -state.side
end

function Brain.engage(state, facing, rivalFacing)
    state.pause = 0
    if facing > 0.72 and math.abs(rivalFacing) < 0.55 then
        state.push = if state.index == 1 then 1.05 else 1.4
        state.reverse, state.align, state.escape = 0, 0, 0
    else
        Brain.backOut(state)
        if facing > 0.7 and rivalFacing > 0.7 then
            state.pause = if state.index == 1 then 0.36 else 0.55
        end
    end
end

function Brain.controls(state, dt, angle, speed, distance)
    if (state.pause or 0) > 0 then
        state.pause -= dt
        return 0, 0, false
    end
    if (state.push or 0) > 0 then
        state.push -= dt
        if state.push > 0 and math.abs(angle) < 0.85 and distance < 22 then
            return 1, math.clamp(angle, -0.35, 0.35), false
        end
        Brain.backOut(state)
    end
    -- A nearby target can sit inside the minimum turning circle. Reverse
    -- while steering towards it, then straighten before accelerating.
    if (state.align or 0) > 0 then
        state.align -= dt
        if math.abs(angle) < 0.18 and distance > 25 then state.align = 0 end
        return -1, math.clamp(angle * (if speed > 3 then 1 else -1), -1, 1), false
    end
    if state.reverse > 0 then
        state.reverse -= dt
        if state.reverse <= 0 then state.escape = 0.65 end
        return -1, state.side * 0.6, false
    end
    if state.escape > 0 then
        state.escape -= dt
        return 1, -state.side, false
    end
    state.stalled = if math.abs(speed) < 4 then state.stalled + dt else 0
    if state.stalled > 0.75 or (distance < 12 and math.abs(speed) < 12) then
        Brain.backOut(state)
        return -1, state.side * 0.6, false
    end

    local error = math.abs(angle)
    state.circling = if error > 0.85 and distance < 55 then state.circling + dt else 0
    if state.circling > 0.9 then
        state.circling = 0
        state.align = 1.9
        return -1, 0, false
    end
    local turn = math.clamp(angle * 1.9, -1, 1)
    local cruise = if state.index == 1 then 73 else 82
    local limit = if error > 1 then 24 elseif error > 0.45 then 40 else cruise
    if error > 1 and speed > 42 then return 0, turn, true end
    return limit / 96, turn, false
end

return Brain
