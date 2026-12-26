local Roll = {threshold = 43, returnTime = 0.94}
local yard = if script then require(game.ReplicatedStorage.Shared.Yard) else require("../shared/Yard")
local obstacles = if script then require(game.ReplicatedStorage.Shared.Obstacles) else require("../shared/Obstacles")
local supplies = if script then require(game.ReplicatedStorage.Shared.Supplies) else require("../shared/Supplies")

local function flat(v)
    return v * Vector3.new(1,0,1)
end

-- Approximate lateral change in velocity. Off-centre hits spend more of
-- their impulse on yaw. A sliding rear axle is less likely to catch.
function Roll.severity(speed, side, front, upright, share, offset, sliding)
    if speed <= 0 or math.abs(side) < 0.84 or front <= 0.6 or upright <= 0.9 then return 0 end
    local lever = math.clamp(math.abs(offset or 0),0,1)
    return speed * (share or 0.5) * math.abs(side) * front * (1 - 0.58*lever^2)
        * (if sliding then 0.74 else 1)
end

function Roll.qualifies(...)
    return Roll.severity(...) >= Roll.threshold
end

function Roll.duration(severity)
    return 1.08 - 0.26 * math.clamp((severity - Roll.threshold)/12,0,1)
end

function Roll.ease(t)
    local u = math.clamp(t,0,1)
    return u*u*(3 - 2*u)
end

-- Support plane for the chassis and offset roof in Vehicle.create.
function Roll.height(right, up, look)
    local x, y, z = math.abs(right), math.abs(up), math.abs(look)
    local base = 3.3*x + 1.2*y + 5.5*z
    local roof = 2.45*x + 0.65*y + 2.125*z - 1.88*up + 0.35*look
    return math.max(base,roof)
end

local function support(frame,p)
    local n = yard.normal(p)
    return yard.ground(p) + Roll.height(frame.RightVector:Dot(n),frame.UpVector:Dot(n),frame.LookVector:Dot(n))/n.Y
end

local function restingFrame(heading,p)
    local up = yard.normal(p)
    return CFrame.lookAt(Vector3.zero,heading-up*heading:Dot(up),up)
end

local function takeControl(driver,now)
    local car = driver.car
    local heading = flat(car.CFrame.LookVector)
    if heading.Magnitude < 0.1 then heading = Vector3.yAxis:Cross(car.CFrame.RightVector) end
    local state = {at=now, heading=heading.Unit}
    driver.roll = state
    car:SetNetworkOwner(nil)
    car:SetAttribute("Rolling",true)
    car:SetAttribute("LocalDrive",false)
    return state
end

function Roll.begin(driver, attacker, axis, speed, now, offset)
    local car = driver.car
    if driver.stats.life == 0 or driver.roll or now < (driver.canRoll or 0) or not yard.grounded(car) then return 0 end
    local side = car.CFrame.RightVector:Dot(axis)
    local front = attacker.car.CFrame.LookVector:Dot(axis)
    local share = attacker.car.AssemblyMass / (car.AssemblyMass + attacker.car.AssemblyMass)
    local severity = Roll.severity(speed,side,front,car.CFrame.UpVector.Y,share,offset,driver.brake)
    if severity < Roll.threshold then return severity end
    local state = takeControl(driver,now)
    state.attacker, state.sign = attacker, math.sign(side)
    state.duration = Roll.duration(severity)
    state.base = restingFrame(state.heading,car.Position)
    local direction = flat(axis).Unit
    local velocity = flat(car.AssemblyLinearVelocity)
    local lateral = velocity - direction*velocity:Dot(direction)
    car.AssemblyLinearVelocity = lateral*0.6 + direction*math.clamp(severity*0.52,18,31)
    car.AssemblyAngularVelocity = Vector3.zero
    return severity
end

function Roll.land(state, stats, now)
    if state.landed then return 0 end
    state.landed = true
    local loss,blocked = supplies.damage(stats,6,now)
    if loss > 0 and stats.life == 0 and state.attacker then state.attacker.stats.kills += 1 end
    return loss,blocked
end

function Roll.ready(age, landed, manual, upright)
    return landed and (age >= 3.5 or (age >= 0.65 and (manual or upright)))
end

