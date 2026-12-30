-- The demon's chase rules, kept apart from the rest so they are easy to tune.
local Config = require(script.Parent.Config)

local Chase = {}

-- The demon speeds up as the car gets closer to the end of the road.
function Chase.speedAt(progress: number): number
	local demon = Config.Demon
	return demon.StartSpeed + (demon.EndSpeed - demon.StartSpeed) * math.clamp(progress, 0, 1)
end

-- Returns the demon's next position and how far it is from the car.
function Chase.step(demonPosition: Vector3, carPosition: Vector3, progress: number, dt: number): (Vector3, number)
	local target = Vector3.new(carPosition.X, 0, carPosition.Z)
	local offset = target - demonPosition
	local gap = offset.Magnitude
	if gap < 0.01 then
		return demonPosition, 0
	end
	local newGap = math.min(math.max(gap - Chase.speedAt(progress) * dt, 0), Config.Demon.MaxGap)
	return target - offset.Unit * newGap, newGap
end

return Chase
