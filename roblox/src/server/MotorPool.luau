-- The same chassis serves one owner on foot, on the street and in combat.
local Tween = game:GetService("TweenService")
local h = require(game.ReplicatedStorage.Shared.Harbor)
local vehicle = require(script.Parent.Vehicle)
local simulate = require(game.ReplicatedStorage.Shared.Simulate)
local trial = require(script.Parent.QuayTrial)
local routes = trial.routes(h)
local tour=require(script.Parent.CityTour)
local at,rot,rgb = CFrame.new,CFrame.Angles,Color3.fromRGB
local Pool = {}
Pool.__index = Pool

local Parking=require(script.Parent.Parking)
local v=Vector3.new
local colors={rgb(255,86,25),rgb(12,178,163)}

local function trim(parent,name,size,offset,paint)
    local p=Instance.new("Part")
    p.Name,p.Size,p.Color=name,size,paint
    p.Material=Enum.Material.SmoothPlastic
    p.Massless,p.CanCollide,p.CanQuery,p.CanTouch=true,false,false,false
    p.CFrame=parent.CFrame*offset
    local weld=Instance.new("WeldConstraint")
    weld.Part0,weld.Part1,weld.Parent=parent,p,p
    p.Parent=parent
end

local function style(car,index)
    vehicle.color(car,false,colors[index])
    if index==2 then
        -- Taller estate body, tailgate and luggage rails on the shared driving chassis.
        trim(car,"Touring",v(5.2,1.68,5.94),at(0,1.85,1.45),rgb(25,54,69))
        trim(car,"Touring",v(5.4,0.34,6.3),at(0,2.79,1.38),colors[index])
        trim(car,"Touring",v(5.5,0.65,0.45),at(0,1.39,4.72),colors[index])
        for _,s in {-1,1} do
            trim(car,"Touring",v(0.28,0.32,5.4),at(s*2.1,3.1,1.4),rgb(32,39,54))
            trim(car,"Touring",v(0.36,1.85,0.42),at(s*2.5,1.92,4.25),colors[index])
        end
    end
end

local function pivot(car,index,side)
    local hinge=at(side*3.22,-0.35,-1.84)
    local door=Instance.new("Part")
    door.Name,door.Size,door.Color="Porta",v(0.18,1.35,3.55),colors[index]
    door.CFrame=car.CFrame*hinge*at(0,0.68,1.78)
    door.Massless,door.CanCollide,door.CanQuery,door.CanTouch=true,false,false,false
    door.Parent=car
    local joint=Instance.new("Motor6D")
    joint.Name,joint.Part0,joint.Part1="Dobradiça",car,door
    joint.C0,joint.C1,joint.Parent=hinge,at(0,-0.68,-1.78),door
    trim(door,"Vidro",v(0.13,1.4,3.35),at(-side*0.25,1.36,0)*rot(0,0,side*0.29),rgb(32,57,68))
    trim(door,"Puxador",v(0.18,0.16,0.62),at(side*0.13,0.29,1.1),rgb(232,228,209))
    return joint,hinge
end

function Pool.new(prompt,action,tell)
    local self=setmetatable({lot=Parking.new(h.spots),tell=tell,prompt=prompt,action=action},Pool)
    for i,x in h.bays do
        local frame=at(h.origin+x,1.31,-188)*rot(0,math.pi,0)
        local car=vehicle.create("Box"..i,colors[i],frame)
        style(car,i)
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
        prompt(car,"Retirar no estacionamento",h.models[i],function(p) action(p,"Drive",i) end)
    end
    return self
end

local function stop(car)
    car.Anchored=true
    car.AssemblyLinearVelocity,car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
end

local function clearMotion(d)
    d.wheel,d.gas,d.steer,d.brake,d.last,d.lap=0,0,0,false,-1,nil
    d.car:SetAttribute("Tour",nil)
    d.car:SetAttribute("Lap",nil)
end

