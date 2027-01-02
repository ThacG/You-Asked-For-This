--!strict
-- Snow, the loudspeaker, the quiz and the meeting on the server, called by ProblemService. The rules are in Bothers, the questions in Quiz.
-- Told to clients by attributes. On the map: SnowDeep, Trod, Ball, Announced, Question, QuizRight, QuizOver. On a player: SnowPace,
-- Snowball, QuizAt, QuizWay, Call, Cue, Said, Buzz.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Meets = require(ReplicatedStorage.Run.Meets)
local Stop = require(script.Parent.Parent.LunchClock)
local Bothers = require(ReplicatedStorage.Run.Bothers)
local CapsuleService = require(script.Parent.CapsuleService)
local CareService = require(script.Parent.CareService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Problems = require(ReplicatedStorage.Run.Problems)
local Quiz = require(ReplicatedStorage.Run.Quiz)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)

local BotherService = {}

BotherService.Extend = nil :: ((number) -> ())? -- set by ProblemService: so many seconds more on the clock

type One = { player: Player, root: BasePart }
type Job = {
	map: any, seed: number, random: Random, has: { [string]: boolean }, floor: Grid.Floor?, last: number?,
	snow: Bothers.Snow, deep: number, trodAt: number, crouched: { [Player]: number }, threw: { [Player]: number }, fed: { [any]: number }, balls: number,
	box: Bothers.Box, horns: { BasePart }, turned: boolean, said: number,
	asked: number, open: number?, places: { [Player]: { at: Vector3, way: Vector3 } },
	nextCall: number, calls: { [Player]: number }, call: Bothers.Call?, who: Player?,
}
local job: Job?

local PLAYER = { "SnowPace", "Snowball", "QuizAt", "QuizWay", "Call", "Cue", "Said", "Buzz" }
local STUCK = { "Swallowed", "Frozen", "Flight", "Detention", "Pawed", "Whirled", "Bubble", "Hidden", "Sheltered", "Pillowed", "Ride" }
local toMap = Floor.map

local function everybody(reason: string, about: any?)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason, about)
	end
end

