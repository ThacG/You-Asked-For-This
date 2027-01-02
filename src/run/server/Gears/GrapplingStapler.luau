--!strict
-- A chain of paper clips with a staple at its end. Light loot and colleagues come to you, a small monster stumbles, and a wall or a ledge
-- pulls you to it. Every way and every landing is checked first, so nobody ends up in a wall, outside or where there is no way home.
-- The server says where and when, the flying body moves itself, see src/run/client/Controllers/GearController.
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local Stapler = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local HIPS = 3
local LEDGE = 8 -- an edge this far over the staple can still be reached
type Load = { id: number, by: Player, from: Vector3, to: Vector3, starts: number, lands: number }
local loads: { Load } = {}

-- Is there room for a body all along this way? The first studs are where it stands now.
local function roomy(points: { Vector3 }): boolean
	local far = Rules.long(points)
	for at = 3, far, 4 do
		if not Reach.free(Rules.along(points, at / far)) then
			return false
		end
	end
	return Reach.free(points[#points])
end

-- Sends somebody through the air.
local function fly(ask: Reach.Ask, player: Player, points: { Vector3 }, hook: Vector3)
	local lands = ask.now + Rules.flight(points, ask.grade.speed)
	player:SetAttribute("Pulled", lands)
	local way: { [string]: any } = { who = player.UserId, stops = lands, hook = hook }
	for i, point in points do
		way["p" .. i] = point
	end
	Reach.tell("GrapplingStapler", "Pull", ask.player, points[1], ask.now, ask.level, way)
end

local function mate(ask: Reach.Ask, one: any): string?
	if one.player:GetAttribute("Promoted") then
		return "GearBig"
	end
	local feet = Reach.beside(ask.root, one.at, 4, true)
	if not feet or not Reach.home(feet) then
		return "GearRoom"
	end
	local _, z = Floor.map(one.at)
	local before, after = (one.at - CapsuleService.Threshold.Position).Magnitude, (feet - CapsuleService.Threshold.Position).Magnitude
	if after > before + 2 and (before < 25 or z < 12 or (Reach.Left and Reach.Left(ask.now) < Rules.Late)) then -- nobody is pulled away from the way home
		return "GearHome"
	end
	local points = { one.at, feet + UP * HIPS }
	if not roomy(points) then
		return "GearRoom"
	end
	fly(ask, one.player, points, one.at)
	return nil
end

local function loot(ask: Reach.Ask, one: any): string?
	local feet = Reach.beside(ask.root, one.at, 2.5, false) or Reach.ground(ask.root.Position, 12)
	if not feet then
		return "GearRoom"
	end
	local lands = ask.now + Rules.flight({ one.at, feet }, ask.grade.speed)
	table.insert(loads, { id = one.id, by = ask.player, from = one.at, to = feet, starts = ask.now, lands = lands })
	Reach.tell("GrapplingStapler", "Loot", ask.player, one.at, ask.now, ask.level, { to = feet, stops = lands })
	return nil
end

local function wall(ask: Reach.Ask, hit: any): string?
	if ask.player:GetAttribute("Promoted") then -- a giant does not fit there
		return "GearNot"
	end
	local at, normal = hit.Position, hit.Normal
	local why = Reach.holds(ask.from, hit)
	if why then
		return why
	end
	local points: { Vector3 }, feet: Vector3? = {}, nil
	if normal.Y > 0.6 then
		feet = at
		points = { ask.root.Position, at + UP * HIPS }
	else
		local out = (normal * FLAT).Unit
		local front = at + out * 1.8
		local edge = Reach.ground(at - out * 1.3 + UP * LEDGE, LEDGE + 0.5)
		if edge and Reach.clear(front, Vector3.new(front.X, edge.Y + HIPS, front.Z)) and Reach.free(edge + UP * HIPS) then
			feet = edge
			points = { ask.root.Position, Vector3.new(front.X, edge.Y + HIPS, front.Z), edge + UP * HIPS }
		else
			feet = Reach.ground(front, 80)
			points = { ask.root.Position, front }
		end
	end
	if not feet or CapsuleService.Contains(points[#points]) then
		return "GearRoom"
	elseif not roomy(points) or not Reach.home(feet) then
		return "GearRoom"
	end
	fly(ask, ask.player, points, at)
	return nil
end

function Stapler.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local hit = Reach.cast(ask.from, ask.way * grade.range)
	local list: { any } = {}
	for _, one in Reach.mates(ask.player, ask.now) do
		table.insert(list, { at = one.at, player = one.player, does = mate })
	end
	for _, one in Reach.beasts() do
		if not one.prey then
			table.insert(list, { at = one.at, beast = one })
		end
	end
	local busy = {}
	for _, one in loads do
		busy[one.id] = true
	end
	for _, item in StorageService.Lying() do
		if not item.heavy and not busy[item.id] and not StorageService.Weight(item.id) and not CapsuleService.Contains(item.position) then
			table.insert(list, { at = item.position, id = item.id, does = loot })
		end
	end
	local one = Rules.pick(list, ask.from, ask.way, grade.range, 3, function(what)
		return Reach.clear(ask.from, what.at + UP * (if what.id then 0.4 else 0))
	end)
	if one and one.beast then
		if one.beast.power >= 3 then
			return "GearBig"
		end
		Reach.stun(one.beast, ask.player, "Staple", grade.trip)
		Reach.tell("GrapplingStapler", "Snag", ask.player, one.at, ask.now, ask.level)
		return nil
	elseif one then
		return one.does(ask, one)
	end
	return if hit then wall(ask, hit) else "GearFar"
end

local function high(id: number): number
	return StorageService.High(id) / 2
end

function Stapler.step(now: number)
	for i = #loads, 1, -1 do
		local one = loads[i]
		if not StorageService.At(one.id) then -- somebody was quicker
			table.remove(loads, i)
		elseif now >= one.lands then
			table.remove(loads, i)
			StorageService.Return(one.id, one.to)
		else
			local share = (now - one.starts) / (one.lands - one.starts)
			StorageService.Float(one.id, one.from:Lerp(one.to, share) - UP * (high(one.id) * (1 - share)) + UP * 3 * share * (1 - share))
		end
	end
end

-- Whatever is on its way lands at once.
function Stapler.drop(player: Player, _: number)
	player:SetAttribute("Pulled", nil)
	for i = #loads, 1, -1 do
		local one = loads[i]
		if one.by == player then
			table.remove(loads, i)
			if StorageService.At(one.id) then
				StorageService.Return(one.id, one.to)
			end
		end
	end
end

function Stapler.clear()
	while #loads > 0 do
		local one = table.remove(loads) :: Load
		if StorageService.At(one.id) then
			StorageService.Return(one.id, one.to)
		end
	end
end

return Stapler
