--!strict
-- Watches what happens to the thing that has to be brought home, lets it grumble and cheer, and has it write its review once the contract
-- is won. The counting is in Care, the wishes in Wishes, the lines in Reviews. Nothing here ever costs the crew anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Care = require(script.Parent.Parent.Care)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Reviews = require(ReplicatedStorage.Run.Reviews)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tally = require(script.Parent.Parent.Tally)
local Tricks = require(ReplicatedStorage.Run.Tricks)

local CareService = {}
CareService.Mercy = false -- while the thing itself does something to somebody, see TrickService.Hit in ContractService

type Job = { target: string, task: string, record: Care.Record, at: number, how: string?, body: Vector3?, start: Vector3?, left: number, noises: number, heardAt: number }
local job: Job?
local LEADS = { Ball = true, Follow = true, Trust = true, Slow = true, Key = true } -- tricks of things that nobody carries
local LOUD, EAR = 40, 45 -- from how loud on it is a noise, and how close
local DRY = { Candyland = true, Underwater = true } -- caramel is no water, and down there everything is

local function water(player: Player): boolean
	local map = workspace:FindFirstChild("ContractMap")
	local humanoid = Body.humanoid(player)
	return (player:GetAttribute("Wade") ~= nil and not (map and DRY[tostring(map:GetAttribute("Place"))])) or (humanoid ~= nil and humanoid:GetState() == Enum.HumanoidStateType.Swimming)
end

local function look(player: Player): Care.Look?
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if not root or not humanoid then
		return nil
	end
	local x, z = Floor.map(root.Position)
	local way = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector)
	local long = math.max(0.01, math.sqrt(way.X ^ 2 + way.Z ^ 2))
	local hunter = math.huge
	for _, one in CreatureService.Hunters() do
		hunter = math.min(hunter, math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2))
	end
	return {
		id = player.UserId, x = x, y = root.Position.Y, z = z, fx = -way.X / long, fz = way.Z / long, sneak = player:GetAttribute("Gait") == "Sneak",
		hurry = player:GetAttribute("Hurry") == true or player:GetAttribute("Gait") == "Sprint", air = humanoid.FloorMaterial == Enum.Material.Air,
		pockets = #StorageService.Pockets(player.UserId, function()
			return true
		end), hunter = hunter, home = math.sqrt(x * x + z * z), inside = CapsuleService.Contains(root.Position), water = water(player),
	}
end

-- A new contract. Nothing to review yet.
function CareService.Load(sheet: any)
	local target = sheet.spec and sheet.spec.target
	StateService.Set("Review", nil)
	job = if sheet.extra or not target then nil else { target = target, task = sheet.task or "Catch", record = Care.new(target), at = workspace:GetServerTimeNow(), how = nil, body = nil, start = nil, left = 0, noises = 0, heardAt = 0 }
end

-- Why it leaves somebody's arms in a moment: "Hand", "Throw" or "Itself". Without a word it is dropped.
function CareService.Say(how: string)
	if job then
		job.how = how
	end
end

-- It changes hands. done: it is aboard.
function CareService.Moved(old: Player?, new: Player?, done: boolean)
	local now = job
	if not now then
		return
	end
	local how = now.how
	now.how = nil
	local clock = workspace:GetServerTimeNow()
	if done then
		Care.home(now.record, clock, now.left, if old then look(old) else nil)
	elseif old and not new then
		local root = Body.root(old)
		if how == "Hand" and root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 4 then
			how = nil -- let go on the run
		end
		Care.loose(now.record, how, water(old))
	end
end

-- Something got somebody of the crew.
function CareService.Hurt(player: Player)
	if job and not CareService.Mercy and player:GetAttribute("Carrying") == job.target then
		Care.hit(job.record, workspace:GetServerTimeNow())
	end
end

local function hear(loud: number, position: Vector3)
	local now, clock = job, workspace:GetServerTimeNow()
	if not now or loud < LOUD then
		return
	end
	if clock - now.heardAt > 1 then
		now.noises, now.heardAt = now.noises + 1, clock
	end
	if now.body and (now.body - position).Magnitude < EAR then
		Care.noise(now.record, clock)
	end
