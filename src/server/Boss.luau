-- The demon fight in the church. The server decides every hit.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Dialogue = require(ReplicatedStorage.Shared.Dialogue)
local Church = require(script.Parent.Church)

local Boss = {}

type Fighter = { player: Player, humanoid: Humanoid, root: BasePart }

local GOLD = Color3.fromRGB(255, 226, 150)

local function livingFighters(players: { Player }): { Fighter }
	local living = {}
	for _, player in players do
		local character = player.Parent and player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			table.insert(living, { player = player, humanoid = humanoid, root = root :: BasePart })
		end
	end
	return living
end

local function giveCross(fighter: Fighter)
	local tool = Instance.new("Tool")
	tool.Name = "Cross"
	tool.CanBeDropped = false
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.4, 2.6, 0.4)
	handle.Color = GOLD
	handle.Material = Enum.Material.Neon
	handle.CanCollide = false
	handle.Parent = tool
	local arm = Instance.new("Part")
	arm.Name = "Arm"
	arm.Size = Vector3.new(1.6, 0.4, 0.4)
	arm.Color = GOLD
	arm.Material = Enum.Material.Neon
	arm.CanCollide = false
	arm.Massless = true
	arm.CFrame = handle.CFrame * CFrame.new(0, 0.6, 0)
	arm.Parent = tool
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = arm
	weld.Parent = arm
	tool.Parent = fighter.player:WaitForChild("Backpack", 5)
	fighter.humanoid:EquipTool(tool)
end

local function drawBeam(from: Vector3, to: Vector3)
	local beam = Instance.new("Part")
	beam.Name = "CrossBeam"
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.Size = Vector3.new(0.4, 0.4, (to - from).Magnitude)
	beam.CFrame = CFrame.lookAt((from + to) / 2, to)
	beam.Color = GOLD
	beam.Material = Enum.Material.Neon
	beam.Parent = Workspace
	Debris:AddItem(beam, 0.15)
end

local function moveIn(players: { Player })
	for index, fighter in livingFighters(players) do
		fighter.humanoid.Sit = false
		fighter.humanoid.UseJumpPower = true
		fighter.humanoid.JumpPower = 50
		fighter.humanoid.Health = fighter.humanoid.MaxHealth
		local character = fighter.humanoid.Parent :: Model
		character:PivotTo(Church.at((index - 2.5) * 7, 4, 58))
		task.spawn(giveCross, fighter)
	end
end

