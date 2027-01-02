--!strict
-- Conducts one run: brings the crew aboard, moves the run along, checks every request and pays out at the end.
-- The rules are in Run, Ledger and Contract. This file connects them to players, doors and saved data.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local Ending = require(ServerScriptService.Common.Ending)
local Extras = require(ServerScriptService.Common.Extras)
local PairService = require(script.Parent.PairService)
local PaperService = require(script.Parent.PaperService)
local PenService = require(script.Parent.PenService)
local Ahead = require(script.Parent.Parent.Ahead)
local Rewrite = require(script.Parent.Parent.Rewrite)
local Perks = require(ServerScriptService.Common.Perks)
local Blanks = require(ReplicatedStorage.Run.Blanks)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CareService = require(script.Parent.CareService)
local CarryService = require(script.Parent.CarryService)
local Contract = (require :: any)(ReplicatedStorage.Contracts.Contract)
local ContractService = require(script.Parent.ContractService)
local CreatureService = require(script.Parent.CreatureService)
local CurseService = require(script.Parent.CurseService)
local Desk = require(script.Parent.Parent.Desk)
local Encore = require(script.Parent.Parent.Encore)
local ExcuseService = require(script.Parent.ExcuseService)
local Fit = require(ReplicatedStorage.Run.Fit)
local GaitService = require(script.Parent.GaitService)
local GearService = require(script.Parent.GearService)
local Guard = require(script.Parent.Parent.Guard)
local Index = require(ReplicatedStorage.Common.Index)
local Clock = require(ServerScriptService.Common.Clock)
local Daily = require(ReplicatedStorage.Common.Daily)
local Floor = require(script.Parent.Parent.Floor)
local Ledger = require(script.Parent.Parent.Ledger)
local Lesson = require(ServerScriptService.Common.Lesson)
local Modes = require(ReplicatedStorage.Common.Modes)
local Notes = require(ServerScriptService.Common.Notes)
local Records = require(ServerScriptService.Common.Records)
local Run = require(script.Parent.Parent.Run)
local RackService = require(script.Parent.RackService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local LootLifeService = require(script.Parent.LootLifeService)
local ProblemService = require(script.Parent.ProblemService)
local StateService = require(script.Parent.StateService)
local StoryService = require(script.Parent.StoryService)
local StorageService = require(script.Parent.StorageService)
local Tally = require(script.Parent.Parent.Tally)
local TravelService = require(script.Parent.TravelService)
local TaleService = require(script.Parent.TaleService)
local Training = require(ReplicatedStorage.Run.Training)
local TrainingService = require(script.Parent.TrainingService)
local TrickService = require(script.Parent.TrickService)
local Underfoot = require(script.Parent.Parent.Underfoot)
local Vault = require(ServerScriptService.Common.Vault)
local Watcher = require(ServerScriptService.Common.Watcher)
local WordService = require(script.Parent.WordService)

local Depth = require(script.Parent.DepthService)
local RunDirector = {}

local run: Run.Run?
local safe: { Ledger.Item } = {} -- items as they were in the last safe room
local downUntil: { [Player]: number } = {}
local why: string? -- how a failed run ended
local savedAt = 0
local openedAt = 0 -- when the doors opened for this contract
local lookedAt = 0 -- when it was last written down where everybody is
local score: { [number]: { day: number, score: number } } = {} -- the contract of the day, by user ID
local writes = 0 -- saves on their way to Roblox
local watched: { [Player]: boolean } = {} -- has loaded and seen the film
local lessonAt = 0 -- when the last training began
local holdUntil: number? -- the first contract waits for those who have not
local greeted: { [Player]: Run.Run } = {} -- which run each player was last brought into
local met: { [number]: boolean } = {} -- who has been aboard in this run, by user ID
local after: Encore.Encore? -- once a run is over: who wants another one
local settled: { [number]: boolean } = {} -- whose last run is paid, by user ID
local homeward: { [Player]: boolean } = {} -- on the way to the lobby
local home = game.PrivateServerId -- this server
local finish: () -> ()

local function clock(): number
	return workspace:GetServerTimeNow()
end

local desk = Desk.new(Contract, RunConfig, Blanks, Fit)
local Quick = require(script.Parent.Parent.Quick)
local compose = desk.compose
local Driver = require(script.Parent.Parent.MonsterDriver)
local Shift = require(ReplicatedStorage.Run.MonsterShift)
if game:GetService("RunService"):IsStudio() then
	local Levels = require(ReplicatedStorage.Common.Levels)
	desk.monster = { compose = compose, xp = function(sheet: any) return Levels.contract(sheet.hard, 1, true) end }
end
desk.story = { checks = StoryService.Checks, sheet = StoryService.Sheet }
function desk.training(words: { [string]: any }): any
	return Training.sheet(compose, words, Lesson.Reward.money)
end
function desk.quick(seed: number, count: number)
	return Quick.roll(compose, seed, count)
end
function desk.compose(...: any): any
	local seed, depth, count, words, fixed = ...
	local daily = run and run.daily
	local sheet = PairService.Task(compose(seed, depth, count, words, fixed), daily, function(task)
		return compose(seed, depth, count, words, task)
	end)
	return PairService.Meet(Extras.swap(sheet, run), daily)
end

local function crew(onJob: boolean?): { Player }
	local list = {}
	for _, id in if run then Run.here(run) else {} do
		if onJob and run and run.shift and id == run.shift.owner then continue end
		local player = Players:GetPlayerByUserId(id)
		if player then
			table.insert(list, player)
		end
	end
	return list
end

-- The first day: a contract like any other, but nothing of it is written down. Only the profile hears that it was begun and done.
local function training(): boolean
	return run ~= nil and run.mode.id == "Training"
end

-- For the analytics of head office, which count real runs.
local function told(player: Player, step: string)
	if not training() then
		Watcher.join(player, step)
	end
end

-- A contract without a clock, in which nobody loses anything: one of the Extras where nothing has to be done, or a chapter of the story.
local function free(): boolean
	local sheet = run and run.sheet :: any
	return training() or sheet ~= nil and sheet.extra ~= nil and (sheet.extra.free == true or sheet.extra.lasting == true)
end

-- A chapter of the story pays for the time it took. pay: gives somebody that much more.
local function chapterPay(current: Run.Run, career: { [string]: any }, pay: (number, number) -> ())
	local state = current.story
	for _, mate in if state then current.crew else {} do
		local key = tostring(mate.id)
		if (state :: any).here[key] then
			local wages, xp, told = StoryService.Wages(state :: any, mate.id)
			pay(mate.id, wages)
			if career[key] then
				career[key].xp += xp
				career[key].story = told
			end
		end
	end
end

local function save(status: string, waitUntil: number?)
	local now = clock()
	local current = run :: Run.Run
	savedAt = now
	if training() then
		return
	end
	-- What the lobby pays out if this server never speaks again.
	local everyone, ifCrashed, crashGoods = {}, {}, {}
	for _, mate in current.crew do
		table.insert(everyone, mate.id)
	end
	for id, entry in Ledger.bank(Ledger.load(RunConfig, safe), everyone, current.pot) do
		ifCrashed[tostring(id)], crashGoods[tostring(id)] = math.max(entry.total, RunConfig.consolation(if current.mode.ballot then 1 else current.depth)), entry.goods
	end
	local crashed = Tally.close(everyone, safe)
	chapterPay(current, crashed, function(id, wages)
		ifCrashed[tostring(id)] = (ifCrashed[tostring(id)] or 0) + wages
	end)
	for id, wages in if current.shift then current.shift.pay else {} do
		ifCrashed[id] = (ifCrashed[id] or 0) + math.round(wages)
	end
	local record: Records.Record = {
		run = Run.save(current), items = safe, status = status, at = now, waitUntil = waitUntil, server = home, ifCrashed = ifCrashed, crashGoods = crashGoods,
		tally = Tally.save(), crashCareer = crashed, gear = GearService.Save(),
	}
	writes += 1
	task.spawn(function()
		local ok, problem = pcall(Records.save, current.id, record)
		writes -= 1
		if not ok then
			warn("[RunDirector] the run could not be saved:", problem)
		end
	end)
end

local function saveHere()
	safe = StorageService.Snapshot()
	save("Running")
end

local function sit(player: Player)
	local seat = CapsuleService.Parts().seats[player:GetAttribute("Seat") :: number]
	local character, humanoid = player.Character, Body.humanoid(player)
	if character and humanoid then
		CurseService.Settle(player)
		Body.unseat(character)
		character:PivotTo(CapsuleService.Beside(player:GetAttribute("Seat") :: number))
		if not seat.Occupant then
			seat:Sit(humanoid)
		end
	end
end

local function down(player: Player)
	Guard.run("DepthRemove", Depth.Remove, player, true)
	Guard.run("GearDrop", GearService.Drop, player)
	Guard.run("LootDrop", LootLifeService.Drop, player)
	Tally.add(player, "Down", if ContractService.IsOpen() then 1 else 0)
	local seen = ContractService.LastSeen(player.UserId)
	Guard.run("CarryDown", CarryService.PutDown, player)
	if run and run.story and ContractService.IsOpen() then -- nobody is carried here: a few seconds later they stand at the last checkpoint
		StateService.Tell(player, "DownStory")
		local rest, all = StoryService.Rest(player)
		downUntil[player] = clock() + rest
		for other, at in if all then downUntil else {} do -- that was the last one, so they all get up together
			downUntil[other] = math.min(at, clock() + rest)
		end
		return
	end
	if training() and ContractService.IsOpen() then
		downUntil[player] = clock() + TrainingService.Caught(player)
		return
	end
	if ContractService.IsOpen() then
		if seen and not seen.inside and not free() then
			Guard.run("Lose", StorageService.Lose, player.UserId, seen.at)
		end
		if ContractService.Rescues() and seen then
			CarryService.Down(player, seen.at)
			CreatureService.Noise("Clatter", seen.at.Position, 60)
			StateService.Tell(player, "DownCarry")
			for _, other in crew() do
				if other ~= player and Body.root(other) then
					StateService.Tell(other, "MateDown", player.DisplayName)
				end
			end
			return
		end
		StateService.Tell(player, "Down")
	end
	downUntil[player] = clock() + (if ContractService.IsOpen() then RunConfig.DownTime else 3)
end

-- A new character, in the player's own seat.
local function wake(player: Player)
	downUntil[player], player.ReplicationFocus = nil, nil
	CarryService.Clear(player)
	player:LoadCharacterAsync()
	task.wait() -- Roblox places the character once more after loading
	local character = player.Character
	local humanoid = Body.humanoid(player)
	if not character or not humanoid then
		return
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Crew"
		end
	end
	character.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			part.CollisionGroup = "Crew"
		end
	end)
	humanoid.BreakJointsOnDeath = false -- teammates may have to carry the body
	humanoid.Died:Once(function()
		Guard.run("Down", down, player)
		if run and (run.story or training()) then
			return
		elseif run and run.shift and ContractService.IsOpen() then
			downUntil[player] = clock() + Shift.Down
			run.shift.down[tostring(player.UserId)] = downUntil[player]
		elseif downUntil[player] and ContractService.IsOpen() then -- the alarm clock and the wake-up call from the shop
			local others = false -- with nobody left standing the contract is over at once, so the call would be wasted
			for _, other in crew() do
				others = others or (other ~= player and Body.root(other) ~= nil)
			end
			downUntil[player] = clock() + (if others and Perks.use(player, "WakeCall") then 4 else RunConfig.DownTime * (player:GetAttribute("PerkWake") or 1))
		end
	end)
	ContractService.Prepare(player)
	if not (run and run.story and ContractService.IsOpen() and StoryService.Land(player)) then
		sit(player)
	end
	StorageService.Refresh(player)
