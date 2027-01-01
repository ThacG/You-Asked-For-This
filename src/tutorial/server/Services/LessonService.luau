--!strict
-- Runs the lesson of everybody in this server, each alone in a copy of the course. It watches where they are, takes what they press, moves
-- the toy and the chicken, and writes down how far they came. What is allowed when is in Steps, the world is in Stage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Tutorial
local Course = require(Shared.Course)
local Hen = require(Shared.Hen)
local Steps = require(Shared.Steps)
local Toy = require(Shared.Toy)
local Blanks = require(ReplicatedStorage.Run.Blanks)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local Lesson = require(ServerScriptService.Common.Lesson)
local Talk = require(ServerScriptService.Common.Talk)
local Stage = require(script.Parent.Parent.Stage)

local LessonService = {}
LessonService.GoHome = nil :: (({ Player }) -> boolean)? -- flies them to the lobby. false: there is none

type Pupil = {
	player: Player, copy: number, ready: boolean, seen: boolean, state: Steps.State, stage: Stage.Stage?,
	toy: Toy.Toy, hen: Hen.Hen, mugAt: Vector3?, gait: string,
	last: Vector3?, walked: number, ran: number, snuck: number, -- how much of a task is done
	asked: { number }, writing: boolean, leaving: boolean, waking: boolean, -- writing: their word is being read
	reward: { [string]: any }?, saves: { () -> () }, saving: boolean,
}
local pupils: { [Player]: Pupil } = {}
local remotes: Folder
local said: RemoteEvent
local open = 0 -- how many are still saving, also those who have left

local STEP = 0.1
local SLACK = 5 -- studs more than a tag reaches, for somebody on a slow line
local MOST = 20 -- presses in two seconds

local function now(): number
	return workspace:GetServerTimeNow()
end

local function tell(pupil: Pupil, what: string, value: any)
	if pupils[pupil.player] == pupil and pupil.player.Parent then
		said:FireClient(pupil.player, what, value)
	end
end

-- Everything their client may know. Sent whole after every change, so nothing can get out of step.
local function show(pupil: Pupil)
	local state, stage = pupil.state, pupil.stage
	if not stage then
		return
	end
	local task_ = Steps.task(state)
	local groups = { "Skip" }
	if state.over then
		table.insert(groups, "Bye")
	elseif task_ then
		table.insert(groups, task_)
		if task_ == "Drop" or task_ == "Counter" then
			table.insert(groups, "First")
		elseif task_ == "Sneak" or task_ == "Pass" then
			table.insert(groups, "Bump")
			table.insert(groups, "Word")
		elseif state.room == #Steps.Rooms then
			table.insert(groups, "More")
			table.insert(groups, "Deeper")
		end
	end
	local usable = Steps.usable(state)
	Stage.show(stage, if pupil.leaving then nil else usable, state.word)
	Stage.pace(stage, if state.hen == "Arms" then RunConfig.Speed.Carry else (RunConfig.Speed :: any)[pupil.gait])
	tell(pupil, "View", {
		origin = stage.origin, room = state.room, task = task_, mug = state.mug, mugAt = pupil.mugAt, hen = state.hen, word = state.word, about = state.about,
		ends = state.ends, extra = state.extra, over = state.over, reward = pupil.reward, lines = Talk.of(groups),
	})
end

-- One after the other, so that a slow answer never writes over a newer one.
local function save(pupil: Pupil, act: () -> ())
	table.insert(pupil.saves, act)
	if pupil.saving then
		return
	end
	pupil.saving = true
	open += 1
	task.spawn(function()
		while pupil.saves[1] do
			local next_ = table.remove(pupil.saves, 1) :: () -> ()
			for try = 1, 3 do
				local ok, problem = pcall(next_)
				if ok then
					break
				end
				warn("[LessonService] not written down:", problem)
				task.wait(try * 2)
			end
		end
		pupil.saving = false
		open -= 1
	end)
end

local function settle(pupil: Pupil, seconds: number) -- waits for what is still being saved
	local limit = os.clock() + seconds
	while pupil.saving and os.clock() < limit do
		task.wait(0.1)
	end
end

local function finish(pupil: Pupil)
	local id = pupil.player.UserId
	task.spawn(function()
		local new: boolean? = nil
		save(pupil, function()
			new = Lesson.finish(id)
		end)
		while pupil.saving do
			task.wait(0.1)
		end
		pupil.reward = if new == nil then { late = true } elseif new then { money = Lesson.Reward.money, xp = Lesson.Reward.xp } else { again = true }
		show(pupil)
	end)
