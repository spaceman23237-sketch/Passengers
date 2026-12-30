-- Plays sound effects, including the engine, wind and heartbeat.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Sounds = require(ReplicatedStorage.Shared.Sounds)

local Sfx = {}

local ready: { [string]: Sound } = {}

-- Built-in files changed type between Roblox versions, so this tries each type until one loads.
local function load(name: string, info: any)
	local choices = if info.Id
		then { info.Id }
		else {
			"rbxasset://sounds/" .. info.File .. ".mp3",
			"rbxasset://sounds/" .. info.File .. ".ogg",
			"rbxasset://sounds/" .. info.File .. ".wav",
		}
	for _, id in choices do
		local item = Instance.new("Sound")
		item.Name = name
		item.SoundId = id
		item.Volume = info.Volume
		item.PlaybackSpeed = info.Speed
		item.Looped = info.Looped == true
		item.Parent = SoundService
		local loaded = false
		pcall(function()
			ContentProvider:PreloadAsync({ item }, function(_, status)
				loaded = status == Enum.AssetFetchStatus.Success
			end)
		end)
		if loaded then
			ready[name] = item
			return
		end
		item:Destroy()
	end
	warn("Sound effect did not load: " .. name .. ". Pick another one in Sounds.luau.")
end

function Sfx.play(name: string)
	local item = ready[name]
	if item then
		SoundService:PlayLocalSound(item)
	end
end

function Sfx.start()
	for name, info in Sounds do
		task.spawn(load, name, info)
	end
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Sound").OnClientEvent:Connect(Sfx.play)

	local state = ReplicatedStorage:WaitForChild("RoundState")
	local lastSpeed = 0
	local nextBeat = 0

	local function setLoop(name: string, on: boolean, speed: number)
		local item = ready[name]
		if item then
			item.PlaybackSpeed = speed
			if item.Playing ~= on then
				item.Playing = on
			end
		end
	end

	RunService.Heartbeat:Connect(function()
		local phase = state:GetAttribute("Phase")
		local van = Workspace:FindFirstChild("Van")
		local root = van and van:FindFirstChild("Root") :: BasePart?
		local driving = phase == "Driving" and root ~= nil
		local speed = if root and driving then root.AssemblyLinearVelocity.Magnitude else 0
		setLoop("Engine", driving, 0.45 + speed / 110)
		setLoop("Wind", phase ~= "Won", Sounds.Wind.Speed)

		if driving and root and not root.Anchored and lastSpeed - speed > 25 then
			Sfx.play("Crash")
		end
		lastSpeed = speed

		-- The heartbeat gets faster as the demon gets closer.
		local gap = state:GetAttribute("Gap") :: number
		if driving and state:GetAttribute("DemonVisible") and gap < Config.Demon.NearDistance and os.clock() >= nextBeat then
			nextBeat = os.clock() + 0.35 + gap / Config.Demon.NearDistance * 0.6
			Sfx.play("Heartbeat")
		end
	end)
end

return Sfx
