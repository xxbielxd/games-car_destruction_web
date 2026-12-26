-- Render from each replicated chassis. No tyre particles or marks on the server.
local tags = game:GetService("CollectionService")
local shared = game:GetService("ReplicatedStorage").Shared
local yard = require(shared.Yard)
local drive = require(shared.Drive)
local feedback = require(shared.Feedback)

local function wheel(body,side)
    local function anchor(x)
        local point = Instance.new("Attachment")
        point.Name,point.Parent = "Pneu",body
        point.Position = Vector3.new(side*2.86+x,-1.2,3.5)
        return point
    end
    local left,right,center = anchor(-0.36),anchor(0.36),anchor(0)
    local line = Instance.new("Trail")
    line.Name,line.Enabled = "MarcaPneu",false
    line.Attachment0,line.Attachment1 = left,right
    line.Color = ColorSequence.new(Color3.fromRGB(7,8,10))
    line.Lifetime,line.MinLength = 2.4,0.12
    line.Transparency = NumberSequence.new(0.14,1)
    line.Parent = body

    local dust = Instance.new("ParticleEmitter")
    dust.Name,dust.Enabled = "Poeira",false
    dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
    dust.Color = ColorSequence.new(Color3.fromRGB(174,152,126),Color3.fromRGB(144,136,126))
    dust.Size = NumberSequence.new(0.65,3.1)
    dust.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,0.52),NumberSequenceKeypoint.new(0.42,0.74),NumberSequenceKeypoint.new(1,1)})
    dust.EmissionDirection,dust.SpreadAngle = Enum.NormalId.Back,Vector2.new(18,32)
    dust.Rotation,dust.RotSpeed = NumberRange.new(0,360),NumberRange.new(-65,65)
    dust.Lifetime,dust.Speed = NumberRange.new(0.35,0.58),NumberRange.new(3,6)
    dust.Acceleration,dust.VelocityInheritance,dust.Drag = Vector3.new(0,6,0),0.12,1.4
    dust.Parent = center
    return {left=left,right=right,center=center,line=line,dust=dust,offset=center.Position}
end

local function press(frame,anchor,offset)
    local point = frame:PointToWorldSpace(offset)
    anchor.Position = frame:PointToObjectSpace(Vector3.new(point.X,yard.ground(point)+0.045,point.Z))
end

local function update(tyre,frame,sliding,lateral,reset)
    local rate = 0
    if sliding then
        local p = frame:PointToWorldSpace(tyre.offset)
        local floor = yard.ground(p)
        rate = feedback.dust(true,lateral,p.Y-floor)
        if rate>0 then
            press(frame,tyre.left,tyre.offset-Vector3.xAxis*0.36)
            press(frame,tyre.right,tyre.offset+Vector3.xAxis*0.36)
            tyre.center.Position = frame:PointToObjectSpace(Vector3.new(p.X,floor+0.32,p.Z))
        end
    end
    local dust,line = tyre.dust,tyre.line
    if rate>0 and rate~=dust.Rate then dust.Rate = rate end
    if dust.Enabled ~= (rate>0) then dust.Enabled,line.Enabled = rate>0,rate>0 end
    if reset then
        dust:Clear()
        line:Clear()
    end
    return dust.Enabled and line.Enabled
end

return function(car)
    local cars = {}
    local function add(body)
        if not cars[body] then cars[body] = {wheel(body,-1),wheel(body,1)} end
    end
    tags:GetInstanceAddedSignal("ArenaCar"):Connect(add)
    tags:GetInstanceRemovedSignal("ArenaCar"):Connect(function(body)
        if not cars[body] then return end
        for _,tyre in cars[body] do
            tyre.line:Destroy()
            tyre.left:Destroy()
            tyre.right:Destroy()
            tyre.center:Destroy()
        end
        cars[body] = nil
    end)
    for _,body in tags:GetTagged("ArenaCar") do add(body) end
    return function(reset)
        local own = 0
        for body,tyres in cars do
            local frame,v = body.CFrame,body.AssemblyLinearVelocity
            local side = v:Dot(frame.RightVector)
            local sliding = not reset and drive.sliding(v:Dot(frame.LookVector),side)
                and not body.Anchored and (body:GetAttribute("Life") or 0)>0
                and not body:GetAttribute("Rolling") and yard.grounded(body)
            for _,tyre in tyres do
                if update(tyre,frame,sliding,side,reset) and body==car then own += 1 end
            end
        end
        return own
    end
end
