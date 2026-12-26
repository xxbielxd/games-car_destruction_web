-- Only fade solid circuit pieces on the local camera's sight lines.
return function(previous, parts, track)
    local current = {}
    for _, part in parts do
        if track and part.Parent == track and (part.CanCollide or (part.GetAttribute and part:GetAttribute("Fade"))) then
            current[part] = previous[part] or part.LocalTransparencyModifier
            part.LocalTransparencyModifier = math.max(current[part], 0.87)
        end
    end
    for part, original in previous do
        if not current[part] and part.Parent then
            part.LocalTransparencyModifier = original
        end
    end
    return current
end
