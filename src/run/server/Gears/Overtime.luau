--!strict
-- Some seconds of running like mad, and then the bill. GaitService multiplies every speed with it, so chains, snow and full arms still count.
local Reach = require(script.Parent.Reach)

local Overtime = {}

local ALL = { "OverFrom", "OverUntil", "PantUntil", "OverFast", "OverSlow" }
local on: { [Player]: { ends: number, level: number } } = {}

function Overtime.use(ask: Reach.Ask): string?
	local player, grade = ask.player, ask.grade
	local from = ask.now + grade.begins
	local stops = from + grade.lasts
	player:SetAttribute("OverFast", grade.fast)
	player:SetAttribute("OverSlow", grade.slow)
	player:SetAttribute("PantUntil", stops + grade.pants)
	player:SetAttribute("OverUntil", stops)
	player:SetAttribute("OverFrom", from)
	on[player] = { ends = stops + grade.pants, level = ask.level }
	Reach.tell("Overtime", "Cast", player, ask.root.Position, from, ask.level, { who = player.UserId, from = ask.now, stops = stops, ends = stops + grade.pants })
	return nil
end

local function off(player: Player)
	on[player] = nil
	for _, name in ALL do
		player:SetAttribute(name, nil)
	end
end

function Overtime.step(now: number)
	for player, one in on do
		if now >= one.ends then
			off(player)
		end
	end
end

function Overtime.drop(player: Player, now: number)
	local one = on[player]
	if one then
		off(player)
		Reach.tell("Overtime", "Off", player, Vector3.zero, now, one.level, { who = player.UserId })
	end
end

function Overtime.clear()
	for player in on do
		off(player)
	end
end

return Overtime