local function speed(root: BasePart): number
	return (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
end

-- Can they stand still and talk just now?
local function free(player: Player, root: BasePart): boolean
	local humanoid = Body.humanoid(player)
	if not humanoid or humanoid.Health <= 0 or root.Anchored or not player.Parent then
		return false
	end
	for _, name in STUCK do
		if player:GetAttribute(name) then
			return false
		end
	end
	return true
end

function BotherService.Unload()
	job = nil
	CreatureService.Snow = nil
	for _, player in Players:GetPlayers() do
		for _, name in PLAYER do
			player:SetAttribute(name, nil)
		end
	end
end

-- A horn on a stand, for turning round. Clients draw it.
local function horn(now: Job, x: number, z: number): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Horn", Vector3.new(1, 1, 1), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = now.map.place(Vector3.new(x, 3, z))
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Turn", "Turn it round", "Loudspeaker"
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = Bothers.Loud.reach, 0.6, false
	prompt.Parent = part
	prompt.Triggered:Connect(function(player: Player)
		local root = Body.exposed(player)
		if job ~= now or now.turned or not now.last or not root or not free(player, root) or not Body.near(player, part.Position, Bothers.Loud.reach + 3) then
			return
		end
		now.turned = true
		for _, one in now.horns do
			one:SetAttribute("Turned", true)
			local other = one:FindFirstChild("Turn") :: ProximityPrompt?
			if other then
				other.Enabled = false
			end
		end
		StateService.Tell(player, "HornTurned")
	end)
	part.Parent = now.map.folder
	return part
end

-- Does snow lie here at all? Not where it is warm, see Meets.
local function covered(map: any, x: number, z: number): boolean
	local folder = map.folder
	local mask = folder:GetAttribute("SnowMask")
	if not mask then return true end
	return Meets.snow(mask, x, z, folder:GetAttribute("LavaLevel"), folder:GetAttribute("Warn"))
end

-- spots: free places on the floor, in map space.
function BotherService.Load(map: any, twists: { string }, seed: number, spots: { Vector3 })
	BotherService.Unload()
	local has, any = {}, false
	for _, id in twists do
		if id == "Snow" or id == "Loudspeaker" or id == "Quiz" or id == "Meeting" then
			has[id], any = true, true
		end
	end
	if not any then
		return
	end
	local now: Job = {
		map = map, seed = seed, random = Random.new(seed + 811), has = has, floor = nil, last = nil,
		snow = Bothers.snow(), deep = 0, trodAt = 0, crouched = {}, threw = {}, fed = {}, balls = 0,
		box = { left = -40, right = 40, near = 0, far = 80 }, horns = {}, turned = false, said = -1,
		asked = -1, open = nil, places = {}, nextCall = Bothers.Call.first, calls = {}, call = nil, who = nil,
	}
	job = now
	for _, spot in spots do
		local box = now.box
		box.left, box.right, box.far = math.min(box.left, spot.X), math.max(box.right, spot.X), math.max(box.far, spot.Z)
	end
	if has.Snow then
		map.folder:SetAttribute("SnowDeep", 0)
		CreatureService.Snow = function(x: number, z: number): number
			return if covered(map, x, z) and not Stop.inside(map.place(Vector3.new(x, 2, z)).Position) then Bothers.pace(now.snow, now.deep, x, z) else 1
		end
	end
	if has.Loudspeaker then
		local pool = table.clone(spots)
		now.random:Shuffle(pool)
		for _, spot in pool do
			local good = spot.X ^ 2 + spot.Z ^ 2 > 34 ^ 2
			for _, other in now.horns do
				local x, z = toMap(other.Position)
				good = good and (x - spot.X) ^ 2 + (z - spot.Z) ^ 2 > 30 ^ 2
			end
			if good and #now.horns < Bothers.Loud.horns then
				table.insert(now.horns, horn(now, spot.X, spot.Z))
			end
		end
	end
end

local function floorOf(now: Job): Grid.Floor?
	if not now.floor and now.map.plan and now.map.layout then
		now.floor = Grid.new(now.map.layout, now.map.plan, 1)
		SmashService.Watch(now.floor, 1)
	end
	return now.floor
end

-- Snow ---------------------------------------------------------------------------------------------------------------------------------
local function snow(now: Job, clock: number, since: number, crowd: { One }, dt: number)
	local deep = Bothers.deep(since)
	if deep ~= now.deep then
		now.deep = deep
		now.map.folder:SetAttribute("SnowDeep", deep)
	end
	local out: { [Player]: boolean } = {}
	for _, one in crowd do
		local player, root = one.player, one.root
		out[player] = true
		local x, z = toMap(root.Position)
		if not covered(now.map, x, z) or player:GetAttribute("LunchBy") or Stop.inside(root.Position) then
			now.crouched[player], now.snow.at[player] = nil, nil
			player:SetAttribute("SnowPace", nil)
			continue
		end
		Bothers.tread(now.snow, player, x, z)
		local pace = Bothers.pace(now.snow, deep, x, z)
		player:SetAttribute("SnowPace", if pace < 1 then pace else nil)
		-- Crouch for a moment, and there is a ball in your hand.
		if player:GetAttribute("Gait") == "Sneak" and speed(root) < Bothers.Snow.still and free(player, root) and not player:GetAttribute("Snowball") then
			now.crouched[player] = (now.crouched[player] or 0) + dt
			if now.crouched[player] >= Bothers.Snow.makes then
				now.crouched[player] = nil
				player:SetAttribute("Snowball", true)
			end
		else
			now.crouched[player] = nil
		end
	end
	for _, player in Players:GetPlayers() do -- it melts aboard, and under whoever lies down
		if not out[player] then
			player:SetAttribute("SnowPace", nil)
			player:SetAttribute("Snowball", nil)
			now.crouched[player] = nil
		end
	end
	for _, hunter in CreatureService.Hunters() do
		if not hunter.walls and not hunter.under and covered(now.map, hunter.x, hunter.z) and not Stop.inside(now.map.place(Vector3.new(hunter.x, 2, hunter.z)).Position) then
			Bothers.tread(now.snow, hunter.hunter, hunter.x, hunter.z)
		end
	end
	if now.snow.changed and clock >= now.trodAt then
		now.snow.changed, now.trodAt = false, clock + 1
		now.map.folder:SetAttribute("Trod", table.concat(now.snow.order, ";"))
	end
end

-- A snowball goes where its owner looks.
local function toss(now: Job, player: Player, root: BasePart)
	local clock = workspace:GetServerTimeNow()
	if clock < (now.threw[player] or 0) or not free(player, root) or CapsuleService.Contains(root.Position) then
		return
	end
	now.threw[player] = clock + Bothers.Snow.again
	player:SetAttribute("Snowball", nil)
	local x, z = toMap(root.Position)
	local from = { x = x, z = z }
	local lookX, lookZ = CreatureService.Facing(player)
	local floor, things = floorOf(now), {}
	for _, hunter in CreatureService.Hunters() do
		if not hunter.walls and not hunter.under and (not floor or Grid.sees(floor, from, hunter)) then
			table.insert(things, { x = hunter.x, z = hunter.z, hunter = hunter.hunter })
		end
	end
	for _, other in Players:GetPlayers() do
		local body = Body.root(other)
		if other ~= player and body and not CapsuleService.Contains(body.Position) then
			local ox, oz = toMap(body.Position)
			if not floor or Grid.sees(floor, from, { x = ox, z = oz }) then
				table.insert(things, { x = ox, z = oz, player = other })
			end
		end
	end
	local hit = Bothers.aim(from, lookX, lookZ, things)
	local long = math.max(math.sqrt(lookX * lookX + lookZ * lookZ), 0.1)
	local to = now.map.place(Vector3.new(if hit then hit.x else x + lookX / long * 20, if hit then 3 else 0, if hit then hit.z else z + lookZ / long * 20)).Position
	now.balls += 1
	local at = root.Position + Vector3.yAxis
	now.map.folder:SetAttribute("Ball", string.format("%.1f,%.1f,%.1f;%.1f,%.1f,%.1f;%d", at.X, at.Y, at.Z, to.X, to.Y, to.Z, now.balls))
	if hit and hit.player then
		StateService.Tell(hit.player, "SnowHit")
		CareService.Hurt(hit.player)
		StateService.Tell(player, "SnowThrown", hit.player.DisplayName)
	elseif hit then
		if clock >= (now.fed[hit.hunter] or 0) then
			now.fed[hit.hunter] = clock + Bothers.Snow.fed
			CreatureService.Stick(hit.hunter, Bothers.Snow.shakes)
			StateService.Tell(player, "SnowStopped")
		else
			StateService.Tell(player, "SnowUsed")
		end
	end
end

-- The loudspeaker ------------------------------------------------------------------------------------------------------------------------
local function announce(now: Job, crowd: { One })
	local said: { any } = {}
	for _, one in crowd do
		local held = StorageService.Held(one.player)
		local carrying = one.player:GetAttribute("Carrying")
		local loot = if held then RunConfig.Loot[held.kind] else nil
		local what, name = Bothers.doing({ carrying = if carrying then RunText.name(carrying) else nil, holding = if loot then loot.name else nil, speed = speed(one.root), sneaks = one.player:GetAttribute("Gait") == "Sneak" })
		if what then
			table.insert(said, { what = what, name = name, root = one.root })
		end
	end
	local turned = now.turned
	now.turned = false
	for _, part in now.horns do
		part:SetAttribute("Turned", nil)
		local prompt = part:FindFirstChild("Turn") :: ProximityPrompt?
		if prompt then
			prompt.Enabled = true
		end
	end
	local pick = if #said > 0 then said[now.random:NextInteger(1, #said)] else nil
	local line: string
	if not pick then
		line = RunText.Loud.Nobody
	else
		local x, z = toMap(pick.root.Position)
		if turned then
			x, z = Bothers.mirror(now.box, x, z)
			local floor = floorOf(now)
			local id = if floor then Grid.nearest(floor, x, z) else nil
			local at = if floor and id then Grid.at(floor, id) else nil
			if at then
				x, z = at.x, at.z
			end
		end
		local where = RunText.Loud.Where[Bothers.area(now.box, x, z % 400)]
		line = string.format(if turned then RunText.Loud.Praise elseif pick.name then string.gsub(RunText.Loud[pick.what], "#", Bothers.some(pick.name)) else RunText.Loud[pick.what], where)
		CreatureService.Noise("Song", now.map.place(Vector3.new(x, 1, z)).Position, Bothers.Loud.loud)
	end
	now.map.folder:SetAttribute("Announced", line)
end

-- The quiz -------------------------------------------------------------------------------------------------------------------------------
-- Where they stand, and which way is right for them. Both sides have to be free, if there is any such way.
local function stand(now: Job, one: One)
	local x, z = toMap(one.root.Position)
	local lookX, lookZ = CreatureService.Facing(one.player)
	local long = math.sqrt(lookX * lookX + lookZ * lookZ)
	if long < 0.1 then
		lookX, lookZ, long = 0, 1, 1
	end
	local rx, rz = lookZ / long, -lookX / long
	local floor, room = floorOf(now), Bothers.Quiz.room
	if floor then
		for _, turn in { 0, 0.5, -0.5, 1, -1, math.pi / 2 } do
			local tx, tz = rx * math.cos(turn) - rz * math.sin(turn), rx * math.sin(turn) + rz * math.cos(turn)
			if Grid.open(floor, x + tx * room, z + tz * room) and Grid.open(floor, x - tx * room, z - tz * room) then
				rx, rz = tx, tz
				break
			end
		end
	end
	local way = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-rx, 0, rz))
	now.places[one.player] = { at = one.root.Position, way = way }
	one.player:SetAttribute("QuizAt", one.root.Position)
	one.player:SetAttribute("QuizWay", way)
