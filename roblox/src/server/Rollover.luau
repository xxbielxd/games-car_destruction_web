local Roll = {}
local function flat(v)
    return v * Vector3.new(1,0,1)
end

-- Require the approach to be mostly across the door, not along it.
function Roll.qualifies(speed, side, front, upright)
    return speed >= 78 and math.abs(side) >= 0.84 and front > 0.6 and upright > 0.9
end

function Roll.begin(driver, attacker, axis, speed, now)
    local car = driver.car
    if driver.stats.life == 0 or driver.roll or now < (driver.canRoll or 0) then return end
    local side = car.CFrame.RightVector:Dot(axis)
    local front = attacker.car.CFrame.LookVector:Dot(axis)
    if not Roll.qualifies(speed,side,front,car.CFrame.UpVector.Y) then return end
    local direction = flat(axis).Unit
    local heading = flat(car.CFrame.LookVector).Unit
    driver.roll = {at=now, attacker=attacker, heading=heading, sign=math.sign(side)}
    car:SetNetworkOwner(nil)
    car:SetAttribute("Rolling",true)
    car:SetAttribute("LocalDrive",false)
    local velocity = flat(car.AssemblyLinearVelocity)
    local along = velocity:Dot(direction)
    local lateral = velocity - direction*along
    -- A short upward impulse gives the roof room to clear the track.
    car.AssemblyLinearVelocity = lateral*0.45 + direction*math.clamp(speed*0.26,20,28) + Vector3.yAxis*43
    car.AssemblyAngularVelocity = heading * (math.sign(side)*7.6)
end

function Roll.land(state, stats)
    if state.landed then return 0 end
    state.landed = true
    local loss = math.min(stats.life,6)
    stats.life -= loss
    if loss > 0 and stats.life == 0 and state.attacker then state.attacker.stats.kills += 1 end
    return loss
end

function Roll.ready(age, landed, manual, upright)
    return landed and (age >= 3.5 or (age >= 0.65 and (manual or upright)))
end

local function restore(driver, now, limits)
    local car = driver.car
    local p = car.Position
    local function inside(x, bound)
        return math.clamp(x, -bound+6.6, bound-6.6)
    end
    local position = Vector3.new(inside(p.X,limits.x),1.32,inside(p.Z,limits.z))
    car.CFrame = CFrame.lookAt(position,position+driver.roll.heading)
    car.AssemblyLinearVelocity = Vector3.zero
    car.AssemblyAngularVelocity = Vector3.zero
    car:SetAttribute("Rolling",nil)
    driver.recoveredManually = driver.roll.manual == true
    driver.roll, driver.canRoll = nil, now + 1.5
    driver.wheel = 0
end

function Roll.step(driver, now, limits, dt)
    local car = driver.car
    if not car or driver.stats.life <= 0 then return 0 end
    -- Include unplanned tip-overs caused by physical obstacles.
    if not driver.roll and car.CFrame.UpVector.Y < 0.35 then
        local heading = flat(car.CFrame.LookVector)
        driver.roll = {at=now, heading=if heading.Magnitude > 0.1 then heading.Unit else -Vector3.zAxis}
        car:SetNetworkOwner(nil)
        car:SetAttribute("Rolling",true)
        car:SetAttribute("LocalDrive",false)
    end
    local state = driver.roll
    if not state then return 0 end
    local age = now - state.at
    if state.sign and age < 0.41 then
        -- Compensate for solver spin loss during takeoff. Ease off near the roof.
        local up = car.CFrame.UpVector
        local angle = math.acos(math.clamp(up.Y,-1,1))
        local speed = math.clamp((math.pi - angle) / math.max(0.04,0.41-age),0,10)
        car.AssemblyAngularVelocity = state.heading * (state.sign*speed)
    end
    local loss = 0
    if age > 0.3 and car.Position.Y < 3.6 and car.AssemblyLinearVelocity.Y < 3 then
        loss = Roll.land(state,driver.stats)
    end
    if state.landed then
        local drag = math.exp(-4*dt)
        car.AssemblyLinearVelocity *= Vector3.new(drag,1,drag)
    end
    if driver.stats.life > 0 and (Roll.ready(age,state.landed,state.manual,car.CFrame.UpVector.Y > 0.93) or age >= 5) then
        restore(driver,now,limits)
    end
    return loss
end

return Roll
