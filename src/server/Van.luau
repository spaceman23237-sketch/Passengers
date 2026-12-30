-- Builds the camper van. The driver's own computer steers it (see DriveController), so it feels responsive.
-- The van glides at a fixed height and the wheels are decoration, which keeps it from flipping.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Figure = require(ReplicatedStorage.Shared.Figure)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

local Van = {}

local CREAM = Color3.fromRGB(214, 202, 176)
local STRIPE = Color3.fromRGB(176, 84, 40)
local BLACK = Color3.fromRGB(18, 18, 20)
local WOOD = Color3.fromRGB(104, 72, 46)

-- Seat 1 drives. The companion sits in the front passenger seat, which is not a real seat.
local SEATS = { "DriverSeat", "PassengerSeat1", "PassengerSeat2", "PassengerSeat3" }
local COMPANION_SPOT = CFrame.new(2.6, -0.1, -7)

local function weldTo(root: BasePart, item: BasePart)
	item.CanCollide = false
	item.Massless = true
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = item
	weld.Parent = item
	item.Anchored = false
end

local function panel(root: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.CFrame = root.CFrame * offset
	weldTo(root, p)
	p.Parent = root.Parent
	return p
end

function Van.build(): Model
	local model = Instance.new("Model")
	model.Name = "Van"

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(10, 5, 27)
	root.Transparency = 1
	root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0)
	root.CFrame = RoadPath.frameAt(Config.Van.StartDistance, Config.Van.RideHeight)
	root.Parent = model
	model.PrimaryPart = root

	local metal = Enum.Material.Metal
	local neon = Enum.Material.Neon
	local warm = Color3.fromRGB(255, 244, 214)

	-- Body
	panel(root, "Floor", Vector3.new(10, 0.5, 27), CFrame.new(0, -1.4, 0), BLACK, metal)
	panel(root, "Nose", Vector3.new(10, 3, 3.5), CFrame.new(0, 0.2, -11.7), CREAM, metal)
	panel(root, "Bumper", Vector3.new(10.4, 0.9, 0.8), CFrame.new(0, -1.2, -13.6), BLACK, metal)
	panel(root, "Roof", Vector3.new(10, 0.5, 23), CFrame.new(0, 7.6, 1.8), CREAM, metal)
	panel(root, "RoofBox", Vector3.new(7, 1.6, 9), CFrame.new(0, 8.6, 5), STRIPE, metal)
	panel(root, "BackWall", Vector3.new(10, 9, 0.4), CFrame.new(0, 3.2, 13.2), CREAM, metal)
	panel(root, "SpareWheel", Vector3.new(0.8, 3.4, 3.4), CFrame.new(0, 2.6, 13.7) * CFrame.Angles(0, math.pi / 2, 0), BLACK, Enum.Material.Rubber).Shape = Enum.PartType.Cylinder
	local windshield = panel(root, "Windshield", Vector3.new(9.4, 5.6, 0.2), CFrame.new(0, 4.6, -9.8), Color3.fromRGB(150, 180, 200), Enum.Material.Glass)
	windshield.Transparency = 0.8

	for _, side in { -1, 1 } do
		panel(root, "SideLower", Vector3.new(0.4, 4, 23), CFrame.new(side * 4.8, 0.8, 1.7), CREAM, metal)
		panel(root, "Stripe", Vector3.new(0.5, 0.8, 23), CFrame.new(side * 4.85, 1.6, 1.7), STRIPE, metal)
		panel(root, "SideUpper", Vector3.new(0.4, 1.6, 23), CFrame.new(side * 4.8, 6.6, 1.7), CREAM, metal)
		for _, z in { -9.6, -4.5, 3.5, 12.6 } do
			panel(root, "Post", Vector3.new(0.4, 3.2, 1), CFrame.new(side * 4.8, 4.3, z), CREAM, metal)
		end
		panel(root, "TailLight", Vector3.new(1, 1.6, 0.3), CFrame.new(side * 4.2, 0.6, 13.5), Color3.fromRGB(200, 20, 20), neon)
		for _, z in { -8.5, 8.5 } do
			local wheel = panel(root, "Wheel", Vector3.new(1.3, 3.2, 3.2), CFrame.new(side * 4.8, -1.4, z), BLACK, Enum.Material.Rubber)
			wheel.Shape = Enum.PartType.Cylinder
		end
		local lamp = panel(root, "Headlight", Vector3.new(1.5, 1.5, 0.3), CFrame.new(side * 3.7, 0.4, -13.5), warm, neon)
		local beam = Instance.new("SpotLight")
		beam.Name = "Beam"
		beam.Face = Enum.NormalId.Front
		beam.Angle = 70
		beam.Range = 60
		beam.Brightness = 6
		beam.Color = warm
		beam.Parent = lamp
	end

	-- Inside: a bed, a little kitchen and a lamp
	panel(root, "Bed", Vector3.new(8.8, 1.4, 5), CFrame.new(0, -0.4, 10.3), WOOD, Enum.Material.Wood)
	panel(root, "Mattress", Vector3.new(8.6, 0.6, 4.8), CFrame.new(0, 0.6, 10.3), Color3.fromRGB(120, 40, 44), Enum.Material.Fabric)
	panel(root, "Kitchen", Vector3.new(1.8, 3, 4), CFrame.new(-3.6, 0.3, 5), WOOD, Enum.Material.Wood)
	panel(root, "FrontPassengerSeat", Vector3.new(3, 0.6, 3), CFrame.new(2.6, -0.4, -7), BLACK, Enum.Material.Fabric)
	local bulb = panel(root, "Lamp", Vector3.new(1, 0.3, 1), CFrame.new(0, 7.2, 3), warm, neon)
	local glow = Instance.new("PointLight")
	glow.Color = warm
	glow.Range = 14
	glow.Brightness = 0.7
	glow.Parent = bulb

	local places = { CFrame.new(-2.6, -0.4, -7), CFrame.new(-2.6, -0.4, -1), CFrame.new(2.6, -0.4, -1), CFrame.new(2.6, -0.4, 5) }
	for index, name in SEATS do
		local seat: any = Instance.new(if index == 1 then "VehicleSeat" else "Seat")
		seat.Name = name
		seat.Size = Vector3.new(3, 0.6, 3)
		seat.Color = BLACK
		seat.CFrame = root.CFrame * places[index]
		if index == 1 then
			seat.HeadsUpDisplay = false
		end
		weldTo(root, seat)
		seat.Parent = model
	end

	local center = Instance.new("Attachment")
	center.Name = "Center"
	center.Parent = root

	-- With nobody driving, this target stays at zero and holds the van still.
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

