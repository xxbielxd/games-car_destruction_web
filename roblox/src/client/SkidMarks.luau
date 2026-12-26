-- Local, short-lived tire marks. Keep the attachments just above the flat test track.
return function(car)
    local trails = {}
    for _, side in {-1,1} do
        local function anchor(offset)
            local attachment = Instance.new("Attachment")
            attachment.Position = Vector3.new(side*2.86 + offset, -1.13, 3.5)
            attachment.Parent = car
            return attachment
        end
        local trail = Instance.new("Trail")
        trail.Enabled = false
        trail.Attachment0 = anchor(-0.36)
        trail.Attachment1 = anchor(0.36)
        trail.Color = ColorSequence.new(Color3.fromRGB(7,8,10))
        trail.Lifetime = 2.4
        trail.MinLength = 0.12
        trail.Transparency = NumberSequence.new(0.14, 1)
        trail.Parent = car
        table.insert(trails, trail)
    end
    return function(sliding, reset)
        for _, trail in trails do
            trail.Enabled = sliding
            if reset then trail:Clear() end
        end
    end
end
