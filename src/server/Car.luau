-- Builds the car. The driver's own computer steers it (see DriveController), so it feels responsive.
-- The car glides at a fixed height and the wheels are decoration, which keeps it from flipping.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

local Car = {}

local BODY = Color3.fromRGB(70, 18, 20)
local BLACK = Color3.fromRGB(18, 18, 20)

local function attach(root: BasePart, item: BasePart, offset: CFrame)
	item.CanCollide = false
	item.Massless = true
	item.CFrame = root.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = item
	weld.Parent = item
	item.Parent = root.Parent
end

local function panel(root: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	attach(root, p, offset)
	return p
end

function Car.build(): Model
	local model = Instance.new("Model")
	model.Name = "Car"

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(9, 5, 20)
	root.Transparency = 1
	root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0)
	root.CFrame = RoadPath.frameAt(Config.Car.StartDistance, Config.Car.RideHeight)
	root.Parent = model
	model.PrimaryPart = root

	local metal = Enum.Material.Metal
	panel(root, "Floor", Vector3.new(9, 0.6, 20), CFrame.new(0, -1.4, 0), BLACK, metal)
	panel(root, "Hood", Vector3.new(9, 2.4, 5.5), CFrame.new(0, 0, -7.2), BODY, metal)
	panel(root, "Trunk", Vector3.new(9, 2.4, 3), CFrame.new(0, 0, 8.5), BODY, metal)
	panel(root, "Roof", Vector3.new(8.6, 0.4, 9), CFrame.new(0, 5, 1.8), BODY, metal)
	for _, side in { -1, 1 } do
		panel(root, "Door", Vector3.new(0.4, 2.4, 11.5), CFrame.new(side * 4.3, 0, 1.3), BODY, metal)
		panel(root, "FrontPillar", Vector3.new(0.4, 4, 0.4), CFrame.new(side * 4.1, 3, -2.6), BLACK, metal)
		panel(root, "BackPillar", Vector3.new(0.4, 4, 0.4), CFrame.new(side * 4.1, 3, 6.2), BLACK, metal)
		panel(root, "TailLight", Vector3.new(1.6, 0.7, 0.3), CFrame.new(side * 3.2, 0.3, 10.1), Color3.fromRGB(200, 20, 20), Enum.Material.Neon)
		for _, z in { -6.5, 6.5 } do
			local wheel = panel(root, "Wheel", Vector3.new(1.2, 3, 3), CFrame.new(side * 4.4, -1.5, z), BLACK, Enum.Material.Rubber)
			wheel.Shape = Enum.PartType.Cylinder
		end

		local lamp = panel(root, "Headlight", Vector3.new(1.6, 0.8, 0.3), CFrame.new(side * 3.2, 0.2, -10.1), Color3.fromRGB(255, 244, 214), Enum.Material.Neon)
		local beam = Instance.new("SpotLight")
		beam.Name = "Beam"
		beam.Face = Enum.NormalId.Front
		beam.Angle = 70
		beam.Range = 60
		beam.Brightness = 6
		beam.Color = lamp.Color
		beam.Parent = lamp
	end

	local driverSeat = Instance.new("VehicleSeat")
	driverSeat.Name = "DriverSeat"
	driverSeat.Size = Vector3.new(3, 0.6, 3)
	driverSeat.Color = BLACK
	driverSeat.HeadsUpDisplay = false
	attach(root, driverSeat, CFrame.new(-2, -0.4, -0.5))
	for index, offset in { CFrame.new(2, -0.4, -0.5), CFrame.new(-2, -0.4, 4.5), CFrame.new(2, -0.4, 4.5) } do
		local seat = Instance.new("Seat")
		seat.Name = "PassengerSeat" .. index
		seat.Size = Vector3.new(3, 0.6, 3)
		seat.Color = BLACK
		attach(root, seat, offset)
	end

	local center = Instance.new("Attachment")
	center.Name = "Center"
	center.Parent = root

	-- With nobody driving, this target stays at zero and holds the car still.
	local drive = Instance.new("LinearVelocity")
	drive.Name = "Drive"
	drive.Attachment0 = center
	drive.RelativeTo = Enum.ActuatorRelativeTo.World
	drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	drive.VectorVelocity = Vector3.zero
	drive.MaxForce = root:GetMass() * 800
	drive.Parent = root

	local steer = Instance.new("AlignOrientation")
	steer.Name = "Steer"
	steer.Mode = Enum.OrientationAlignmentMode.OneAttachment
	steer.Attachment0 = center
	steer.CFrame = root.CFrame.Rotation
	steer.MaxTorque = math.huge
	steer.Responsiveness = 40
	steer.Parent = root

	model.Parent = Workspace
	return model
end

-- Puts a character in the first empty seat. Returns false if the car is full.
function Car.seat(car: Model, humanoid: Humanoid): boolean
	for _, name in { "DriverSeat", "PassengerSeat1", "PassengerSeat2", "PassengerSeat3" } do
		local seat = car:FindFirstChild(name) :: any
		-- "Taken" is set right away so two players can't pick the same seat at the same moment.
		if seat and not seat.Occupant and not seat:GetAttribute("Taken") then
			seat:SetAttribute("Taken", true)
			-- The doors are locked: no jumping out of the car.
			humanoid.JumpPower = 0
			humanoid.JumpHeight = 0
			seat:Sit(humanoid)
			return true
		end
	end
	return false
end

return Car