end

local function forget(now: Job)
	table.clear(now.places)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("QuizAt", nil)
		player:SetAttribute("QuizWay", nil)
	end
end

local function judge(now: Job, crowd: { One })
	local index = now.open :: number
	now.open = nil
	local _, onRight = Quiz.pick(now.seed, index)
	local sides, first = {}, nil :: BasePart?
	for _, one in crowd do
		local place = now.places[one.player]
		if place then
			first = first or one.root
			table.insert(sides, (one.root.Position - place.at):Dot(place.way))
		end
	end
	forget(now)
	if #sides == 0 then -- everybody is aboard or lies down
		now.map.folder:SetAttribute("QuizOver", `None#{index}`)
		return
	end
	local result = Bothers.answer(sides, onRight)
	now.map.folder:SetAttribute("QuizOver", `{result}#{index}`)
	if result == "Right" then
		if BotherService.Extend then
			BotherService.Extend(Bothers.Quiz.more)
		end
		everybody("QuizRight", Bothers.Quiz.more)
	else
		CreatureService.Noise("Clatter", (first :: BasePart).Position, Bothers.Quiz.loud)
		everybody(if result == "Nobody" then "QuizNobody" else "QuizWrong")
	end
end

local function quiz(now: Job, clock: number, openAt: number, crowd: { One })
	local wave = Problems.wave("Quiz", now.seed, clock - openAt)
	if now.open and (wave.step ~= "On" or wave.index ~= now.open) then
		judge(now, crowd)
	end
	if wave.step ~= "On" then
		return
	end
	if now.asked ~= wave.index then
		now.asked, now.open = wave.index, wave.index
		local question, onRight = Quiz.pick(now.seed, wave.index)
		now.map.folder:SetAttribute("QuizRight", onRight)
		now.map.folder:SetAttribute("Question", question)
	end
	for _, one in crowd do -- also for whoever steps out of the capsule now
		if not now.places[one.player] and free(one.player, one.root) then
			stand(now, one)
		end
	end
