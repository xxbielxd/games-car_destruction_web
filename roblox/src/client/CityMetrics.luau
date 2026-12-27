-- Local Studio diagnostics. Only collect during a tour or a boarding camera transition.
local Metrics={}

function Metrics.new(label,memory,smooth)
    return {label=label,memory=memory,smooth=smooth,frames={},elapsed=0,peak=0,misses=0,switches=0}
end

function Metrics.sample(m,dt,speed,supported,smooth)
    if dt<=0 or dt~=dt or dt==math.huge then return end
    table.insert(m.frames,dt*1000)
    m.elapsed+=dt
    m.peak=math.max(m.peak,speed)
    if not supported then m.misses+=1 end
    if smooth~=m.smooth then m.smooth=smooth m.switches+=1 end
end

function Metrics.usage(before,after)
    if not before or not after then return "indisponível" end
    local function change(key,format)
        if before[key] and after[key] then return string.format(format,before[key],after[key]) end
        return "indisponível"
    end
    return change("total","%.1f -> %.1f MB").." | Luau "..change("heap","%.1f -> %.1f MB")
        .." | instâncias "..change("objects","%d -> %d")
end

function Metrics.summary(m,memory)
    local n=#m.frames
    if n==0 then return nil end
    table.sort(m.frames)
    local usage=Metrics.usage(m.memory,memory)
    return string.format("T19: %s | %.2f s | %d quadros | %.1f FPS | p95 %.1f ms | pior %.1f ms | memória %s | pico %.1f studs/s | sem piso %d | C %d",
        m.label,m.elapsed,n,n/m.elapsed,m.frames[math.ceil(n*0.95)],m.frames[n],usage,m.peak,m.misses,m.switches)
end

function Metrics.attach(car)
    local stats=game:GetService("Stats")
    local function memory()
        local sample={heap=gcinfo()/1024}
        pcall(function() sample.total=stats:GetTotalMemoryUsageMb() end)
        pcall(function() sample.objects=stats.InstanceCount end)
        return sample
    end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={workspace:WaitForChild("Cais07")}
    local down=Vector3.new(0,-2,0)
    local active
    return function(dt,smooth)
        local mode=car:GetAttribute("Hub")
        local label=if mode=="In" then "EMBARQUE" elseif mode=="Out" then "DESEMBARQUE"
            elseif mode=="Drive" then car:GetAttribute("Tour") else nil
        if active and active.label~=label then
            local report=Metrics.summary(active,memory())
            if report then print(report) end
            active=nil
        end
        if not label then return end
        if not active then active=Metrics.new(label,memory(),smooth) end
        local hit=workspace:Raycast(car.Position,down,params)
        local supported=hit and hit.Material==Enum.Material.Asphalt and math.abs(hit.Position.Y)<0.05
        Metrics.sample(active,dt,car.AssemblyLinearVelocity.Magnitude,supported,smooth)
    end
end

return Metrics
