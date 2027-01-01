--!strict
local Grid = require(script.Parent.Creatures.Grid)
local Settings = require(game:GetService("ReplicatedStorage").Run.RunConfig).Trouble
local Trouble = {}

function Trouble.new()
	return { level = 0, noise = 0, heard = -10 }
end
function Trouble.noise(s: any, now: number, loud: number)
	if loud >= Settings.Loud and now - s.heard >= Settings.Gap then
		s.heard, s.noise = now, math.min(Settings.MaxNoise, s.noise + Settings.Noise)
	end
end
function Trouble.step(s: any, elapsed: number, seconds: number, open: boolean, stolen: boolean, caught: boolean): number
	local score = elapsed / seconds + s.noise + (if open then Settings.Open else 0) + (if stolen then Settings.Stolen else 0)
	for i, need in Settings.Levels do
		if score >= need then
			s.level = math.max(i, s.level)
		end
	end
	if caught or seconds - elapsed <= Settings.Last then
		s.level = 4
	end
	return s.level
end

local function blocked(layout: any, plan: any, rect: any)
	local copy = table.clone(plan)
	copy.walls = table.clone(plan.walls)
	for _, shift in plan.shifts or {} do
		table.insert(copy.walls, shift.wall)
	end
	if rect then
		table.insert(copy.walls, rect)
	end
	return Grid.new(layout, copy, 2)
end

-- A shutter needs a wall on both sides, so it only comes down in a real doorway.
Trouble.Widest = 16
local function doorway(plan: any, rect: any): boolean
	local along = rect.w > rect.d
	local half, sides = math.max(rect.w, rect.d) / 2 + 1, 0
	for _, side in { -1, 1 } do
		local x, z = rect.x + (if along then side * half else 0), rect.z + (if along then 0 else side * half)
		for _, wall in plan.walls do
			if math.abs(x - wall.x) <= wall.w / 2 + 0.5 and math.abs(z - wall.z) <= wall.d / 2 + 0.5 then
				sides += 1
				break
			end
		end
	end
	return sides == 2
end

-- Even if every moving door shuts, no walkable cell may be cut off.
function Trouble.gate(layout: any, plan: any, to: any): (any, any)
	local start = { x = 0, z = 0 }
	local original = blocked(layout, plan, nil)
	local path = Grid.path(original, start, to)
	if not path then
		return nil, nil
	end
	local reach = Grid.search(original, start, math.huge)
	local options = {}
	for _, link in plan.links do
		if link.width and link.width <= Trouble.Widest and plan.rooms[link.a].kind ~= "Stairs" and plan.rooms[link.b].kind ~= "Stairs" and link.x ^ 2 + link.z ^ 2 > (layout.Safe + 12) ^ 2 then
			local gap = math.huge
			local from = start
			for _, p in path do
				local dx, dz = p.x - from.x, p.z - from.z
				local t = math.clamp(((link.x - from.x) * dx + (link.z - from.z) * dz) / math.max(1, dx * dx + dz * dz), 0, 1)
				gap = math.min(gap, (link.x - from.x - dx * t) ^ 2 + (link.z - from.z - dz * t) ^ 2)
				from = p
			end
			local across = plan.rooms[link.a].box.x < link.x and plan.rooms[link.b].box.x > link.x
				or plan.rooms[link.b].box.x < link.x and plan.rooms[link.a].box.x > link.x
			table.insert(options, { gap = gap, rect = { x = link.x, z = link.z, w = if across then 1 else link.width, d = if across then link.width else 1 } })
		end
	end
	table.sort(options, function(a, b)
		return a.gap < b.gap
	end)
	for i, candidate in options do
		if i > 6 then
			break
		end
		local rect = candidate.rect
		if not doorway(plan, rect) or not Grid.open(original, rect.x, rect.z) then
			continue
		end
		local floor = blocked(layout, plan, rect)
		local after = Grid.search(floor, start, math.huge)
		local safe = true
		for _, id in reach.reached do
			if not floor.blocked[id] and not after.cost[id] then
				safe = false
				break
			end
		end
		if safe and Grid.open(floor, to.x, to.z) and Grid.path(floor, start, to) then
			return rect, floor
		end
	end
	return nil, nil
end
return Trouble
