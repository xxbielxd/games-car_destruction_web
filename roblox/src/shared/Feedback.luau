local Feedback = {limit=8}

-- Called by every health publication, including simultaneous eliminations.
function Feedback.eliminated(stats)
    if stats.life > 0 or stats.destroyed then return false end
    stats.destroyed = true
    return true
end

function Feedback.smoking(life,maximum)
    return life > 0 and life <= maximum*0.3
end

function Feedback.warning(life,maximum,slot,hidden)
    if hidden or slot == 0 or not Feedback.smoking(life,maximum) then return nil end
    return string.format("VIDA CRÍTICA   /   %d HP",life)
end

-- Per rear tyre. Do not draw across a gap when the chassis clears a crest.
function Feedback.dust(sliding,side,gap)
    if not sliding or math.abs(gap)>0.38 then return 0 end
    return math.round(8 + 24*math.clamp((math.abs(side)-5)/27,0,1))
end

-- The club can detach the observer before Life changes back to full.
function Feedback.restoreShell(state)
    if not state.hidden then return end
    for part,original in state.hidden do part.Transparency = original end
    state.hidden = nil
end

-- The player's root stays replicated for the HUD and the next round. Hide
-- the shell under the explosion, preserving the panel-specific local trim.
function Feedback.hideWreck(body,state,life)
    if life == 0 and not state.hidden then
        state.hidden = {}
        for _,part in body:GetDescendants() do
            if part:IsA("BasePart") and part.Transparency < 1 then
                state.hidden[part] = part.Transparency
                part.Transparency = 1
            end
        end
    elseif life > 0 then
        Feedback.restoreShell(state)
    end
end

function Feedback.burst(kind, strength, distance)
    local power = math.clamp(strength,0,1)
    local blast = kind == "wreck"
    local sparks = if blast then 24 else math.round(15*math.max(0,power-0.22))
    local proximity = math.clamp(1-distance/42,0,1)
    local shake = (if blast then 0.18 else 0.13*power^2) * proximity
    return sparks, shake, if blast then 1.8 else 0.7
end

function Feedback.spark(index)
    local angle = index*2.399963
    local speed = 12 + (index*7)%13
    local rise = 11 + (index*5)%12
    return math.cos(angle)*speed,rise,math.sin(angle)*speed,0.24 + (index%5)*0.04
end

function Feedback.vibration(age, amount)
    if age >= 0.32 then return 0,0 end
    local wave = amount * (1 - age/0.32)^3
    return math.sin(age*76)*wave, math.sin(age*52)*wave*0.7
end

function Feedback.scrub(sliding,side,load)
    local drift = if sliding then math.clamp(math.abs(side)/32,0.15,1) else 0
    return math.max(drift,math.clamp(load,0,1)*0.62)
end

return Feedback
