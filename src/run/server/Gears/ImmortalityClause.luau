--!strict
local Blow = require(script.Parent.Blow)
local Reach = require(script.Parent.Reach)
local Running = require(script.Parent.Running)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Floor = require(script.Parent.Parent.Floor)
local Clause = Running.of("ImmortalityClause", { from = "ClauseFrom", till = "ClauseTill", paid = "ClausePaid", fast = "ClauseFast", slow = "ClauseSlow" })
local start = Clause.use

function Clause.use(): string
	return "GearItself"
end

function Clause.save(ask: Reach.Ask)
	start(ask)
	local at, radius = ask.from, ask.grade.radius
	for _, one in Reach.beasts() do
		local delta = one.at - at
		if not one.prey and delta.Magnitude <= radius and Blow.solid(one) then
			local go = delta * Vector3.new(1, 0, 1)
			Blow.beast(one, if go.Magnitude > 0.1 then go.Unit else Vector3.zAxis, radius, ask.player, "ImmortalityClause", 1, ask.level, ask.now)
		end
	end
	local x, z = Floor.map(at)
	GiantService.Flinch(x, z, radius, 1)
end

return Clause
