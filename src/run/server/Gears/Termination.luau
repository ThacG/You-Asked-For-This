--!strict
-- The notice of termination: a form, a name, and when the time is up the nearest monster of that name walks out through a door. Nobody dies.
-- What it looks like is in src/run/client/GearFxNotice, and its times have to fit the ones here.
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Reach = require(script.Parent.Reach)
local Creatures = require(script.Parent.Parent.Services.CreatureService)
local State = require(script.Parent.Parent.Services.StateService)

local Termination = {}
local forms: { [Player]: number } = {}
type Letter = { player: Player, level: number, stops: number, pause: number, walks: number?, last: number, way: { x: number, z: number }? }
local letters: { [any]: Letter } = {}
local writers: { [Player]: { till: number, human: Humanoid? } } = {}
local WRITES, SAFE = 2.4, 0.4 -- seconds somebody stands still and signs, and how much longer nothing hurts them
local STEPS, PACE, FANS = 6, 6, 16 -- studs to the door, studs a second, and the directions that are tried for it

-- Where the door can stand: behind it for whoever is nearest, so that they see it go, and a little aside where there is no room. In map space.
local function out(a: any): ({ x: number, z: number }, number)
	local at = a.model:GetPivot()
	local look, gap = at.LookVector, 60
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		local delta = if root then (at.Position - root.Position) * Vector3.new(1, 0, 1) else nil
		if delta and delta.Magnitude > 1 and delta.Magnitude < gap then
			look, gap = delta.Unit, delta.Magnitude
		end
	end
	local first, mind = math.atan2(look.Z, -look.X), a.mind
	local floor = a.world and a.world.floor
	local function open(way: { x: number, z: number }, far: number): boolean
		for d = 1, far + 1 do -- a crate is low enough to look over it, and still in the way
			if not Grid.open(floor, mind.x + way.x * d, mind.z + way.z * d) then
				return false
			end
		end
		return Grid.sees(floor, mind, { x = mind.x + way.x * (far + 1), z = mind.z + way.z * (far + 1) })
	end
	for _, far in { STEPS, 4.5, 3 } do
		for i = 0, FANS - 1 do
			local turn = first + math.ceil(i / 2) * (if i % 2 == 0 then 1 else -1) * 2 * math.pi / FANS
			local way = { x = math.cos(turn), z = math.sin(turn) }
			if not floor or open(way, far) then
				return way, far
			end
		end
	end
	return { x = math.cos(first), z = math.sin(first) }, 3
end

local function free(player: Player)
	local one = writers[player]
	if one then
		writers[player] = nil
		if one.human then
			Body.free(one.human, "Notice")
		end
		player:SetAttribute("FormsStill", nil)
	end
end

local function mark(a: any, letter: Letter?) -- for whoever comes later, see GearFxNotice.Watch
	a.model:SetAttribute("NoticeTill", if letter then letter.stops else nil)
	a.model:SetAttribute("NoticeName", if letter then a.name else nil)
end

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
	mark(best.beast, letters[best.beast])
	free(player)
	local human = Body.humanoid(player)
	if human then
		Body.hold(human, "Notice")
	end
	player:SetAttribute("FormsStill", true)
	player:SetAttribute("ClauseSafe", math.max(player:GetAttribute("ClauseSafe") or 0, now + WRITES + SAFE)) -- see GearService.Damage
	writers[player] = { till = now + WRITES, human = human }
	Reach.tell("Termination", "Stamp", player, best.at, now, ask.level, { body = best.beast.model, name = best.beast.name, stops = stops })
	return nil
end

local function finish(a: any, letter: Letter, now: number, remove: boolean)
	letters[a] = nil
	local body = a.model
	mark(a, nil)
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
	for player, one in writers do
		if now >= one.till then free(player) end
	end
	for a, letter in letters do
		if not a.model.Parent or not eligible(a) then
			finish(a, letter, now, false)
		elseif now >= letter.stops then
			if not letter.walks then
				letter.walks = now + letter.pause
				a.departing = true
				a.model:SetAttribute("Leaving", true)
				mark(a, nil)
				local way, far = out(a)
				letter.way = { x = way.x * far / STEPS, z = way.z * far / STEPS }
				Reach.tell("Termination", "Leave", letter.player, a.model:GetPivot().Position, now, letter.level, { body = a.model, stops = letter.walks, way = Vector3.new(-way.x, 0, way.z), far = far })
			elseif now >= letter.walks + 1 then
				finish(a, letter, now, true)
			elseif now >= letter.walks then
				local way, pace = letter.way :: { x: number, z: number }, math.clamp(now - letter.last, 0, 0.15) * PACE
				Creatures.Drift(a, way.x * pace, way.z * pace)
			end
			letter.last = now
		end
	end
end

function Termination.drop(player: Player, now: number)
	forms[player] = nil
	free(player)
	for a, letter in letters do
		if letter.player == player then finish(a, letter, now, false) end
	end
end

function Termination.clear()
	table.clear(forms)
	for player in writers do free(player) end
	for a, letter in letters do finish(a, letter, workspace:GetServerTimeNow(), false) end
end

return Termination
