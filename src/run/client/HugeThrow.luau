--!strict
-- What one of the huge ones throws or lets fall: half a house, a wardrobe, a canoe. It flies from where the zone says it came from to the
-- ring on the ground. Plain blocks, only for the eye. Whoever draws the monster keeps the list and steps it.
local HugeThrow = {}

type Lump = { part: BasePart, from: Vector3, start: number, spin: number }
export type List = { [Instance]: Lump }

function HugeThrow.lump(what: string?): BasePart
	local part, house = Instance.new("Part"), what == "House"
	part.Name, part.Size, part.Color = "Lump", if house then Vector3.new(9, 8, 11) else Vector3.new(5, 4, 6), Color3.fromHex(if house then "B08A5E" else "9A6B3F")
	part.Material = Enum.Material.WoodPlanks
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Parent = true, false, false, false, workspace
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
