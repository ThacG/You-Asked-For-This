--!strict
-- Nobody loses the way home to a teleport. Every problem and monster that puts somebody down elsewhere asks here first.
-- Pure rules in map space: the capsule's door is at 0, 0.
local Grid = require(script.Parent.Creatures.Grid)

local Homeward = {}

Homeward.Near = 45 -- this close to the capsule nobody is moved
Homeward.Hop = 25 -- how far somebody without a partner is moved, at most
Homeward.Least = 8 -- less would not be noticed
Homeward.Walk = 40 -- and it is never further than this on foot, so not behind a long wall
Homeward.Calm = 18 -- not into the arms of a monster

export type Who = { x: number, z: number, laden: boolean, carried: boolean } -- laden: arms full of a target, a colleague, heavy loot or parts

function Homeward.of(player: Player, root: BasePart, x: number, z: number): Who
	return {
		x = x, z = z, carried = root:FindFirstChild("Carried") ~= nil,
		laden = player:GetAttribute("Carrying") ~= nil or (player:GetAttribute("TaskBag") :: number? or 0) > 0,
	}
end

-- From the capsule, whatever the storey: right above it counts as near too.
function Homeward.away(at: Grid.Point): number
	return math.sqrt(at.x ^ 2 + (at.z - Grid.Storey(at.z) * 400) ^ 2)
end

-- May a monster grab them and carry them along? Whatever is in their arms stays where they were.
function Homeward.grabs(who: Who): boolean
	return not who.carried and Homeward.away(who) >= Homeward.Near
end

-- May they suddenly stand somewhere else?
function Homeward.moves(who: Who): boolean
	return not who.laden and Homeward.grabs(who)
end

-- How far it is on foot from the capsule to everywhere. Walls only ever break, so it stays an upper limit for the whole contract.
function Homeward.map(floor: Grid.Floor): { [number]: number }
	return Grid.search(floor, { x = 0, z = 2 }, math.huge).cost
end

-- A free spot close by for somebody without a partner, or nothing. home: from Homeward.map. It is never further from the capsule than
-- before, neither in a straight line nor on foot.
function Homeward.hop(floor: Grid.Floor, home: { [number]: number }, from: Grid.Point, random: any, hunters: { Grid.Point }?): Grid.Point?
	local start = Grid.nearest(floor, from.x, from.z)
	local before = start and home[start]
	if not before then
		return nil
	end
	local away, storey, list = Homeward.away(from), Grid.Storey(from.z), {}
	for _, id in Grid.search(floor, from, Homeward.Walk).reached do
		local at = Grid.at(floor, id)
		local far = math.sqrt((at.x - from.x) ^ 2 + (at.z - from.z) ^ 2)
		if far >= Homeward.Least and far <= Homeward.Hop and Grid.Storey(at.z) == storey and home[id] and home[id] <= before and Homeward.away(at) <= away then
			local calm = true
			for _, hunter in hunters or {} do
				calm = calm and (hunter.x - at.x) ^ 2 + (hunter.z - at.z) ^ 2 > Homeward.Calm ^ 2
			end
			if calm then
				table.insert(list, at)
			end
		end
	end
	return if #list > 0 then list[random:NextInteger(1, #list)] else nil
end

return Homeward
