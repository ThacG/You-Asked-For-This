--!strict
-- Straight roads through a building: a car comes out of one wall and disappears into another. Pure rules in map space.
local Smash = require(script.Parent.Parent.Smash)

local Lanes = {}

-- x0, z0 and x1, z1: where the road meets the two walls. dx, dz: from the first to the second one.
export type Lane = { x0: number, z0: number, x1: number, z1: number, dx: number, dz: number, long: number }

Lanes.Half = 3.8 -- of a car, across
Lanes.Shortest, Lanes.Most = 74, 7
local PORTAL = 6.1 -- half a tunnel. The wall has to be there for all of it

-- The face of the wall that ends a road. way: 1 or -1, the direction the road runs in.
local function face(plan: any, alongX: boolean, middle: number, from: number, way: number): number?
	local best: number?
	for _, wall in plan.walls do
		local at, across, thick, wide = wall.x, wall.z, wall.w, wall.d
		if not alongX then
			at, across, thick, wide = wall.z, wall.x, wall.d, wall.w
		end
		local near = at - way * thick / 2
		local gap = (near - from) * way
		if gap > -1 and gap < 8 and across - wide / 2 <= middle - PORTAL and across + wide / 2 >= middle + PORTAL and (not best or gap < (best - from) * way) then
			best = near
		end
	end
	return best
end

-- The longest ones first. Nothing that stands there can stop a car unless nothing in the world moves it.
function Lanes.find(plan: any, layout: any): { Lane }
	local fixed = {}
	for _, thing in plan.things do
		if Smash.Class[thing.kind] == "Fixed" then
			table.insert(fixed, thing)
		end
	end
	local room = {} -- which room every square belongs to
	for _, one in plan.rooms do
		for c = one.c, one.c + one.w - 1 do
			for r = one.r, one.r + one.h - 1 do
				room[r * 100 + c] = one.id
			end
		end
	end
	local solid = layout.blocked({ walls = plan.walls, things = fixed, rooms = plan.rooms, links = plan.links }, Lanes.Half + 0.7)
	local cell, half, step = layout.Cell, layout.Half, layout.Step
	local far = layout.Side - 1
	local list: { Lane } = {}
	for _, alongX in { true, false } do
		for k = 1, layout.Grid do
			local middle = (k - 0.5) * cell -- counted from the edge of the building
			local start: number?
			for s = 0, far + 1 do
				local along = s * step
				local c, r = if alongX then along // cell + 1 else k, if alongX then k else along // cell + 1
				local id = room[r * 100 + c]
				local column, row = if alongX then s else middle / step, if alongX then middle / step else s
				if s <= far and id and id ~= 1 and not solid[row * layout.Side + column + 1] then
					start = start or along
				elseif start then
					local shift = if alongX then half else 0 -- x runs from -half, z from 0
					local line = if alongX then middle else middle - half
					local a, b = face(plan, alongX, line, start - shift, -1), face(plan, alongX, line, along - step - shift, 1)
					if a and b and b - a >= Lanes.Shortest then
						table.insert(list, if alongX then { x0 = a, z0 = line, x1 = b, z1 = line, dx = 1, dz = 0, long = b - a } else { x0 = line, z0 = a, x1 = line, z1 = b, dx = 0, dz = 1, long = b - a })
					end
					start = nil
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return if a.long ~= b.long then a.long > b.long elseif a.x0 ~= b.x0 then a.x0 < b.x0 else a.z0 < b.z0
	end)
	return table.move(list, 1, math.min(#list, Lanes.Most), 1, {})
end

-- Is somebody in the way of a car whose nose moved from here to there? body: how thick they are. All counted along the road.
function Lanes.meets(lane: Lane, back: boolean, x: number, z: number, from: number, to: number, body: number): boolean
	local along, across = (x - lane.x0) * lane.dx + (z - lane.z0) * lane.dz, math.abs((x - lane.x0) * lane.dz + (z - lane.z0) * lane.dx)
	if back then
		along = lane.long - along
	end
	return across < Lanes.Half + body and along > from - body and along < to + body
end

return Lanes
