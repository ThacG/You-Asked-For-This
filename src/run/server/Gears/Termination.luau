--!strict
local Reach = require(script.Parent.Reach)
local Creatures = require(script.Parent.Parent.Services.CreatureService)
local State = require(script.Parent.Parent.Services.StateService)

local Termination = {}
local forms: { [Player]: number } = {}
type Letter = { player: Player, level: number, stops: number, pause: number, walks: number?, last: number }
local letters: { [any]: Letter } = {}

local function eligible(a: any): boolean
	local size = a.model:GetAttribute("Size")
	return a.name ~= nil and not a.mind.big and size ~= "Big" and size ~= "Huge" and size ~= "Giant" and not a.gone
		and not a.mind.lockedAway and not (Creatures.Driver and Creatures.First() == a)
end

function Termination.use(ask: Reach.Ask): (string?, boolean?)
	local kinds = {}
	for _, one in Reach.beasts() do
		local a = one.beast
		if not one.prey and eligible(a) and not letters[a] and not table.find(kinds, a.name) then
			table.insert(kinds, a.name)
		end
	end
	table.sort(kinds)
	forms[ask.player] = ask.now + ask.grade.form
	State.Gear:FireClient(ask.player, { kind = "Termination", what = "Form", at = ask.from, when = ask.now,
		level = ask.level, by = ask.player.UserId, kinds = kinds, stops = forms[ask.player] })
	return nil, true
end

local function key(name: string): string
	return (string.lower(name):gsub("%s", ""))
end

function Termination.answer(ask: Reach.Ask, name: string): string?
	local player, now = ask.player, ask.now
	if now >= (forms[player] or 0) then return "GearNot" end
	local best, near = nil :: any, math.huge
	for _, one in Reach.beasts() do
		local a, gap = one.beast, (one.at - ask.root.Position).Magnitude
		if not one.prey and eligible(a) and not letters[a] and key(a.name) == key(name) and gap < near then
			best, near = one, gap
		end
	end
	if not best then return "GearName" end
	forms[player] = nil
	local stops = now + ask.grade.lasts
	letters[best.beast] = { player = player, level = ask.level, stops = stops, pause = ask.grade.pause, last = now }
	Reach.tell("Termination", "Stamp", player, best.at, now, ask.level, { body = best.beast.model, name = best.beast.name, stops = stops })
	return nil
end

local function finish(a: any, letter: Letter, now: number, remove: boolean)
	letters[a] = nil
	local body = a.model
	Reach.tell("Termination", "Off", letter.player, if body.Parent then body:GetPivot().Position else Vector3.zero, now, letter.level, { body = body })
	if letter.walks and body.Parent then
		a.departing = nil
		body:SetAttribute("Leaving", nil)
		if remove then Creatures.Dismiss(false, a) end
	end
end

function Termination.step(now: number)
	for player, stops in forms do
		if now >= stops then forms[player] = nil end
	end
	for a, letter in letters do
		if not a.model.Parent or not eligible(a) then
			finish(a, letter, now, false)
		elseif now >= letter.stops then
			if not letter.walks then
				letter.walks = now + letter.pause
				a.departing = true
				a.model:SetAttribute("Leaving", true)
				Reach.tell("Termination", "Leave", letter.player, a.model:GetPivot().Position, now, letter.level, { body = a.model, stops = letter.walks })
			elseif now >= letter.walks + 1 then
				finish(a, letter, now, true)
			elseif now >= letter.walks then
				Creatures.Drift(a, 0, math.clamp(now - letter.last, 0, 0.15) * 6)
			end
			letter.last = now
		end
	end
end

function Termination.drop(player: Player, now: number)
	forms[player] = nil
	for a, letter in letters do
		if letter.player == player then finish(a, letter, now, false) end
	end
end

function Termination.clear()
	table.clear(forms)
	for a, letter in letters do finish(a, letter, workspace:GetServerTimeNow(), false) end
end

return Termination