end

-- The meeting ----------------------------------------------------------------------------------------------------------------------------
local function hangUp(now: Job)
	local who = now.who
	now.call, now.who = nil, nil
	if who then
		for _, name in { "Call", "Cue", "Said" } do
			who:SetAttribute(name, nil)
		end
	end
end

-- The boss takes it personally, and now every phone rings.
local function angry(now: Job, clock: number, crowd: { One })
	local who = now.who
	hangUp(now)
	for _, one in crowd do
		CreatureService.Noise("Clatter", one.root.Position, if one.player == who then Bothers.Call.angry else Bothers.Call.all)
		one.player:SetAttribute("Buzz", clock + Bothers.Call.buzz)
	end
	everybody("BossAngry")
end

local function after(now: Job, event: string?, clock: number, crowd: { One })
	local who = now.who
	local call = now.call
	if not event or not who or not call then
		return
	elseif event == "Angry" then
		angry(now, clock, crowd)
	elseif event == "Done" then
		hangUp(now)
		StateService.Tell(who, "CallDone")
	elseif event == "Good" then
		who:SetAttribute("Cue", nil)
		who:SetAttribute("Said", call.said)
	elseif event == "Hello" then
		who:SetAttribute("Cue", nil)
		StateService.Tell(who, "CallHello")
	end
