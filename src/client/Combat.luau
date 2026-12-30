-- Sends where you are aiming when you use the cross. The server decides if it hits.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Combat = {}

function Combat.start()
	local player = Players.LocalPlayer
	local mouse = player:GetMouse()
	local attack = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Attack") :: RemoteEvent

	local function onCharacter(character: Model)
		local connected: { [Tool]: boolean } = {}
		local function onChild(child: Instance)
			if not child:IsA("Tool") or connected[child] then
				return
			end
			connected[child] = true
			child.Activated:Connect(function()
				local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if root then
					attack:FireServer(mouse.Hit.Position - root.Position)
				end
			end)
		end
		character.ChildAdded:Connect(onChild)
		for _, child in character:GetChildren() do
			onChild(child)
		end
	end

	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

return Combat
