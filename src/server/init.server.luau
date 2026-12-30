-- Runs the game: welcome screen, drive, hitchhiker, chase, church fight, thank you screen, repeat.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Boss = require(script.Boss)
local Church = require(script.Church)
local Van = require(script.Van)
local World = require(script.World)
local Chase = require(ReplicatedStorage.Shared.Chase)
local Config = require(ReplicatedStorage.Shared.Config)
local Dialogue = require(ReplicatedStorage.Shared.Dialogue)
local Figure = require(ReplicatedStorage.Shared.Figure)
local RoadPath = require(ReplicatedStorage.Shared.RoadPath)

Players.CharacterAutoLoads = false

-- Messages between the server and the players.
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(name: string): RemoteEvent
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = remotes
	return event
end
local chooseRemote = remote("Choose")
local startRemote = remote("Start")
local attackRemote = remote("Attack")
local sayRemote = remote("Say")
local soundRemote = remote("Sound")
remotes.Parent = ReplicatedStorage

-- Players' screens read these attributes.
local state = Instance.new("Folder")
state.Name = "RoundState"
state:SetAttribute("Phase", "Lobby") -- Lobby, Driving, Boss, Won or Lost
state:SetAttribute("HostId", 0) -- the player who chooses the companion, starts and drives
state:SetAttribute("Companion", "") -- Girl or Boy
state:SetAttribute("DemonVisible", false)
state:SetAttribute("DemonPosition", Vector3.zero)
state:SetAttribute("DemonLook", Vector3.zero)
state:SetAttribute("Gap", Config.Demon.StartGap)
state:SetAttribute("Distance", 0)
state:SetAttribute("BossHealth", 1)
state:SetAttribute("BossMaxHealth", 1)
state.Parent = ReplicatedStorage

World.build()

local waiting: { Player } = {} -- everyone here, in the order they joined
local travellers: { Player } = {} -- up to 4 players on this trip
local currentVan: Model? = nil
local startPressed = false

local function say(line: any)
	local speaker = line[1]
	if speaker == "Companion" then
		speaker = state:GetAttribute("Companion")
	end
	sayRemote:FireAllClients(speaker, line[2])
end

local function sound(name: string)
	soundRemote:FireAllClients(name)
end

local function updateHost()
	local host = waiting[1]
	state:SetAttribute("HostId", if host then host.UserId else 0)
end

local function putInVan(player: Player, van: Model, seatIndex: number)
	player:LoadCharacterAsync()
	local character = player.Character
	local humanoid = character and character:WaitForChild("Humanoid", 10)
	if not character or not humanoid or not character:WaitForChild("HumanoidRootPart", 10) then
		return
	end
	task.wait(0.2) -- sitting fails if the character is not fully in the world yet
	if currentVan == van and state:GetAttribute("Phase") == "Driving" then
		Van.sit(van, humanoid :: Humanoid, seatIndex)
	else
		character:Destroy() -- the drive ended while they were loading
	end
end

local function addPlayer(player: Player)
	if table.find(waiting, player) then
		return
	end
	table.insert(waiting, player)
	updateHost()
	-- Someone joining mid-drive hops in the back if there is room.
	local van = currentVan
	if van and state:GetAttribute("Phase") == "Driving" and #travellers < Config.MaxPlayers then
		table.insert(travellers, player)
		putInVan(player, van, #travellers)
	end
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	local index = table.find(waiting, player)
	if index then
		table.remove(waiting, index)
	end
	updateHost()
end)
for _, player in Players:GetPlayers() do
	task.spawn(addPlayer, player)
end

local function isHost(player: Player): boolean
	return state:GetAttribute("Phase") == "Lobby" and player == waiting[1]
end

chooseRemote.OnServerEvent:Connect(function(player, kind)
	if isHost(player) and (kind == "Girl" or kind == "Boy") and state:GetAttribute("Companion") ~= kind then
		state:SetAttribute("Companion", kind)
		say(Dialogue.Chosen[kind])
	end
end)

startRemote.OnServerEvent:Connect(function(player)
	if isHost(player) and state:GetAttribute("Companion") ~= "" then
		startPressed = true
	end
end)

local function buildHitchhiker(): Model
	local model = Figure.build(Figure.Looks.Hitchhiker, false)
	local spot = RoadPath.frameAt(Config.Hitchhiker.Distance) * CFrame.new(Config.Road.Width / 2 + 3, 0, 0)
	model:PivotTo(spot * CFrame.Angles(0, math.pi, 0)) -- facing the van
	local lamp = Instance.new("PointLight")
	lamp.Range = 26
	lamp.Brightness = 1.5
	lamp.Color = Color3.fromRGB(190, 210, 255)
	lamp.Parent = model:FindFirstChild("Head")
	model.Parent = Workspace
	return model
end

