-- The shape of the road. The road runs toward -Z and bends side to side.
local Config = require(script.Parent.Config)

local RoadPath = {}

-- Sideways position of the middle of the road after `distance` studs.
function RoadPath.xAt(distance: number): number
	local t = math.clamp(distance / 600, 0, 1)
	local easeIn = t * t * (3 - 2 * t) -- the start is straight
	return easeIn * (100 * math.sin(distance / 420) + 40 * math.sin(distance / 170))
end

function RoadPath.pointAt(distance: number, height: number?): Vector3
	return Vector3.new(RoadPath.xAt(distance), height or 0, -distance)
end

-- Position on the road, facing along it.
function RoadPath.frameAt(distance: number, height: number?): CFrame
	return CFrame.lookAt(RoadPath.pointAt(distance, height), RoadPath.pointAt(distance + 1, height))
end

function RoadPath.isOnRoad(position: Vector3): boolean
	return math.abs(position.X - RoadPath.xAt(-position.Z)) <= Config.Road.Width / 2
end

return RoadPath
