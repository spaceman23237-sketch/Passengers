-- Builds the night road, forest, wrecked cars and the gas station at the end.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

local World = {}

local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, solid: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function buildGround(parent: Instance)
	local tile = 2000
	for z = tile / 2, -(Config.Road.Length + tile), -tile do
		part(parent, "Ground", Vector3.new(tile, 4, tile), CFrame.new(0, -2, z), Color3.fromRGB(24, 32, 22), Enum.Material.Grass, true)
	end
end

local function buildRoad(parent: Instance)
	local road = Config.Road
	for distance = -200, road.Length + 400, road.SegmentLength do
		local a = RoadPath.pointAt(distance)
		local b = RoadPath.pointAt(distance + road.SegmentLength)
		local frame = CFrame.lookAt((a + b) / 2, b)
		local length = (b - a).Magnitude
		part(parent, "Asphalt", Vector3.new(road.Width, 0.2, length + 2), frame, Color3.fromRGB(38, 38, 42), Enum.Material.Asphalt, false)
		if (distance / road.SegmentLength) % 2 == 0 then
			part(parent, "Line", Vector3.new(0.8, 0.1, length * 0.7), frame * CFrame.new(0, 0.1, 0), Color3.fromRGB(190, 160, 60), Enum.Material.SmoothPlastic, false)
		end
		if (distance / road.SegmentLength) % 4 == 0 then
			for _, side in { -1, 1 } do
				part(parent, "Reflector", Vector3.new(0.4, 3, 0.4), frame * CFrame.new(side * (road.Width / 2 + 2), 1.5, 0), Color3.fromRGB(150, 40, 30), Enum.Material.Neon, false)
			end
		end
	end
end

local function buildForest(parent: Instance, random: Random)
	for distance = -100, Config.Road.Length + 200, 36 do
		for _, side in { -1, 1 } do
			local away = Config.Road.Width / 2 + random:NextNumber(14, 90)
			local at = RoadPath.pointAt(distance + random:NextNumber(-14, 14)) + Vector3.new(side * away, 0, 0)
			local height = random:NextNumber(26, 46)
			part(parent, "Trunk", Vector3.new(2.5, height, 2.5), CFrame.new(at + Vector3.new(0, height / 2, 0)), Color3.fromRGB(40, 30, 24), Enum.Material.Wood, true)
			local leaves = part(parent, "Leaves", Vector3.new(16, height * 0.7, 16), CFrame.new(at + Vector3.new(0, height * 0.8, 0)), Color3.fromRGB(16, 28, 18), Enum.Material.Grass, false)
			local cone = Instance.new("SpecialMesh")
			cone.MeshType = Enum.MeshType.Sphere
			cone.Parent = leaves
		end
	end
end

local function buildWrecks(parent: Instance, random: Random)
	local road = Config.Road
	local distance = road.FirstWreck
	while distance < road.Length - 300 do
		local side = if random:NextInteger(0, 1) == 0 then -1 else 1
		local frame = RoadPath.frameAt(distance) * CFrame.new(side * road.Width / 4, 0, 0) * CFrame.Angles(0, random:NextNumber(-0.7, 0.7), 0)
		part(parent, "Wreck", Vector3.new(9, 4, 19), frame * CFrame.new(0, 2.5, 0), Color3.fromRGB(80, 50, 40), Enum.Material.CorrodedMetal, true)
		part(parent, "WreckRoof", Vector3.new(8, 3, 9), frame * CFrame.new(0, 6, 1), Color3.fromRGB(50, 36, 32), Enum.Material.CorrodedMetal, true)
		local hazard = part(parent, "Hazard", Vector3.new(7, 0.6, 0.3), frame * CFrame.new(0, 3, 9.6), Color3.fromRGB(255, 120, 20), Enum.Material.Neon, false)
		local glow = Instance.new("PointLight")
		glow.Color = hazard.Color
		glow.Range = 24
		glow.Parent = hazard
		distance += random:NextNumber(road.WreckGapMin, road.WreckGapMax)
	end
end

local function buildGasStation(parent: Instance)
	local frame = RoadPath.frameAt(Config.Road.Length)
	local width = Config.Road.Width
	for _, side in { -1, 1 } do
		part(parent, "Pillar", Vector3.new(3, 24, 3), frame * CFrame.new(side * (width / 2 + 4), 12, 0), Color3.fromRGB(200, 200, 200), Enum.Material.Metal, true)
	end
	part(parent, "Canopy", Vector3.new(width + 20, 3, 40), frame * CFrame.new(0, 25, 0), Color3.fromRGB(220, 220, 220), Enum.Material.Metal, false)
	local lamp = part(parent, "Lamp", Vector3.new(width, 0.5, 30), frame * CFrame.new(0, 23, 0), Color3.fromRGB(255, 244, 214), Enum.Material.Neon, false)
	local light = Instance.new("PointLight")
	light.Range = 60
	light.Brightness = 4
	light.Color = lamp.Color
	light.Parent = lamp
end

function World.build()
	-- Studio's starter template would show through the road and hide the fog.
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "World"
	local random = Random.new(Config.Road.Seed)
	buildGround(folder)
	buildRoad(folder)
	buildForest(folder, random)
	buildWrecks(folder, random)
	buildGasStation(folder)
	folder.Parent = Workspace
end

return World
