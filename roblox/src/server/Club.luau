local storage=game:GetService("ReplicatedStorage")
local studio=game:GetService("RunService"):IsStudio()
local frontal=studio and require(storage.Shared.StudioFrontal)
local h=require(storage.Shared.Harbor)
local Lineup=require(script.Parent.Lineup)
local marquee=require(script.Parent.Marquee)
local timeText=require(storage.Shared.Round).time
local promenade=require(script.Parent.Promenade)
local Pool=require(script.Parent.MotorPool)
local trial=require(script.Parent.QuayTrial)
local pilot=require(script.Parent.Pilot)
local vehicle=require(script.Parent.Vehicle)
local Club={}
Club.__index=Club

local function alive(d)
    return d and d.root and d.root.Parent and d.hum and d.hum.Health>0
end

local function inCity(d)
    return alive(d) and (d.mode=="Walk" or d.mode=="Drive")
end

-- Default queries also see cars and pilots that do not collide with one another.
local function spaceFor(root)
    local query=OverlapParams.new()
    if root then query.FilterDescendantsInstances={root.Parent} end
    query.MaxParts=1
    return function(x,z)
        local frame=CFrame.new(h.origin+x,3.2,z)
        return #workspace:GetPartBoundsInBox(frame,Vector3.new(4.6,5.6,4.6),query)==0
    end
end

local function park(d)
    local car=d.car
    d.cafe=nil
    car:RemoveTag("ArenaCar")
    car.Anchored,car.CanCollide,car.RoofCollider.CanCollide=true,false,false
    car.AssemblyLinearVelocity,car.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
    car.CFrame=CFrame.new(h.origin,-45,0)
    for _,key in {"Bots","Ready","LocalDrive","Slot","Versus","Phase","Impact","Winner","Watching",
        "Rolling","Test","Result","PushLoad","Duel","Reason","LocalPush","Lap","Bay","FrontalAt"} do
        car:SetAttribute(key,nil)
    end
    vehicle.repair(car)
    car.RoofCollider.CanCollide=false
    car:SetAttribute("Life",200)
    car:SetAttribute("SessionId",(car:GetAttribute("SessionId") or 0)+1)
end

local function onFoot(d,position)
    if not d.urban then park(d) end
    if alive(d) then
        local root=d.root
        local spot=(d.player.UserId%5-2)*3
        root.CFrame=position or CFrame.new(h.origin+spot,4,24)
        root.AssemblyLinearVelocity,root.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
        d.hum.Sit,d.hum.AutoRotate=false,true
        root.Anchored=false
        d.player.ReplicationFocus=nil
        d.mode="Walk"
    else
        d.mode="Loading"
    end
    d.car:SetAttribute("Hub",d.mode)
end

local function leaveSeat(d)
    local hum=d.hum
    d.cafe=nil
    if hum.SeatPart then
        local joint=hum.SeatPart:FindFirstChild("SeatWeld")
        if joint and joint.Part1 and joint.Part1:IsDescendantOf(d.root.Parent) then joint:Destroy() end
    end
    hum.Sit=false
end

local function stow(d)
    leaveSeat(d)
    d.root.Anchored=true
    d.root.CFrame=CFrame.new(h.origin,-37,0)
end

function Club.new(room,drivers)
    local physics=game:GetService("PhysicsService")
    for _,group in {"CaisPilot","CaisCar"} do
        if not physics:IsCollisionGroupRegistered(group) then physics:RegisterCollisionGroup(group) end
    end
    physics:CollisionGroupSetCollidable("CaisPilot","CaisCar",false)
    local self=setmetatable({room=room,drivers=drivers,people={},line=Lineup.new(),nextCheck=0},Club)
    local remote=Instance.new("RemoteEvent")
    remote.Name,remote.Parent="Club",storage
    self.remote=remote
    local function action(p,key,index) self:action(p,key,index) end
    local signs,prompt=promenade(action)
    self.signs=signs
    self.pool=Pool.new(prompt,action,function(d,msg) remote:FireClient(d.player,msg) end)
    if studio then
        self.pool:checkLayout()
        local clear=spaceFor()
        local terminals={}
        for _,p in workspace:GetDescendants() do
            if p:IsA("ProximityPrompt") and p.Parent:IsA("BasePart") then
                local pos=p.Parent.Position
                local index=h.district(pos.X-h.origin,pos.Z)
                local entry=h.entries[index]
                local distance=(pos-Vector3.new(h.origin+entry.x,3,entry.z)).Magnitude
                if p.Enabled and distance<=p.MaxActivationDistance and p.HoldDuration==0 then
                    terminals[index]=true
                end
            end
        end
        for index,entry in h.entries do
            assert(clear(entry.x,entry.z),"T20 entrada bloqueada em "..h.destinations[index][1])
            if index~=5 and index~=8 then
                assert(terminals[index],"T20 terminal fora de alcance em "..h.destinations[index][1])
            end
        end
    end
    room.onComplete=function() self:finish() end
    remote.OnServerEvent:Connect(function(p,key,arg)
        if type(key)=="string" and #key<=12 and (arg==nil or
            (type(arg)=="number" and arg==arg and math.abs(arg)<1e15)) then
            self:action(p,key,arg)
        end
    end)
    return self