-- Runs the whole fight. Returns "Won" or "Lost".
function Boss.fight(players: { Player }, state: Instance, attack: RemoteEvent, say: (any) -> (), sound: (string) -> ()): string
	local settings = Config.Boss
	local cross = Config.Cross
	moveIn(players)

	local maxHealth = settings.Health + settings.HealthPerExtraPlayer * math.max(#livingFighters(players) - 1, 0)
	local health = maxHealth
	local position = Church.at(0, 0, -42).Position
	local chest = Vector3.new(0, 9, 0)
	local nextShot: { [Player]: number } = {}
	local fireballs: { { part: Part, velocity: Vector3, dies: number } } = {}

	local walls = RaycastParams.new()
	walls.FilterType = Enum.RaycastFilterType.Include
	walls.FilterDescendantsInstances = { Workspace:WaitForChild("World") }

	state:SetAttribute("DemonPosition", position)
	state:SetAttribute("DemonLook", Church.at(0, 0, 58).Position)
	state:SetAttribute("DemonVisible", true)
	state:SetAttribute("BossMaxHealth", maxHealth)
	state:SetAttribute("BossHealth", health)
	state:SetAttribute("Phase", "Boss")
	sound("ChurchBell")
	say(Dialogue.BossStart)
	say(Dialogue.BossHelp)

	-- A player used the cross. Only the aim comes from their computer.
	local connection = attack.OnServerEvent:Connect(function(player: Player, direction: any)
		if typeof(direction) ~= "Vector3" or not (direction.Magnitude > 0.1 and direction.Magnitude < 10000) then
			return
		end
		local now = os.clock()
		if health <= 0 or now < (nextShot[player] or 0) then
			return
		end
		local shooter: Fighter? = nil
		for _, fighter in livingFighters(players) do
			if fighter.player == player then
				shooter = fighter
			end
		end
		if not shooter then
			return
		end
		nextShot[player] = now + cross.Cooldown

		local from = shooter.root.Position + Vector3.new(0, 1.5, 0)
		local toDemon = position + chest - from
		local aimedWell = direction.Unit:Dot(toDemon.Unit) > 0.94 or toDemon.Magnitude < 14
		sound("CrossBeam")
		if aimedWell and toDemon.Magnitude <= cross.Range then
			health = math.max(health - cross.Damage, 0)
			state:SetAttribute("BossHealth", health)
			drawBeam(from, position + chest)
			sound("DemonHurt")
		else
			drawBeam(from, from + direction.Unit * 80)
		end
	end)

	local result = "Lost"
	local angry = false
	local almost = false
	local startsAt = os.clock() + 3 -- a moment to look around
	local nextClaw = 0
	local nextFire = startsAt + 2

	while true do
		local dt = RunService.Heartbeat:Wait()
		local now = os.clock()
		local living = livingFighters(players)
		if health <= 0 then
			result = "Won"
			break
		elseif #living == 0 then
			break
		end

		if not angry and health <= maxHealth / 2 then
			angry = true
			sound("Roar")
			say(Dialogue.BossAngry)
		elseif not almost and health <= maxHealth / 5 then
			almost = true
			say(Dialogue.BossAlmost)
		end

		-- Go for whoever is closest.
		local target = living[1]
		local closest = math.huge
		for _, fighter in living do
			local gap = ((fighter.root.Position - position) * Vector3.new(1, 0, 1)).Magnitude
			if gap < closest then
				closest = gap
				target = fighter
			end
		end
		local ground = Vector3.new(target.root.Position.X, 0, target.root.Position.Z)

		if now >= startsAt then
			if closest > 5 then
				local speed = if angry then settings.AngrySpeed else settings.Speed
				position = Church.keepInside(position + (ground - position).Unit * math.min(speed * dt, closest))
			end
			if closest <= settings.ClawRange and now >= nextClaw then
				nextClaw = now + settings.ClawCooldown
				target.humanoid:TakeDamage(settings.ClawDamage)
				sound("Claw")
			end
			if now >= nextFire then
				nextFire = now + if angry then settings.AngryFireEvery else settings.FireEvery
				sound("Fireball")
				for _, fighter in living do
					local ball = Instance.new("Part")
					ball.Name = "Fireball"
					ball.Shape = Enum.PartType.Ball
					ball.Anchored = true
					ball.CanCollide = false
					ball.CanTouch = false
					ball.Size = Vector3.new(3, 3, 3)
					ball.Position = position + chest
					ball.Color = Color3.fromRGB(255, 90, 20)
					ball.Material = Enum.Material.Neon
					local fire = Instance.new("Fire")
					fire.Size = 6
					fire.Parent = ball
					ball.Parent = Workspace
					local aim = fighter.root.Position - ball.Position
					table.insert(fireballs, { part = ball, velocity = aim.Unit * settings.FireSpeed, dies = now + 5 })
				end
			end
		end

		for index = #fireballs, 1, -1 do
			local ball = fireballs[index]
			local step = ball.velocity * dt
			local done = now > ball.dies or Workspace:Raycast(ball.part.Position, step, walls) ~= nil
			for _, fighter in living do
				if not done and (fighter.root.Position - ball.part.Position).Magnitude < 4 then
					fighter.humanoid:TakeDamage(settings.FireDamage)
					done = true
				end
			end
			if done then
				ball.part:Destroy()
				table.remove(fireballs, index)
			else
				ball.part.Position += step
			end
		end

		state:SetAttribute("DemonPosition", position)
		state:SetAttribute("DemonLook", ground)
	end

	connection:Disconnect()
	for _, ball in fireballs do
		ball.part:Destroy()
	end
	if result == "Won" then
		local blast = Instance.new("Explosion")
		blast.BlastPressure = 0
		blast.DestroyJointRadiusPercent = 0
		blast.BlastRadius = 20
		blast.Position = position + chest
		blast.Parent = Workspace
		sound("DemonDeath")
		say(Dialogue.BossDead)
		state:SetAttribute("DemonVisible", false)
		task.wait(4)
	end
	return result
end

return Boss