end

-- After every rule that did something.
local function after(pupil: Pupil, result: Steps.Result?)
	if not result then
		return
	elseif result.why then
		tell(pupil, "Notice", result.why)
		return
	end
	local room = result.room
	pupil.walked, pupil.ran, pupil.snuck = 0, 0, 0
	if room and pupil.stage then
		Stage.open(pupil.stage, room)
		if pupil.state.over then
			finish(pupil)
		else
			local id = pupil.player.UserId
			save(pupil, function()
				Lesson.reach(id, room)
			end)
		end
	end
	show(pupil)
end

local function near(pupil: Pupil, at: Vector3, reach: number): boolean
	local me = if pupil.stage then Stage.where(pupil.stage) else nil
	return me ~= nil and (Vector3.new(me.X, 0, me.Z) - Vector3.new(at.X, 0, at.Z)).Magnitude <= reach + SLACK
end

local function placeOf(pupil: Pupil, name: string): Vector3
	if name == "Hen" then
		local middle = Course.place(5, Course.Ring.Yard)
		return middle + Vector3.new(pupil.hen.x, 0, pupil.hen.z)
	end
	return if name == "Mug" and pupil.mugAt then pupil.mugAt else Course.anchor(name)
end

local function used(player: Player, name: string)
	local pupil = pupils[player]
	if not pupil or pupil.leaving or Steps.usable(pupil.state) ~= name then
		return
	elseif not near(pupil, placeOf(pupil, name), if name == "Hen" then Course.Grab else Course.Reach) then
		tell(pupil, "Notice", "Far")
		return
	end
	if name == "Mug" then
		pupil.mugAt = nil
	end
	after(pupil, Steps.use(pupil.state, name, now()))
end

-- What the word is, how it may be printed, and what the boss says to it. Yields.
function LessonService.judge(player: Player, text: any): (string?, string?)
	local word = Blanks.clean(text, "Target")
	if word == "" then
		return nil, nil
	elseif not Blanks.allowed(word) then
		return "CHICKEN", "Refused"
	end
	local id, known, close = Blanks.match("Target", word)
	if id == "Chicken" and not close then
		return "CHICKEN", "Chicken"
	elseif id and known then -- our own spelling, so it needs no filter
		return string.upper(known), "Known"
	end
	local good = Stage.filter(player, word)
	return if good then string.upper(good) else "CHICKEN", if good then "New" else "Refused"
end

local function write(pupil: Pupil, text: any)
	if pupil.writing or Steps.task(pupil.state) ~= "Write" then
		return
	end
	pupil.writing = true
	local ok, word, about = pcall(LessonService.judge, pupil.player, text)
	pupil.writing = false
	if pupils[pupil.player] ~= pupil then
		return
	elseif not ok then
		warn("[LessonService] a word could not be read:", word)
		word, about = "CHICKEN", "Refused"
	end
	if word and about then
		after(pupil, Steps.write(pupil.state, word, about))
	else
		tell(pupil, "Empty", nil)
	end
end

local function leave(pupil: Pupil)
	if pupil.leaving then
		return
	end
	pupil.leaving = true
	show(pupil)
	settle(pupil, 8) -- the lobby reads the same profile
	local ok, there = pcall(function()
		return LessonService.GoHome ~= nil and LessonService.GoHome({ pupil.player })
	end)
	if pupils[pupil.player] == pupil then -- still here
		pupil.leaving = false
		if not ok then
			warn("[LessonService] the way home:", there)
		end
		tell(pupil, "Stay", if ok and not there then "NoLobby" else "Trip")
		show(pupil)
	end
end

local wake: (Pupil) -> ()
function wake(pupil: Pupil)
	local stage = pupil.stage
	if pupil.waking or not stage or pupils[pupil.player] ~= pupil then
		return
	end
	pupil.waking = true
	local ok, problem = pcall(Stage.wake, stage, pupil.state.room, function()
		task.wait(1.5)
		wake(pupil)
	end)
	pupil.waking, pupil.last = false, nil
	if not ok then
		warn("[LessonService] no character:", problem)
		task.delay(3, wake, pupil)
	elseif pupils[pupil.player] == pupil then
		show(pupil)
	end
end

