-- Codes use the driver's left/right. F/B first = bumper, L/R first = door.
local PanelDamage = {}
PanelDamage.codes = table.freeze({"FL","FC","FR","BL","BC","BR","LF","LB","RF","RB"})

function PanelDamage.locate(zone, right, offset)
    if zone == "side" then
        local side = if right < 0 then "L" else "R"
        return side .. (if offset < -0.01 then "B" else "F")
    end
    local endCode = if zone == "front" then "F" else "B"
    return endCode .. (if offset < -1/3 then "L" elseif offset > 1/3 then "R" else "C")
end

function PanelDamage.stage(loss)
    return if loss >= 26 then 3 elseif loss >= 12 then 2 elseif loss >= 2 then 1 else 0
end

-- Local outward normal of the panel, followed by its twist direction.
function PanelDamage.direction(code)
    local first = code:sub(1,1)
    if first == "L" or first == "R" then
        return if first == "L" then -1 else 1, 0, if code:sub(2) == "F" then -1 else 1
    end
    return 0, if first == "F" then -1 else 1, if code:sub(2) == "L" then -1 else 1
end

local poses = {
    [0] = {depth=0, fold=0, shade=0},
    [1] = {depth=0.08, fold=3, shade=0.16},
    [2] = {depth=0.32, fold=10, shade=0.36},
    [3] = {depth=0.57, fold=18, shade=0.56},
}

function PanelDamage.pose(stage)
    local p = poses[stage]
    return p.depth, math.rad(p.fold), p.shade
end

-- Structural wear is local and uses damage already paid after armor.
-- Limit a single contact so a pristine part cannot break off in one hit.
function PanelDamage.add(stats, code, damage)
    if damage <= 0 then return nil end
    stats.wear = stats.wear or {}
    local before = stats.wear[code] or 0
    local after = math.min(26,before + math.min(12,damage))
    stats.wear[code] = after
    if PanelDamage.stage(after) == PanelDamage.stage(before) then return nil end
    return PanelDamage.stage(after)
end

return PanelDamage
