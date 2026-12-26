--!strict
-- Raycer ce1d4ab, adapted for direct keyboard controls in Studio solo.
--[[
MIT License

Copyright (c) 2026 Ransomwave

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
--[=[
	Lightweight arcade car physics. Each car is one rigid body held up by a raycast spring per
	wheel, with tire forces computed in code and applied through a VectorForce and a Torque.
	Wheels are visual only.

	Cars use the A-Chassis model layout: a `DriveSeat` VehicleSeat, a `Wheels` folder holding
	`FL`, `FR`, `RL` and `RR`, and an optional `Body` folder. Input comes from the VehicleSeat's
	ThrottleFloat and SteerFloat, which Roblox's default controls fill for keyboard, gamepad and touch.

	Each car's tune comes from the ModuleScript its `Config` ObjectValue points to, layered over
	DefaultConfig, so a tune only needs the values it changes.
	@class Raycer
]=]
local Raycer = {}
Raycer.__index = Raycer


local Players = game:GetService("Players")


local DefaultConfig = require(script.DefaultConfig)

export type Config = typeof(DefaultConfig)

local CAR_TAG = "Raycer"
local WHEEL_NAMES = { "FL", "FR", "RL", "RR" }

export type Raycer = typeof(setmetatable({} :: { car: Model, _connections: { RBXScriptConnection } }, Raycer))

type Wheel = {
	part: BasePart,
	motor: Motor6D,
	rest: Vector3, -- Wheel centre at rest, in seat space
	radius: number,
	isFront: boolean,
	localUp: Vector3, -- Car up and right in the wheel's own space, for Motor6D.Transform
	localAxle: Vector3,
	spin: number,
}

type Vehicle = {
	car: Model,
	seat: VehicleSeat,
	frame: CFrame, -- Level car frame in seat space, built from the wheel layout
	config: Config,
	wheels: { Wheel },
	steer: number,
	flipTime: number,

	attachment: Attachment?,
	force: VectorForce?,
	torque: Torque?,
}

--- Builds a level frame in the space of the given points, centred between the wheels.
local function frameFromWheels(points: { [string]: Vector3 }): CFrame
	local right = ((points.FR - points.FL) + (points.RR - points.RL)).Unit
	local forward = ((points.FL + points.FR) - (points.RL + points.RR)).Unit
	local up = right:Cross(forward).Unit
	local center = (points.FL + points.FR + points.RL + points.RR) / 4
	return CFrame.fromMatrix(center, forward:Cross(up).Unit, up)
end

--- Reads the tune from the car's `Config` ObjectValue, filling unset values from the default.
local function loadConfig(car: Model): Config
	local configValue = car:FindFirstChild("Config")
	local module = if configValue and configValue:IsA("ObjectValue") then configValue.Value else nil
	if not module or not module:IsA("ModuleScript") or module == script.DefaultConfig then
		return DefaultConfig
	end

	local success, overrides = pcall(require, module)
	if not success or typeof(overrides) ~= "table" then
		warn(`[Raycer] Config "{module:GetFullName()}" failed to load, using the default: {overrides}`)
		return DefaultConfig
	end

	local config = table.clone(DefaultConfig)
	for key, value in overrides do
		if DefaultConfig[key] == nil then
			warn(`[Raycer] Unknown config key "{key}" in "{module:GetFullName()}"`)
		end
		config[key] = value
	end
	return table.freeze(config)
end

local function getWheelPart(car: Model, name: string): BasePart
	return (car:WaitForChild("Wheels") :: Instance):WaitForChild(name) :: BasePart
end

--[=[
	Wraps a car model. Call `Init` on the server to build it.
	@param car The car model.
	@param config Tune to use instead of the one the car's `Config` ObjectValue points to.
]=]
function Raycer.new(car: Model, config: ModuleScript?): Raycer
	if config then
		local configValue = car:FindFirstChild("Config") or Instance.new("ObjectValue")
		assert(configValue:IsA("ObjectValue"), `"{car:GetFullName()}.Config" must be an ObjectValue`)
		configValue.Name = "Config"
		configValue.Value = config
		configValue.Parent = car
	end
	return setmetatable({ car = car, _connections = {} }, Raycer)
end

--[=[
	Welds the car into one rigid body, adds its collision hull, and hands physics to the driver.
	Server only.
]=]
function Raycer:Init()
	local car = self.car
	local seat = car:WaitForChild("DriveSeat") :: VehicleSeat

	local points: { [string]: Vector3 } = {}
	for _, name in WHEEL_NAMES do
		points[name] = getWheelPart(car, name).Position
	end
	local frame = frameFromWheels(points)
	local radius = getWheelPart(car, "FL").Size.Y / 2

	-- Collision hull from the body's footprint, raised off the ground so only the springs touch it
	local minCorner, maxCorner = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, part in (car:FindFirstChild("Body") or car):GetDescendants() do
		if not part:IsA("BasePart") then continue end
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					local corner = frame:PointToObjectSpace(part.CFrame * (part.Size / 2 * Vector3.new(x, y, z)))
					minCorner, maxCorner = minCorner:Min(corner), maxCorner:Max(corner)
				end
			end
		end
	end
	local hull = Instance.new("Part")
	hull.Name = "#Hull"
	hull.Transparency = 1
	hull.Size = Vector3.new(maxCorner.X - minCorner.X, radius * 1.2, maxCorner.Z - minCorner.Z)
	hull.CFrame = frame * CFrame.new((minCorner.X + maxCorner.X) / 2, 0, (minCorner.Z + maxCorner.Z) / 2)
	hull.CustomPhysicalProperties = PhysicalProperties.new(2, 0, 0.2, 100, 1)
	hull.Parent = car:FindFirstChild("Body") or car

	for _, part in car:GetDescendants() do
		if not part:IsA("BasePart") or part == seat then continue end

		part.Massless = part ~= hull
		if part.Parent and part.Parent.Name == "Wheels" then
			part.CanCollide = false
			local motor = Instance.new("Motor6D")
			motor.Name = "Suspension"
			motor.Part0 = seat
			motor.Part1 = part
			motor.C0 = seat.CFrame:ToObjectSpace(part.CFrame)
			motor.Parent = part
		else
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = seat
			weld.Part1 = part
			weld.Parent = part
		end
	end
	for _, part in car:GetDescendants() do
		if part:IsA("BasePart") then part.Anchored = false end
	end

	table.insert(
		self._connections,
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local occupant = seat.Occupant
			local player = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
			if seat:CanSetNetworkOwnership() then seat:SetNetworkOwner(player) end
		end)
	)

	car:AddTag(CAR_TAG)
end

--- Disconnects the server-side listeners.
function Raycer:Destroy()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

local function buildVehicle(car: Model): Vehicle?
	local seat = car:WaitForChild("DriveSeat", 10) :: VehicleSeat?
	if not seat then return nil end

	local wheels: { Wheel } = {}
	local points: { [string]: Vector3 } = {}
	for _, name in WHEEL_NAMES do
		local part = getWheelPart(car, name)
		local motor = part:WaitForChild("Suspension") :: Motor6D
		points[name] = motor.C0.Position
		table.insert(wheels, {
			part = part,
			motor = motor,
			rest = motor.C0.Position,
			radius = part.Size.Y / 2,
			isFront = name:sub(1, 1) == "F",
			localUp = Vector3.zero,
			localAxle = Vector3.zero,
			spin = 0,
		})
	end

	local frame = frameFromWheels(points)
	for _, wheel in wheels do
		wheel.localUp = wheel.motor.C0.Rotation:VectorToObjectSpace(frame.UpVector)
		wheel.localAxle = wheel.motor.C0.Rotation:VectorToObjectSpace(frame.RightVector)
	end

	local config = loadConfig(car)


	return {
		car = car,
		seat = seat,
		frame = frame,
		config = config,
		wheels = wheels,
		steer = 0,
		flipTime = 0,

	}
end

local function setDriving(vehicle: Vehicle, driving: boolean)
	if driving == (vehicle.attachment ~= nil) then return end

	if vehicle.attachment then
		vehicle.attachment:Destroy()
		vehicle.attachment, vehicle.force, vehicle.torque = nil, nil, nil
		return
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "RaycerForces"
	local force = Instance.new("VectorForce")
	force.Attachment0 = attachment
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.ApplyAtCenterOfMass = true
	force.Force = Vector3.zero
	force.Parent = attachment
	local torque = Instance.new("Torque")
	torque.Attachment0 = attachment
	torque.RelativeTo = Enum.ActuatorRelativeTo.World
	torque.Torque = Vector3.zero
	torque.Parent = attachment
	attachment.Parent = vehicle.seat
	vehicle.attachment, vehicle.force, vehicle.torque = attachment, force, torque
end

--- Target forward acceleration for the throttle input at the current forward speed.
local function getDriveAcceleration(config: Config, throttle: number, speed: number, dt: number): number
	if throttle > 0 then
		if speed < -1 then return config.BRAKE_DECELERATION * throttle end
		return config.ACCELERATION * throttle * math.clamp((config.MAX_SPEED - speed) / (config.MAX_SPEED * 0.15), 0, 1)
	elseif throttle < 0 then
		if speed > 1 then return config.BRAKE_DECELERATION * throttle end
		return config.ACCELERATION
			* throttle
			* math.clamp((config.REVERSE_SPEED + speed) / (config.REVERSE_SPEED * 0.15), 0, 1)
	end
	return -math.sign(speed) * math.min(config.COAST_DECELERATION, math.abs(speed) / dt)
end

local function flipUpright(vehicle: Vehicle)
	local seat = vehicle.seat
	local look = (seat.CFrame * vehicle.frame).LookVector * Vector3.new(1, 0, 1)
	local flatLook = if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis
	local target = CFrame.lookAt(seat.Position, seat.Position + flatLook) + Vector3.yAxis * 3
	vehicle.car:PivotTo((target * vehicle.frame:Inverse()) * seat.CFrame:ToObjectSpace(vehicle.car:GetPivot()))
	seat.AssemblyLinearVelocity = Vector3.zero
	seat.AssemblyAngularVelocity = Vector3.zero
end

local function stepVehicle(vehicle: Vehicle, dt: number, rayParams: RaycastParams, driving: boolean, brake: boolean?)
	local seat = vehicle.seat
	local config = vehicle.config
	local frame = seat.CFrame * vehicle.frame
	local up = frame.UpVector
	local velocity = seat.AssemblyLinearVelocity
	local speed = frame.LookVector:Dot(velocity)
	local mass = seat.AssemblyMass
	local wheelMass = mass / #vehicle.wheels
	local centerOfMass = seat.AssemblyCenterOfMass

	-- Default controls normalise the input diagonal (W+D gives 0.7 each), so stretch it back to a square
	local throttle, steerInput = seat.ThrottleFloat, seat.SteerFloat
	local inputMax = math.max(math.abs(throttle), math.abs(steerInput))
	if inputMax > 0 then
		local scale = math.min(math.sqrt(throttle ^ 2 + steerInput ^ 2), 1) / inputMax
		throttle *= scale
		steerInput *= scale
	end

	local steerStep = config.STEER_SPEED * dt
	vehicle.steer += math.clamp(steerInput - vehicle.steer, -steerStep, steerStep)
	local speedFraction = math.min(math.abs(speed) / config.MAX_SPEED, 1)
	local steerAngle = -vehicle.steer
		* math.rad(config.STEER_ANGLE + (config.HIGH_SPEED_STEER_ANGLE - config.STEER_ANGLE) * speedFraction)

	local stiffness = wheelMass * (2 * math.pi * config.SUSPENSION_FREQUENCY) ^ 2
	local damping = 2 * config.SUSPENSION_DAMPING * math.sqrt(stiffness * wheelMass)
	local travel = config.SUSPENSION_TRAVEL
	local slipRate = math.min(config.SLIP_RATE, 0.5 / dt) -- One frame never pushes past zero slip

	rayParams.FilterDescendantsInstances = { vehicle.car }
	local hits: { [Wheel]: RaycastResult } = {}
	local groundedCount = 0
	for _, wheel in vehicle.wheels do
		local origin = seat.CFrame * wheel.rest + up * travel
		local hit = workspace:Raycast(origin, -up * (travel * 2 + wheel.radius), rayParams)
		if hit then
			hits[wheel] = hit
			groundedCount += 1
		end
	end

	local acceleration = if brake then -math.clamp(speed / dt, -config.BRAKE_DECELERATION, config.BRAKE_DECELERATION)
        else getDriveAcceleration(config, throttle, speed, dt)
    local driveForce = if driving and groundedCount > 0
		then mass * acceleration / groundedCount
		else 0
	local totalForce, totalTorque = Vector3.zero, Vector3.zero

	for _, wheel in vehicle.wheels do
		local hit = hits[wheel]
		local wheelSteer = if wheel.isFront then steerAngle else 0
		local offset = -travel

		if hit then
			offset = travel - (hit.Distance - wheel.radius)
			-- Springs push along the ground normal, so a pitched chassis can't push itself forward
			local normal = hit.Normal
			local pointVelocity = seat:GetVelocityAtPosition(hit.Position)
			local load =
				math.max(wheelMass * workspace.Gravity + stiffness * offset - damping * normal:Dot(pointVelocity), 0)

			local forward = CFrame.fromAxisAngle(up, wheelSteer):VectorToWorldSpace(frame.LookVector)
			forward = (forward - normal * forward:Dot(normal)).Unit
			local right = forward:Cross(normal)

			local tire = right * (-right:Dot(pointVelocity) * wheelMass * slipRate) + forward * driveForce
			local maxTire = config.GRIP * load
			if tire.Magnitude > maxTire then tire = tire.Unit * maxTire end

			-- Tire forces act at centre-of-mass height so cornering never rolls the car over
			local tirePoint = hit.Position + up * up:Dot(centerOfMass - hit.Position)
			totalForce += normal * load + tire
			totalTorque += (hit.Position - centerOfMass):Cross(normal * load) + (tirePoint - centerOfMass):Cross(tire)
		end

		wheel.spin -= speed / wheel.radius * dt
		wheel.motor.Transform = CFrame.new(wheel.localUp * math.clamp(offset, -travel, travel))
			* CFrame.fromAxisAngle(wheel.localUp, wheelSteer)
			* CFrame.fromAxisAngle(wheel.localAxle, wheel.spin % (2 * math.pi))
	end



	if not driving then return end

	vehicle.flipTime = if up.Y < 0.2 then vehicle.flipTime + dt else 0
	if vehicle.flipTime > config.FLIP_DELAY then
		vehicle.flipTime = 0
		flipUpright(vehicle)
	end

	local force, torque = vehicle.force, vehicle.torque
	if force and torque then
		force.Force = totalForce
		torque.Torque = totalTorque
	end
end

-- Arena solo has no humanoid. Simulate only the one local vehicle.
function Raycer.bindSolo(car: Model)
    local vehicle = assert(buildVehicle(car))
    local params = RaycastParams.new()
    params.RespectCanCollide = true
    params.FilterType = Enum.RaycastFilterType.Exclude
    setDriving(vehicle, true)
    return function(gas: number, steer: number, brake: boolean, dt: number, reset: boolean)
        if dt <= 0 then return end
        if reset then
            vehicle.steer, vehicle.flipTime = 0, 0
            vehicle.seat.CFrame = CFrame.new(0, 1.24, 120)
            vehicle.seat.AssemblyAngularVelocity = Vector3.zero
            vehicle.seat.AssemblyLinearVelocity = Vector3.zero
        end
        vehicle.seat.ThrottleFloat = gas
        vehicle.seat.SteerFloat = steer
        stepVehicle(vehicle, dt, params, true, brake)
    end
end

return Raycer