local function begin(pupil: Pupil)
	local id, finished = pupil.player.UserId, 0
	for try = 1, 3 do
		local ok, result = pcall(Lesson.read, id)
		if ok then
			finished = if type(result.room) == "number" then result.room else 0
			break
		end
		warn("[LessonService] the profile could not be read:", result)
		task.wait(try)
	end
	local dev = workspace:GetAttribute("DevRoom") -- Studio only: the room to start in, 1 to 6
	if RunService:IsStudio() and type(dev) == "number" then
		finished = dev - 1
	end
	if pupils[pupil.player] ~= pupil then
		return
	end
	pupil.state = Steps.begin(finished, now())
	local stage = Stage.new(pupil.player, pupil.copy, used)
	pupil.stage = stage
	for room = 1, pupil.state.room - 1 do
		Stage.open(stage, room)
	end
	save(pupil, function()
		Lesson.begin(id)
	end)
	show(pupil) -- so that the looks are there before the character is
	wake(pupil)
end

-- Ten times a second: how far they are, what the toy and the chicken do, and the clock.
local function step(pupil: Pupil, dt: number, random: Random)
	local state, stage = pupil.state, pupil.stage
	if not stage or state.over or pupil.leaving then
		return
	end
	if Steps.tick(state, now()) then
		show(pupil)
	end
	local me = Stage.where(stage)
	local last = pupil.last
	pupil.last = me
	if me and me.Y < -4 then
		tell(pupil, "Notice", "Fallen")
		Stage.flag(stage, state.room)
		pupil.last = nil
		return
	end
	local room = if me then Course.roomAt(me.X) else 0
	local moved = if me and last then math.min(4, (Vector3.new(me.X, 0, me.Z) - Vector3.new(last.X, 0, last.Z)).Magnitude) else 0
	local speed = moved / dt
	local task_ = Steps.task(state)
	if me and task_ == "Walk" then
		pupil.walked += moved
		if pupil.walked >= Steps.Need.Walk then
			after(pupil, Steps.reach(state, "Walk"))
		end
	elseif me and task_ == "Sprint" then
		local door = Course.anchor("BooksDoor")
		local there = (Vector3.new(door.X, 0, door.Z) - Vector3.new(me.X, 0, me.Z)).Magnitude < 9 -- whoever stands at the door already only has to press the key
		pupil.ran += if pupil.gait == "Sprint" and (there or speed > RunConfig.Speed.Walk * 0.6) then dt else 0
		if pupil.ran >= Steps.Need.Sprint then
			after(pupil, Steps.reach(state, "Sprint"))
		end
	elseif me and task_ == "Sneak" then
		pupil.snuck += if pupil.gait == "Sneak" and speed > 2 then dt else 0
		if pupil.snuck >= Steps.Need.Sneak then
			after(pupil, Steps.reach(state, "Sneak"))
		end
	elseif me and task_ and Course.Lines[task_] and room == state.room and me.X - Course.Starts[room] >= Course.Lines[task_] then
		after(pupil, Steps.reach(state, task_))
	end

	if state.room == 4 or room == 4 then
		local middle = Course.place(4, Course.Ring.Dino)
		local who = if me and room == 4 and me.Y < 7 then { x = me.X - middle.X, z = me.Z - middle.Z, sneaks = pupil.gait == "Sneak" } else nil -- on the crate nobody is in its way
		local heard = Toy.step(pupil.toy, dt, who)
		local x, z, lookX, lookZ = Toy.at(pupil.toy)
		Stage.pose(stage, "Toy", Vector3.new(middle.X + x, math.atan2(lookX, lookZ), middle.Z + z))
		if heard == "Bump" then
			state.bumps += 1
			pupil.toy.tired = state.bumps >= Steps.Tired
			Stage.flag(stage, 4)
			pupil.last = nil
			tell(pupil, "Bump", math.min(state.bumps, 3))
		elseif heard == "Spot" then
			tell(pupil, "Spot", nil)
		end
	end
	if state.room == 5 and state.hen == "Yard" then -- it runs before they are in the yard too, they see it through the door
		local middle = Course.place(5, Course.Ring.Yard)
		local inside = me and room == 5
		Hen.step(pupil.hen, dt, if me and inside then me.X - middle.X else nil, if me and inside then me.Z - middle.Z else nil, random:NextNumber())
		local at = placeOf(pupil, "Hen")
		Stage.pose(stage, "Hen", Vector3.new(at.X, math.atan2(math.cos(pupil.hen.way), math.sin(pupil.hen.way)), at.Z))
		Stage.move(stage, "Hen", at + Vector3.yAxis * 2)
	end
end