end

-- state: "Loose", "Carried", "Floor" or "Aboard". ready: it may be taken now. left: seconds on the clock.
function CareService.Step(clock: number, model: Model?, carrier: Player?, state: string, ready: boolean, left: number, crew: { Player })
	local now = job
	if not now or not model or not model.Parent then
		return
	end
	local dt = math.clamp(clock - now.at, 0, 0.5)
	now.at, now.left, now.how = clock, left, nil -- whatever was said, nothing came of it
	local at = model:GetPivot().Position
	local before = now.body
	now.body, now.start = at, now.start or at
	local who: Player?, near = carrier, math.huge
	if not who then
		for _, player in crew do
			local root = Body.root(player)
			if root and (root.Position - at).Magnitude < near then
				who, near = player, (root.Position - at).Magnitude
			end
		end
	end
	local leads = now.task == "Escort" or LEADS[(Tricks.List[now.target] or {}).trick]
	local mode: Care.Mode = "Loose"
	if carrier then
		mode = "Held"
	elseif leads then
		local off = now.task == "Escort" and near < 20 and (at - (now.start :: Vector3)).Magnitude > 6
		mode = if now.record.takenAt or off or (now.task ~= "Escort" and state ~= "Loose") then "Led" else "Loose"
	elseif now.record.takenAt then
		mode = if before and dt > 0 and near < 20 and (at - before).Magnitude / dt > 1 then "Led" else "Floor" -- a chick on its own feet
	end
	local tx, tz = Floor.map(at)
	local said = Care.step(now.record, mode, if who then look(who) else nil, tx, tz, clock, dt, ready)
	local wish = now.record.wish
	if said and wish then
		for _, player in crew do
			if Body.near(player, at, 60) then
				StateService.Tell(player, "Note", { title = `THE {string.upper(RunText.name(now.target))}`, line = if said == "Cheer" then wish.glad else wish.hint, sign = if said == "Cheer" then "good" else "info" })
			end
		end
	end
end

-- The contract is won, and it writes. lasted: seconds the contract had. paid: what it brought. Returns the tip.
function CareService.Close(sheet: any, paid: number, crew: { Player }): number
	local now = job
	if not now then
		return 0
	end
	job = nil
	local r = now.record
	local own = r.homeAt ~= nil -- something came home, so it may speak for itself
	local share = math.clamp(now.left / math.max(1, sheet.seconds or 1), 0, 1)
	local facts: Reviews.Facts = {
		drops = r.drops, throws = r.throws, hits = r.hits, wet = r.wet, loud = if own then r.loud else now.noises, hands = r.hands, held = r.held, danger = r.danger, jumps = r.jumps, hurry = r.hurry, still = r.still,
		walk = r.walk, rest = r.rest, water = r.water, left = share, broken = Tally.since("Break"), downs = Tally.since("Down"), mates = #crew,
	}
	local fulfilled = own and Care.fulfilled(r)
	local stars = if own then Care.stars(r) else Care.service({ left = share, broken = facts.broken, loud = facts.loud, downs = facts.downs })
	local seed = math.floor(math.abs(sheet.seed or 0)) + (sheet.depth or 0) * 13
	local name = RunText.name(now.target)
	local words = if own then Reviews.write(now.target, stars, fulfilled, facts, seed) else Reviews.serve(now.task, name, stars, facts, seed)
	local tip = Care.tip(stars, paid)
	for _, player in crew do
		Tally.add(player, "Review")
		Tally.add(player, "Stars", stars)
		if fulfilled then
			Tally.add(player, "Wish" .. now.target)
		end
	end
	StateService.SetTable("Review", { of = now.target, by = if own then `THE {string.upper(name)}` else "THE CUSTOMER", stars = stars, text = words.text, own = words.own, tip = tip, wish = fulfilled })
	return tip
end

function CareService.Start()
	CreatureService.Ear = hear
	Players.PlayerRemoving:Connect(function(player)
		if job and job.record.last and job.record.last.id == player.UserId then
			job.record.last = nil
		end
	end)
end

return CareService