end

function Club:refresh()
    local count,public,available=0,0,0
    for id,d in self.people do
        local e=self.line.entries[id]
        if e and e.kind=="Public" then public+=1 end
        if not e and inCity(d) then available+=1 end
        if d.mode~="Match" then count+=1 end
        local p=d.player
        local partner,token,ready,deadline=self.line:status(id)
        local other=self.people[partner]
        p:SetAttribute("Queue",e and e.kind)
        p:SetAttribute("Partner",other and other.player.Name)
        p:SetAttribute("Offer",token)
        p:SetAttribute("Confirm",ready)
        p:SetAttribute("Deadline",deadline)
        p:SetAttribute("PositionInLine",self.line:position(id))
        p:SetAttribute("AtClub",inCity(d))
    end
    local occupied=#self.room.roster>0
    self.remote:SetAttribute("Checking",self.line.check~=nil)
    local show=marquee.read(self.room.roster,public,self.line.check,self.lastShow,timeText)
    self.remote:SetAttribute("Count",count)
    self.remote:SetAttribute("Public",public)
    self.remote:SetAttribute("Busy",occupied)
    self.remote:SetAttribute("Watch",show.watch)
    self.signs(show,public,available)
end

function Club:finish()
    local lead=self.room.roster[1]
    if lead then
        local winner=lead.car:GetAttribute("Winner")
        self.lastShow=marquee.result(winner) or self.lastShow
    end
    self.room:clear()
    for player in self.drivers do
        self.drivers[player]=nil
        local d=self.people[player.UserId]
        if d then onFoot(d) end
    end
    self:refresh()
end

function Club:cancel(id)
    local other=self.line:status(id)
    self.line:cancel(id)
    local partner=other and self.people[other]
    if partner then
        self.pool.tell(partner,if self.line:position(other) then "Rival saiu. Você manteve seu lugar na fila."
            else "Convite ou dupla encerrada.")
    end
end

function Club:withdraw(d)
    if self.waitingBay then self.waitingBay=nil end
    self:cancel(d.player.UserId)
    self.pool:release(d)
    local active=self.drivers[d.player]
    if active then
        self.drivers[d.player]=nil
        self.room:leave(active,time())
    end
end

function Club:join(player)
    player.CameraMaxZoomDistance=36
    player.CameraMinZoomDistance=16
    local car=vehicle.create("Car_"..player.UserId)
    local d={player=player,mode="Loading",car=car,selected=1,lastAction=-2,lastOffer=-15}
    car:SetAttribute("ModelIndex",1)
    self.people[player.UserId]=d
    onFoot(d)
    self:refresh()
    local function load()
        if self.people[player.UserId]~=d then return end
        pilot(player,CFrame.new(h.origin,4,24))
    end
    player.CharacterAdded:Connect(function(character)
        local hum=character:WaitForChild("Humanoid",10)
        local root=character:WaitForChild("HumanoidRootPart",10)
        if self.people[player.UserId]~=d or player.Character~=character then return end
        if not hum or not root then task.delay(3,load) return end
        d.root,d.hum=root,hum
        local function seated()
            if d.hum==hum then player:SetAttribute("CafeSeat",hum.SeatPart~=nil) end
        end
        hum:GetPropertyChangedSignal("SeatPart"):Connect(seated)
        seated()
        hum.Died:Once(function()
            if self.people[player.UserId]~=d or d.root~=root then return end
            self:withdraw(d)
            d.root,d.hum=nil,nil
            onFoot(d)
            self:refresh()
            task.delay(2,load)
        end)
        onFoot(d)
        self:refresh()
        local data=player:GetJoinData().LaunchData
        local host=type(data)=="string" and tonumber(data:match("^Cais07:(%d+)$"))
        local owner=host and self.people[host]
        if owner and owner~=d and owner.player:GetAttribute("Queue")=="Host" then
            self.remote:FireClient(owner.player,player.Name.." chegou. Escolha o piloto na sala.")
            self.remote:FireClient(player,"Aguarde o convite de "..owner.player.Name)
        end
    end)
    task.spawn(load)