-- Drive the next pose with bounded velocities. Keep physical contact with
-- the track and other cars. Ground clearance follows the current roll angle.
local function steerPose(car, target, horizontal, lift, dt)
    local delta = target * car.CFrame.Rotation:Inverse()
    local axis, angle = delta:ToAxisAngle()
    local y = support(target,car.Position+horizontal*dt) + lift
    local rise = (y-car.Position.Y)/dt + 0.5*workspace.Gravity*dt
    car.AssemblyAngularVelocity = axis * math.min(angle/dt,7)
    car.AssemblyLinearVelocity = horizontal + Vector3.yAxis*math.clamp(rise,-18,18)
end

local function startReturn(state,car,now,limits)
    state.returnAt = now
    state.from = car.CFrame.Rotation
    state.to = CFrame.lookAt(Vector3.zero,state.heading)
    state.origin = flat(car.Position)
    local function inside(x, bound)
        return math.clamp(x, -bound+6.6, bound-6.6)
    end
    local p = state.origin + state.to.RightVector * (state.sign or 0) * 2.5
    local x,z = inside(p.X,limits.x),inside(p.Z,limits.z)
    for _,box in obstacles.islands do x,z = obstacles.clear(x,z,box) end
    for i,box in obstacles.crates do
        local crate = workspace.Circuito:FindFirstChild("Caixa"..i)
        if crate and crate.CanCollide then x,z = obstacles.clear(x,z,box) end
    end
    state.goal = Vector3.new(x,0,z)
    state.to = restingFrame(state.heading,state.goal)
end

local function rightCar(driver,state,now,dt)
    local car = driver.car
    local t = (now - state.returnAt + dt)/Roll.returnTime
    local progress = Roll.ease(t)
    local desired = state.origin:Lerp(state.goal,progress)
    local motion = (desired-flat(car.Position))/dt
    if motion.Magnitude > 9 then motion = motion.Unit*9 end
    steerPose(car,state.from:Lerp(state.to,progress),motion,0.12*math.sin(math.pi*progress),dt)
    if t < 1 then return end
    if car.CFrame.UpVector:Dot(state.to.UpVector) < 0.998 or car.Position.Y > support(state.to,car.Position)+0.22 then
        if t < 2 then return end
        -- A pile-up prevented motion for a second full return interval.
        car.CFrame = state.to + state.goal + Vector3.yAxis*(support(state.to,state.goal)+0.08)
    end
    car.AssemblyLinearVelocity = Vector3.zero
    car.AssemblyAngularVelocity = Vector3.zero
    car:SetAttribute("Rolling",nil)
    driver.recoveredManually = state.manual == true
    driver.roll, driver.canRoll = nil, now + 1.5
    driver.wheel = 0
end

function Roll.step(driver, now, limits, dt)
    local car = driver.car
    if not car or driver.stats.life <= 0 then return 0 end
    if not driver.roll and car.CFrame.UpVector.Y < 0.35 then takeControl(driver,now) end
    local state = driver.roll
    if not state then return 0 end
    dt = math.clamp(dt,1/240,1/15)
    if state.returnAt then
        rightCar(driver,state,now,dt)
        return 0
    end
    local age = now - state.at
    local velocity = car.AssemblyLinearVelocity
    if state.sign and not state.landed then
        local fraction = Roll.ease((age + dt)/state.duration)
        local angle = math.pi * fraction
        local target = state.base * CFrame.Angles(0,0,-state.sign*angle)
        steerPose(car,target,flat(velocity)*math.exp(-2.2*dt),0.24*math.sin(angle)^2,dt)
        if age < state.duration then return 0 end
    end
    local loss,blocked = 0,0
    if not state.landed and age > 0.3 and car.Position.Y <= support(car.CFrame,car.Position)+0.18 and velocity.Y < 3 then
        state.landedAt = now
        loss,blocked = Roll.land(state,driver.stats,now)
    end
    if state.landed then
        local drag = math.exp(-4*dt)
        car.AssemblyLinearVelocity *= Vector3.new(drag,1,drag)
    end
    local settled = state.landedAt and now - state.landedAt >= 0.26
    if driver.stats.life > 0 and ((settled and Roll.ready(age,true,state.manual,car.CFrame.UpVector.Y > 0.93)) or age >= 5) then
        startReturn(state,car,now,limits)
    end
    return loss,blocked
end

return Roll
