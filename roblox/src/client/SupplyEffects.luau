-- Outline the bumpers, not the transparent chassis. Attachments and beams
-- follow the vehicle without introducing colliders or changing its mass.
local FX = {}
FX.corners = {{-2.85,-5.8},{2.85,-5.8},{3.65,-4.95},{3.65,4.95},
    {2.85,5.8},{-2.85,5.8},{-3.65,4.95},{-3.65,-4.95}}

function FX.apply(guard,trails,points,ticks)
    for _,beam in guard do beam.Enabled = (points or 0)>0 end
    local active = (ticks or 0)>0
    for _,trail in trails do
        if trail.Enabled and not active then trail:Clear() end
        trail.Enabled = active
    end
end

function FX.guard(car,color,parts)
    local anchors,beams = {},{}
    for i,pos in FX.corners do
        local anchor = Instance.new("Attachment")
        anchor.Position = Vector3.new(pos[1],-0.25,pos[2])
        anchor.Name,anchor.Parent = "Escudo"..i,car
        anchors[i] = anchor
        table.insert(parts,anchor)
    end
    for i,a in anchors do
        local beam = Instance.new("Beam")
        beam.Name,beam.Color = "Blindagem",ColorSequence.new(color)
        beam.LightEmission,beam.LightInfluence = 0.65,0
        beam.Attachment0,beam.Attachment1 = a,anchors[i%#anchors+1]
        beam.FaceCamera,beam.Segments = true,1
        beam.Width0,beam.Width1 = 0.24,0.24
        beam.Transparency = NumberSequence.new(0.04)
        beam.Enabled,beam.Parent = false,car
        table.insert(parts,beam)
        beams[i] = beam
    end
    return beams
end

return FX
