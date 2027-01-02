--!strict
-- A stamp as large as a house, where you look. Its shadow is there first. Whatever hunts lies flat, giants lose their step, colleagues
-- bounce, and loose things break. Never at the capsule.
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local InflatableBoss = require(script.Parent.InflatableBoss)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local Stamp = {}

local FLAT = Vector3.new(1, 0, 1)
local LOUD = 70
type Cast = { player: Player, at: Vector3, lands: number, grade: any, level: number }
local casts: { Cast } = {}

function Stamp.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local at = Reach.spot(ask.from, ask.way, grade.range)
	if not at then
		return "GearFar"
	elseif not Reach.safe(at, grade.radius) then
		return "GearHome"
	end
	local lands = ask.now + grade.lands
	table.insert(casts, { player = ask.player, at = at, lands = lands, grade = grade, level = ask.level })
	Reach.tell("Stamp", "Cast", ask.player, at, lands, ask.level, { from = ask.now, radius = grade.radius, high = Reach.high(at) })
	return nil
end

local function land(one: Cast)
	local radius, grade = one.grade.radius, one.grade
	Reach.flatten(one.at, radius, one.player, "Stamp", grade.flat, grade.giant, true)
	for _, mate in Reach.mates(nil, one.lands) do -- whoever cast it, too
		local away = mate.at - one.at
		if (away * FLAT).Magnitude <= radius and math.abs(away.Y) < 8 then
			local out = if (away * FLAT).Magnitude > 0.5 then (away * FLAT).Unit else Vector3.zero
			Reach.tell("Stamp", "Bounce", one.player, mate.at, one.lands, one.level, { who = mate.player.UserId, push = Vector3.yAxis * 56 + out * 10 })
		end
	end
	InflatableBoss.prick(one.at, radius, one.lands, true)
	local x, z = Floor.map(one.at)
	SmashService.Crush(x, z, radius * 0.8)
	CreatureService.Noise("Clatter", one.at, LOUD)
end

function Stamp.step(now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if now >= one.lands then
			table.remove(casts, i)
			land(one)
		end
	end
end

-- Whoever goes down or leaves takes the stamp along, unless it has landed.
function Stamp.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.player == player then
			table.remove(casts, i)
			Reach.tell("Stamp", "Off", player, one.at, now, one.level)
		end
	end
end

function Stamp.clear()
	table.clear(casts)
end

return Stamp
