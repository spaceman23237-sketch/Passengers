-- Builds simple people out of blocks: your companion and the hitchhiker.
local Figure = {}

export type Look = {
	Name: string,
	Skin: Color3,
	Hair: Color3,
	Shirt: Color3,
	Pants: Color3,
	LongHair: boolean?,
	Hood: boolean?,
	ThumbOut: boolean?,
}

Figure.Looks = {
	Girl = { Name = "Maya", Skin = Color3.fromRGB(224, 172, 135), Hair = Color3.fromRGB(70, 38, 24), Shirt = Color3.fromRGB(214, 120, 50), Pants = Color3.fromRGB(50, 66, 100), LongHair = true },
	Boy = { Name = "Jake", Skin = Color3.fromRGB(224, 172, 135), Hair = Color3.fromRGB(40, 30, 24), Shirt = Color3.fromRGB(50, 100, 170), Pants = Color3.fromRGB(60, 58, 54) },
	Hitchhiker = { Name = "Hitchhiker", Skin = Color3.fromRGB(196, 192, 180), Hair = Color3.fromRGB(20, 20, 20), Shirt = Color3.fromRGB(72, 70, 58), Pants = Color3.fromRGB(34, 34, 38), Hood = true, ThumbOut = true },
} :: { [string]: Look }

-- The model's pivot is at the feet, or at the seat if sitting. It faces -Z. Parts start anchored.
function Figure.build(look: Look, sitting: boolean): Model
	local model = Instance.new("Model")
	model.Name = look.Name
	local base = if sitting then -2 else 0

	local function add(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.CFrame = offset + Vector3.new(0, base, 0)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end

	add("Torso", Vector3.new(2, 2, 1), CFrame.new(0, 3, 0), look.Shirt)
	local head = add("Head", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 4.6, 0), look.Skin)
	local face = Instance.new("Decal")
	face.Face = Enum.NormalId.Front
	face.Texture = "rbxasset://textures/face.png"
	face.Parent = head
	add("Hair", Vector3.new(1.4, 0.5, 1.4), CFrame.new(0, 5.25, 0.05), look.Hair)
	if look.LongHair then
		add("HairBack", Vector3.new(1.4, 2.2, 0.4), CFrame.new(0, 4.2, 0.7), look.Hair)
	end
	if look.Hood then
		add("Hood", Vector3.new(1.5, 1.5, 0.5), CFrame.new(0, 4.7, 0.65), look.Shirt)
	end

	for _, side in { -1, 1 } do
		if sitting then
			add("Leg", Vector3.new(0.95, 0.95, 2.2), CFrame.new(side * 0.5, 2.3, -1.2), look.Pants)
		else
			add("Leg", Vector3.new(0.95, 2, 0.95), CFrame.new(side * 0.5, 1, 0), look.Pants)
		end
		if look.ThumbOut and side == 1 then
			add("Arm", Vector3.new(2.2, 0.8, 0.8), CFrame.new(2.1, 3.6, 0), look.Shirt)
			add("Thumb", Vector3.new(0.3, 0.8, 0.3), CFrame.new(3, 4.2, 0), look.Skin)
		else
			add("Arm", Vector3.new(0.9, 2, 0.9), CFrame.new(side * 1.5, 3, 0), look.Shirt)
		end
	end
	model.WorldPivot = CFrame.new()
	return model
end

return Figure
