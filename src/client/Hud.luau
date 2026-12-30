-- Screen text: how close it is, how far is left, and the endings.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local Hud = {}

local RED = Color3.fromRGB(255, 40, 30)
local PALE = Color3.fromRGB(220, 220, 225)

local function label(parent: Instance, position: UDim2, size: UDim2, textSize: number): TextLabel
	local text = Instance.new("TextLabel")
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Position = position
	text.Size = size
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.SpecialElite
	text.TextColor3 = PALE
	text.TextSize = textSize
	text.TextWrapped = true
	text.Text = ""
	text.Parent = parent
	return text
end

function Hud.start()
	local state = ReplicatedStorage:WaitForChild("RoundState")

	local gui = Instance.new("ScreenGui")
	gui.Name = "HorrorHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true

	local cover = Instance.new("Frame")
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.Parent = gui

	local danger = label(gui, UDim2.fromScale(0.5, 0.1), UDim2.fromScale(0.8, 0.08), 28)
	local distance = label(gui, UDim2.fromScale(0.5, 0.93), UDim2.fromScale(0.8, 0.06), 22)
	local title = label(gui, UDim2.fromScale(0.5, 0.45), UDim2.fromScale(0.9, 0.2), 60)
	local subtitle = label(gui, UDim2.fromScale(0.5, 0.6), UDim2.fromScale(0.8, 0.1), 26)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local function onPhase()
		local phase = state:GetAttribute("Phase")
		cover.BackgroundTransparency = if phase == "Driving" then 1 elseif phase == "Escaped" then 0.4 else 0
		title.TextColor3 = if phase == "Caught" then RED else PALE
		if phase == "Caught" then
			title.Text = "IT GOT IN"
			subtitle.Text = "Never slow down."
		elseif phase == "Escaped" then
			title.Text = "YOU MADE IT"
			subtitle.Text = "But something is sitting in the back seat..."
		elseif phase == "Driving" then
			title.Text = ""
			subtitle.Text = "W to drive, A and D to steer, S to brake. Don't stop."
			task.delay(5, function()
				if state:GetAttribute("Phase") == "Driving" then
					subtitle.Text = ""
				end
			end)
		else
			title.Text = ""
			subtitle.Text = "Get in the car."
		end
	end
	state:GetAttributeChangedSignal("Phase"):Connect(onPhase)
	onPhase()

	RunService.PreRender:Connect(function()
		local driving = state:GetAttribute("Phase") == "Driving"
		danger.Visible = driving
		distance.Visible = driving
		if not driving then
			return
		end
		local gap = state:GetAttribute("Gap") :: number
		local near = gap < Config.Demon.NearDistance
		danger.Text = if near then "IT'S RIGHT BEHIND YOU" else string.format("Something is %d studs behind you", gap)
		danger.TextColor3 = if near then RED else PALE
		local left = (1 - (state:GetAttribute("Progress") :: number)) * Config.Road.Length
		distance.Text = string.format("Gas station: %d studs", left)
	end)
end

return Hud
