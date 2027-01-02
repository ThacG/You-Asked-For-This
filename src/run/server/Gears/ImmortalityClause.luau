--!strict
-- The immortality clause works by itself when somebody would go down, see GearService.Damage. For one second everything near them stands still
-- and they hang in the air. Then the seal comes down, whoever is near stumbles back, and wings make them fast for a while.
local Blow = require(script.Parent.Blow)
local Body = require(script.Parent.Parent.Body)
local Reach = require(script.Parent.Reach)
local Running = require(script.Parent.Running)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Floor = require(script.Parent.Parent.Floor)
local Clause = Running.of("ImmortalityClause", { from = "ClauseFrom", till = "ClauseTill", paid = "ClausePaid", fast = "ClauseFast", slow = "ClauseSlow", safe = "ClauseSafe" })
local start, step, drop, clear = Clause.use, Clause.step, Clause.drop, Clause.clear

local LANDS, SAFE = 1, 1.3 -- seconds after the seal: back on their feet, and blows hurt again
type Saved = { hit: number, lands: number, radius: number, level: number, human: Humanoid?, done: boolean }
local saved: { [Player]: Saved } = {}

function Clause.use(): string
	return "GearItself"
end

local function free(player: Player)
	local one = saved[player]
	if one then
		saved[player] = nil
		if one.human then
			Body.free(one.human, "Clause")
		end
		player:SetAttribute("FormsStill", nil)
	end
end

function Clause.save(ask: Reach.Ask)
	local player, grade = ask.player, ask.grade
	start(ask)
	local hit = ask.now + grade.begins
	player:SetAttribute("ClauseSafe", hit + SAFE)
	local human = Body.humanoid(player)
	if human then
		Body.hold(human, "Clause")
	end
	player:SetAttribute("FormsStill", true)
	saved[player] = { hit = hit, lands = hit + LANDS, radius = grade.radius, level = ask.level, human = human, done = false }
	for _, one in Reach.beasts() do
		if not one.prey and (one.at - ask.from).Magnitude <= grade.radius and Blow.solid(one) then
			Reach.stun(one, player, "ImmortalityClause", grade.begins + 0.2)
		end
	end
end

local function shove(player: Player, one: Saved, at: Vector3, now: number)
	for _, beast in Reach.beasts() do
		local delta = beast.at - at
		if not beast.prey and delta.Magnitude <= one.radius and Blow.solid(beast) then
			local go = delta * Vector3.new(1, 0, 1)
			Blow.beast(beast, if go.Magnitude > 0.1 then go.Unit else Vector3.zAxis, one.radius, player, "ImmortalityClause", 1, one.level, now)
		end
	end
	local x, z = Floor.map(at)
	GiantService.Flinch(x, z, one.radius, 1)
end

function Clause.step(now: number)
	for player, one in saved do
		local root = Body.root(player)
		if not one.done and now >= one.hit then
			one.done = true
			if root then
				shove(player, one, root.Position, now)
			end
		end
		if now >= one.lands then
			free(player)
		end
	end
	step(now)
end

function Clause.drop(player: Player, now: number)
	free(player)
	drop(player, now)
end

function Clause.clear()
	for player in saved do
		free(player)
	end
	clear()
end

return Clause
