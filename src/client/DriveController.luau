-- Turns W/A/S/D (or a gamepad or touch controls) into car movement for the driver.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

local DriveController = {}

local function approach(value: number, target: number, amount: number): number
	if value < target then
		return math.min(value + amount, target)
	end
	return math.max(value - amount, target)
end

local function currentSeat(): VehicleSeat?
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if seat and seat:IsA("VehicleSeat") and seat.Name == "DriverSeat" then
		return seat
	end
	return nil
end

function DriveController.start()
	local settings = Config.Car
	local state = ReplicatedStorage:WaitForChild("RoundState")
	local activeSeat: VehicleSeat? = nil
	local speed = 0
	local heading = 0

	RunService.PreSimulation:Connect(function(dt)
		local seat = currentSeat()
		local root = seat and seat.Parent and seat.Parent:FindFirstChild("Root") :: BasePart?
		local drive = root and root:FindFirstChild("Drive") :: LinearVelocity?
		local steer = root and root:FindFirstChild("Steer") :: AlignOrientation?
		if not seat or not root or not drive or not steer then
			activeSeat = nil
			return
		end
		if seat ~= activeSeat then
			activeSeat = seat
			speed = 0
			local _, yaw = root.CFrame:ToOrientation()
			heading = yaw
		end

		local driving = state:GetAttribute("Phase") == "Driving"
		local throttle = if driving then seat.ThrottleFloat else 0
		local turn = if driving then seat.SteerFloat else 0

		-- After hitting something, carry on from the speed the car really has.
		local realSpeed = root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector)
		if math.abs(speed - realSpeed) > 25 then
			speed = realSpeed
		end

		local topSpeed = if RoadPath.isOnRoad(root.Position) then settings.MaxSpeed else settings.OffRoadMaxSpeed
		if throttle > 0 then
			local target = topSpeed * throttle
			local rate = if speed > target then settings.Braking else settings.Acceleration
			speed = approach(speed, target, rate * dt)
		elseif throttle < 0 then
			local rate = if speed > 0 then settings.Braking else settings.Acceleration
			speed = approach(speed, settings.ReverseSpeed * throttle, rate * dt)
		else
			speed = approach(speed, 0, settings.Coasting * dt)
		end

		-- Turning needs some speed, and flips direction in reverse like a real car.
		heading -= turn * settings.TurnRate * math.clamp(speed / 30, -1, 1) * dt
		local facing = CFrame.Angles(0, heading, 0)
		steer.CFrame = facing
		local lift = (settings.RideHeight - root.Position.Y) * 8
		drive.VectorVelocity = facing.LookVector * speed + Vector3.new(0, lift, 0)
	end)
end

return DriveController