-- The road trip. Returns "Church" if they make it, or "Lost".
local function drive(van: Model, hitchhiker: Model): string
	local root = van.PrimaryPart :: BasePart
	local hitch = Config.Hitchhiker
	local demonPosition: Vector3? = nil
	local chaseStartsAt = 0
	local nextDriveLine = 1
	local nextChaseLine = 1
	local spotted = false
	local ownedBy: Humanoid? = nil
	local driverTries = 0

	local function reveal(startGap: number, line: any)
		hitchhiker:Destroy()
		local position = Vector3.new(root.Position.X, 0, root.Position.Z + startGap)
		demonPosition = position
		chaseStartsAt = os.clock() + Config.Demon.GraceSeconds
		state:SetAttribute("DemonPosition", position)
		state:SetAttribute("Gap", startGap)
		state:SetAttribute("DemonVisible", true)
		sound("Roar")
		say(line)
		say(Dialogue.Run)
	end

	while true do
		local dt = RunService.Heartbeat:Wait()

		local driver = Van.driver(van)
		if not driver then
			driverTries += 1
			if driverTries > 12 or #Players:GetPlayers() == 0 then
				return "Lost"
			end
			task.wait(0.5) -- they may still be loading in
			if driverTries > 6 and not Van.driver(van) then
				Van.replaceDriver(van)
			end
			continue
		end
		if driver ~= ownedBy then
			ownedBy = driver
			driverTries = 0
			local player = Players:GetPlayerFromCharacter(driver.Parent)
			if player then
				root:SetNetworkOwner(player)
			end
		end

		local distance = -root.Position.Z
		state:SetAttribute("Distance", distance)

		if not demonPosition then
			local nextLine = Dialogue.Drive[nextDriveLine]
			if nextLine and distance >= nextLine.At then
				nextDriveLine += 1
				say(nextLine.Line)
			end
			if not spotted and distance >= hitch.Distance - hitch.WarnDistance then
				spotted = true
				say(Dialogue.SeesHitchhiker)
			end
			if distance >= hitch.Distance + 30 then
				reveal(Config.Demon.StartGap, Dialogue.RevealPassed)
			elseif math.abs(distance - hitch.Distance) <= hitch.StopRange and root.AssemblyLinearVelocity.Magnitude < 6 then
				say(Dialogue.Stopped)
				sound("VanDoor")
				task.wait(5)
				reveal(hitch.StoppedGap, Dialogue.RevealStopped)
			end
			continue
		end

		local progress = Chase.progressAt(distance)
		local gap = (Vector3.new(root.Position.X, 0, root.Position.Z) - demonPosition).Magnitude
		if os.clock() >= chaseStartsAt then
			demonPosition, gap = Chase.step(demonPosition, root.Position, progress, dt)
		end
		state:SetAttribute("DemonPosition", demonPosition)
		state:SetAttribute("DemonLook", Vector3.new(root.Position.X, 0, root.Position.Z))
		state:SetAttribute("Gap", gap)

		local chaseLine = Dialogue.ChaseLines[nextChaseLine]
		if chaseLine and progress >= chaseLine.At then
			nextChaseLine += 1
			say(chaseLine.Line)
		end

		if distance >= Config.Road.Length then
			return "Church"
		elseif gap <= Config.Demon.CatchDistance then
			return "Lost"
		end
	end
end

local function churchFight(van: Model): string
	local root = van.PrimaryPart :: BasePart
	root.Anchored = true
	root.AssemblyLinearVelocity = Vector3.zero
	state:SetAttribute("DemonVisible", false)
	Van.unload(van)
	task.wait(0.3)

	local companion = Figure.build(Figure.Looks[state:GetAttribute("Companion")], false)
	companion:PivotTo(Church.at(20, 0.2, 68))
	companion.Parent = Workspace
	local result = Boss.fight(travellers, state, attackRemote, say, sound)
	companion:Destroy()
	return result
end

local function playRound()
	local van = Van.build()
	currentVan = van
	startPressed = false
	travellers = {}
	state:SetAttribute("Companion", "")
	state:SetAttribute("DemonVisible", false)
	state:SetAttribute("Distance", 0)
	state:SetAttribute("Phase", "Lobby")
	while not startPressed do
		task.wait(0.1)
	end

	for index = 1, math.min(#waiting, Config.MaxPlayers) do
		travellers[index] = waiting[index]
	end
	Van.addCompanion(van, state:GetAttribute("Companion"))
	local hitchhiker = buildHitchhiker()
	state:SetAttribute("Phase", "Driving")
	sound("VanDoor")
	for index, player in table.clone(travellers) do
		task.spawn(putInVan, player, van, index)
	end

	local result = drive(van, hitchhiker)
	hitchhiker:Destroy()
	if result == "Church" then
		result = churchFight(van)
	end

	state:SetAttribute("Phase", result)
	if result == "Won" then
		sound("Victory")
		say(Dialogue.Won)
		say(Dialogue.ThankYou)
		task.wait(Config.ThankYouSeconds)
	else
		sound("Roar")
		say(Dialogue.Lost)
		task.wait(Config.LostSeconds)
	end

	currentVan = nil
	for _, player in Players:GetPlayers() do
		if player.Character then
			player.Character:Destroy()
		end
	end
	van:Destroy()
end

while true do
	playRound()
	task.wait(0.5)
end
