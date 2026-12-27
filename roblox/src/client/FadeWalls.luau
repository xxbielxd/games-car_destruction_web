-- Fade obstructions in the active area, never the other arena or other players.
return function(previous, parts, track)
    local current = {}
    for _, part in parts do
        if track and part.Parent == track and (part.CanCollide or part:GetAttribute("Fade")) then
            current[part] = previous[part] or part.LocalTransparencyModifier
            part.LocalTransparencyModifier = math.max(current[part], 0.87)
            if part.Name and part.Name:match("^Caixa") then
                for _,child in part:GetChildren() do
                    if child:IsA("BasePart") then
                        current[child] = previous[child] or child.LocalTransparencyModifier
                        child.LocalTransparencyModifier = math.max(current[child],0.87)
                    end
                end
            end
        end
    end
    for part, original in previous do
        if not current[part] and part.Parent then
            part.LocalTransparencyModifier = original
        end
    end
    return current
end