function Pool:release(d)
    local car=d.car
    if not d.urban then return end
    d.urban=nil
    if d.tween then d.tween:Cancel() d.tween=nil end
    if d.prompt then d.prompt:Destroy() d.prompt=nil end
    for _,part in car:GetChildren() do
        if part.Name=="Touring" or part.Name=="Porta" then part:Destroy() end
    end
    car.CollisionGroup,car.RoofCollider.CollisionGroup="Default","Default"
    car:SetAttribute("Urban",nil)
    car:SetAttribute("Bay",nil)
    clearMotion(d)
end

local function frameFor(spot)
    local p=v(h.origin+spot.x,1.26,spot.z)
    return CFrame.lookAt(p,p+v(0,0,spot.dir))
end

-- Default queries see both CaisPilot and CaisCar, including non-colliding limbs.
local function empty(frame,size,ignore)
    local query=OverlapParams.new()
    query.FilterDescendantsInstances=ignore
    query.MaxParts=1
    return #workspace:GetPartBoundsInBox(frame,size,query)==0
end

local function freeCar(d,frame)
    return empty(frame*at(0,2.15,0),v(12.8,6.4,15),{d.car})
end

function Pool:parkInLot(d)
    local owner=d.player.UserId
    local function clear(spot) return freeCar(d,frameFor(spot)) end
    local ticket=self.lot:reserve(owner,time(),clear)
    if not ticket then return false end
    local car=d.car
    local placed=self.lot:place(owner,ticket,time(),clear,function(spot)
        stop(car)
        car.CFrame=frameFor(spot)
        car.CanCollide,car.RoofCollider.CanCollide=true,true
        car.CollisionGroup,car.RoofCollider.CollisionGroup="CaisCar","CaisCar"
        car:SetAttribute("Bay",spot.id)
        clearMotion(d)
    end)
    if placed and d.mode=="Drive" then
        car.Anchored=false
        car:SetNetworkOwner(nil)
    end
    return placed
end

local function doorSide(d)
    local base=d.car.CFrame
    local function clear(side)
        local f=base*at(5.85*side,1.9,0.45)
        return h.inBounds(f.X-h.origin,f.Z) and f.Y>2 and f.Y<4.5
            and empty(f,v(4.6,5.6,4.6),{d.car,d.root.Parent})
    end
    return h.exitSide(clear(-1),clear(1))
end