end

function Club:leave(player)
    local d=self.people[player.UserId]
    if not d then return end
    self:withdraw(d)
    self.people[player.UserId]=nil
    if player.Character then player.Character:Destroy() end
    d.car:Destroy()
    self:refresh()
end

function Club:prepare(d)
    self.pool:release(d)
    stow(d)
    d.player.ReplicationFocus=d.car
    d.mode="Match"
    d.car:SetAttribute("Hub","Match")
end

function Club:admit(d,other)
    self:prepare(d)
    if not other then
        self.drivers[d.player]=self.room:join(d.car)
        return
    end
    -- Duel publishes both life totals immediately. Both cars must have left the city.
    self:prepare(other)
    local first,second=self.room:joinPair(d.car,other.car)
    self.drivers[d.player],self.drivers[other.player]=first,second
    if studio then
        for i,driver in {first,second} do
            local car=driver.car
            assert(driver.slot==i and not driver.session and not car:GetNetworkOwner(),"T06 largada")
            assert(car:GetAttribute("OrangeLife")==first.stats.life
                and car:GetAttribute("BlueLife")==second.stats.life,"T06 placar inicial")
        end
    end
    self.room.duel:input(first,time(),first.car:GetAttribute("SessionId"),0,0,false,"start")
end

function Club:dispatch()
    local clock=workspace:GetServerTimeNow()
    local expired=self.line:expire(clock)
    if expired then
        for id,kind in expired do
            local d=self.people[id]
            if d then
                self.pool.tell(d,if kind=="invite" then "Convite expirado."
                    elseif self.line:position(id) then "Tempo esgotado. Seu lugar na fila foi mantido."
                    else "Confirmação expirada. Duelo cancelado.")
            end
        end
    end
    if #self.room.roster>0 then return end
    -- A door may still be opening. Never consume half a party.
    local group=self.line:take(clock,function(id) return inCity(self.people[id]) end)
    if not group then return end
    self:admit(self.people[group[1]],self.people[group[2]])
end

function Club:queue(d,key,arg,now)
    local id=d.player.UserId
    local line=self.line
    local clock=workspace:GetServerTimeNow()
    local function tell(message) self.pool.tell(d,message) end
    if key=="Cancel" then
        local _,token=line:status(id)
        if token and token==arg then self:cancel(id) end
    elseif key=="Confirm" then
        if not line:confirm(id,arg,clock) then tell("Esta confirmação já terminou.") end
    elseif key=="Invite" then
        if now-d.lastOffer<4 then tell("Aguarde antes de convidar de novo") return end
        if not inCity(self.people[arg]) or not line:invite(id,arg,clock) then
            tell("Piloto indisponível") return
        end
        d.lastOffer=now
    elseif key=="Accept" then
        if not line:accept(id,arg,clock) then tell("Convite expirado") end
    elseif not line:enter(id,key) then
        tell("Saia da fila ou da sala primeiro")
    end
end

local queueActions={Cancel=true,Confirm=true,Invite=true,Accept=true,Host=true,Public=true,Solo=true}

