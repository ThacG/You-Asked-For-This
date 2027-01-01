--!strict
-- Reserve clear cells on the same connected floor as the doors.
local Grid = require(script.Parent.Creatures.Grid)
local Candy = require(game:GetService("ReplicatedStorage").Run.Candy)
local Cold = require(game:GetService("ReplicatedStorage").Run.Cold)
local DepthMap = {}

function DepthMap.new(layout: any, plan: any, loot: { Vector3 }, seed: number)
	local floor = if plan then Grid.new(layout, plan, 2) else nil
	local reach = if floor then Grid.search(floor, { x = 0, z = 0 }, math.huge) else nil
	local spots = {} :: { any }
	local safe = if layout then layout.Safe else 20
	local function add(x: number, z: number, room: number)
		local id = floor and Grid.nearest(floor, x, z)
		if floor and not (id and reach.cost[id]) or plan and plan.rooms[room] and plan.rooms[room].locked then
			return
		end
		local p = if floor then Grid.at(floor, id) else { x = x, z = z }
		if p.x ^ 2 + p.z ^ 2 < (safe + 4) ^ 2 or plan and plan.lake and Cold.cell(plan.lake, p.x, p.z) or plan and plan.river and (Candy.near(plan.river, p.x, p.z) < Candy.Half + 3 or Candy.caught(plan.caramel, p.x, p.z) or Candy.caught(plan.jellies, p.x, p.z)) or plan and plan.volcano and p.z > 74 then -- nothing to do on thin ice, in the chocolate, in caramel or in jelly, nor where the lava comes
			return
		end
		for _, other in spots do
			if (p.x - other.x) ^ 2 + (p.z - other.z) ^ 2 < 25 then
				return
			end
		end
		table.insert(spots, { x = p.x, z = p.z, room = room, walk = if id then reach.cost[id] else math.abs(x) + z })
	end
	if plan then
		for _, p in plan.loot do
			add(p.x, p.z, p.room)
		end
		for i, r in plan.rooms do
			if r.kind ~= "Stairs" then
				add(r.box.x, r.box.z, i)
			end
		end
		-- A volcano keeps its tasks on the top terrace, so it needs more places up there than the loot gives.
		if plan.volcano then
			for x = -150, 150, 25 do
				for z = 20, 70, 25 do
					for i, r in plan.rooms do
						if math.abs(x - r.box.x) < r.box.w / 2 and math.abs(z - r.box.z) < r.box.d / 2 then
							add(x, z, i)
							break
						end
					end
				end
			end
		end
	else
		for i, p in loot do
			add(p.X, p.Z, i)
		end
	end
	Random.new(seed + 812):Shuffle(spots)
	return { spots = spots, free = table.clone(spots), floor = floor, used = {} :: { [number]: number }, safe = safe }
end

function DepthMap.take(s: any, far: boolean?): any
	local best, score = nil, -math.huge
	for i, p in s.free do
		local value = if far then p.walk else -(s.used[p.room] or 0)
		if value > score then
			best, score = i, value
		end
	end
	if not best then
		return nil
	end
	local p = table.remove(s.free, best)
	s.used[p.room] = (s.used[p.room] or 0) + 1
	return p
end

-- Nothing new within so many studs of these.
function DepthMap.avoid(s: any, taken: { any }, gap: number)
	for i = #s.free, 1, -1 do
		for _, other in taken do
			if (s.free[i].x - other.x) ^ 2 + (s.free[i].z - other.z) ^ 2 < gap * gap then
				table.remove(s.free, i)
				break
			end
		end
	end
end

function DepthMap.near(s: any, x: number, z: number): any
	local best, gap = nil, math.huge
	if s.floor then
		local id = Grid.nearest(s.floor, x, z)
		if id then
			local p = Grid.at(s.floor, id)
			if p.x ^ 2 + p.z ^ 2 >= (s.safe + 4) ^ 2 and Grid.path(s.floor, { x = 0, z = 0 }, p) then
				return p
			end
		end
	end
	for _, p in s.spots do
		local d = (p.x - x) ^ 2 + (p.z - z) ^ 2
		if d < gap then
			best, gap = p, d
		end
	end
	return best
end

-- Where the thing of a task waits. In a volcano on the highest terrace, because the lava takes the others.
function DepthMap.home(s: any, plan: any): any
	if not plan.volcano or plan.chicken.z <= 74 then
		return plan.chicken
	end
	return DepthMap.near({ spots = s.spots }, plan.chicken.x, 60)
end
return DepthMap