local GAITS = { Walk = true, Sprint = true, Sneak = true } :: { [string]: boolean }
local acts: { [string]: (Pupil, any) -> () } = {
	Seen = function(pupil) -- their loading screen is gone, so the minutes count from now
		if not pupil.seen then
			pupil.seen = true
			if pupil.state.ends then
				pupil.state.ends = now() + Steps.Clock.First
				show(pupil)
			end
		end
	end,
	Look = function(pupil)
		after(pupil, Steps.reach(pupil.state, "Look"))
	end,
	Slot = function(pupil)
		after(pupil, Steps.slot(pupil.state))
	end,
	Drop = function(pupil)
		local me = if pupil.stage then Stage.where(pupil.stage) else nil
		if not me then
			return
		end
		local result = Steps.drop(pupil.state)
		if pupil.state.mug == "Floor" and pupil.stage then
			pupil.mugAt = Course.lay(3, me + Vector3.new(1.5, 0, 2.5))
			Stage.move(pupil.stage, "Mug", pupil.mugAt + Vector3.yAxis * 0.5)
		end
		after(pupil, result)
	end,
	Gait = function(pupil, gait)
		if type(gait) == "string" and GAITS[gait] and gait ~= pupil.gait then
			pupil.gait = gait
			if pupil.stage then
				Stage.pace(pupil.stage, if pupil.state.hen == "Arms" then RunConfig.Speed.Carry else (RunConfig.Speed :: any)[gait])
			end
		end
	end,
	Write = write,
	Choose = function(pupil, what)
		if Steps.task(pupil.state) ~= "Choose" then
			return
		elseif what == "Deeper" then
			tell(pupil, "Deeper", nil)
		elseif what == "Home" then
			after(pupil, Steps.choose(pupil.state, "Home"))
		end
	end,
	Leave = leave, -- after the last page, or in the middle of it. Nothing is paid for leaving early
}

local function onAct(player: Player, what: any, value: any)
	local pupil = pupils[player]
	if not pupil or type(what) ~= "string" then
		return
	end
	local time = os.clock()
	while pupil.asked[1] and time - pupil.asked[1] > 2 do
		table.remove(pupil.asked, 1)
	end
	if #pupil.asked >= MOST then
		return
	end
	table.insert(pupil.asked, time)
	if what == "Ready" then
		if not pupil.ready then
			pupil.ready = true
			begin(pupil)
		else
			show(pupil)
		end
	elseif acts[what] and pupil.stage and not pupil.leaving then
		acts[what](pupil, value)
	end
end

local function arrive(player: Player)
	if pupils[player] then
		return
	end
	local taken = {}
	for _, other in pupils do
		taken[other.copy] = true
	end
	local copy = 1
	while taken[copy] do
		copy += 1
	end
	pupils[player] = {
		player = player, copy = copy, ready = false, seen = false, state = Steps.begin(0, now()), stage = nil, toy = Toy.new(), hen = Hen.new(), mugAt = nil, gait = "Walk",
		last = nil, walked = 0, ran = 0, snuck = 0, asked = {}, writing = false, leaving = false, waking = false, reward = nil, saves = {}, saving = false,
	}
end

local function gone(player: Player)
	local pupil = pupils[player]
	pupils[player] = nil
	if pupil and pupil.stage then
		Stage.remove(pupil.stage)
	end
end

function LessonService.Init()
	remotes = Instance.new("Folder")
	remotes.Name = "Lesson"
	said = Instance.new("RemoteEvent")
	said.Name, said.Parent = "Said", remotes
	local act = Instance.new("RemoteEvent")
	act.Name, act.Parent = "Act", remotes
	act.OnServerEvent:Connect(onAct)
	remotes.Parent = ReplicatedStorage
end

function LessonService.Start()
	Players.PlayerAdded:Connect(arrive)
	Players.PlayerRemoving:Connect(gone)
	for _, player in Players:GetPlayers() do
		arrive(player)
	end
	game:BindToClose(function()
		local limit = os.clock() + 20
		while open > 0 and os.clock() < limit do
			task.wait(0.1)
		end
	end)
	local random = Random.new()
	while true do
		local dt = math.min(0.25, task.wait(STEP))
		for _, pupil in table.clone(pupils) do
			local ok, problem = pcall(step, pupil, dt, random)
			if not ok then
				warn("[LessonService]", problem)
			end
		end
	end
end

-- For tests and for looking at it in Studio.
function LessonService.state(player: Player): Steps.State?
	return if pupils[player] then pupils[player].state else nil
end

return LessonService
