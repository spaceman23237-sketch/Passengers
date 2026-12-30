-- The church at the end of the road. The demon fight happens inside.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

local Church = {}

local HALF_WIDTH = 55
local HALF_DEPTH = 75
local WALL_HEIGHT = 40
local ROOF_RISE = 25

-- Middle of the floor. The altar is toward -Z and the entrance is toward +Z.
local frame = RoadPath.frameAt(Config.Road.Length) * CFrame.new(0, 0, -(40 + HALF_DEPTH))

function Church.at(x: number, y: number, z: number): CFrame
	return frame * CFrame.new(x, y, z)
end

-- Keeps the demon inside the walls.
function Church.keepInside(position: Vector3): Vector3
	local inside = frame:PointToObjectSpace(position)
	return frame:PointToWorldSpace(Vector3.new(
		math.clamp(inside.X, -HALF_WIDTH + 6, HALF_WIDTH - 6),
		0,
		math.clamp(inside.Z, -HALF_DEPTH + 14, HALF_DEPTH - 6)
	))
end

function Church.build(parent: Instance)
	local stone = Color3.fromRGB(92, 88, 86)
	local wood = Color3.fromRGB(66, 44, 30)
	local roofColor = Color3.fromRGB(38, 34, 38)
	local gold = Color3.fromRGB(255, 214, 130)

	local function add(name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material, solid: boolean, className: string?): BasePart
		local p = Instance.new((className or "Part") :: any) :: BasePart
		p.Name = name
		p.Anchored = true
		p.CanCollide = solid
		p.Size = size
		p.CFrame = frame * offset
		p.Color = color
		p.Material = material
		p.Parent = parent
		return p
	end

	local function light(holder: BasePart, color: Color3, range: number, brightness: number)
		local lamp = Instance.new("PointLight")
		lamp.Color = color
		lamp.Range = range
		lamp.Brightness = brightness
		lamp.Parent = holder
	end

	local function cross(offset: CFrame, scale: number)
		local upright = add("Cross", Vector3.new(1.2, 10, 1.2) * scale, offset, gold, Enum.Material.Neon, false)
		add("CrossArm", Vector3.new(6, 1.2, 1.2) * scale, offset * CFrame.new(0, 2 * scale, 0), gold, Enum.Material.Neon, false)
		light(upright, gold, 60, 2)
	end

	local brick = Enum.Material.Brick
	local planks = Enum.Material.WoodPlanks
	add("ChurchFloor", Vector3.new(HALF_WIDTH * 2, 0.4, HALF_DEPTH * 2), CFrame.new(0, 0, 0), wood, planks, true)
	add("BackWall", Vector3.new(HALF_WIDTH * 2, WALL_HEIGHT, 2), CFrame.new(0, WALL_HEIGHT / 2, -HALF_DEPTH), stone, brick, true)
	add("FrontWall", Vector3.new(HALF_WIDTH * 2, WALL_HEIGHT, 2), CFrame.new(0, WALL_HEIGHT / 2, HALF_DEPTH), stone, brick, true)

	local roofAngle = math.atan2(ROOF_RISE, HALF_WIDTH)
	local roofLength = math.sqrt(ROOF_RISE ^ 2 + HALF_WIDTH ^ 2) + 3
	for _, side in { -1, 1 } do
		add("SideWall", Vector3.new(2, WALL_HEIGHT, HALF_DEPTH * 2), CFrame.new(side * HALF_WIDTH, WALL_HEIGHT / 2, 0), stone, brick, true)
		local middle = CFrame.new(side * HALF_WIDTH / 2, WALL_HEIGHT + ROOF_RISE / 2, 0)
		add("Roof", Vector3.new(roofLength, 1.5, HALF_DEPTH * 2 + 6), middle * CFrame.Angles(0, 0, -side * roofAngle), roofColor, Enum.Material.Slate, true)
		for _, z in { -HALF_DEPTH, HALF_DEPTH } do
			-- The triangles that close the ends of the roof.
			local gable = CFrame.fromMatrix(Vector3.new(side * HALF_WIDTH / 2, WALL_HEIGHT + ROOF_RISE / 2, z), Vector3.new(0, 0, side), Vector3.new(0, 1, 0), Vector3.new(-side, 0, 0))
			add("Gable", Vector3.new(2, ROOF_RISE, HALF_WIDTH), gable, stone, brick, true, "WedgePart")
		end
		for z = -45, 45, 30 do
			add("Pillar", Vector3.new(4, WALL_HEIGHT, 4), CFrame.new(side * 28, WALL_HEIGHT / 2, z), stone, Enum.Material.Concrete, true)
			local candle = add("Candle", Vector3.new(0.6, 1.4, 0.6), CFrame.new(side * 25.4, 9, z), gold, Enum.Material.Neon, false)
			light(candle, gold, 34, 1.4)
			local glass = if (z / 15) % 4 == 1 then Color3.fromRGB(150, 40, 60) else Color3.fromRGB(60, 80, 170)
			add("Window", Vector3.new(2.4, 18, 8), CFrame.new(side * HALF_WIDTH, 22, z), glass, Enum.Material.Neon, false)
			add("Pew", Vector3.new(18, 3, 3), CFrame.new(side * 42, 1.7, z + 10), wood, planks, true)
		end
	end

	add("Altar", Vector3.new(20, 5, 5), CFrame.new(0, 2.7, -HALF_DEPTH + 6), stone, Enum.Material.Marble, true)
	cross(CFrame.new(0, 22, -HALF_DEPTH + 2), 1.8)

	-- The front, seen from the road.
	add("Tower", Vector3.new(26, 80, 10), CFrame.new(0, 40, HALF_DEPTH + 6), stone, brick, true)
	add("Doors", Vector3.new(14, 18, 0.6), CFrame.new(0, 9, HALF_DEPTH + 11.2), wood, planks, false)
	cross(CFrame.new(0, 86, HALF_DEPTH + 6), 1.4)
	local porch = add("PorchLamp", Vector3.new(4, 1, 1), CFrame.new(0, 21, HALF_DEPTH + 12), gold, Enum.Material.Neon, false)
	light(porch, gold, 60, 4)
end

return Church
