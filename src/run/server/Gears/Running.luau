--!strict
-- Some seconds of running like mad, and then the bill: Overtime and the triple espresso. GaitService multiplies every speed with it, so
-- chains, snow and full arms still count. When both run at once the faster one counts, see Rules.legs.
local Reach = require(script.Parent.Reach)

local Running = {}

-- names: the attributes that say from when, until when, when it is paid back, how fast and how slow.
function Running.of(id: string, names: { from: string, till: string, paid: string, fast: string, slow: string, safe: string? }): any
	local act = {}
	local on: { [Player]: { ends: number, level: number } } = {}

	local function off(player: Player, now: number?)
		if now then
			Reach.tell(id, "Off", player, Vector3.zero, now, on[player].level, { who = player.UserId })
		end
		on[player] = nil
		for _, name in names :: { [string]: string } do
			if name ~= names.safe or workspace:GetServerTimeNow() >= (player:GetAttribute(name) or 0) then -- something else may have made them safe since
				player:SetAttribute(name, nil)
			end
		end
	end

	function act.use(ask: Reach.Ask): string?
		local player, grade = ask.player, ask.grade
		local from = ask.now + grade.begins
		local stops = from + grade.lasts
		player:SetAttribute(names.fast, grade.fast)
		player:SetAttribute(names.slow, grade.slow)
		player:SetAttribute(names.paid, stops + grade.pants)
		player:SetAttribute(names.till, stops)
		player:SetAttribute(names.from, from)
		on[player] = { ends = stops + grade.pants, level = ask.level }
		Reach.tell(id, "Cast", player, ask.root.Position, from, ask.level, { who = player.UserId, from = ask.now, stops = stops, ends = stops + grade.pants })
		return nil
	end

	function act.step(now: number)
		for player, one in on do
			if now >= one.ends then
				off(player, if id == "ImmortalityClause" then now else nil)
			end
		end
	end

	function act.drop(player: Player, now: number)
		local one = on[player]
		if one then
			off(player, now)
		end
	end

	function act.clear()
		for player in on do
			off(player, if id == "ImmortalityClause" then workspace:GetServerTimeNow() else nil)
		end
	end
	return act
end

return Running
