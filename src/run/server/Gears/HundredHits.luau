--!strict
-- Everywhere at once. Whoever uses it visits up to six monsters in a second and leaves nothing behind but a thin line on each. Then they stand
-- behind the last one, put the cap back on their pen, and all the hits land together. Nobody is hurt: monsters fall flat, giants lose their step,
-- and what stands close to a stroke breaks. Until then nothing can touch them, and nobody is really moved but once, to a place from which there
-- is a way home.
local Blow = require(script.Parent.Blow)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local HundredHits = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local ID = "HundredHits"
local FIRST, EVERY = 0.75, 0.18 -- seconds after the press until the first line is drawn, and from one to the next
local ENDS = 1.83 -- they stand still behind the last one
local AFTER = 0.9 -- so long after the hits nobody can touch them, or the film would end badly
local HIPS, LOUD = 3, 110
local BREAKS, LOOT = 5, 7 -- studs round a stroke

type Hit = { one: any, at: Vector3, when: number }
type Cast = { player: Player, hit: number, from: number, grade: any, level: number, hits: { Hit }, human: Humanoid?, moved: boolean, struck: boolean }
local casts: { Cast } = {}

-- Nobody else of them is near, or the end would be a hug.
local function alone(at: Vector3, but: any): boolean
	for _, one in Reach.beasts() do
		if one.beast ~= but and ((one.at - at) * FLAT).Magnitude < 7 and math.abs(one.at.Y - at.Y) < 8 then
			return false
		end
	end
	return true
end

-- Where somebody can stand for a blink beside a monster, on this side of it if there is room. feet: of the monster.
local function beside(feet: Vector3, way: Vector3, far: number, but: any): Vector3?
	for _, turn in { 0, 50, -50, 100, -100, 150, -150 } do
		local to = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(way)
		local foot = Reach.ground(feet + to * far + UP * 3, 8)
		if foot and math.abs(foot.Y - feet.Y) < 3 and Reach.clear(feet + UP * 3, foot + UP * 3) and Reach.free(foot + UP * HIPS) and not CapsuleService.Contains(foot + UP * HIPS) and (not but or alone(foot, but)) then
			return foot
		end
	end
	return nil
end

-- Is any of it in sight? Its feet may be behind a shelf.
local function seen(from: Vector3, feet: Vector3): boolean
	return Reach.clear(from, feet + UP) or Reach.clear(from, feet + UP * 3) or Reach.clear(from, feet + UP * 5)
end

-- From one to the next nearest that can be seen from there, or from where it began.
local function chain(ask: Reach.Ask): { any }
	local left, list = {}, {}
	for _, one in Reach.beasts() do
		if not one.prey and Blow.solid(one) and not one.beast.departing and (one.at - ask.root.Position).Magnitude <= ask.grade.range then
			table.insert(left, one)
		end
	end
	local here = ask.from
	while #list < ask.grade.count do
		local best, near = nil :: number?, math.huge
		for i, one in left do
			local gap = (one.at - here).Magnitude
			if gap < near and (seen(here, one.at) or seen(ask.from, one.at)) then
				best, near = i, gap
			end
		end
		if not best then
			break
		end
		local one = table.remove(left, best)
		table.insert(list, one)
		here = one.at + UP * 3
	end
	return list
end