end

-- Brings a player aboard: first arrival, late arrival or coming back after a disconnect.
function RunDirector.Arrive(player: Player)
	while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	local current = run
	if not current or not player.Parent or homeward[player] or greeted[player] == current then
		return
	end
	greeted[player] = current
	local mate = Run.mate(current, player.UserId)
	if not mate and Vault.IsStandIn and (not current.shift or current.phase ~= "Ended") and #current.crew < RunConfig.MaxCrew then -- practice in Studio: anyone may join
		mate = { id = player.UserId, seat = #current.crew + 1, here = false }
		table.insert(current.crew, mate)
	end
	if not mate and training() then
		greeted[player] = nil -- the last pupil has only just left. The next day is theirs, see lesson
		return
	elseif not mate then
		player:Kick("This capsule belongs to another crew.")
		return
	end
	player:SetAttribute("Seat", mate.seat)
	if training() then -- their bag stays shut, so nothing out of it can be used up
		writes += 1
		task.spawn(function()
			TrainingService.Started(player)
			writes -= 1
		end)
	else
		task.spawn(Perks.pack, player, current.id)
	end
	player.DevEnableMouseLock = false -- Shift is for sprinting
	CapsuleService.SetName(mate.seat, player.DisplayName)
	wake(player)
	if run ~= current or not player.Parent then
		return
	end
	met[player.UserId] = true
	Extras.call("Run", "Arrive", player)
	if player:GetAttribute("ProfileReady") and Perks.profile(player).stats.runs >= 1 then
		told(player, "SecondRun")
	end
	local late = current.phase ~= "Boarding"
	Run.arrive(current, player.UserId, clock())
	StoryService.Join(player)
	if not player:GetAttribute("ProfileReady") then
		player:GetAttributeChangedSignal("ProfileReady"):Once(function()
			StoryService.Join(player)
		end)
	end
	if current.shift and current.phase == "Contract" then
		Driver.park(player)
		local at = current.shift.down[tostring(player.UserId)]
		if at and at > clock() then
			if player.Character then player.Character:Destroy() end
			player.Character, downUntil[player] = nil, at
		end
	end
	if late then
		StateService.Tell(player, "Late")
	end
end

-- Is somebody of this crew still on the way in? At the start everybody who has not been here yet, later only who is loading here already.
local function coming(current: Run.Run, gone: Player): boolean
	for _, mate in current.crew do
		local player = Players:GetPlayerByUserId(mate.id)
		if player ~= gone and not mate.here and ((player and player.Parent) or (current.phase == "Boarding" and not met[mate.id])) then
			return true
		end
	end
	return false
end

-- A player is gone. Outside, they drop what they carry. In the capsule it stays theirs.
function RunDirector.Depart(player: Player)
	Depth.Remove(player, false)
	Guard.run("GearDrop", GearService.Drop, player)
	Guard.run("LootDrop", LootLifeService.Drop, player)
	greeted[player] = nil
	downUntil[player] = nil
	CarryService.PutDown(player)
	CarryService.Clear(player)
	Extras.call("Run", "Depart", player)
	local current = run
	if not current or not Run.mate(current, player.UserId) then
		return
	end
	local before = current.phase
	local seen = ContractService.LastSeen(player.UserId)
	if ContractService.IsOpen() and seen and not seen.inside and not free() then
		StorageService.Lose(player.UserId, seen.at)
	end
	if not Run.leave(current, player.UserId, clock(), coming(current, player)) then
		return
	end
	if current.phase == "Ended" then -- that was the last one: the run is over, everybody gets what they earned, and this server closes
		CapsuleService.SetDoors(false)
		ContractService.Unload()
		finish()
		return
	end
	-- Nobody is aboard, but somebody is still on the way in. Back to the last safe room until they are here.
	if before == "Contract" or before == "Travel" then
		CapsuleService.SetDoors(false)
		ContractService.Unload()
		StorageService.Use(Ledger.load(RunConfig, safe))
	else
		safe = StorageService.Snapshot()
	end
	save("Waiting", clock() + RunConfig.BoardWait)
end

-- Handed in, or nothing to write.
local function wrote(current: Run.Run, id: any): boolean
	if current.sent[id] or not current.endsAt then
		return current.sent[id] == true
	end
	for _, owner in current.asks do
		if owner == id then
			return false
		end
	end
	return true
end

local function publish()
	local current = run :: Run.Run
	local mates = {}
	for _, mate in current.crew do
		local player = Players:GetPlayerByUserId(mate.id)
		local root = player and Body.root(player)
		table.insert(mates, {
			id = mate.id, seat = mate.seat, here = mate.here, name = if player then player.DisplayName else "Away",
			vote = current.votes[mate.id], wrote = current.phase == "Write" and wrote(current, mate.id), down = mate.here and root == nil and not (current.shift and current.shift.owner == mate.id), saved = player ~= nil and CarryService.Saved(player), aboard = root ~= nil and CapsuleService.Contains(root.Position),
		})
	end
	StateService.SetTable("Crew", mates)
	Driver.publish(current.shift)
	StateService.Set("Depth", current.depth)
	StateService.Set("Damage", current.damage)
	StateService.Set("Done", current.done)
	StateService.Set("Pot", current.pot)
	StateService.SetTable("Sheet", current.sheet)
	StateService.Set("Shown", current.shown)
	if current.phase == "Write" then -- who fills what, never the words themselves
		local sent = {}
		for id in current.sent do
			table.insert(sent, id)
		end
		StateService.SetTable("Writing", { asks = current.asks, sent = sent, open = current.endsAt ~= nil })
	else
		StateService.Set("Writing", nil)
	end
	local ends, soon = current.endsAt, current.settleAt ~= nil
	if soon and ends then
		ends = math.min(ends, current.settleAt :: number)
	end
	if current.phase == "Contract" and ContractService.IsOpen() then
		ends, soon = ContractService.EndsAt()
		if free() and not soon and not training() then -- the training has a clock to look at. It only never runs out
			ends = nil
		end
	end
	if current.phase == "Excuse" then
		ends = ExcuseService.EndsAt()
	end
	if holdUntil and ends and ends < clock() then
		ends = nil -- the clock has nothing to count
	end
	StateService.Set("EndsAt", ends)
	StateService.Set("Soon", soon)
	if not soon then
		StateService.Set("LeftBy", nil)
	end
	StateService.Set("Job", ContractService.Phase())
	StateService.Set("Target", ContractService.Target())
	StateService.Set("Phase", current.phase)

	local choices = CapsuleService.Parts().choices
	choices.Return.ActionText = if current.phase == "Contract" then "Leave" else "End the run"
	choices.Return.Enabled = current.phase == "Vote" or (current.phase == "Contract" and ContractService.IsOpen() and ContractService.Target() == "Aboard")
	choices.Deeper.Enabled = current.phase == "Vote"
end

-- The training is over. Whoever was there until the end is paid for their first day, once. What was in their pockets goes back.
local function graduate(current: Run.Run)
	settled = {}
	local won, pay, late = current.outcome == "Returned", {}, false
	for _, id in Run.here(current) do
		local money: number? = 0
		if won then
			writes += 1
			money = TrainingService.Finished(id)
			writes -= 1
		end
		late = late or money == nil
		pay[tostring(id)], settled[id] = { own = 0, share = money or 0, total = money or 0, goods = {} }, money ~= nil
	end
	if run ~= current then
		return
	end
	for _, player in if late then Players:GetPlayers() else {} do
		StateService.Tell(player, "SaveFailed")
	end
	StateService.SetTable("Ending", { kind = if won then "Returned" else "Closed", pay = pay, depth = 1, done = current.done, awards = {} })
end

function finish()
	local current = run :: Run.Run
	if training() then
		task.spawn(graduate, current)
		return
	end
	local ledger = StorageService.Ledger()
	local everyone, present = {}, Run.here(current)
	for _, mate in current.crew do
		table.insert(everyone, mate.id)
	end
	local kind = if current.outcome == "Failed" then why or "Abandoned" elseif current.missed then "Missed" else current.outcome
	local comes = current.outcome ~= "Failed" and not current.missed
	local career = Guard.run("Career", Tally.close, everyone, if comes then Ledger.save(ledger) else safe, current.seed) or {}
	for id, result in score do
		if career[tostring(id)] then
			local loot = 0
			for _, item in if comes then ledger.items else {} do
				loot += if item.owner == id and (item.place == "Hand" or item.place == "Locker") then item.value else 0
			end
			career[tostring(id)].daily = { day = result.day, score = if result.score > 0 then Daily.score(true, result.score, loot) else 0 }
		end
	end
	local pay: { [any]: Ledger.Pay }
	if not comes then -- a failed contract costs what it brought. Whatever was aboard when its doors opened is theirs, like the pay before it.
		Ledger.lose(ledger)
		pay = Ledger.bank(Ledger.load(RunConfig, safe), everyone, current.pot)
		for _, entry in pay do
			entry.total = math.max(entry.total, RunConfig.consolation(if current.mode.ballot then 1 else current.depth))
			entry.share = entry.total
		end
	else
		pay = Ledger.bank(ledger, if current.shift or #present == 0 then everyone else present, current.pot)
	end

	if current.shift then
		for id, entry in pay do
			local key = tostring(id)
			local wages = math.round(current.shift.pay[key] or 0)
			entry.share += wages
			entry.total += wages
			if career[key] then career[key].xp += math.round(current.shift.xp[key] or 0) end
		end
	end
	chapterPay(current, career, function(id, wages)
		local entry = pay[id] or { own = 0, share = 0, total = 0, goods = {} } -- also for whoever had to go before the end
		entry.share += wages
		entry.total += wages
		pay[id] = entry :: any
	end)
	local totals, goods, shown = {}, {}, {}
	for id, entry in pay do
		totals[tostring(id)], goods[tostring(id)] = entry.total, entry.goods
		shown[tostring(id)] = entry
	end
	-- The amounts are written down first. If a payment fails here, the lobby pays the same receipt later.
	local record: Records.Record = { run = Run.save(current), items = {}, status = current.outcome :: string, at = clock(), pay = totals, goods = goods, career = career, server = home }
	writes += 1 -- a closing server waits for this too
	local kept, problem = pcall(Records.save, current.id, record)
	if not kept then
		warn("[RunDirector] the result could not be saved:", problem)
	end
	settled = {}
	for id, entry in pay do
		writes += 1
		task.spawn(function()
			-- Statistics, pay and leaderboards, once per run. When this fails the lobby does it later.
			local paid, _, profile, coins = pcall(Ending.settle, id, current.id, entry.total, entry.goods, Ending.summary(record, entry.total, entry.goods, id))
			writes -= 1
			settled[id] = paid
			local player = Players:GetPlayerByUserId(id)
			if player and not paid then
				StateService.Tell(player, "SaveFailed")
			elseif player and profile then
				Perks.update(player, profile, coins)
				Watcher.money(player, entry.total, Perks.view(player).cash, "Gameplay", "RunPay")
				Perks.tell(player) -- levels, new entries and awards for the result screen
				if current.story then
					StoryService.Dress(player, current.story)
				end
			end
		end)
	end
	writes -= 1
	-- Pictures last, so nothing on screen can ever stand between a crew and its pay.
	local awards = {}
	for id, one in career do
		awards[id] = one.awards
	end
	StateService.SetTable("Ending", { kind = kind, pay = shown, depth = current.depth, done = current.done, awards = awards, daily = current.daily, chapter = if current.story then StoryService.Result(current.story) else nil })
	StorageService.Use(ledger)
end

-- Where everybody ends up when the doors shut.
local function gather(player: Player, wiped: boolean)
	if wiped then
		if not Body.root(player) then
			downUntil[player] = math.min(downUntil[player] or math.huge, clock() + 3)
		end
		return
	end
	CarryService.PutDown(player)
	ContractService.PutDown(player)
	local root = Body.root(player)
	if not root then
		task.spawn(wake, player)
	elseif not CapsuleService.Contains(root.Position) then
		if not free() then
			StorageService.Lose(player.UserId, root.CFrame)
			StateService.Tell(player, "LeftOutside")
		end
		sit(player)
	end
end

-- For the analytics of head office: how this contract went, and how far each of them came.
local function funnel(current: Run.Run, what: string)
	for _, player in if training() then {} else crew() do
		Watcher.contract(player, `{current.id}-{current.depth}`, what)
	end
end

local function report(current: Run.Run, result: string)
	local sheet = current.sheet :: any
	for _, player in if result == "won" then crew() else {} do
		told(player, "ObjectiveDone")
	end
	if result == "won" then
		funnel(current, "ObjectiveDone")
		funnel(current, "Home")
	end
	local first = crew()[1]
	if first and not sheet.extra then
		Watcher.result(first, {
			place = sheet.spec.location, monster = sheet.monster and sheet.monster.id or "None", objective = sheet.task or "Catch", problem = (sheet.twists or {})[1] or "None",
			depth = current.depth, difficulty = sheet.hard or 4.5, seconds = math.floor(clock() - openedAt), result = result,
		})
	end
end

-- Everybody aboard but the one who plays the monster.
local function workers(current: Run.Run): { number }
	local list = {}
	for _, id in Run.here(current) do
		if not current.shift or current.shift.owner ~= id then
			table.insert(list, id)
		end
	end
	return list
end

-- The doors shut once, so nothing in here may keep the contract from being settled: whatever fails is left out.
local function close(result: string)
	local current = run :: Run.Run
	local forced, reason = ContractService.Ending()
	why = reason
	Guard.run("Doors", CapsuleService.SetDoors, false)
	if training() then
		for _, player in crew() do
			Guard.run("Gather", gather, player, false)
		end
		Run.settleContract(current, "won", false, clock(), 1, false)
		task.delay(1.1, function() -- once the doors are shut
			if run == current then
				ContractService.Unload()
			end
		end)
		finish()
		return
	end
	Guard.run("Pen", PenService.Reset)
	Guard.run("Due", Rewrite.settle, current.sheet)
	local left = Guard.run("Left", CarryService.Left) or 0
	Guard.run("DepthEnds", Depth.Finish, result == "won", crew(true), clock())
	Guard.run("GearRest", GearService.Rest)
	Guard.run("LootRest", LootLifeService.Unload)
	for _, player in crew() do
		Guard.run("Gather", gather, player, result == "wiped" and not current.shift)
	end
	Guard.run("Sweep", StorageService.Sweep)
	local bonus = Guard.run("Bonus", ContractService.Bonus) or 0
	local before = current.pot
	Guard.run("Count", function()
		local here = Run.here(current)
		Tally.shut()
		if not (free() and (current.sheet :: any).extra.idle) then -- idle: it is no work, so it counts for nobody
			Tally.contract(here, Tally.plain(current.sheet), result == "won")
			if result == "won" and not (current.sheet :: any).extra then -- neither the Extras nor the story
				Tally.feats(workers(current), current.sheet)
			end
			local pair = PairService.Found()
			for _, id in if pair then here else {} do
				Tally.open(id, Index.strange(pair))
			end
		end
		report(current, result)
		if current.daily and Daily.open(current.daily, clock()) then -- played to its end. A win keeps at least a second on the clock.
			for _, id in here do
				score[id] = { day = current.daily, score = if result == "won" then math.max(1, ContractService.Left(clock())) else 0 }
			end
		end
	end)
	Run.settleContract(current, result, forced, clock(), CarryService.Share(left) + bonus, #crew() > 0 and not (current.sheet :: any).extra)
	if current.shift then
		Driver.bind(nil)
		ContractService.Unload()
		CarryService.Reset()
		if current.phase == "Ended" then finish() else saveHere() end
		return
	end
	local tip = if result == "won" then Guard.run("Review", CareService.Close, current.sheet, current.pot - before, crew()) or 0 else 0
	if result ~= "wiped" then
		current.pot = math.max(before, current.pot - (Guard.run("Bill", ContractService.Bill) or 0)) -- the minibar is paid out of this pay, never out of older savings
		current.pot += Guard.run("Settle", Depth.Settle, current.pot - before) or 0
	end
	current.pot += tip -- last, so that it is a share of the pay alone
	if result == "won" and bonus > 0 then
		for _, player in crew() do
			StateService.Tell(player, "BonusPaid")
		end
	end
	if result == "won" and left > 0 then
		for _, player in crew() do
			StateService.Tell(player, "CrewLeft", math.floor(100 * (1 - CarryService.Share(left)) + 0.5))
		end
	end
	if current.phase == "Excuse" then
		Guard.run("Excuse", ExcuseService.Begin, current.sheet, result == "missed", current.seed + current.depth)
	end
	if result ~= "wiped" or current.phase == "Excuse" then
		task.delay(1.1, function() -- once the doors are shut
			if run == current and (current.phase == "Vote" or current.phase == "Ended" or current.phase == "Excuse") then
				ContractService.Unload()
				for _, player in crew() do
					ContractService.Prepare(player)
				end
			end
		end)
	end
	if not current.story then
		Extras.call("Run", "Close", result, current, crew())
	end
	if current.phase == "Vote" then
		saveHere()
	elseif current.phase == "Ended" then
		finish()
	end
end

-- Builds the map. The crew sits in a shut capsule until it stands, so this never gives up. It is always the place the crew asked for:
-- first exactly as planned, then laid out anew, and from the fourth try on without the extras (problems, company, special task, side jobs).
-- Only a chapter of the story has no other map than its own. False when that cannot be built.
local function build(sheet: any): boolean
	local try = 0
	local books = {}
	for _, player in crew() do
		table.insert(books, Index.bonus(Perks.book(player)))
	end
	StorageService.Bonus = Index.crew(books)
	Guard.wait("Houses", Ahead.ready, sheet.spec.location)
	repeat
		try += 1
		if try > 1 then
			if sheet.story and try > 4 then
				return false
			end
			sheet.seed += if sheet.story then 0 else 1009
			task.wait(math.min(try / 10, 2)) -- a new slice of time, in case the server was too slow
		end
		if try > 3 and not sheet.story then
			sheet.twists, sheet.company, sheet.task, sheet.bare = {}, {}, "Catch", true
			sheet.spec = table.clone(sheet.spec)
			if sheet.extra then -- whatever the Extras wanted does not work here, so it becomes an ordinary contract
				sheet.extra, sheet.monster, sheet.seconds, sheet.spec.target = nil, nil, RunConfig.ContractTime, "Chicken"
			end
			if try > 6 and not sheet.quickTime then
				sheet.spec.location = "Supermarket" -- the plainest place there is
			end
		end
		local built = Guard.wait(`Map {sheet.spec.location}`, function()
			ContractService.Load(sheet)
			return true
		end)
	until built
	return true
end

-- Where everybody is and how they are, for the numbers in their profiles.
local function look(now: number)
	local dt = math.min(1, now - lookedAt)
	lookedAt = now
	local out = (run :: Run.Run).phase == "Contract" and ContractService.IsOpen()
	local looks: { [string]: Tally.Look } = {}
	for _, player in if dt > 0 then crew() else {} do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if Perks.awake(player) then
			Tally.busy(player, Clock.day(), dt)
		end
		if not out or not root or not humanoid then
			Tally.add(player, "Time", dt)
		else
			local x, z = Floor.map(root.Position)
			local held, inside = StorageService.Held(player), CapsuleService.Contains(root.Position)
			if not inside then
				told(player, "CapsuleLeft") -- told once
			end
			looks[tostring(player.UserId)] = {
				x = x, y = root.Position.Y, z = z, inside = inside, air = humanoid.FloorMaterial == Enum.Material.Air, health = humanoid.Health,
				heavy = held ~= nil and RunConfig.Loot[held.kind].heavy == true, task = player:GetAttribute("Carrying") ~= nil,
			}
		end
	end
	if out then
		Tally.watch(looks, dt, ContractService.Left(now))
	end
end

local function step()
	local current, now = run :: Run.Run, clock()
	local event = Run.tick(current, now)
	if event == "pick" then
		saveHere()
		if not current.endsAt then
			holdUntil = now + RunConfig.LoadWait
		end
	elseif event == "travel" then
		if current.story then
			local length = StoryService.Ride(current.story, function() -- as soon as everybody has seen it
				if current.phase == "Travel" then
					current.endsAt = math.min(current.endsAt or math.huge, clock() + 1)
				end
			end)
			if length > 0 then
				current.endsAt = now + length + 1
			end
			publish()
			task.wait(0.1)
		elseif not training() and Extras.call("Run", "Phase", "leaving", current) == true then -- they show something on the way, and may move current.endsAt. The contract's clock starts later
			publish()
			task.wait(0.1) -- it has to be out before the map takes all of the server's time
		end
		Guard.wait("Save", saveHere)
		Driver.bind(current.shift)
		if not build(current.sheet) then -- nobody did anything wrong, and it goes on from the same checkpoint another time
			Run.close(current)
			finish()
			return
		end
		if current.depth == 1 and not current.mode.ballot and not current.shift then
			holdUntil = now + RunConfig.LoadWait
		else
			Run.ready(current)
		end
	elseif event == "ballot" then
		holdUntil = now + RunConfig.LoadWait
	elseif event == "write" then
		saveHere()
		holdUntil = now + (if current.depth == 1 then RunConfig.LoadWait else 10) -- deeper down only somebody who just came back is still loading
	elseif event == "open" then
		Guard.wait("Save", saveHere)
		if current.shift then
			for _, player in crew() do Driver.park(player) end
		end
		Guard.wait("Open", ContractService.Open, now)
		CapsuleService.SetDoors(true)
		Tally.doors()
		openedAt = now
		funnel(current, "DoorsOpen")
	elseif event == "vote" or event == "reveal" then
		saveHere()
		if event == "reveal" then
			StateService.Set("Offers", nil)
			funnel(current, "Dealt")
		end
	elseif event == "returned" or event == "failed" then
		finish()
	end
	if event and not current.story and not training() then
		Extras.call("Run", "Phase", event, current)
	end
	if holdUntil then
		local everyone = true
		for _, player in crew() do
			everyone = everyone and watched[player] == true
		end
		if everyone or now >= holdUntil then
			holdUntil = nil
			Run.begin(current, now)
			if current.phase == "Travel" then
				Run.ready(current, now)
			end
		end
	end
	Guard.run("Watch", look, now)
	if training() and current.phase == "Write" and current.endsAt then
		for _, player in crew() do
			if watched[player] then
				TrainingService.Paper(player, 0.1, wrote(current, player.UserId))
			elseif now - lessonAt < Training.Load then -- the form waits for somebody who is still loading
				current.endsAt = math.max(current.endsAt :: number, now + Training.Write)
			end
		end
	end
	if current.phase == "Contract" then
		Guard.run("Carry", CarryService.Step)
		if current.shift then Guard.run("Monster", Driver.step, current.shift, Run.here(current), now, downUntil) end
		Guard.run("Pen", PenService.Step, now)
		if not training() then
			Extras.call("Run", "Step", now, crew())
		end
		local result = Guard.run("Contract", ContractService.Step, crew(true), now)
		if result then
			close(result)
		end
	end
	if current.phase == "Excuse" then
		local accepted = Guard.run("Excuse", ExcuseService.Step, crew())
		if accepted ~= nil and Run.excuse(current, accepted, now) then
			if current.phase ~= "Ended" then
				saveHere()
			else
				finish()
			end
		end
	end
	for player, at in downUntil do
		if now >= at or (current.phase ~= "Contract" and current.phase ~= "Ended") then
			task.spawn(wake, player)
		end
	end
	if current.phase ~= "Ended" and now - savedAt > 60 and not training() then
		savedAt = now
		task.spawn(pcall, Records.beat, current.id, now)
	end
end

-- Somebody who is down looks at a teammate. The map is only there around whoever it is sent for, so it is sent around that teammate.
local function watch(player: Player, id: any)
	local other = if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
	local mate = if other and run then Run.mate(run, other.UserId) else nil
	local root = if mate and mate.here and other ~= player and not Body.root(player) then Body.root(other :: Player) else nil
	player.ReplicationFocus = root
end

-- Requests: at most 8 in any 2 seconds. Anything else, or anything malformed, is ignored.
local recent: { [Player]: { number } } = {}

local function allowed(player: Player): boolean
	local list, now = recent[player] or {}, os.clock()
	recent[player] = list
	while list[1] and now - list[1] > 2 do
		table.remove(list, 1)
	end
	if #list >= 8 then
		return false
	end
	table.insert(list, now)
	return true
end

local function vote(player: Player, choice: any)
	if run and Body.root(player) then
		Run.vote(run, player.UserId, choice, clock())
	end
end

-- One form with all of a player's blanks. Roblox asks for one text per player a minute, so it is one text and one request.
local function write(player: Player, raw: any)
	local current = run :: Run.Run
	local id = player.UserId
	if current.phase ~= "Write" or PaperService.Busy(player) or current.sent[id] then
		return
	end
	local words, others = PaperService.Read(player, current.asks, raw, (current.endsAt or clock()) - clock(), current, "Censored")
	if run == current and player.Parent then
		if Run.write(current, id, words, clock()) then
			told(player, "FirstContractWritten")
			WordService.Count(if training() then {} else others)
			for _ in words do
				Tally.add(player, "QWord")
			end
		end
	end
end

local function leave(player: Player)
	if run and run.phase == "Contract" then
		local was = select(2, ContractService.EndsAt())
		if ContractService.Leave(player, crew(true), clock()) and not was then
			StateService.Set("LeftBy", player.DisplayName) -- the plate that counts down says who it was
		end
	end
end

local function onRequest(player: Player, action: any, first: any, second: any, third: any)
	if player:GetAttribute("LunchBy") or (player:GetAttribute("AwayTill") and action ~= "Gait") then return end
	if run and run.shift and run.phase == "Contract" and run.shift.owner == player.UserId then return end
	Perks.press(player)
	if action == "Gait" then -- many small presses, with its own limit
		GaitService.Ask(player, first)
		return
	end
	if action == "Slot" then
		StorageService.Select(player, first)
		return
	end
	if action == "Loaded" then
		watched[player] = true
		return
	end
	if action == "After" then
		if after and allowed(player) and Encore.pick(after, player.UserId, first) and first == "Lobby" then
			RunDirector.Home(player)
		end
		return
	end
	if action == "SkipTraining" then -- at any time, also in the middle of it
		if training() and allowed(player) then
			if (run :: Run.Run).phase ~= "Ended" then
				settled[player.UserId] = false -- nothing to wait for
			end
			RunDirector.Home(player)
		end
		return
	end
	local mate = run and Run.mate(run, player.UserId)
	if not allowed(player) or not mate or not mate.here or (run :: Run.Run).phase == "Ended" then
		return
	elseif action == "UseTool" and (run :: Run.Run).phase == "Contract" and ContractService.IsOpen() then
		if not LootLifeService.Use(player, first, second) then
			Depth.Use(player, first, second, third)
		end
	elseif action == "Pen" and (run :: Run.Run).phase == "Contract" then
		if first == "Write" then
			PenService.Write(player, second, third, run)
		else
			PenService.Close(player)
		end
	elseif action == "Termination" and (run :: Run.Run).phase == "Contract" and ContractService.IsOpen() then
		GearService.Answer(player, first, second)
	elseif action == "Gear" and (run :: Run.Run).phase == "Contract" and ContractService.IsOpen() then
		GearService.Use(player, first, second, third)
	elseif action == "Wriggle" then
		CurseService.Wriggle(player)
	elseif action == "Pop" then
		ProblemService.Pop(player)
	elseif action == "Bother" and (run :: Run.Run).phase == "Contract" and ContractService.IsOpen() then -- a snowball, or a word on the phone
		ProblemService.Press(player, first == true)
	elseif action == "Vote" then
		vote(player, first)
	elseif action == "Write" then
		write(player, first)
	elseif action == "Excuse" then
		if (run :: Run.Run).phase == "Excuse" then
			ExcuseService.Take(player, first)
		end
	elseif action == "Torch" then
		if type(first) == "boolean" then
			player:SetAttribute("TorchOff", first)
		end
	elseif action == "Leave" then
		leave(player)
	elseif action == "Watch" then
		watch(player, first)
	elseif action == "Move" then
		StorageService.Move(player, first, second, third)
	elseif action == "StoreAll" then
		StorageService.StoreAll(player, first)
	elseif action == "Point" then -- at whatever they look at. Nothing comes with it, so there is nothing to believe
		if not TaleService.Point(player) then
			CreatureService.Point(player)
		end
	elseif action == "Spread" then
		if not TrickService.Toggle(player) then
			TaleService.Toggle(player)
		end
	elseif action == "Drop" then
		-- What fills both arms first, then what the screen shows in the hand, small things for the task, and a borrowed tool last.
		StorageService.Select(player, first) -- the screen may be a moment ahead
		local tool = player:GetAttribute("KitSlot") ~= nil and player:GetAttribute("Slot") == player:GetAttribute("KitSlot")
		local done = StoryService.PutDown(player) or CarryService.PutDown(player) or (player:GetAttribute("Carrying") ~= nil and ContractService.PutDown(player, true)) or (not tool and StorageService.Drop(player, first))
		if not done and not ContractService.PutDown(player, true) then
			RackService.PutDown(player)
		end
	end
end

local function board(new: Run.Run, items: { Ledger.Item }, tally: any, gear: any)
	why, holdUntil, met, score = nil, nil, {}, {}
	if new.offers then new.notes.ballotSeed = new.seed end
	Driver.bind(nil)
	StateService.Set("MonsterShift", nil)
	Tally.start(tally)
	CarryService.Reset()
	PenService.Reset()
	GearService.Fresh(gear)
	ContractService.Unload()
	CapsuleService.Build(new.capsule)
	StorageService.Use(Ledger.load(RunConfig, items))
	StorageService.Hook()
	safe = items
	local choices = CapsuleService.Parts().choices
	choices.Return.Triggered:Connect(function(player)
		if new.phase == "Contract" then
			leave(player)
		else
			vote(player, "Return")
		end
	end)
	choices.Deeper.Triggered:Connect(function(player)
		vote(player, "Deeper")
	end)
	StateService.SetTable("Offers", new.offers)
	StateService.Set("Mode", new.mode.id)
	StateService.Set("Capsule", new.capsule)
	StateService.Set("RunId", new.id)
	StateService.Set("Ending", nil)
	StateService.Set("After", nil)
	ExcuseService.Reset()
	StateService.Set("DepthReport", nil)
	StateService.Set("Practice", Vault.IsStandIn)
	run = new
	for _, player in Players:GetPlayers() do
		task.spawn(RunDirector.Arrive, player)
	end
end

-- To the lobby, and nowhere else any more. Roblox may refuse for a while, so it tries until they are gone.
function RunDirector.Home(player: Player)
	if homeward[player] then
		return
	end
	homeward[player] = true
	task.spawn(function()
		local limit = os.clock() + 10
		while settled[player.UserId] == nil and player.Parent and os.clock() < limit do -- it is nicer when the money is there first
			task.wait(0.1)
		end
		while player.Parent and homeward[player] do
			if not TravelService.ToLobby({ player }) then
				homeward[player] = nil -- practice in Studio: there is no lobby to go to
				if training() then
					StateService.Tell(player, "Note", { title = "NO LOBBY HERE", line = "This is only a test.", sign = "info" })
				end
				return
			end
			task.wait(5)
		end
	end)
end

-- Continues the saved run with this ID, or starts it from the lobby's ticket. False when there is nothing left to play.
local function resume(id: string): boolean
	local record = Records.read(id)
	if not record or Records.judge(record, clock()) ~= "play" then
		return false
	end
	local saved = record.run
	local new = if saved.fresh then Run.new(RunConfig, desk, id, saved.capsule, saved.crew, saved.seed, clock(), if Daily.open(saved.daily, clock()) then saved.daily else nil, saved.mode, (saved :: any).story) else Run.load(RunConfig, desk, saved, clock())
	board(new, record.items, record.tally, record.gear)
	save("Running")
	return true
end

-- Studio has no lobby in front of this place, so whoever is here gets a ticket.
-- Workspace attributes for testing: DevCrew (players to wait for), DevCapsule, DevSeed, DevMode. With DevMode Story: DevChapter and DevCheckpoint.
local function practice()
	local minimum = if workspace:GetAttribute("DevMode") == "Monster" then 2 else 1
	while #Players:GetPlayers() < math.max(minimum, workspace:GetAttribute("DevCrew") or 1) do
		task.wait(0.2)
	end
	local ids = {}
	for _, player in Players:GetPlayers() do
		table.insert(ids, player.UserId)
	end
	local seed = workspace:GetAttribute("DevSeed") or os.time() % 100000
	local id = `practice-{seed}-{math.floor(clock())}`
	Records.open(id, workspace:GetAttribute("DevCapsule") or "Stapler", ids, seed, clock(), if workspace:GetAttribute("DevDaily") then Daily.day(clock()) else nil, nil, workspace:GetAttribute("DevMode"), if workspace:GetAttribute("DevMode") == "Story" then { n = workspace:GetAttribute("DevChapter") or 1, k = workspace:GetAttribute("DevCheckpoint") or 0 } else nil)
	resume(id)
end

-- The training, in the place Tutorial or in Studio with DevMode Training. There is no ticket and no record: whoever is here begins at once,
-- and the next one begins anew on the same server.
local function lesson()
	local ids: { number } = {}
	repeat
		for _, player in Players:GetPlayers() do
			if not homeward[player] and #ids < Modes.Training.to then
				table.insert(ids, player.UserId)
			end
		end
		if #ids == 0 then
			task.wait(0.2)
		end
	until #ids > 0
	settled = {}
	TrainingService.Begin()
	lessonAt = clock()
	board(Run.new(RunConfig, desk, `training-{HttpService:GenerateGUID(false)}`, workspace:GetAttribute("DevCapsule") or "Stapler", ids, 1, clock(), nil, "Training"), {}, nil, nil)
end

local function begin()
	if Training.here() or (Vault.IsStandIn and workspace:GetAttribute("DevMode") == "Training") then
		lesson()
		return
	end
	if Vault.IsStandIn then
		practice()
		return
	end
	local first = if home ~= "" and game.PrivateServerOwnerId == 0 then Records.read(home) else nil
	if first and resume(first.next or home) then
		return
	end
	-- Nothing to continue: this server was opened by accident or too late. The lobby settles any pay.
	Players.PlayerAdded:Connect(function(player)
		TravelService.ToLobby({ player })
	end)
	TravelService.ToLobby(Players:GetPlayers())
end

-- The run is over. Everybody chooses, and whoever wants to goes on at once on this server, with a run of its own that has its own record
-- and its own pay. Returns when the next run has begun or nobody is left.
local function onward(last: Run.Run)
	local state = Encore.new(clock(), RunConfig.AfterTime)
	after = state
	local list: { any }?
	repeat
		local here = {}
		for _, mate in last.crew do
			local player = Players:GetPlayerByUserId(mate.id)
			if player and not homeward[player] then
				table.insert(here, mate.id)
			end
		end
		local picks = {}
		for id, choice in state.picks do
			picks[tostring(id)] = choice
		end
		StateService.SetTable("After", { endsAt = state.endsAt, here = #here, picks = picks })
		Guard.run("Publish", publish)
		for player, at in downUntil do -- also somebody who went down gets up again to choose
			if clock() >= at then
				task.spawn(wake, player)
			end
		end
		list = Encore.tick(state, here, clock())
		task.wait(0.1)
	until list
	after = nil
	local crew_ = list :: { any }
	for _, player in Players:GetPlayers() do
		if not table.find(crew_, player.UserId) then
			RunDirector.Home(player)
		end
	end
	if last.mode.id == "Training" then -- again, or the next one who comes in
		lesson()
		return
	end
	if #crew_ < last.mode.from then
		if Vault.IsStandIn then
			practice()
		else
			task.wait(5)
		end
		return
	end
	local limit = os.clock() + 15
	while os.clock() < limit do -- the last run is paid before the next one is theirs
		local open = false
		for _, id in crew_ do
			open = open or settled[id] == nil
		end
		if not open then
			break
		end
		task.wait(0.1)
	end
	local id = HttpService:GenerateGUID(false)
	local daily = if last.daily and Daily.open(last.daily, clock()) then last.daily else nil
	local ok, problem = pcall(function()
		local seed = math.random(1, 99999)
		if last.mode.ballot and seed == last.notes.ballotSeed then seed += 1 end
		Records.open(id, last.capsule, crew_, seed, clock(), daily, home, last.mode.id, if last.story then StoryService.Next(last.story) else nil)
		if home ~= "" then
			Records.follow(home, id)
		end
		for _, who in crew_ do
			if settled[who] then -- otherwise the lobby still has to find the last run
				Bank.enlist(who, id)
			end
		end
		assert(resume(id), "the new run is not there")
	end)
	if not ok then
		warn("[RunDirector] no other run:", problem)
		for _, player in Players:GetPlayers() do
			RunDirector.Home(player)
		end
		task.wait(5)
	end
end

-- An empty server is the crew's own choice, and the run ended when the last one left. Roblox does not always give the reason, so what
-- counts is whether anybody is still aboard. Any other shutdown is not their fault, so they are paid.
function RunDirector.Close(reason: Enum.CloseReason)
	if run and run.phase ~= "Ended" and reason ~= Enum.CloseReason.ServerEmpty and #Run.here(run) > 0 then
		Run.close(run)
		StorageService.Sweep()
		finish()
	end
end

function RunDirector.Current(): Run.Run?
	return run
end

function RunDirector.Init()
	Players.CharacterAutoLoads = false
	if not PhysicsService:IsCollisionGroupRegistered("Crew") then
		PhysicsService:RegisterCollisionGroup("Crew")
	end
	PhysicsService:CollisionGroupSetCollidable("Crew", "Crew", false) -- nobody can block a doorway
end

function RunDirector.Start()
	Ahead.Start()
	Depth.Bind(function(player)
		local mate = run and Run.mate(run, player.UserId)
		return mate ~= nil and mate.here
	end, function()
		return run
	end, allowed)
	StoryService.Bind(function()
		return run
	end)
	StoryService.Saved = function() -- a server that stops now goes on from here
		safe = StorageService.Snapshot()
		save("Running")
	end
	Perks.start("Run")
	Underfoot.Start()
	StateService.Request.OnServerEvent:Connect(onRequest)
	StateService.Hunt.OnServerEvent:Connect(Driver.request)
	Players.PlayerAdded:Connect(RunDirector.Arrive)
	Players.PlayerRemoving:Connect(function(player)
		recent[player], watched[player], homeward[player] = nil, nil, nil
		RunDirector.Depart(player)
	end)
	game:BindToClose(function(reason: Enum.CloseReason)
		RunDirector.Close(reason)
		task.wait(1) -- the last player may still be on the way out
		local limit = os.clock() + 20
		while writes > 0 and os.clock() < limit do
			task.wait(0.1)
		end
	end)
	Notes.start()
	Extras.call("Run", "Start", function()
		return run
	end)
	begin()
	while run do
		Guard.wait("Step", step)
		Guard.run("Publish", publish)
		if (run :: Run.Run).phase == "Ended" then
			Guard.wait("Onward", onward, run :: Run.Run)
		end
		task.wait(0.1)
	end
end

return RunDirector
