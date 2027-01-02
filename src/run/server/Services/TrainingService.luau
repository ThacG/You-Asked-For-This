--!strict
-- The training on a real map: puts one contract's worth of things close to the capsule, lets the monster in when it is time, and shows the
-- hints. What comes when is decided in Training. Nobody loses anything here, and the clock never runs out.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Hunter = require(script.Parent.Parent.Creatures.Hunter)
local Lesson = require(ServerScriptService.Common.Lesson)
local Notes = require(ServerScriptService.Common.Notes)
local Perks = require(ServerScriptService.Common.Perks)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Training = require(ReplicatedStorage.Run.Training)

local TrainingService = {}

local LOOT, NEAR, FAR = 8, 14, 64 -- pieces of loot, and how many steps they are from the door
local PREY, AROUND = 62, 105 -- how far the target is, and how far the monster goes
local STOPS, APART = 6, 14 -- so many points the monster walks between, and at least so many studs from one to the next
type Live = { map: any, sheet: any, floor: Grid.Floor, steps: { [number]: number }, body: Model?, player: Player?, tough: number }
local live: Live? = nil
local state = Training.new()
local last = 0

-- A new one begins, with the form.
function TrainingService.Begin()
	live, state, last = nil, Training.new(), 0
end

-- Studs on foot from the door of the capsule to everything this close.
local function walks(floor: Grid.Floor, most: number): { [number]: number }
	return Grid.search(floor, { x = 0, z = 3 }, most).cost
end

local function away(floor: Grid.Floor, steps: { [number]: number }, x: number, z: number): number?
	local id = Grid.nearest(floor, x, z)
	return if id then steps[id] else nil
end

-- As soon as the map stands. It is a place like any other, and only what this contract needs moves closer.
function TrainingService.Plan(map: any, sheet: any)
	local plan = map.plan
	local floor = Grid.new(map.layout, plan, map.layout.Body.Player)
	local steps = walks(floor, 150)
	local list = {}
	for _, spot in map.loot do
		local far = away(floor, steps, spot.X, spot.Z)
		if far and far >= NEAR and far <= FAR then
			table.insert(list, { at = spot, far = far })
		end
	end
	table.sort(list, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.at.X < b.at.X
	end)
	assert(#list >= 5, "there is not enough close to the capsule")
	local prey = list[1] -- the one that is closest to the distance we want
	for _, one in list do
		prey = if math.abs(one.far - PREY) < math.abs(prey.far - PREY) then one else prey
	end
	local loot = {}
	for _, one in list do
		if one ~= prey and #loot < LOOT then
			table.insert(loot, one.at)
		end
	end
	map.loot, map.upper, map.lootShare, sheet.loot = loot, nil, 1, #loot
	plan.chicken = { x = prey.at.X, z = prey.at.Z, room = plan.chicken.room, walk = prey.far }
	map.objective = { Vector3.new(prey.at.X, 1.5, prey.at.Z) }
	live = { map = map, sheet = sheet, floor = floor, steps = steps, body = nil, player = nil, tough = -1 }
end

-- Everything stands.
function TrainingService.Load(_map: any, _sheet: any, body: Model)
	if live then
		live.body = body
	end
end

function TrainingService.Unload()
	live = nil
	for _, player in Players:GetPlayers() do
		player:SetAttribute("TaskGoals", nil)
	end
end

local function hint(player: Player, step: Training.Step)
	local row = Training.Hints[step]
	if step == "Form" then
		Notes.send(player, { kind = "Line", name = "THE BOSS", text = row.line, seconds = 4 })
		return
	end
	local name = if live then string.upper(RunText.name(live.sheet.spec.target)) else ""
	StateService.Tell(player, "Note", { title = string.gsub(row.title, "%%s", name), line = row.line, sign = if step == "Hide" then "warn" else "info" })
end

-- While the form is open: one line of the boss, and a nudge for somebody who waits.
function TrainingService.Paper(player: Player, dt: number, sent: boolean)
	if not state.done.Form then
		state.done.Form = true
		Notes.send(player, { kind = "Line", name = "THE BOSS", text = Training.Hello, seconds = 4 })
	end
	for _ in Training.form(state, dt, sent) do
		hint(player, "Form")
	end
end

-- The monster comes in, not too close and out of sight if there is such a spot.
local function enter(now: Live, x: number, z: number)
	local monster = now.sheet.monster
	local best, most = nil, -math.huge
	for _, room in now.map.plan.rooms do
		local id = if room.wide then Grid.nearest(now.floor, room.box.x, room.box.z) else nil
		local far = if id then now.steps[id] else nil
		if not id or not far or far > AROUND then
			continue
		end
		local at = Grid.at(now.floor, id)
		local gap, home = math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2), math.sqrt(at.x ^ 2 + at.z ^ 2)
		local score = -math.abs(gap - 55) - (if gap < 30 or home < 34 then 500 else 0) - (if Grid.sees(now.floor, at, { x = x, z = z }) then 15 else 0)
		if score > most then
			best, most = at, score
		end
	end
	CreatureService.Bring(monster, now.sheet.seed, false, { far = 40, at = best })
	local list = CreatureService.Hunters()
	local world = if list[1] then list[1].hunter.world else nil
	if world then -- it stays where the training is
		local close = {}
		for _, room in world.rooms do
			if (away(now.floor, now.steps, room.x, room.z) or math.huge) <= AROUND and room.x ^ 2 + room.z ^ 2 >= Hunter.Rounds ^ 2 then
				table.insert(close, room)
			end
		end
		-- Large places have few rooms this close, and nobody is afraid of a monster that stands still. So it gets points of the floor as well,
		-- each as far from the others as it can be.
		local search, free = Grid.search(world.floor, { x = 0, z = 3 }, AROUND), {}
		for _, id in search.reached do
			local at = Grid.at(world.floor, id)
			if at.x ^ 2 + at.z ^ 2 >= Hunter.Rounds ^ 2 then
				table.insert(free, at)
			end
		end
		while #close < STOPS do
			local next: Grid.Point?, widest = nil, APART
			for _, at in free do
				local gap = math.sqrt((at.x - list[1].x) ^ 2 + (at.z - list[1].z) ^ 2)
				for _, other in close do
					gap = math.min(gap, math.sqrt((at.x - other.x) ^ 2 + (at.z - other.z) ^ 2))
				end
				if gap > widest then
					next, widest = at, gap
				end
			end
			if not next then
				break
			end
			table.insert(close, next)
		end
		world.rooms = if #close > 0 then close else world.rooms
	end
