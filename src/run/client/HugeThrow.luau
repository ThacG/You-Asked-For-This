--!strict
-- What one of the huge ones throws or lets fall: half a house, a wardrobe, a canoe. It flies from where the zone says it came from to the
-- ring on the ground. Only for the eye. Whoever draws the monster keeps the list and steps it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HugeThrow = {}

type Lump = { part: BasePart, from: Vector3, start: number, spin: number }
export type List = { [Instance]: Lump }

-- Something in a hand or in the air: a rock, a bathtub, or a garden shed. Each model is one mesh around its own middle. Blocks without them.
local THROWN = { House = "CyclopsShed", Thing = "CyclopsThing" } :: { [string]: string }
local GROWN = { CyclopsShed = 1.35, CyclopsThing = 1.7, CyclopsRock = 1.5 } :: { [string]: number } -- its fist hides anything smaller
function HugeThrow.lump(what: string?): BasePart
	local set = ReplicatedStorage:FindFirstChild("CreaturePieces")
	local ready = set and set:FindFirstChild(what and THROWN[what] or "CyclopsRock")
	if ready and ready:IsA("BasePart") then
		local model = ready:Clone()
		model.Size *= GROWN[model.Name]
		model.Anchored, model.CanCollide, model.CanTouch, model.CanQuery = true, false, false, false
		model.Parent = workspace
		return model
	end
	local part = Instance.new("Part")
	part.Name, part.Material = "Lump", Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	if what == "House" then
		part.Size, part.Color = Vector3.new(12, 9, 12), Color3.fromHex("B08A5E")
		local roof = Instance.new("SpecialMesh")
		roof.MeshType, roof.Scale, roof.Parent = Enum.MeshType.Brick, Vector3.one, part
	elseif what == "Thing" then
		part.Size, part.Color, part.Material = Vector3.new(7, 6, 7), Color3.fromHex("9A6B3F"), Enum.Material.WoodPlanks
	else
		part.Size, part.Color, part.Material = Vector3.new(8, 7, 7.5), Color3.fromHex("7C8286"), Enum.Material.Slate
		local round = Instance.new("SpecialMesh")
		round.MeshType, round.Parent = Enum.MeshType.Sphere, part
	end
	part.Parent = workspace
	return part
end

-- kind: which zones. from: where it starts, if the zone does not say. arc: how much higher than straight it flies.
function HugeThrow.step(list: List, monster: BasePart, kind: string, time: number, arc: number, from: ((Instance) -> Vector3?)?)
	local map, index = monster.Parent, monster:GetAttribute("Index")
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == kind and zone:GetAttribute("Giant") == index and not list[zone] and time < (zone:GetAttribute("Lands") or 0) then
			local at = (if from then from(zone) else nil) or zone:GetAttribute("From") or monster.Position + Vector3.yAxis * 30
			list[zone] = { part = HugeThrow.lump(zone:GetAttribute("Holds") :: string?), from = at, start = time, spin = math.random() * 6 }
		end
	end
	for zone, one in list do
		local lands = zone:GetAttribute("Lands") :: number
		if not zone.Parent or time >= lands then
			one.part:Destroy()
			list[zone] = nil
		else
			local t = math.clamp((time - one.start) / math.max(0.1, lands - one.start), 0, 1)
			local to = (zone :: BasePart).Position
			local at = one.from:Lerp(to, t) + Vector3.yAxis * arc * 4 * t * (1 - t)
			if arc == 0 then -- it only falls
				at = one.from:Lerp(to, t * t)
			end
			one.part.CFrame = CFrame.new(at) * CFrame.Angles(t * 5, one.spin, t * 2)
		end
	end
end

function HugeThrow.clear(list: List)
	for zone, one in list do
		one.part:Destroy()
		list[zone] = nil
	end
end

return HugeThrow
