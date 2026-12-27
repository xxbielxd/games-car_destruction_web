-- Static display cars have a door pivot. The driving body keeps its arcade colliders.
local Tween = game:GetService("TweenService")
local h = require(game.ReplicatedStorage.Shared.Harbor)
local vehicle = require(script.Parent.Vehicle)
local simulate = require(game.ReplicatedStorage.Shared.Simulate)
local trial = require(script.Parent.QuayTrial)
local routes = trial.routes(h)
local at,rot,rgb = CFrame.new,CFrame.Angles,Color3.fromRGB
local Pool = {}
Pool.__index = Pool

local function pivot(car,color)
    local hinge = at(-3.22,-0.35,-1.84)
    local door = Instance.new("Part")
    door.Name,door.Size,door.Color = "Porta",Vector3.new(0.18,1.35,3.55),color
    door.CFrame = car.CFrame*hinge*at(0,0.68,1.78)
    door.CanCollide,door.CanTouch,door.CanQuery,door.Massless = false,false,false,true
    door.Parent = car
    local joint = Instance.new("Motor6D")
    joint.Name,joint.Part0,joint.Part1 = "Dobradiça",car,door
    joint.C0,joint.C1,joint.Parent = hinge,at(0,-0.68,-1.78),car
    local function trim(size,offset,paint)
        local p=Instance.new("Part")
        p.CanCollide,p.CanTouch,p.CanQuery,p.Massless=false,false,false,true
        p.Size,p.Color,p.CFrame,p.Parent = size,paint,door.CFrame*offset,door
        local weld=Instance.new("WeldConstraint")
        weld.Part0,weld.Part1,weld.Parent = door,p,p
    end
    trim(Vector3.new(0.13,1.4,3.35),at(0.25,1.36,0)*rot(0,0,-0.29),rgb(32,57,68))
    trim(Vector3.new(0.18,0.16,0.62),at(-0.13,0.29,1.1),rgb(232,228,209))
    return joint,hinge
end

function Pool.new(prompt,action)
    local self=setmetatable({bays={}},Pool)
    local colors={rgb(255,78,21),rgb(24,177,166),rgb(244,171,39)}
    for i,x in h.bays do
        local frame = at(h.origin+x,1.24,-22)*rot(0,math.pi,0)
        local car=vehicle.create("Box"..i,colors[i],frame)
        if game:GetService("RunService"):IsStudio() then
            task.delay(1,function()
                local wheels=0
                for _,part in car:GetChildren() do
                    if part:IsA("Part") and part.Shape==Enum.PartType.Cylinder then
                        assert((part.Position-car.Position).Magnitude<6,"T16 roda deslocada")
                        wheels+=1
                    end
                end
                assert(wheels==8 and (car.RoofCollider.Position-car.Position).Magnitude<2,"T16 cabine")
            end)
        end
        local door,closed=pivot(car,colors[i])
        local bay={display=car,door=door,closed=closed,index=i,color=colors[i]}
        bay.prompt=prompt(car,"Entrar no carro","Oficina 0"..i,function(p) action(p,"Drive",i) end)
        self.bays[i]=bay
    end
    return self
end

function Pool:release(d)
    local bay=d.bay
    if not bay then return end
    d.car.CollisionGroup,d.car.RoofCollider.CollisionGroup="Default","Default"
    if d.tween then d.tween:Cancel() end
    bay.door.C0,bay.prompt.Enabled,bay.user = bay.closed,true,nil
    d.tween,d.bay,d.lap=nil,nil,nil
    d.car:SetAttribute("Bay",nil)
    d.car:SetAttribute("Lap",nil)
end

local function tween(obj,seconds,params)
    local t=Tween:Create(obj,TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),params)
    t:Play()
    return t
end

local function resetDrive(d)
    local car=d.car
    local x,z=h.start(d.bay.index)
    car.CFrame=at(h.origin+x,1.24,z)
    car.AssemblyLinearVelocity,car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
    d.wheel,d.gas,d.steer,d.brake,d.last,d.lap=0,0,0,false,-1,nil
    car:SetAttribute("Lap",nil)
end

