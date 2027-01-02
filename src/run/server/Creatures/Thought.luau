--!strict
-- A thought of an animal that may take several steps of the server, because looking for a way over half the map is slow. Meanwhile it keeps
-- walking the way it had, or sets out straight towards where it wants to go, as far as the ground is free. When something happens to it in
-- between, the thought is dropped and it begins again. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Turns = require(script.Parent.Parent.Turns)

local Thought = {}

export type Thought = { job: Turns.Job, mode: string, x: number, z: number, at: number, since: number } -- and how things stood when it was put aside

local HASTY = { Chase = true, Stalk = true, Track = true, Investigate = true, Search = true, Leave = true, Run = true } :: { [string]: boolean } -- these set out while they still look for the way
local AHEAD, ROUND = { 0 }, { 0, 0.7, -0.7, 1.4, -1.4 }

-- Thinks until that time of Turns.clock, or goes on with the thought it has. Says whether it is done. flees: any way out will do. least: see Turns.go.
function Thought.go(animal: any, now: number, till: number, work: () -> (), flees: boolean?, least: number?): boolean
	local mind, old = animal.mind, animal.thought :: Thought?
	if old and (mind.led or mind.mode ~= old.mode or math.abs(mind.x - old.x) + math.abs(mind.z - old.z) > 5 + 60 * (now - old.at)) then
		Turns.stop(old.job)
		old, mind.planAt = nil, now
	end
	animal.servedAt = now
	local one: Thought = old or { job = Turns.new(work), mode = "", x = 0, z = 0, at = 0, since = now }
	animal.thought = nil -- also when it fails
	if Turns.go(one.job, till, least) then
		return true
	end
	one.mode, one.x, one.z, one.at = mind.mode, mind.x, mind.z, now
	animal.thought = one
	local goal = one.job.goal
	if goal and not mind.up and HASTY[mind.mode] and Brain.arrived(mind) then
		local far, ahead = math.max(Brain.away(mind, goal), 0.1), math.atan2(goal.x - mind.x, goal.z - mind.z)
		for _, turn in if flees then ROUND else AHEAD do
			for step = math.min(12, far), 3, -3 do
				local at = { x = mind.x + math.sin(ahead + turn) * step, z = mind.z + math.cos(ahead + turn) * step }
				if (flees or Brain.away(at, { x = 0, z = 0 }) > 34) and Grid.clear(animal.world.floor, mind, at) then
					Brain.follow(mind, { at }, math.max(mind.want, if mind.kind then mind.kind.roam else 12))
					return false
				end
			end
		end
	end
	return false
end

return Thought
