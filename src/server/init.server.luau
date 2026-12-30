-- Runs the game: start a drive, chase the car, show the ending, repeat.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Car = require(script.Car)
local World = require(script.World)
local Chase = require(ReplicatedStorage.Shared.Chase)
local Config = require(ReplicatedStorage.Shared.Config)

Players.CharacterAutoLoads = false

-- Clients read these attributes to draw the demon and the screen text.
local state = Instance.new("Folder")
state.Name = "RoundState"
state:SetAttribute("Phase", "Waiting") -- Waiting, Driving, Caught or Escaped
state:SetAttribute("DemonPosition", Vector3.zero)
state:SetAttribute("Gap", Config.Demon.StartGap)
state:SetAttribute("Progress", 0)
state.Parent = ReplicatedStorage

World.build()

local currentCar: Model? = nil

local function putInCar(player: Player, car: Model)
	player:LoadCharacterAsync()
	local character = player.Character
	local humanoid = character and character:WaitForChild("Humanoid", 10)
	if not humanoid or not character:WaitForChild("HumanoidRootPart", 10) then
		return
	end
	task.wait(0.2) -- sitting fails if the character is not fully in the world yet
	if currentCar == car and player.Parent and not Car.seat(car, humanoid :: Humanoid) then
		character:Destroy() -- the car is full, so they watch until the next drive
	end
end

local function waitForDriver(car: Model): Humanoid?
	local seat = car:FindFirstChild("DriverSeat") :: VehicleSeat
	local deadline = os.clock() + 15
	while os.clock() < deadline do
		if seat.Occupant then
			return seat.Occupant
		end
		task.wait(0.1)
	end
	return nil
end

-- Returns "Caught" or "Escaped".
local function chase(car: Model, driver: Humanoid): string
	local root = car.PrimaryPart :: BasePart
	local demonPosition = Vector3.new(root.Position.X, 0, root.Position.Z + Config.Demon.StartGap)
	local startedAt = os.clock()

	while true do
		local dt = RunService.Heartbeat:Wait()
		if not driver.Parent or driver.Health <= 0 or not root.Parent then
			return "Caught"
		end

		local progress = math.clamp(-root.Position.Z / Config.Road.Length, 0, 1)
		local gap = (Vector3.new(root.Position.X, 0, root.Position.Z) - demonPosition).Magnitude
		if os.clock() - startedAt > Config.Demon.GraceSeconds then
			demonPosition, gap = Chase.step(demonPosition, root.Position, progress, dt)
		end

		state:SetAttribute("DemonPosition", demonPosition)
		state:SetAttribute("Gap", gap)
		state:SetAttribute("Progress", progress)

		if progress >= 1 then
			return "Escaped"
		elseif gap <= Config.Demon.CatchDistance then
			return "Caught"
		end
	end
end

local function playRound()
	local car = Car.build()
	currentCar = car
	for _, player in Players:GetPlayers() do
		task.spawn(putInCar, player, car)
	end

	local driver = waitForDriver(car)
	if driver then
		local root = car.PrimaryPart :: BasePart
		local player = Players:GetPlayerFromCharacter(driver.Parent)
		if player then
			root:SetNetworkOwner(player)
		end
		state:SetAttribute("Gap", Config.Demon.StartGap)
		state:SetAttribute("Progress", 0)
		state:SetAttribute("DemonPosition", root.Position + Vector3.new(0, -root.Position.Y, Config.Demon.StartGap))
		state:SetAttribute("Phase", "Driving")
		state:SetAttribute("Phase", chase(car, driver))
		if root.Parent then
			root.Anchored = true
		end
		task.wait(Config.EndScreenSeconds)
	end

	currentCar = nil
	state:SetAttribute("Phase", "Waiting")
	car:Destroy()
end

Players.PlayerAdded:Connect(function(player)
	-- Someone joining mid-drive takes a passenger seat if one is free.
	local car = currentCar
	if car and state:GetAttribute("Phase") == "Driving" then
		putInCar(player, car)
	end
end)

while true do
	if #Players:GetPlayers() == 0 then
		Players.PlayerAdded:Wait()
	end
	playRound()
	task.wait(0.5)
end
