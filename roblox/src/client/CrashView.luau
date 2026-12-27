local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local tags = game:GetService("CollectionService")
local feedback = require(storage.Shared.Feedback)
local combat = require(storage.Shared.Combat)
local smokeTexture = "rbxasset://textures/particles/smoke_main.dds"
local rgb = Color3.fromRGB
local sources = {
    metal = "rbxasset://sounds/impact_explosion_03.mp3",
    knock = "rbxasset://sounds/action_jump_land.mp3",
    scrub = "rbxasset://sounds/action_falling.ogg",
}

local function sound(parent,name,low,mid,high)
    local s = Instance.new("Sound")
    s.Name, s.SoundId, s.Volume = name,sources[name],0
    s.RollOffMinDistance,s.RollOffMaxDistance = 25,130
    s.RollOffMode = Enum.RollOffMode.InverseTapered
    local eq = Instance.new("EqualizerSoundEffect")
    eq.LowGain,eq.MidGain,eq.HighGain = low,mid,high
    eq.Parent = s
    s.Parent = parent
    return s
end

local function particles(parent,texture,color,startSize,endSize,lifetime)
    local p = Instance.new("ParticleEmitter")
    p.Enabled = false
    p.Texture,p.Color = texture,color
    p.Lifetime = NumberRange.new(lifetime*0.65,lifetime)
    p.Size = NumberSequence.new(startSize,endSize)
    p.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,0.18),NumberSequenceKeypoint.new(0.4,0.42),NumberSequenceKeypoint.new(1,1)})
    p.Rotation = NumberRange.new(0,360)
    p.RotSpeed = NumberRange.new(-55,55)
    p.SpreadAngle = Vector2.new(42,42)
    p.Parent = parent
    return p
end

-- One smoke outlet per damaged vehicle. Clean the stream when a round restarts.
local outlets = {}
local function watch(body)
    if outlets[body] then return end
    local state = {}
    outlets[body] = state
    local function refresh()
        local life = body:GetAttribute("Life") or combat.maxLife
        feedback.hideWreck(body,state,life)
        local low = feedback.smoking(life,combat.maxLife)
        if low and not state.outlet then
            local a = Instance.new("Attachment")
            a.Name,a.Position,a.Parent = "EngineSmoke", Vector3.new(0.7,1,-3.8), body
            local p = particles(a,smokeTexture,ColorSequence.new(rgb(52,54,60),rgb(114,116,121)),1.2,4.7,1.25)
            p.Rate,p.Speed,p.Acceleration = 11,NumberRange.new(3,5),Vector3.new(0,3,0)
            p.VelocityInheritance,p.Enabled = 0.15,true
            state.outlet = a
        elseif not low and state.outlet then
            state.outlet:Destroy()
            state.outlet = nil
        end
    end
    state.connection = body:GetAttributeChangedSignal("Life"):Connect(refresh)
    refresh()
end

tags:GetInstanceAddedSignal("ArenaCar"):Connect(watch)
tags:GetInstanceRemovedSignal("ArenaCar"):Connect(function(body)
    local state = outlets[body]
    if state then
        state.connection:Disconnect()
        feedback.restoreShell(state)
        if state.outlet then state.outlet:Destroy() end
        outlets[body] = nil
    end
end)
for _,body in tags:GetTagged("ArenaCar") do watch(body) end

local function spray(part,count,wood)
    local sparks = {}
    for i=1,count do
        local x,y,z,life = feedback.spark(i)
        local ember = Instance.new("Part")
        ember.Name,ember.Anchored,ember.CastShadow = "Spark",true,false
        ember.CanCollide,ember.CanQuery,ember.CanTouch = false,false,false
        ember.Size,ember.Material = Vector3.new(0.055,0.055,0.32+i%4*0.1),Enum.Material.Neon
        ember.Color,ember.Position,ember.Parent = rgb(255,225,127),part.Position,part
        if wood then
            ember.Size,ember.Material = Vector3.new(0.25,0.52,1.2+i%4*0.6),Enum.Material.Wood
            ember.Color = rgb(200,146,82)
        end
        sparks[i] = {part=ember,v=Vector3.new(x,y,z),life=life,wood=wood}
    end
    return sparks
end

local function moveSparks(item)
    local t = item.age
    local origin = item.part.Position+Vector3.yAxis*0.65
    for i=#item.sparks,1,-1 do
        local spark = item.sparks[i]
        local p = origin+spark.v*t-Vector3.yAxis*(48*t*t)
        if t >= spark.life or p.Y < 0.1 then
            spark.part:Destroy()
            table.remove(item.sparks,i)
        else
            spark.part.CFrame = CFrame.lookAt(p,p+spark.v-Vector3.yAxis*(96*t))
            spark.part.Transparency = (t/spark.life)^2
            if spark.wood then
                spark.part.CFrame *= CFrame.Angles(i+9*t,0,i*5*t)
            else
                spark.part.Color = rgb(255,225-130*t/spark.life,100-80*t/spark.life)
            end
        end
    end