function Pool:transition(d,leaving,onFoot)
    local bay,root,hum = d.bay,d.root,d.hum
    local car=d.car
    local mode=if leaving then "Out" else "In"
    d.mode=mode
    car:SetAttribute("Bay",bay.index)
    car:SetAttribute("Hub",mode)
    if leaving then
        car.Anchored,car.CanCollide,car.RoofCollider.CanCollide=true,false,false
        car:RemoveTag("ArenaCar")
        car.CFrame=at(h.origin,-42,0)
    end
    local base=bay.display.CFrame
    local stand=base*at(-5.7,hum.HipHeight+root.Size.Y/2-1.05,0.82)*rot(0,-math.pi/2,0)
    if hum.RigType==Enum.HumanoidRigType.R6 then stand=stand+Vector3.yAxis*2 end
    local lean=base*at(-3.95,1.07,1.02)*rot(-0.29,-0.62,-0.09)
    local seat=base*at(-1.1,-0.15,0.62)*rot(-0.12,0,0)
    root.Anchored,hum.AutoRotate=true,false
    hum.Sit=leaving
    root.CFrame=if leaving then seat else stand
    local function valid()
        return d.mode==mode and d.bay==bay and d.root==root and root.Parent and hum.Health>0
    end
    task.spawn(function()
        d.tween=tween(bay.door,0.32,{C0=bay.closed*rot(0,-1.32,0)})
        task.wait(0.27)
        if not valid() then return end
        d.tween=tween(root,0.34,{CFrame=lean})
        task.wait(0.34)
        if not valid() then return end
        hum.Sit=not leaving
        d.tween=tween(root,0.38,{CFrame=if leaving then stand else seat})
        task.wait(0.4)
        if not valid() then return end
        d.tween=tween(bay.door,0.33,{C0=bay.closed})
        task.wait(0.35)
        if not valid() then return end
        if leaving then
            self:release(d)
            onFoot(d,stand)
        else
            root.CFrame=at(h.origin,-36,0)
            hum.Sit=false
            resetDrive(d)
            car.CollisionGroup,car.RoofCollider.CollisionGroup="CaisCar","CaisCar"
            car.Anchored,car.CanCollide,car.RoofCollider.CanCollide=false,true,true
            car:SetNetworkOwner(nil)
            d.player.ReplicationFocus=car
            vehicle.color(car,false,bay.color)
            car:SetAttribute("Life",200)
            car:AddTag("ArenaCar")
            d.mode="Drive"
            car:SetAttribute("Hub","Drive")
        end
    end)
end

function Pool:enter(d,index)
    for i,bay in self.bays do
        if (not index or index==i) and not bay.user then
            bay.user,d.bay,bay.prompt.Enabled=d,bay,false
            self:transition(d,false)
            return true
        end
    end
    return false
end

function Pool:input(d,now,gas,steer,brake,reset)
    if reset==true then
        if now-(d.reset or -2)>1 then resetDrive(d) d.reset=now end
        return
    end
    if reset or now-d.last<0.01 or not h.controls(0,gas,steer,brake) then return end
    d.last,d.gas,d.steer,d.brake=now,gas,steer,brake
    if gas~=0 or steer~=0 or brake then
        d.lap=nil
        d.car:SetAttribute("Lap",nil)
    end
end

function Pool:lap(d,now)
    resetDrive(d)
    d.lap={start=now,z=d.car.Position.Z}
    d.car:SetAttribute("Lap","T16   /   RETA")
end

function Pool:cross(d,now,walker,index,results)
    resetDrive(d)
    index=index or 1
    local route=routes[index]
    local start=Vector3.new(h.origin+route.x,1.24,route.z)
    d.car.CFrame=CFrame.lookAt(start,start+Vector3.new(route.dx,0,route.dz))
    d.lap={start=now,index=index,results=results or {},walker=walker}
    d.car:SetAttribute("Lap","T19   /   "..route.name)
end

local function crossing(self,d,now)
    local lap,car=d.lap,d.car
    local route,p=routes[lap.index],car.Position
    local state,distance=trial.step(route,lap,now-lap.start,p.X-h.origin,p.Z,car.AssemblyLinearVelocity.Magnitude)
    local walker=lap.walker
    if walker and lap.index==1 then
        if not walker.root.Parent or not walker.hum.Parent then
            state="fail"
        else
            local pos=walker.root.Position
            walker.peak=math.max(walker.peak or 0,(pos-walker.origin).Magnitude)
            if math.abs(p.X-pos.X)<4 and math.abs(p.Z-pos.Z)<3 then walker.crossed=true end
            if state=="pass" and not trial.walkerOk(walker.peak,walker.hum.Health,walker.life,walker.crossed) then
                state="fail"
            end
        end
    end
    if state=="gas" then return 1,0,false end
    if state=="brake" then return 0,0,true end
    local torso=d.root.Parent.Torso
    if state=="fail" or car:CanCollideWith(torso) or car.RoofCollider:CanCollideWith(torso) then
        car:SetAttribute("Lap",string.format("T19 FALHA  /  %s  %.1f",route.name,distance))
        d.lap=nil
    else
        table.insert(lap.results,string.format("%.1f",distance))
        if lap.index<#routes then
            self:cross(d,now,walker,lap.index+1,lap.results)
        else
            local suffix=if walker then string.format("  /  PÉ %.2f",walker.peak) else ""
            car:SetAttribute("Lap","T19 OK  /  "..table.concat(lap.results," · ")..suffix)
            d.lap=nil
        end
    end
    return 0,0,true
end

function Pool:step(d,now,dt)
    local car=d.car
    local p=car.Position
    if not h.inBounds(p.X-h.origin,p.Z) or p.Y < -3 or p.Y>8 then resetDrive(d) end
    local g,s,b=h.controls(now-d.last,d.gas,d.steer,d.brake)
    if d.lap and d.lap.index then
        g,s,b=crossing(self,d,now)
    elseif d.lap then
        local age=now-d.lap.start
        g,s,b=h.lap(age)
        if age>3 then
            local travel=d.lap.z-car.Position.Z
            local ok=travel>65 and travel<86 and car.AssemblyLinearVelocity.Magnitude<1
            car:SetAttribute("Lap",string.format("T16 %s  /  %.1f STUDS",if ok then "OK" else "FALHA",travel))
            d.lap=nil
        end
    end
    d.wheel=simulate(car,d.wheel,g,s,b,dt)
end

return Pool