-- Run once in Studio before spawning any characters. Use the real physics queries.
function Pool:checkLayout()
    local car=Instance.new("Part")
    car.Anchored,car.Size,car.CollisionGroup=true,v(6.6,2.4,11),"CaisCar"
    local test={car=car,root={Parent=car}}
    local obstacles={}
    local function block(frame,size,group)
        local p=Instance.new("Part")
        p.Anchored,p.Size,p.CFrame,p.CollisionGroup=true,size,frame,group
        p.CanCollide=group~="CaisPilot"
        p.Parent=workspace
        table.insert(obstacles,p)
        return p
    end
    local ok,err=pcall(function()
        local first=frameFor(h.spots[1])
        car.CFrame,car.Parent=first,workspace
        for _,spot in h.spots do assert(freeCar(test,frameFor(spot)),spot.id) end
        assert(doorSide(test)==-1,"porta livre")
        local left=block(first*at(-5,2,0),v(2,4,2),"CaisPilot")
        assert(not freeCar(test,first) and doorSide(test)==1,"pedestre")
        local right=block(first*at(5,2,0),v(2,4,2),"Default")
        assert(not doorSide(test),"portas bloqueadas")
        left:Destroy()
        right:Destroy()
        local other=block(first*at(10,0,0)*rot(0,math.pi/2,0),car.Size,"CaisCar")
        assert(not freeCar(test,first),"saída parcial")
        other.CFrame=first*at(15,0,0)
        assert(freeCar(test,first),"saída completa")
        other:Destroy()
        for i=2,#h.spots do block(frameFor(h.spots[i]),car.Size,"CaisCar") end
        local function free(spot) return freeCar(test,frameFor(spot)) end
        local ticket=self.lot:reserve(1,0,free)
        assert(ticket and not self.lot:reserve(2,0,free),"última vaga")
        local late=block(first,v(2,4,2),"CaisPilot")
        assert(not self.lot:place(1,ticket,0,free,function() error("vaga ocupada") end))
        assert(not self.lot:reserve(2,0,free),"estacionamento cheio")
        -- Force a failure after adding the SUV parts, before the pilot boards.
        late:Destroy()
        car.Parent=nil
        assert(freeCar(test,first),"A12 ocupada antes da montagem")
        local base=at(h.origin,-45,0)
        local body=vehicle.create("T18",nil,base)
        table.insert(obstacles,body)
        body.CanCollide,body.RoofCollider.CanCollide=false,false
        local guest={car=body,player={UserId=3},mode="Walk",selected=1}
        local attempted=false
        local broken=setmetatable({lot=self.lot,tell=function() end,
            prompt=function() attempted=true error("T18 montagem interrompida") end},Pool)
        local result,reason=broken:enter(guest,2)
        assert(attempted,"montagem não iniciada")
        assert(not guest.urban and not body:GetAttribute("Urban") and not body:GetAttribute("Bay")
            and not body:FindFirstChild("Touring") and freeCar(test,first),"carro órfão após falha")
        assert(result=="failed" and string.find(reason,"montagem interrompida",1,true)
            and guest.selected==1 and not self.lot.byOwner[3],"montagem")
        assert(self:parkInLot(guest) and body:GetAttribute("Bay")==h.spots[1].id,"nova tentativa")
        local parked=body.CFrame
        block(first*at(5,1,0),v(2,4,2),"CaisPilot")
        guest.mode,guest.urban="Drive",true
        broken:input(guest,1,0,0,false,true)
        assert(body.CFrame==parked and guest.urban and not next(self.lot.bySpot),"R com lotação")
    end)
    for _,part in obstacles do part:Destroy() end
    car:Destroy()
    assert(ok,"T18: "..tostring(err))
    workspace.Cais07:SetAttribute("ParkingChecked",true)
end

local function tween(obj,seconds,params)
    local t=Tween:Create(obj,TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),params)
    t:Play()
    return t
end

function Pool:transition(d,leaving,onFoot)
    local root,hum,car=d.root,d.hum,d.car
    local side=doorSide(d)
    if not side then self.tell(d,"Portas bloqueadas. Use R para voltar às vagas.") return false end
    local mode=if leaving then "Out" else "In"
    stop(car)
    clearMotion(d)
    d.mode=mode
    d.prompt.Enabled=false
    car:SetAttribute("Side",side)
    car:SetAttribute("Hub",mode)
    local base=car.CFrame
    local door,closed=pivot(car,d.selected,side)
    local stand=base*at(side*5.85,3.15-base.Y,0.45)*rot(0,side*math.pi/2,0)
    local lean=base*at(side*3.95,1.07,0.62)*rot(-0.29,0.62*side,0)
    local seat=base*at(side*1.1,0.65,0.12)
    root.Anchored,hum.AutoRotate=true,false
    hum.Sit=leaving
    root.CFrame=if leaving then seat else stand
    local function valid()
        return d.mode==mode and d.root==root and root.Parent and hum.Health>0 and door.Parent
    end
    task.spawn(function()
        d.tween=tween(door,0.32,{C0=closed*rot(0,side*1.32,0)})
        task.wait(0.27)
        if not valid() then return end
        d.tween=tween(root,0.34,{CFrame=lean})
        task.wait(0.34)
        if not valid() then return end
        hum.Sit=not leaving
        d.tween=tween(root,0.38,{CFrame=if leaving then stand else seat})
        task.wait(0.4)
        if not valid() then return end
        d.tween=tween(door,0.33,{C0=closed})
        task.wait(0.35)
        if not valid() then return end
        door.Parent:Destroy()
        d.tween=nil
        if leaving then
            d.prompt.Enabled=true
            onFoot(d,stand)
        else
            root.CFrame=at(h.origin,-36,0)
            hum.Sit=false
            car.Anchored=false
            car:SetNetworkOwner(nil)
            d.player.ReplicationFocus=car
            car:AddTag("ArenaCar")
            d.mode="Drive"
            car:SetAttribute("Hub","Drive")
        end
    end)
    return true
