--!strict
-- The survey belongs to this contract, including when the red pen replaces it.
local Run = game:GetService("ReplicatedStorage").Run
local Players = game:GetService("Players")
local Meets = require(Run.Meets)
local Volcano = require(Run.Volcano)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Stop = require(script.Parent.Parent.LunchClock)
local Floor = require(script.Parent.Parent.Floor)
local Creature = require(script.Parent.CreatureService)
local Capsule = require(script.Parent.CapsuleService)

local Meet = {}
local active: any
local function clear(player: Player)
	for _, name in { "MeetPace", "MeetNoise", "MeetStep", "ColdHole" } do
		player:SetAttribute(name, nil)
	end
end

function Meet.unload()
	if not active then
		return
	end
	for _, player in Players:GetPlayers() do
		clear(player)
	end
	for _, name in { "MeetFlood", "MeetLava", "MeetSpots", "SnowMask", "Ash", "AfterLava", "Steam" } do
		active.map.folder:SetAttribute(name, nil)
	end
	active.map.meetDrift = nil
	Creature.Meet = nil
	Grid.Steam = nil
	active = nil
end

local function survey(map: any, row: any)
	local floor = if row.shade then Grid.new(map.layout, map.plan, 1) else nil
	local sx, sz = 1, 0
	if floor then
		local sun = game:GetService("Lighting"):GetSunDirection()
		if sun then
			local direction = Capsule.Threshold:VectorToObjectSpace(sun)
			local length = math.sqrt(direction.X ^ 2 + direction.Z ^ 2)
			if length > 0.001 then
				sx, sz = -direction.X / length, direction.Z / length
			end
		end
	end
	return Meets.survey(row.shade, function(x, z)
		if floor then
			return Grid.solid(floor, x, z)
		end
		for _, stream in map.plan.volcano.streams do
			if math.abs(stream.x - x) <= Volcano.Stream / 2 + row.margin and z >= stream.z0 - row.margin then
				return true
			end
		end
		return false
	end, sx, sz)
end

function Meet.patches(map: any, row: any, seed: number, spots: { Vector3 })
	local layout = map.layout
	local foot = layout.walk(map.plan, layout.Body.Player)
	local reserved = if row.travel then {} else table.clone(spots)
	if not row.travel then
		for _, point in map.objective or {} do
			table.insert(reserved, point)
		end
	end
	local function free(x: number, z: number, r: number): boolean
		for _, at in reserved do
			if (at.X - x) ^ 2 + (at.Z - z) ^ 2 < (r - 4) ^ 2 then
				return false
			end
		end
		for u = -r, r, layout.Step do
			for v = -r, r, layout.Step do
				if u * u + v * v > r * r then
					continue
				end
				local i = math.round((z + v) / layout.Step) * layout.Side + math.round((x + u + layout.Half) / layout.Step) + 1
				if not foot[i] then
					return false
				end
			end
		end
		return true
	end
	return Meets.spots(row, seed, free, map.plan.height)
end

local function encode(list: { any }): string
	local words = {}
	for _, p in list do
		local word = string.format("%.3f,%.3f,%.3f,%.3f", p.x, p.z, p.y, p.r)
		if p.heights then
			for _, height in p.heights do
				word ..= string.format(",%.3f", height)
			end
			word ..= string.format(",%.3f,%.3f", p.delay or 0, p.paused or -1)
		end
		table.insert(words, word)
	end
	return table.concat(words, ";")
end

Stop.watch(function(inside, clock)
	local now = active
	local caught = {}
	if now and now.kind == "Moon" then
		local since = clock - (now.map.folder:GetAttribute("OpenAt") or clock)
		for _, p in now.spots do
			local x, z, y = Meets.ball(p, since)
			if not p.paused and inside(Capsule.Threshold:PointToWorldSpace(Vector3.new(-x, y, z))) then
				p.paused = since
				table.insert(caught, p)
			end
		end
		if #caught > 0 then
			now.map.folder:SetAttribute("MeetSpots", encode(now.spots))
		end
	end
	return function(dt)
		if active ~= now or #caught == 0 then
			return
		end
		for _, p in caught do
			p.paused, p.delay = nil, (p.delay or 0) + dt
		end
		now.map.folder:SetAttribute("MeetSpots", encode(now.spots))
	end
end)

-- Use body height for floating water. Ground hazards end at a jump.
local function contact(now: any, x: number, z: number, y: number?): boolean
	local map = now.map
	if now.kind == "Volcano" then
		local land, k = map.plan.volcano, Volcano.terrace(z)
		local top = Volcano.floor(k) + now.row.depth
		return z > 0
			and z <= Volcano.Back
			and x >= land.left
			and x <= land.right
			and Meets.dry(map.folder:GetAttribute("LavaLevel") or Volcano.Low, k)
			and not Volcano.stream(land, x, z)
			and Volcano.height(land, x, z) < top
			and (not y or y <= top + 3)
	end
	for _, p in now.spots do
		local cx, cz, cy = p.x, p.z, p.y
		if now.kind == "Moon" then
			cx, cz, cy = Meets.ball(p, now.since)
		end
		local d = (cx - x) ^ 2 + (cz - z) ^ 2
		if d > p.r ^ 2 then
			continue
		end
		if now.kind == "Moon" then
			if not p.paused and d + ((y or cy - p.r + 1.2) - cy) ^ 2 <= p.r ^ 2 then
				return true
			end
		elseif not y or math.abs(y - cy) < 4.4 then
			return true
		end
	end
	return false
