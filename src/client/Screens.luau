-- Everything on screen: the welcome screen, drive text, demon health, and the endings.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Sfx = require(script.Parent.Sfx)

local Screens = {}

local RED = Color3.fromRGB(255, 40, 30)
local PALE = Color3.fromRGB(220, 220, 225)
local DARK = Color3.fromRGB(24, 22, 28)
local FONT = Enum.Font.SpecialElite

local function label(parent: Instance, y: number, height: number, textSize: number): TextLabel
	local text = Instance.new("TextLabel")
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Position = UDim2.fromScale(0.5, y)
	text.Size = UDim2.fromScale(0.86, height)
	text.BackgroundTransparency = 1
	text.Font = FONT
	text.TextColor3 = PALE
	text.TextStrokeTransparency = 0.5
	text.TextScaled = true
	text.Text = ""
	text.Parent = parent
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = textSize
	limit.Parent = text
	return text
end

local function button(parent: Instance, x: number, y: number, width: number, words: string, onPress: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(x, y)
	b.Size = UDim2.fromScale(width, 0.09)
	b.BackgroundColor3 = DARK
	b.Font = FONT
	b.TextColor3 = PALE
	b.TextScaled = true
	b.Text = words
	b.Parent = parent
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 28
	limit.Parent = b
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = b
	b.Activated:Connect(function()
		Sfx.play("Click")
		onPress()
	end)
	return b
end

local function inviteFriends()
	pcall(function()
		if SocialService:CanSendGameInviteAsync(Players.LocalPlayer) then
			SocialService:PromptGameInvite(Players.LocalPlayer)
		end
	end)
end

-- Builds the screens and returns the caption the characters' lines appear in.
function Screens.start(): TextLabel
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local state = ReplicatedStorage:WaitForChild("RoundState")
	local choose = remotes:WaitForChild("Choose") :: RemoteEvent
	local start = remotes:WaitForChild("Start") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "PassengersScreens"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true

	local cover = Instance.new("Frame")
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.Parent = gui

	local title = label(gui, 0.2, 0.16, 84)
	local subtitle = label(gui, 0.34, 0.07, 28)
	local top = label(gui, 0.1, 0.06, 28)
	local bottom = label(gui, 0.95, 0.05, 22)
	local caption = label(gui, 0.84, 0.08, 28)

	-- Welcome screen
	local lobby = Instance.new("Frame")
	lobby.Size = UDim2.fromScale(1, 1)
	lobby.BackgroundTransparency = 1
	lobby.Parent = gui
	local girl = button(lobby, 0.38, 0.47, 0.22, "Girl: Maya", function()
		choose:FireServer("Girl")
	end)
	local boy = button(lobby, 0.62, 0.47, 0.22, "Boy: Jake", function()
		choose:FireServer("Boy")
	end)
	button(lobby, 0.38, 0.6, 0.22, "Invite friends", inviteFriends)
	local go = button(lobby, 0.62, 0.6, 0.22, "Start the trip", function()
		start:FireServer()
	end)
	local crew = label(lobby, 0.72, 0.06, 24)

	-- Demon health bar
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.fromScale(0.5, 0.15)
	bar.Size = UDim2.fromScale(0.5, 0.025)
	bar.BackgroundColor3 = DARK
	bar.BorderSizePixel = 0
	bar.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = RED
	fill.BorderSizePixel = 0
	fill.Parent = bar
	gui.Parent = player:WaitForChild("PlayerGui")

	local COVER = { Lobby = 0.35, Driving = 1, Boss = 1, Won = 0.35, Lost = 0 }
	local WORDS = {
		Lobby = { "PASSENGERS", "Who's coming on the trip with you?" },
		Driving = { "", "W to drive, A and D to steer, S to brake" },
		Boss = { "", "Click or tap the demon to use the cross" },
		Won = { "THANK YOU FOR PLAYING", "You killed the demon and survived the road." },
		Lost = { "IT GOT YOU", "Never slow down." },
	}

	local function onPhase()
		local phase = state:GetAttribute("Phase") :: string
		cover.BackgroundTransparency = COVER[phase]
		title.Text = WORDS[phase][1]
		title.TextColor3 = if phase == "Lobby" or phase == "Lost" then RED else PALE
		subtitle.Text = WORDS[phase][2]
		lobby.Visible = phase == "Lobby"
		bar.Visible = phase == "Boss"
		if phase == "Driving" or phase == "Boss" then
			task.delay(6, function()
				if state:GetAttribute("Phase") == phase then
					subtitle.Text = ""
				end
			end)
		end
	end
	state:GetAttributeChangedSignal("Phase"):Connect(onPhase)
	onPhase()

	local function showLobby()
		local hostId = state:GetAttribute("HostId")
		local isHost = hostId == player.UserId
		local companion = state:GetAttribute("Companion")
		for kind, choice in { Girl = girl, Boy = boy } do
			choice.BackgroundColor3 = if companion == kind then RED else DARK
			choice.AutoButtonColor = isHost
		end
		go.Visible = isHost
		go.TextTransparency = if companion == "" then 0.6 else 0
		local names = {}
		for _, other in Players:GetPlayers() do
			table.insert(names, other.DisplayName)
		end
		local people = string.format("%d of %d players: %s", #names, Config.MaxPlayers, table.concat(names, ", "))
		if not isHost then
			local host = Players:GetPlayerByUserId(hostId :: number)
			people ..= string.format(". %s picks and drives.", if host then host.DisplayName else "The driver")
		end
		crew.Text = people

		-- Look at the van parked on the dark road.
		local camera = Workspace.CurrentCamera
		local van = Workspace:FindFirstChild("Van")
		local root = van and van:FindFirstChild("Root") :: BasePart?
		if camera and root then
			camera.CameraType = Enum.CameraType.Scriptable
			local angle = 0.6 + math.sin(os.clock() * 0.15) * 0.25
			local from = root.CFrame * CFrame.Angles(0, angle, 0) * Vector3.new(0, 5, -34)
			camera.CFrame = CFrame.lookAt(from, root.Position + Vector3.new(0, 4, 0))
		end
	end

	RunService.PreRender:Connect(function()
		local phase = state:GetAttribute("Phase")
		top.Text = ""
		bottom.Text = ""
		if phase == "Lobby" then
			showLobby()
			return
		end

		local camera = Workspace.CurrentCamera
		if camera and camera.CameraType == Enum.CameraType.Scriptable then
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local van = Workspace:FindFirstChild("Van")
			camera.CameraSubject = humanoid or (van and van:FindFirstChild("Root") :: BasePart?)
			camera.CameraType = Enum.CameraType.Custom
		end

		if phase == "Driving" then
			if state:GetAttribute("DemonVisible") then
				local gap = state:GetAttribute("Gap") :: number
				local near = gap < Config.Demon.NearDistance
				top.Text = if near then "IT'S RIGHT BEHIND YOU" else string.format("The demon is %d studs behind you", gap)
				top.TextColor3 = if near then RED else PALE
			end
			local left = math.max(Config.Road.Length - (state:GetAttribute("Distance") :: number), 0)
			bottom.Text = string.format("Church: %d studs", left)
		elseif phase == "Boss" then
			top.Text = "THE DEMON"
			top.TextColor3 = RED
			local health = (state:GetAttribute("BossHealth") :: number) / (state:GetAttribute("BossMaxHealth") :: number)
			fill.Size = UDim2.fromScale(math.clamp(health, 0, 1), 1)
		end
	end)

	return caption
end

return Screens
