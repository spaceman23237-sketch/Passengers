-- Speaks the characters' lines out loud with Roblox text-to-speech, and shows them as captions.
-- If Roblox can't make the voice, the caption still shows.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Cast = require(ReplicatedStorage.Shared.Cast)

local Voice = {}

local queue: { { speaker: string, text: string } } = {}
local output: AudioDeviceOutput
local warned = false

local function speak(speaker: string, text: string, onStart: () -> ())
	local who = Cast[speaker]
	local speech = Instance.new("AudioTextToSpeech")
	speech.Text = text
	speech.VoiceId = who.Voice
	speech.Pitch = who.Pitch
	speech.Speed = who.Speed
	speech.Volume = 2
	speech.Parent = SoundService
	local wire = Instance.new("Wire")
	wire.SourceInstance = speech
	wire.TargetInstance = output
	wire.Parent = speech

	-- Don't hold the story up if the voice is slow to arrive.
	local finished = false
	local loaded = false
	task.spawn(function()
		local ok, status = pcall(function()
			return speech:LoadAsync()
		end)
		loaded = ok and status == Enum.AssetFetchStatus.Success
		finished = true
	end)
	local giveUpAt = os.clock() + 4
	while not finished and os.clock() < giveUpAt do
		task.wait()
	end

	onStart()
	if loaded then
		local ended = false
		speech.Ended:Once(function()
			ended = true
		end)
		speech:Play()
		local stopAt = os.clock() + math.max(speech.TimeLength, 2) + 3
		while not ended and os.clock() < stopAt do
			task.wait(0.05)
		end
	else
		if not warned then
			warned = true
			warn("Voices are not available, so only captions will show. Publish the game to Roblox to turn voices on.")
		end
		task.wait(1.5 + #text / 18)
	end
	speech:Destroy()
end

function Voice.say(speaker: string, text: string)
	if Cast[speaker] then
		table.insert(queue, { speaker = speaker, text = text })
	end
end

function Voice.start(caption: TextLabel)
	output = Instance.new("AudioDeviceOutput")
	output.Name = "VoiceOutput"
	output.Parent = SoundService

	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Say").OnClientEvent:Connect(Voice.say)

	-- A new part of the game makes any lines still waiting out of date.
	local state = ReplicatedStorage:WaitForChild("RoundState")
	state:GetAttributeChangedSignal("Phase"):Connect(function()
		table.clear(queue)
	end)

	task.spawn(function()
		while true do
			local line = table.remove(queue, 1)
			if line then
				speak(line.speaker, line.text, function()
					caption.TextColor3 = Cast[line.speaker].Color
					caption.Text = Cast[line.speaker].Name .. ": " .. line.text
				end)
				caption.Text = ""
			else
				task.wait(0.1)
			end
		end
	end)
end

return Voice
