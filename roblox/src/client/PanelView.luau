-- Cosmetic damage is rendered from authoritative panel stages. No loose
-- part participates in contact, ray casts or network simulation.
local tags = game:GetService("CollectionService")
local run = game:GetService("RunService")
local panels = require(game.ReplicatedStorage.Shared.PanelDamage)
local bindings, animating, fragments = {}, {}, {}
local dark = Color3.fromRGB(40,35,35)

local function removeFragment(index)
    local item = table.remove(fragments,index)
    item.part:Destroy()
end

local function clear(joint)
    for i=#fragments,1,-1 do
        if not joint or fragments[i].joint == joint then removeFragment(i) end
    end
end

local function shed(joint,trim,normal)
    if #fragments >= 12 then removeFragment(1) end
    local part = Instance.new("Part")
    part.Name = "LooseTrim"
    part.Anchored = true
    part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false,false,false,false
    part.Size,part.Color,part.Material = trim.Size,trim.Color,trim.Material
    part.CFrame = trim.CFrame
    local velocity = trim.AssemblyLinearVelocity * 0.35 + normal*11 + Vector3.yAxis*9
    part.Parent = workspace
    table.insert(fragments,{part=part,joint=joint,velocity=velocity,age=0,spin=8})
end

local function apply(joint, state, initial)
    local root = joint.Part1
    if not root or not joint.Parent then return end
    local stage = joint:GetAttribute("Stage") or 0
    local x,z,twist = panels.direction(root.Name)
    local normal = Vector3.new(x,0,z)
    local depth,angle,shade = panels.pose(stage)
    local offset = CFrame.new(-normal*depth + Vector3.yAxis*(depth*0.22))
        * CFrame.Angles(z*angle,twist*angle*0.65,-x*angle)
    state.paint = joint.Parent:GetAttribute("PaintColor") or state.paint or root.Color
    root.Color = state.paint:Lerp(dark,shade)
    local lamp = root:FindFirstChild("Lamp")
    if lamp then
        state.light = state.light or lamp.Color
        lamp.Color = if stage >= 2 then dark else state.light
        lamp.Material = if stage >= 2 then Enum.Material.SmoothPlastic else Enum.Material.Neon
        lamp.LocalTransparencyModifier = if stage == 3 then 1 else 0
    end
    local trim = root:FindFirstChild("Trim")
    if trim then
        if not initial and stage == 3 and state.stage ~= 3 then
            shed(joint,trim,root.CFrame:VectorToWorldSpace(normal))
        end
        trim.LocalTransparencyModifier = if stage == 3 then 1 else 0
    end
    if stage == 0 then clear(joint) end
    state.stage = stage
    if initial or stage == 0 then
        joint.Transform = offset
        animating[joint] = nil
    else
        animating[joint] = {from=joint.Transform,to=offset,age=0}
    end
end

local function bind(joint)
    if bindings[joint] then return end
    local state = {}
    bindings[joint] = state
    state.stageConnection = joint:GetAttributeChangedSignal("Stage"):Connect(function()
        apply(joint,state,false)
    end)
    state.partConnection = joint:GetPropertyChangedSignal("Part1"):Connect(function()
        apply(joint,state,true)
    end)
    apply(joint,state,true)
end

tags:GetInstanceAddedSignal("ArenaPanel"):Connect(bind)
tags:GetInstanceRemovedSignal("ArenaPanel"):Connect(function(joint)
    local state = bindings[joint]
    if not state then return end
    state.stageConnection:Disconnect()
    state.partConnection:Disconnect()
    bindings[joint], animating[joint] = nil, nil
    clear(joint)
end)
for _, joint in tags:GetTagged("ArenaPanel") do bind(joint) end

run.PreSimulation:Connect(function(dt)
    for joint,tween in animating do
        tween.age += dt
        local t = math.min(1,tween.age/0.14)
        joint.Transform = tween.from:Lerp(tween.to,1-(1-t)^3)
        if t == 1 then animating[joint] = nil end
    end
    for i=#fragments,1,-1 do
        local item = fragments[i]
        item.age += dt
        if item.age >= 1.65 then
            removeFragment(i)
            continue
        end
        local part = item.part
        local velocity = item.velocity
        local gravity = Vector3.yAxis*workspace.Gravity
        local pos = part.Position + velocity*dt - gravity*(dt*dt*0.5)
        velocity -= gravity*dt
        local rotation = part.CFrame.Rotation * CFrame.Angles(item.spin*dt,item.spin*dt*0.7,0)
        local half = part.Size*0.5
        local floor = math.abs(rotation.RightVector.Y)*half.X + math.abs(rotation.UpVector.Y)*half.Y
            + math.abs(rotation.LookVector.Y)*half.Z
        if pos.Y < floor then
            pos = Vector3.new(pos.X,floor,pos.Z)
            velocity = velocity * Vector3.new(0.68,-0.28,0.68)
            item.spin *= 0.6
        end
        item.velocity = velocity
        part.CFrame = rotation + pos
        part.Transparency = math.clamp((item.age-1.1)/0.55,0,1)
    end
end)

return clear