function HundredHits.use(ask: Reach.Ask): string?
	if ask.player:GetAttribute("Carrying") then
		return "GearArms"
	elseif ask.player:GetAttribute("Promoted") then
		return "GearNot"
	elseif not Reach.ground(ask.root.Position, 8) then
		return "GearEdge"
	end
	local found = chain(ask)
	if #found == 0 then
		return "GearNone"
	end
	local hits: { Hit } = {}
	local send = {}
	local here = ask.root.Position
	for i = 1, ask.grade.count do -- with fewer monsters some of them get more than one
		local one = found[(i - 1) % #found + 1]
		local feet = Reach.ground(one.at + UP, 16)
		if feet then
			local way = (one.at - here) * FLAT
			way = if way.Magnitude > 1 then way.Unit else ask.way * FLAT
			way = CFrame.Angles(0, if i % 2 == 0 then 0.8 else -0.8, 0):VectorToWorldSpace(if way.Magnitude > 0.05 then way.Unit else Vector3.zAxis)
			local at = beside(feet, way, if one.power >= 3 then 8 else 5, nil) or feet
			local when = ask.now + FIRST + EVERY * (i - 1)
			table.insert(hits, { one = one, at = at, when = when })
			table.insert(send, { body = one.beast.model, at = at, to = feet, when = when, large = one.power >= 3 })
			here = at
		end
	end
	if #hits == 0 then
		return "GearNone"
	end
	local hit = ask.now + ask.grade.begins
	for _, one in found do -- from here on they only stare
		CreatureService.Stick(one.beast, ask.grade.begins + 0.1)
	end
	table.insert(casts, { player = ask.player, hit = hit, from = ask.now, grade = ask.grade, level = ask.level, hits = hits, human = Body.humanoid(ask.player), moved = false, struck = false })
	Reach.tell(ID, "Cast", ask.player, ask.root.Position, hit, ask.level, { from = ask.now, hits = send, rests = ask.now + ENDS })
	return nil
end

local function free(one: Cast)
	if one.human then
		Body.free(one.human, ID)
		one.human = nil
	end
	one.player:SetAttribute("FormsStill", nil)
	one.player:SetAttribute("AwayTill", nil)
end

-- Behind the last one, with the back to all of them. They stay where they began when there is no good place.
local function rest(one: Cast, now: number)
	local root, last = Body.root(one.player), one.hits[#one.hits]
	if not root then
		return
	end
	local middle = Vector3.zero
	for _, hit in one.hits do
		middle += hit.one.at / #one.hits
	end
	local way = (last.one.at - middle) * FLAT
	way = if way.Magnitude > 2 then way.Unit else ((last.one.at - root.Position) * FLAT + Vector3.zAxis * 0.01).Unit
	local feet = Reach.ground(last.one.at + UP, 16)
	local to: Vector3? = nil
	for _, far in if last.one.power >= 3 then { 14, 17, 11 } else { 10, 12, 8 } do
		to = to or (feet and beside(feet, way, far, last.one.beast))
	end
	local stays = not to or not Reach.home(to)
	local at = if stays then Reach.ground(root.Position, 8) or root.Position - UP * HIPS else to :: Vector3
	local face = (at - middle) * FLAT
	face = if face.Magnitude > 1 then face.Unit else root.CFrame.LookVector
	if not stays then
		Reach.put(one.player, at, face)
	end
	Reach.tell(ID, "Arrive", one.player, at, now, one.level, { face = face, middle = middle, stays = stays, hit = one.hit })
end

local function strike(one: Cast, now: number)
	local seen: { [any]: boolean }, places: { Vector3 } = {}, {}
	for _, hit in one.hits do
		local beast = hit.one.beast
		if not beast.model.Parent or seen[beast] then
			continue
		end
		seen[beast] = true
		local at = beast.model:GetPivot().Position
		Reach.stun(hit.one, one.player, ID, one.grade.daze)
		if Reach.safe(at, BREAKS) then
			local x, z = Floor.map(at)
			SmashService.Crush(x, z, BREAKS, 2)
			SmashService.Clear(x, z, BREAKS)
			GiantService.Flinch(x, z, 12, one.grade.giant)
		end
		table.insert(places, at)
	end
	Blow.loot(now, function(from)
		for _, at in places do
			local go = (from - at) * FLAT
			if go.Magnitude <= LOOT and math.abs(from.Y - at.Y) <= 6 then
				return if go.Magnitude > 0.3 then go.Unit else Vector3.zAxis, 9
			end
		end
		return nil, 0
	end)
	CreatureService.Noise("Clatter", one.hits[#one.hits].at, LOUD)
end

function HundredHits.step(now: number)
	Blow.step(now)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.human and not one.struck and not one.player:GetAttribute("AwayTill") then
			Body.hold(one.human, ID)
			one.player:SetAttribute("FormsStill", true)
			one.player:SetAttribute("AwayTill", one.hit + AFTER)
			CreatureService.LoseSight(one.player)
		end
		if not one.moved and now >= one.from + ENDS then
			one.moved = true
			rest(one, now)
		end
		if not one.struck and now >= one.hit then
			one.struck = true
			strike(one, now)
		end
		if now >= one.hit + AFTER then
			table.remove(casts, i)
			free(one)
		end
	end
end

function HundredHits.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.player == player then
			table.remove(casts, i)
			free(one)
			if not one.struck then
				Reach.tell(ID, "Off", player, one.hits[1].at, now, one.level)
			end
		end
	end
end

function HundredHits.clear()
	for _, one in casts do
		free(one)
	end
	table.clear(casts)
	Blow.clear()
end

return HundredHits