end

local function meeting(now: Job, clock: number, since: number, crowd: { One }, dt: number)
	local who, call = now.who, now.call
	if not call then
		if since < now.nextCall then
			return
		end
		local best, least = nil :: One?, math.huge
		for _, one in crowd do -- whoever had the fewest calls
			local had = (now.calls[one.player] or 0) + now.random:NextNumber(0, 0.5)
			if had < least and free(one.player, one.root) then
				best, least = one, had
			end
		end
		if not best then
			now.nextCall = since + 3
			return
		end
		now.nextCall = since + Bothers.Call.every
		now.calls[best.player] = (now.calls[best.player] or 0) + 1
		now.who, now.call = best.player, Bothers.call()
		best.player:SetAttribute("Said", 0)
		StateService.Tell(best.player, "CallRings")
		return
	end
	local mine: One? = nil
	for _, one in crowd do
		if one.player == who and free(one.player, one.root) then
			mine = one
		end
	end
	if not mine then -- aboard, down or gone: no reception
		hangUp(now)
		return
	end
	local event, number = Bothers.ring(call, dt, speed(mine.root), now.random)
	if event == "Ring" then
		mine.player:SetAttribute("Call", `Ring{number}`)
		CreatureService.Noise("Clatter", mine.root.Position, Bothers.Call.loud[number :: number])
	elseif event == "Talk" then
		mine.player:SetAttribute("Call", "Talk")
	elseif event == "Cue" then
		mine.player:SetAttribute("Cue", clock + Bothers.Call.window)
	else
		after(now, event, clock, crowd)
	end
	if call.stage == "Talk" then -- it would be rude to interrupt
		local x, z = toMap(mine.root.Position)
		for _, hunter in CreatureService.Hunters() do
			if (hunter.x - x) ^ 2 + (hunter.z - z) ^ 2 < Bothers.Call.waits ^ 2 then
				CreatureService.Stick(hunter.hunter, 0.5)
			end
		end
	end
end

local outsiders: () -> { One } = function()
	return {}
end

-- The button on the screen. second: the other one, which hangs up. Nothing else comes from a client.
function BotherService.Press(player: Player, second: boolean)
	local now = job
	local root = Body.exposed(player)
	if not now or not now.last or not root then
		return
	end
	local call = now.call
	if call and now.who == player then
		local clock = workspace:GetServerTimeNow()
		if second then
			angry(now, clock, outsiders())
		else
			after(now, Bothers.say(call, now.random), clock, outsiders())
		end
	elseif not second and player:GetAttribute("Snowball") then
		toss(now, player, root)
	end
end

-- outside: who is out there, from ProblemService.
function BotherService.Step(clock: number, openAt: number, outside: () -> { One })
	local now = job
	if not now then
		return
	end
	outsiders = outside
	local dt = math.clamp(clock - (now.last or clock), 0, 0.3)
	now.last = clock
	local crowd: { One } = {}
	for _, one in outside() do
		local humanoid = Body.humanoid(one.player)
		if humanoid and humanoid.Health > 0 then
			table.insert(crowd, one)
		end
	end
	local since = clock - openAt
	if now.has.Snow then
		snow(now, clock, since, crowd, dt)
	end
	if now.has.Loudspeaker then
		local wave = Problems.wave("Loudspeaker", now.seed, since)
		if wave.step == "On" and now.said ~= wave.index then
			now.said = wave.index
			announce(now, crowd)
		end
	end
	if now.has.Quiz then
		quiz(now, clock, openAt, crowd)
	end
	if now.has.Meeting then
		meeting(now, clock, since, crowd, dt)
	end
end

function BotherService.Look(): any -- for tests
	return job
end

return BotherService
