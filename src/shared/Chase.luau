-- The demon's chase rules, kept apart from the rest so they are easy to tune.
local Config = require(script.Parent.Config)

local Chase = {}

-- How far through the chase the van is: 0 at the hitchhiker, 1 at the church.
function Chase.progressAt(distance: number): number
	local start = Config.Hitchhiker.Distance
	return math.clamp((distance - start) / (Config.Road.Length - start), 0, 1)
end

-- The demon speeds up as the van gets closer to the church.
function Chase.speedAt(progress: number): number
	local demon = Config.Demon
	return demon.StartSpeed + (demon.EndSpeed - demon.StartSpeed) * math.clamp(progress, 0, 1)
end

-- Returns the demon's next position and how far it is from the van.
function Chase.step(demonPosition: Vector3, vanPosition: Vector3, progress: number, dt: number): (Vector3, number)
	local target = Vector3.new(vanPosition.X, 0, vanPosition.Z)
	local offset = target - demonPosition
	local gap = offset.Magnitude
	if gap < 0.01 then
		return demonPosition, 0
	end
	local newGap = math.min(math.max(gap - Chase.speedAt(progress) * dt, 0), Config.Demon.MaxGap)
	return target - offset.Unit * newGap, newGap
end

return Chase