function Van.addCompanion(van: Model, kind: string)
	local root = van.PrimaryPart :: BasePart
	local companion = Figure.build(Figure.Looks[kind], true)
	companion:PivotTo(root.CFrame * COMPANION_SPOT)
	for _, item in companion:GetChildren() do
		if item:IsA("BasePart") then
			weldTo(root, item)
		end
	end
	companion.Parent = van
end

local function findSeat(van: Model, index: number): any
	return van:FindFirstChild(SEATS[index])
end

function Van.sit(van: Model, humanoid: Humanoid, index: number)
	local seat = findSeat(van, index)
	if seat then
		-- The doors are locked: no jumping out of the van.
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
		seat:Sit(humanoid)
	end
end

function Van.driver(van: Model): Humanoid?
	local seat = findSeat(van, 1)
	local humanoid = seat and seat.Occupant
	if humanoid and humanoid.Health > 0 then
		return humanoid
	end
	return nil
end

-- If the driver left, moves someone from the back into the driver's seat.
function Van.replaceDriver(van: Model)
	for index = 2, #SEATS do
		local seat = findSeat(van, index)
		local humanoid = seat and seat.Occupant
		if humanoid and humanoid.Health > 0 then
			humanoid.Sit = false
			task.wait(0.3)
			if humanoid.Parent then
				Van.sit(van, humanoid, 1)
			end
			task.wait(0.3)
			return
		end
	end
end

-- Lets everyone out by removing the seats.
function Van.unload(van: Model)
	for index = 1, #SEATS do
		local seat = findSeat(van, index)
		if seat then
			seat:Destroy()
		end
	end
end

return Van