function Club:action(p,key,arg)
    local id,now=p.UserId,time()
    local d=self.people[id]
    if not alive(d) or now-d.lastAction<0.18 then return end
    if key~="LastBay" and self.waitingBay and self.waitingBay.driver==d then self.waitingBay=nil end
    d.lastAction=now
    local function tell(message) self.remote:FireClient(p,message) end
    if key=="Back" and d.mode=="Match" then
        self:withdraw(d)
        onFoot(d)
    elseif key=="Frontal" and studio and d.mode=="Match" then
        local message=frontal.request(self.room.duel,self.drivers[p],arg,workspace:GetServerTimeNow())
        if message then tell(message) end
        return
    elseif queueActions[key] and inCity(d) then
        self:queue(d,key,arg,now)
    elseif key=="Back" and d.mode=="Drive" then
        self.pool:transition(d,true,onFoot)
    elseif key=="Tour" and d.mode=="Drive" and studio then
        self.pool:tour(d,now,arg==2)
    elseif key=="Lap" and d.mode=="Drive" and studio then
        self.pool:lap(d,now)
    elseif key=="Cross" and studio then
        if d.mode=="Drive" then
            local walker
            if #game.Players:GetPlayers()>1 then
                for _,other in self.people do
                    if other.mode=="Walk" and alive(other) then
                        local pos=other.root.Position
                        local seat=other.hum.SeatPart
                        if math.abs(pos.X-h.origin)<10 and math.abs(pos.Z-h.crossing)<3 then
                            walker={root=other.root,origin=pos,hum=other.hum,life=other.hum.Health}
                            break
                        elseif seat and seat:HasTag("CafeSeat") and seat.Occupant==other.hum then
                            local route=trial.terrace(h,seat.Position.X-h.origin,seat.Position.Z,
                                math.round(seat.CFrame.LookVector.X))
                            if route then
                                walker={root=other.root,origin=pos,hum=other.hum,life=other.hum.Health,
                                    seat=seat,route=route}
                                break
                            end
                        end
                    end
                end
                if not walker then tell("Outro piloto na chegada ou sentado no café") return end
            end
            self.pool:cross(d,now,walker)
        elseif d.mode=="Walk" and not d.hum.Sit then
            d.cafe=nil
            d.hum:MoveTo(Vector3.new(h.origin-103,0,h.crossing))
        end
        return
    elseif d.mode~="Walk" then return
    elseif key=="Visit" then
        if not h.entries[arg] or now<(d.nextVisit or 0) or d.root.Anchored then return end
        if d.hum.Sit or d.hum.SeatPart then tell("Levante com 6 para visitar outro lugar.") return end
        local x,z,dir=h.approach(arg,spaceFor(d.root))
        if not x then tell("Entrada ocupada. Aguarde um instante.") return end
        d.cafe,d.nextVisit=nil,now+1
        local point=Vector3.new(h.origin+x,3.2,z)
        d.root.Parent:PivotTo(CFrame.lookAt(point,point+Vector3.zAxis*dir))
        d.root.AssemblyLinearVelocity,d.root.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
        d.hum:MoveTo(point)
        self.remote:FireClient(p,nil,dir)
        return
    elseif key=="Stand" then
        local seat=d.hum.SeatPart
        if not seat or seat.Occupant~=d.hum or not seat:IsDescendantOf(workspace.Cais07) then return end
        local center,f=seat.Position,seat.CFrame.LookVector
        local clear=spaceFor(d.root)
        local function exitPoint()
            local x,z=h.stand(center.X-h.origin,center.Z,f.X,f.Z,clear)
            return if x then Vector3.new(h.origin+x,3.2,z) else nil
        end
        local pos=exitPoint()
        if not pos then tell("Saída bloqueada. Aguarde espaço para levantar.") return end
        leaveSeat(d)
        -- Let the client detach from the seat before sending the new position.
        local root,hum=d.root,d.hum
        root.Anchored=true
        local function walking()
            return self.people[id]==d and d.mode=="Walk" and d.root==root and alive(d)
        end
        task.delay(0.09,function()
            if not walking() then return end
            pos=exitPoint()
            if not pos then
                root.Anchored=false
                if seat.Parent and not seat.Occupant then seat:Sit(hum) end
                tell("A saída foi ocupada. Tente novamente.")
                return
            end
            root.Parent:PivotTo(CFrame.lookAt(pos,pos+f))
            root.AssemblyLinearVelocity,root.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
            hum:MoveTo(pos)
            task.delay(0.08,function()
                if walking() then root.Anchored=false end
            end)
        end)
        if studio then
            task.delay(0.7,function()
                if not pos or not walking() or d.lastAction~=now or hum.MoveDirection.Magnitude>0 then return end
                local at=root.Position
                local ok=not root.Anchored and not hum.SeatPart and not hum.Sit
                    and h.standing(at.X-pos.X,at.Y,at.Z-pos.Z) and clear(at.X-h.origin,at.Z)
                tell(string.format("T16 %s   /   X %.1f   Y %.1f   Z %.1f",if ok then "OK" else "FALHA",
                    at.X-h.origin,at.Y,at.Z))
            end)
        end
        return
    elseif key=="Cafe" then
        if d.hum.Sit then tell("Use 6 para levantar") return end
        local best,dist=nil,math.huge
        for _,seat in game:GetService("CollectionService"):GetTagged("CafeSeat") do
            local distance=(seat.Position-d.root.Position).Magnitude
            if not seat.Occupant and distance<dist then best,dist=seat,distance end
        end
        if not best then tell("Escolha outra mesa no café") return end
        d.cafe,d.untilSeat=best,now+8
        local approach=best.Position-best.CFrame.LookVector*4.15
        local transfer=dist>100 or math.abs(d.root.Position.X-h.origin+220)<48
        if transfer then
            -- The shortcut lands on the public terrace, still walking to the seat.
            local entry=approach-Vector3.zAxis*11
            d.root.CFrame=CFrame.new(entry.X,3.1,entry.Z)
        end
        -- A CFrame replication can cancel MoveTo on the owner's next physics step.
        task.delay(if transfer then 0.22 else 0,function()
            if self.people[id]==d and d.mode=="Walk" and d.cafe==best and alive(d) then
                d.hum:MoveTo(approach)
            end
        end)
        return
    elseif key=="LastBay" and studio then
        if #game.Players:GetPlayers()~=2 then tell("T18 precisa de dois clientes locais.") return end
        for uid,other in self.people do
            if not alive(other) or other.mode~="Walk" or self.line.entries[uid]
                or other.hum.Sit or other.cafe or other.urban then
                tell("T18 requer dois pilotos a pé e sem carro.") return
            end
        end
        local first=self.waitingBay
        self.waitingBay=nil
        if first and first.driver==d and first.untilTime>now then tell("T18 cancelado.") return end
        if not first or first.untilTime<=now then
            self.waitingBay={driver=d,untilTime=now+60}
            tell("T18    /    Use J no outro cliente em até 60 s.")
            return
        end
        local ok=self.pool:checkLast(first.driver,d)
        self.pool.tell(first.driver,if ok then "T18    /    Única vaga A12. Saia deste cliente." else "T18 falhou.")
        tell(if ok then "T18    /    Lotado. Após a saída do rival, use 4." else "T18 falhou.")
    elseif key=="Drive" then
        if d.hum.SeatPart then tell("Levante com 6 para dirigir") return end
        d.cafe=nil
        local result,err=self.pool:enter(d,arg or d.selected)
        if result=="failed" then warn("Garagem: "..tostring(err)) end
    elseif key=="Model" then
        if d.urban then tell("Guarde o carro para trocar de modelo.") return end
        d.selected=d.selected%#h.models+1
        d.car:SetAttribute("ModelIndex",d.selected)
        tell("Garagem    /    "..h.models[d.selected])
    elseif key=="Store" and d.urban then
        self.pool:release(d)
        park(d)
        tell("Carro guardado na garagem.")
    elseif key=="Watch" or key=="Cinema" then
        if self.line.entries[id] then tell("Saia da fila ou da sala primeiro") return end
        local show=marquee.read(self.room.roster,self.remote:GetAttribute("Public") or 0,self.line.check,self.lastShow,timeText)
        if show.watch then
            self:admit(d)
        else
            tell(show.hint or show.detail)
        end
    else return end
    self:dispatch()
    self:refresh()
end

function Club:step(now,dt)
    local tick=now>=self.nextCheck
    for _,d in self.people do
        if d.mode=="Drive" then
            self.pool:step(d,now,dt)
        elseif tick and d.mode=="Walk" and alive(d) then
            local p=d.root.Position
            if not h.inBounds(p.X-h.origin,p.Z) or p.Y< -3 then
                onFoot(d)
            elseif d.cafe then
                local seat=d.cafe
                if now>d.untilSeat or seat.Occupant or d.hum.Sit then
                    d.cafe=nil
                elseif (p-seat.Position).Magnitude<5.2 then
                    d.cafe=nil
                    seat:Sit(d.hum)
                end
            end
        end
    end
    if tick then
        self.nextCheck=now+0.45
        self:dispatch()
        self:refresh()
    end
end

return Club