end

local function drift(now: any, position: Vector3, clock: number): Vector3?
	local x, z = Floor.map(position)
	local y = position.Y - Capsule.Threshold.Y
	for _, p in now.spots do
		if p.paused or math.abs(p.x - x) > 14 or math.abs(p.z - z) > 14 then
			continue
		end
		local a, b, c = Meets.ball(p, now.since)
		if (a - x) ^ 2 + (b - z) ^ 2 + (c - y) ^ 2 > p.r ^ 2 then
			continue
		end
		local u, v, h = Meets.ball(p, clock - now.map.folder:GetAttribute("OpenAt"))
		return Capsule.Threshold:VectorToWorldSpace(Vector3.new(a - u, h - c, v - b))
	end
	return nil
end

function Meet.load(map: any, sheet: any, spots: { Vector3 })
	local place = map.id or (sheet.spec and sheet.spec.location)
	if not place then
		return
	end
	local now: any = { map = map, spots = {}, wet = {}, since = 0 }
	for _, id in sheet.twists do
		local row = Meets.get(id, place)
		if not row then
			continue
		end
		active = now
		if id == "Snow" then
			map.folder:SetAttribute("Ash", place == "Volcano")
			map.folder:SetAttribute("SnowMask", survey(map, row))
		elseif id == "Lava" then
			map.folder:SetAttribute("MeetLava", place)
			now.lava = row
			if row.limit then
				now.kind, now.row = place, row
			end
		elseif id == "Flood" then
			map.folder:SetAttribute("MeetFlood", place)
			now.kind, now.row = place, row
			if row.least then
				now.spots = Meet.patches(map, row, sheet.seed, spots)
				map.folder:SetAttribute("MeetSpots", encode(now.spots))
			end
		end
	end
	if now.kind == "Moon" then
		map.meetDrift = function(at: Vector3, clock: number): Vector3?
			return drift(now, at, clock)
		end
	end
	if now.kind == "Moon" or now.kind == "Desert" or now.kind == "Arctic" then
		Creature.Meet = function(x: number, z: number): number
			return if contact(now, x, z) and not Stop.inside(map.place(Vector3.new(x, 2, z)).Position) then now.row.pace else 1
		end
	end
end

function Meet.cool(strike: any)
	local now = active
	if not now or not now.lava or strike.why ~= "Lava" then
		return
	end
	local list = now.spots
	local x, z = strike.x, strike.z
	local at = now.map.place(Vector3.new(x, 0, z)).Position
	if not now.lava.limit then
		local offset = Capsule.Threshold:PointToObjectSpace(at)
		x, z = -offset.X, offset.Z
	end
	-- Stone lasts just long enough to show the all clear. Holes last until displaced.
	if not now.lava.limit then
		list = now.stones or {}
		now.stones = list
	end
	table.insert(
		list,
		{ x = x, z = z, y = at.Y - Capsule.Threshold.Y, r = strike.radius, at = at, over = workspace:GetServerTimeNow() + (now.lava.stone or 0) }
	)
	if now.lava.limit and #list > now.lava.limit then
		table.remove(list, 1)
	end
	now.map.folder:SetAttribute("AfterLava", encode(list))
end

function Meet.step(clock: number, since: number, outside: any)
	local now = active
	if not now then
		return
	end
	if now.stones then
		local changed = false
		for i = #now.stones, 1, -1 do
			if now.stones[i].over <= clock then
				table.remove(now.stones, i)
				changed = true
			end
		end
		if changed then
			now.map.folder:SetAttribute("AfterLava", encode(now.stones))
		end
	end
	if not now.kind or now.kind == "Underwater" then
		return
	end
	now.since = since
	local seen = {}
	for _, one in outside() do
		local player, at = one.player, one.root.Position
		if player:GetAttribute("AwayTill") or player:GetAttribute("LunchBy") or Stop.inside(at) then
			continue
		end
		seen[player] = true
		local x, z = Floor.map(at)
		local inside = contact(now, x, z, at.Y - Capsule.Threshold.Y)
		if inside and now.row.wet then
			now.wet[player] = clock + now.row.wet
		end
		local wet = inside or (now.wet[player] or 0) > clock
		player:SetAttribute("MeetPace", if inside then now.row.pace else nil)
		player:SetAttribute("MeetNoise", if wet then now.row.loud else nil)
		player:SetAttribute("MeetStep", if wet then now.kind else nil)
		player:SetAttribute("ColdHole", if inside and now.kind == "Arctic" then true else nil)
	end
	for _, player in Players:GetPlayers() do
		if not seen[player] then
			clear(player)
		end
	end
end

return Meet
