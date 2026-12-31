--!strict
-- Moves walls in the back office while nobody can see them. When, and which ones, is decided in Shifts. This file puts the real walls
-- up and takes them down, and tells the creatures. Once somebody has the target, every wall stays where it is.
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local CreatureService = require(script.Parent.CreatureService)
local Shifts = require(script.Parent.Parent.Backrooms.Shifts)
local SmashService = require(script.Parent.SmashService)

local ShiftService = {}

local PAUSE = 0.5 -- seconds between two looks
type Scene = { map: any, state: Shifts.State, walls: { [number]: Instance }, opened: number?, nextAt: number, count: number }
local scene: Scene?

local function set(now: Scene, index: number, closed: boolean)
	local rect = now.map.plan.shifts[index].wall
	if closed then
		now.walls[index] = now.map.wall(now.map.folder, rect)
	elseif now.walls[index] then
		now.walls[index]:Destroy()
		now.walls[index] = nil
	end
	SmashService.Wall(rect, closed)
end

function ShiftService.Unload()
	scene = nil
end

-- After SmashService and CreatureService. Maps without moving walls are left alone.
function ShiftService.Load(map: any, seed: number)
	scene = nil
	if not map.wall or not map.plan.shifts then
		return
	end
	local new: Scene = { map = map, state = Shifts.new(map.plan, seed + 91, SmashService.Broken()), walls = {}, nextAt = 0, count = 0 }
	for index, closed in new.state.closed do
		if closed then
			set(new, index, true)
		end
	end
	scene = new
end

function ShiftService.Open(now: number)
	if scene then
		scene.opened = now
	end
end

function ShiftService.Step(clock: number, caught: boolean)
	local now = scene
	if not now or not now.opened or clock < now.nextAt then
		return
	end
	now.nextAt = clock + PAUSE
	if caught then
		Shifts.stop(now.state)
		return
	end
	local people = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root then -- no direction: the server does not know where their camera points
			local x, z = Floor.map(root.Position)
			table.insert(people, { x = x, z = z })
		end
	end
	for _, change in Shifts.step(now.state, clock - now.opened, people, CreatureService.Hunters()) do
		set(now, change.index, change.closed)
		if change.closed then
			CreatureService.Reroute()
		end
		-- Everybody nearby hears it, see SmashController.
		local rect = now.map.plan.shifts[change.index].wall
		now.count += 1
		now.map.folder:SetAttribute("ShiftAt", now.map.place(Vector3.new(rect.x, 4, rect.z)).Position)
		now.map.folder:SetAttribute("Shifts", now.count)
	end
end

function ShiftService.Look(): any -- for tests
	return scene
end

return ShiftService