end

local function puff(part,blast)
    if not blast then return nil end
    local smoke = particles(part,smokeTexture,ColorSequence.new(rgb(84,66,60),rgb(61,63,69)),3,10,1.6)
    smoke.Speed = NumberRange.new(4,10)
    smoke:Emit(16)
    local fire = particles(part,smokeTexture,ColorSequence.new(rgb(255,211,107),rgb(251,70,22)),3.5,9,0.45)
    fire.Speed,fire.LightEmission = NumberRange.new(5,12),1
    fire:Emit(12)
    local light = Instance.new("PointLight")
    light.Color,light.Range,light.Brightness,light.Parent = rgb(255,135,42),15,3,part
    return light
end

return function(car)
    local focus = car
    local active = {}
    local skid = sound(car,"scrub",-28,0,4)
    skid.Looped = true
    local shake,age = 0,1
    local sample
    local function remove(i)
        table.remove(active,i).part:Destroy()
    end
    local function reset()
        while #active>0 do remove(#active) end
        skid:Stop()
        skid.Volume,shake,age,sample = 0,0,1,nil
    end

    storage:WaitForChild("CrashCue").OnClientEvent:Connect(function(kind,point,strength)
        local distance = (focus.Position-point).Magnitude
        if distance > 150 then return end
        local count,amount,lifetime = feedback.burst(kind,strength,distance)
        local blast = kind == "wreck"
        if #active >= feedback.limit then remove(1) end
        if sample and blast then sample.blasts += 1 end
        if amount > 0 and (age > 0.08 or amount > shake) then shake,age = amount,0 end
        local part = Instance.new("Part")
        part.Name,part.Anchored,part.Transparency = "ArenaBurst",true,1
        part.CanCollide,part.CanQuery,part.CanTouch = false,false,false
        part.Size,part.Position,part.Parent = Vector3.one*0.2,point,workspace
        local light = puff(part,blast)
        local sparks = spray(part,if kind=="crate" then 9 else count,kind=="crate")
        local hit = sound(part,if blast or strength > 0.48 then "metal" else "knock",
            if blast then 1 else -5,2,if blast then -3 else 4)
        hit.Volume = if blast then 0.32 else 0.08+strength*0.2
        hit.PlaybackSpeed = if blast then 0.93 elseif kind=="roof" then 1.26 else 2.1-strength*0.45
        hit:Play()
        table.insert(active,{part=part,light=light,sparks=sparks,sound=hit,volume=hit.Volume,age=0,lifetime=lifetime})
    end)

    if run:IsStudio() then
        car:GetAttributeChangedSignal("Test"):Connect(function()
            if car:GetAttribute("Test") == "T15  /  FUMAÇA" then
                sample = {time=0,frames=0,blasts=0,peak=0,smoke=false}
            end
        end)
    end
    local function step(dt,sliding,side,subject)
        focus = subject
        age += dt
        local amount = feedback.scrub(sliding,side,car:GetAttribute("PushLoad") or 0)
        if focus ~= car or car:GetAttribute("Result") or car:GetAttribute("Rolling") then amount = 0 end
        skid.Volume += (0.22*amount-skid.Volume)*(1-math.exp(-12*dt))
        if amount > 0 then
            skid.PlaybackSpeed = 1.2 + 0.85*amount
            if not skid.IsPlaying then skid:Play() end
        elseif skid.Volume < 0.003 and skid.IsPlaying then
            skid:Stop()
        end
        if sample and not sample.done then
            sample.time += dt
            sample.frames += 1
            if not sample.smoke then
                local blue = workspace:FindFirstChild("AZUL")
                sample.smoke = blue ~= nil and blue:FindFirstChild("EngineSmoke") ~= nil
            end
        end
        for i=#active,1,-1 do
            local item = active[i]
            item.age += dt
            if item.age >= item.lifetime then
                remove(i)
            else
                if #item.sparks > 0 then moveSparks(item) end
                if item.light then item.light.Brightness = 3*math.max(0,1-item.age/0.25) end
                item.sound.Volume = item.volume * math.clamp((item.lifetime-item.age)*4,0,1)
                if sample and not sample.done and item.sound.IsLoaded then
                    sample.peak = math.max(sample.peak,item.sound.PlaybackLoudness)
                end
            end
        end
        local x,y = feedback.vibration(age,shake)
        return CFrame.new(x,y,0)
    end
    local function report()
        if not sample or sample.frames == 0 then return "T15  /  AGUARDE" end
        if not sample.done then
            local ok = sample.smoke and sample.blasts == 1 and #active == 0 and sample.peak > 0
            sample.done = string.format("T15 %s  %dx  %d FX  %.0f ms  ♪%d",if ok then "OK" else "FALHA",
                sample.blasts,#active,1000*sample.time/sample.frames,math.round(sample.peak))
            print(sample.done,"smoke",sample.smoke)
        end
        return sample.done
    end
    return {reset=reset,step=step,report=report}
end