end

function Pool:enter(d,index)
    if not h.selection(index) then return end
    if d.urban and d.selected~=index then self.tell(d,"Guarde o carro atual antes de trocar.") return end
    if not d.urban then
        local car=d.car
        local base=car.CFrame
        if not self:parkInLot(d) then self.tell(d,"Estacionamento cheio. Tente novamente.") return "full" end
        -- The ticket is gone. From here the physical chassis holds the bay.
        d.urban=true
        local ok,err=pcall(function()
            style(car,index)
            d.prompt=self.prompt(car,"Entrar",h.models[index],function(p)
                if p==d.player then self.action(p,"Drive",index) end
            end)
            assert(d.prompt,"Sem comando de entrada")
        end)
        if not ok then
            self:release(d)
            car.CanCollide,car.RoofCollider.CanCollide=false,false
            car.CFrame=base
            self.tell(d,"Falha ao preparar o carro. Tente novamente.")
            return "failed",err
        end
        d.selected=index
        car:SetAttribute("ModelIndex",index)
        car:SetAttribute("Urban",true)
        self.tell(d,h.models[index].."    /    Vaga "..car:GetAttribute("Bay"))
    end
    return self:transition(d,false)
end

-- Studio only. Both clients opted in. The 23 temporary volumes never cross a physics step.
function Pool:checkLast(first,second)
    local blockers=Instance.new("Folder")
    blockers.Parent=workspace
    local ok,err=pcall(function()
        for i,spot in h.spots do
            local frame=frameFor(spot)
            assert(freeCar(first,frame),"estacionamento ocupado")
            if i>1 then
                local p=Instance.new("Part")
                p.Anchored,p.CanCollide,p.CanTouch=true,false,false
                p.Size,p.CFrame,p.Parent=first.car.Size,frame,blockers
                assert(not freeCar(first,frame),spot.id)
            end
        end
        local base=second.car.CFrame
        local won=self:enter(first,first.selected)
        local lost=self:enter(second,second.selected)
        local spot=h.spots[1]
        assert(won==true and first.mode=="In" and first.car:GetAttribute("Bay")==spot.id
            and (first.car.Position-frameFor(spot).Position).Magnitude<0.1,"retirada")
        assert(lost=="full" and not second.urban and second.mode=="Walk" and second.car.CFrame==base
            and not second.car:GetAttribute("Bay") and not next(self.lot.byOwner),"duplicação")
        print("T18: "..spot.id.." única / "..first.player.Name.." embarcou / "..second.player.Name.." a pé")
    end)
    blockers:Destroy()
    if not ok then warn("T18: "..tostring(err)) end
    return ok
end

function Pool:input(d,now,gas,steer,brake,reset)
    if reset==true then
        if now-(d.reset or -2)>1 then
            d.reset=now
            if not self:parkInLot(d) then self.tell(d,"Estacionamento cheio.") end
        end
        return
    end
    if reset or now-d.last<0.01 or not h.controls(0,gas,steer,brake) then return end
    d.last,d.gas,d.steer,d.brake=now,gas,steer,brake
    if gas~=0 or steer~=0 or brake then
        d.lap=nil
        d.car:SetAttribute("Tour",nil)
        d.car:SetAttribute("Lap",nil)
    end
end

function Pool:tour(d,now,coast)
    local frame=at(h.origin-110,1.24,-172)*rot(0,math.pi,0)
    if not freeCar(d,frame) then self.tell(d,"Saída da garagem ocupada.") return end
    clearMotion(d)
    d.car.AssemblyLinearVelocity,d.car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
    d.car.CFrame=frame
    d.lap=tour.new(coast,now)
    d.tourNumber=(d.tourNumber or 0)+1
    d.car:SetAttribute("Tour",d.lap.name.." #"..d.tourNumber)
    d.car:SetAttribute("Lap","CINE 07    /    VIA "..d.lap.name)
end

