-- Draws the demon. The server decides where it is; this makes it look smooth and flickers the headlights.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Demon = {}

local function build(): Model
	local model = Instance.new("Model")
	model.Name = "Demon"

	local function add(name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.Size = size
		p.CFrame = offset
		p.Color = color
		p.Material = material
		p.Parent = model
		return p
	end

	local skin = Color3.fromRGB(12, 10, 12)
	local rough = Enum.Material.Slate
	model.PrimaryPart = add("Body", Vector3.new(3, 8, 2), CFrame.new(0, 9, 0), skin, rough)
	add("Head", Vector3.new(2.4, 3.2, 2.4), CFrame.new(0, 14.6, -0.6), skin, rough)
	for _, side in { -1, 1 } do
		add("Leg", Vector3.new(0.9, 5.5, 0.9), CFrame.new(side * 0.9, 2.7, 0), skin, rough)
		-- Long arms reaching forward.
		add("Arm", Vector3.new(0.7, 0.7, 8), CFrame.new(side * 2.2, 11, -4), skin, rough)
		add("Horn", Vector3.new(0.4, 2.4, 0.4), CFrame.new(side * 0.9, 17, -0.6) * CFrame.Angles(0, 0, -side * 0.35), skin, rough)
		add("Eye", Vector3.new(0.6, 0.4, 0.2), CFrame.new(side * 0.6, 15, -1.85), Color3.fromRGB(255, 20, 10), Enum.Material.Neon)
	end
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 30, 10)
	glow.Range = 40
	glow.Brightness = 3
	glow.Parent = model.PrimaryPart
	return model
end

function Demon.start()
	local state = ReplicatedStorage:WaitForChild("RoundState")
	local model = build()
	local shown: Vector3? = nil

	RunService.PreRender:Connect(function(dt)
		if not state:GetAttribute("DemonVisible") then
			model.Parent = nil
			shown = nil
			return
		end

		local target = state:GetAttribute("DemonPosition") :: Vector3
		local position = if shown then shown:Lerp(target, 1 - math.exp(-12 * dt)) else target
		shown = position
		local look = state:GetAttribute("DemonLook") :: Vector3
		if (look - position).Magnitude > 0.5 then
			local sway = math.sin(os.clock() * 9) * 0.12
			-- The body is 9 studs up, and the body is what gets moved.
			model:PivotTo(CFrame.lookAt(position, look) * CFrame.Angles(0, 0, sway) * CFrame.new(0, 9, 0))
		end
		model.Parent = Workspace

		local van = Workspace:FindFirstChild("Van")
		if van and state:GetAttribute("Phase") == "Driving" then
			local near = (state:GetAttribute("Gap") :: number) < Config.Demon.NearDistance
			local lightsOn = not near or math.noise(os.clock() * 9, 0.5) > -0.15
			for _, item in van:GetDescendants() do
				if item:IsA("SpotLight") then
					item.Enabled = lightsOn
				end
			end
		end
	end)
end

return Demon