end

local function free(x: number, z: number): { x: number, z: number }? -- the closest loot that still lies about
	local best, near = nil, math.huge
	for _, item in StorageService.Lying() do
		local ix, iz = Floor.map(item.position)
		local gap = (ix - x) ^ 2 + (iz - z) ^ 2
		if gap < near then
			best, near = { x = ix, z = iz }, gap
		end
	end
	return best
end

local function mark(now: Live, player: Player, x: number, z: number)
	local list, step = {}, state.step
	if step and Training.marked(state) then
		local body = now.body and now.body.PrimaryPart
		local to: { x: number, z: number }? = { x = 0, z = 0 }
		if step == "Grab" then
			to = free(x, z)
		elseif step == "Catch" and body then
			local bx, bz = Floor.map(body.Position)
			to = { x = bx, z = bz }
		end
		if to then
			local at = now.map.place(Vector3.new(to.x, 3, to.z)).Position
			table.insert(list, { x = math.round(at.X), y = math.round(at.Y), z = math.round(at.Z), l = "Story", t = Training.Marks[step] })
		end
	end
	local text = if #list > 0 then HttpService:JSONEncode(list) else nil
	if player:GetAttribute("TaskGoals") ~= text then
		player:SetAttribute("TaskGoals", text)
	end
end

-- Ten times a second while the doors are open. target: see ContractService.Target.
function TrainingService.Step(crew: { Player }, now: number, target: string)
	local here, player = live, crew[1]
	local dt = if last > 0 then math.clamp(now - last, 0, 1) else 0
	last = now
	if not here or not player then
		return
	end
	local root = Body.root(player)
	local x, z = 0, 0
	if root then
		x, z = Floor.map(root.Position)
	end
	local near: number? = nil
	for _, hunter in CreatureService.Hunters() do
		near = math.min(near or math.huge, math.sqrt((hunter.x - x) ^ 2 + (hunter.z - z) ^ 2))
	end
	local events = Training.step(state, dt, {
		target = target, down = root == nil, inside = root ~= nil and CapsuleService.Contains(root.Position), sneaks = player:GetAttribute("Gait") == "Sneak", near = near,
		holds = #StorageService.Pockets(player.UserId, function()
			return true
		end) > 0,
	})
	for _, event in events do
		if event.kind == "Monster" then
			enter(here, x, z)
		elseif event.kind == "Nudge" and root then
			CreatureService.Noise("Clatter", root.Position, 110)
		elseif event.kind == "Hint" and event.step then
			hint(player, event.step)
		end
	end
	mark(here, player, x, z)
	local prey, tough = CreatureService.Prey(), Training.fear(state)
	if prey and tough ~= here.tough then -- the longer somebody tries, the easier it gets
		here.tough, prey.mind.tough = tough, tough
	end
end

-- It had them. Nothing is lost, and they stand in the capsule a moment later. Gives the seconds until then.
function TrainingService.Caught(player: Player): number
	local joke, over = Training.caught(state)
	CreatureService.LoseSight(player)
	StateService.Tell(player, "Note", { title = joke[1], line = joke[2], sign = "warn" })
	if over then
		CreatureService.Dismiss()
	end
	return Training.Down
end

-- What the profile hears ------------------------------------------------------------------------------------------------------------------------

local function try(what: string, act: () -> any): any
	for count = 1, 3 do
		local ok, result = pcall(act)
		if ok then
			return result
		end
		warn(`[TrainingService] {what} was not written down:`, result)
		task.wait(count * 2)
	end
	return nil
end

-- Both yield.
function TrainingService.Started(player: Player)
	try("the start", function()
		return Lesson.begin(player.UserId)
	end)
end

-- Gives the money that came with it, 0 when they had it before, or nil when it could not be saved.
function TrainingService.Finished(id: number): number?
	local new = try("the end", function()
		return Lesson.finish(id)
	end)
	local player = Players:GetPlayerByUserId(id)
	if new and player then
		Perks.refresh(player)
	end
	return if new == nil then nil elseif new then Lesson.Reward.money else 0
end

function TrainingService.Look(): Training.State -- for tests
	return state
end

return TrainingService