function Pool:lap(d,now)
    local start=at(h.origin-110,1.24,22)
    if not freeCar(d,start) then self.tell(d,"Início da reta ocupado.") return end
    clearMotion(d)
    d.car.CFrame=start
    d.car.AssemblyLinearVelocity,d.car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
    d.lap={start=now,z=d.car.Position.Z}
    d.car:SetAttribute("Lap","T16   /   RETA")
end

function Pool:cross(d,now,walker,index,results)
    clearMotion(d)
    index=index or 1
    local route=(walker and walker.route) or routes[index]
    local start=Vector3.new(h.origin+route.x,1.24,route.z)
    local face=CFrame.lookAt(start,start+Vector3.new(route.dx,0,route.dz))
    if not freeCar(d,face) then self.tell(d,"Início do trajeto ocupado.") return end
    d.car.AssemblyLinearVelocity,d.car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
    d.car.CFrame=face
    d.lap={start=now,index=index,route=route,results=results or {},walker=walker}
    d.car:SetAttribute("Lap","T19   /   "..route.name)
end

local function crossing(self,d,now)
    local lap,car=d.lap,d.car
    local route,p=lap.route,car.Position
    local state,distance=trial.step(route,lap,now-lap.start,p.X-h.origin,p.Z,car.AssemblyLinearVelocity.Magnitude)
    local walker=lap.walker
    if walker and lap.index==1 then
        if not walker.root.Parent or not walker.hum.Parent then
            state="fail"
        else
            local pos=walker.root.Position
            walker.peak=math.max(walker.peak or 0,(pos-walker.origin).Magnitude)
            if walker.seat then
                if walker.hum.SeatPart~=walker.seat or walker.seat.Occupant~=walker.hum then state="fail" end
                walker.crossed=distance>=route.min
            elseif math.abs(p.X-pos.X)<4 and math.abs(p.Z-pos.Z)<3 then walker.crossed=true end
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
        if walker and walker.seat then
            car:SetAttribute("Lap",string.format("T19 OK  /  VARANDA %.1f  /  Δ %.2f",distance,walker.peak))
            d.lap=nil
        elseif lap.index<#routes then
            self:cross(d,now,walker,lap.index+1,lap.results)
        else
            local suffix=if walker then string.format("  /  PÉ %.2f",walker.peak) else ""
            car:SetAttribute("Lap","T19 OK  /  "..table.concat(lap.results," · ")..suffix)
            d.lap=nil
        end
    end
    return 0,0,true
end

local function traffic(car,lap,speed)
    local range=tour.sight(lap,speed)
    local frame=car.CFrame*at(0,0,-(car.Size.Z+range)/2)
    for _,part in workspace:GetPartBoundsInBox(frame,v(car.Size.X+1,2,range)) do
        if part~=car and part:GetAttribute("Urban") then return true end
    end
    return false
end

function Pool:step(d,now,dt)
    local car=d.car
    local p=car.Position
    if not h.inBounds(p.X-h.origin,p.Z) or p.Y < -3 or p.Y>8 then
        if now-(d.rescue or -2)>1 then
            d.rescue=now
            if not self:parkInLot(d) then stop(car) self.tell(d,"Aguardando vaga livre.") end
        end
        return
    end
    local g,s,b=h.controls(now-d.last,d.gas,d.steer,d.brake)
    if d.lap and d.lap.path then
        local f,speed=car.CFrame.LookVector,car.AssemblyLinearVelocity.Magnitude
        local waiting,result=d.lap.waiting,nil
        g,s,b,result=tour.step(d.lap,now,p.X-h.origin,p.Z,f.X,f.Z,speed,traffic(car,d.lap,speed))
        if result then
            car:SetAttribute("Tour",nil)
            car:SetAttribute("Lap","CINE 07  /  "..d.lap.name.."  /  "..result)
            d.lap=nil
        elseif waiting~=d.lap.waiting then
            car:SetAttribute("Lap",if d.lap.waiting then "CINE 07    /    AGUARDANDO VIA"
                else "CINE 07    /    VIA "..d.lap.name)
        end
    elseif d.lap and d.lap.index then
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
