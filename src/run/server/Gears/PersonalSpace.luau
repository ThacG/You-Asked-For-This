--!strict
-- A raised hand, and everything around keeps its distance: monsters and loose things fly away, giants lose their step, the furniture and the
-- inner walls close by break. Colleagues fly too, without harm.
local Blow = require(script.Parent.Blow)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local InflatableBoss = require(script.Parent.InflatableBoss)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local PersonalSpace = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 90
local HIGH = 14 -- so far above and below it is felt
local LEAST = 10 -- studs that everybody flies, and how far outside of the circle they end up
local WAVES = { { 0, 0.34 }, { 0.1, 0.62 }, { 0.2, 0.9 } } -- seconds after the blow, and the share of the circle it has broken by then
local WALLS = 0.5 -- inner walls within this share of it

type Cast = { player: Player, at: Vector3, hit: number, grade: any, level: number, wave: number }
local casts: { Cast } = {}

function PersonalSpace.use(ask: Reach.Ask): string?
	local at = Reach.ground(ask.root.Position, 12)
	if not at then
		return "GearNot"
	end
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, at = at, hit = hit, grade = ask.grade, level = ask.level, wave = 0 })
	Reach.tell("PersonalSpace", "Cast", ask.player, at, hit, ask.level, { from = ask.now, radius = ask.grade.radius, high = Reach.high(at) })
	return nil
end

local function outwards(at: Vector3, from: Vector3, radius: number): (Vector3?, number)
	local go = (at - from) * FLAT
	if go.Magnitude > radius or math.abs(at.Y - from.Y) > HIGH then
		return nil, 0
	end
	return if go.Magnitude > 0.3 then go.Unit else Vector3.zAxis, math.max(LEAST, radius + 4 - go.Magnitude)
end

local function blow(one: Cast, now: number)
	local radius, grade = one.grade.radius, one.grade
	for _, beast in Reach.beasts() do
		local way, far = outwards(beast.at, one.at, radius)
		if way and Blow.solid(beast) then
			Blow.beast(beast, way, if beast.prey then math.min(far, 12) else far, one.player, "PersonalSpace", if beast.prey then 1 else grade.daze, one.level, now)
		end
	end
	for _, mate in Reach.mates(one.player, now) do
		local way, far = outwards(mate.at, one.at, radius)
		if way then
			local home = not Reach.safe(mate.at + way * 6, 0) -- in front of the door they only hop
			Reach.tell("PersonalSpace", "Bounce", one.player, mate.at, now, one.level, { who = mate.player.UserId, push = UP * (26 + far * 0.6) + (if home then Vector3.zero else way * (22 + far)) })
		end
	end
	Blow.loot(now, function(at)
		return outwards(at, one.at, radius)
	end)
	InflatableBoss.prick(one.at, radius * 0.8, now)
	local x, z = Floor.map(one.at)
	GiantService.Flinch(x, z, radius, grade.giant)
	CreatureService.Noise("Clatter", one.at, LOUD)
end

function PersonalSpace.step(now: number)
	Blow.step(now)
	for i = #casts, 1, -1 do
		local one = casts[i]
		local root = now < one.hit and one.player.Character and one.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then -- it happens where they are then
			one.at = Reach.ground(root.Position, 12) or one.at
		end
		while WAVES[one.wave + 1] and now >= one.hit + WAVES[one.wave + 1][1] do
			one.wave += 1
			if one.wave == 1 then
				blow(one, now)
			end
			local x, z = Floor.map(one.at)
			local wide = one.grade.radius * WAVES[one.wave][2]
			if WAVES[one.wave][2] >= WALLS and WAVES[one.wave - 1][2] < WALLS then
				SmashService.Breach(x, z, one.grade.radius * WALLS * 1.6, 3)
			end
			SmashService.Crush(x, z, wide, 2)
		end
		if one.wave >= #WAVES then
			table.remove(casts, i)
		end
	end
end

-- Whoever goes down before it happens does not do it.
function PersonalSpace.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.player == player and one.wave == 0 then
			table.remove(casts, i)
			Reach.tell("PersonalSpace", "Off", player, one.at, now, one.level)
		end
	end
end

function PersonalSpace.clear()
	table.clear(casts)
	Blow.clear()
end

return PersonalSpace
