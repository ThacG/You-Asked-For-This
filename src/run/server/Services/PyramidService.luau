--!strict
-- What happens in the tomb under the desert's pyramid. The rules are in shared/Tomb. Everything counts here and nowhere else: who goes in
-- and out, who stands on what, what is open, who gets hurt. Clients read the attributes of the folder and move the stones, see
-- PyramidController. What opens or slides is written down as the moment it started, so somebody who arrives late sees the same.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CarryService = require(script.Parent.CarryService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tally = require(script.Parent.Parent.Tally)
local Tomb = require(ReplicatedStorage.Run.Tomb)

local PyramidService = {}
PyramidService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)? -- set by ContractService, never deadly

local IDOL = "CatIdol"
local EASY, HARD = 1.2, 3 -- seconds of pushing at the way out, before and after it shut
local DARK = 0.3 -- how long the screen needs to go black. Nobody is moved before that.
local STREAM = 2 -- and how long it may wait for the other side to arrive, at most
local ASK = 4 -- seconds until the same place is streamed ahead of somebody again
local REST = 0.3 -- between two turns of a mirror

type Volley = { row: number, at: number }
type Job = {
	site: any, folder: Folder, now: number, opened: number?, random: Random,
	bars: number?, vault: number?, pressed: { boolean }, moved: { number }, turns: { number }, turned: { number }, armed: { [number]: number },
	volleys: { Volley }, item: any?, fallAt: number?, nextAt: number, shut: boolean, prompts: { [string]: ProximityPrompt },
	loose: { any }, shakeAt: number, before: { [Player]: Vector3 },
	map: any, shots: number, passing: { [Player]: boolean }, asked: { [Player]: number },
}
local job: Job?

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function within(now: Job, player: Player): Vector3?
	local root = Body.root(player)
	local at = if root then now.site.at:PointToObjectSpace(root.Position) else nil
	return if at and Tomb.inside(at.X, at.Y, at.Z) then at else nil
end

local function tell(now: Job, why: string, detail: any?)
	for _, player in Players:GetPlayers() do
		if within(now, player) then
			StateService.Tell(player, why, detail)
		end
	end
end

local function busy(player: Player): boolean
	return (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled")) and true or false
end

local function hurt(player: Player, damage: number, why: string)
	if PyramidService.Hit then
		PyramidService.Hit(player, damage, why, nil)
	end
end

local function volley(now: Job, row: number, wait: number)
	table.insert(now.volleys, { row = row, at = now.now + wait })
	now.shots += 1
	now.folder:SetAttribute("Volley", Vector3.new(row, now.shots, wait)) -- so that every one of them is news
end

-- From one place to another -------------------------------------------------------------------------------------------

-- Where feet end up on the other side: a little to the side of each other, looking into the room, or away from the pyramid.
local function other(now: Job, going: string): CFrame
	local aside = now.random:NextNumber(-2.5, 2.5)
	if going == "Door" then
		return now.site.at * CFrame.new(Tomb.Start + Vector3.new(aside, 0, 0))
	end
	local at = now.site.front * CFrame.new(Tomb.Front.Out.X + aside, 0, Tomb.Front.Out.Z)
	return CFrame.new(at.X, Floor.at(at.Position), at.Z) * at.Rotation * CFrame.Angles(0, math.pi, 0)
end

-- feet: where the soles go. Whatever they carry comes along.
local function stand(player: Player, feet: CFrame)
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if root and humanoid then
		local character = player.Character :: Model
		Body.unseat(character)
		character:PivotTo(feet * CFrame.new(0, humanoid.HipHeight + root.Size.Y / 2 + 0.2, 0))
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function ahead(player: Player, to: Vector3) -- the other side starts to arrive while somebody is still pushing
	pcall(player.RequestStreamAroundAsync, player, to, STREAM)
end

-- Everybody goes for themselves: the screen turns black, the other side streams in, and then they stand there.
local function pass(now: Job, player: Player, going: string)
	if now.passing[player] then
		return
	end
	now.passing[player] = true
	local feet, start = other(now, going), os.clock()
	player:SetAttribute("Passage", feet) -- their own screen goes dark until this is gone, see PyramidController
	now.folder:SetAttribute(if going == "Door" then "Knock" else "Leave", clock())
	task.spawn(function()
		ahead(player, feet.Position)
		local left = DARK - (os.clock() - start)
		if left > 0 then
			task.wait(left)
		end
		-- A lot can happen in between: the contract ends, somebody is swapped away, swallowed or down.
		if job == now and player.Parent and Body.near(player, now.site.hooks[going].Position, 20) and not busy(player) then
			stand(player, feet)
			player:SetAttribute("Sheltered", if going == "Door" then true else nil)
		end
		player:SetAttribute("Passage", nil)
		now.passing[player] = nil
	end)
end

-- What people can do --------------------------------------------------------------------------------------------------

local use: { [string]: (Job, Player) -> () } = {}

function use.Door(now, player)
	local held = StorageService.Held(player)
	if player:GetAttribute("Carrying") and not (held and RunConfig.Loot[held.kind].heavy) then -- a teammate or the target stays outside
		StateService.Tell(player, "ArmsFull")
		return
	end
	CreatureService.Noise("Clatter", now.site.hooks.Door.Position, Tomb.Loud)
	Tally.secret({ player }, "FindPyramid")
	pass(now, player, "Door")
end

function use.Out(now, player)
	pass(now, player, "Out")
end

for i = 1, #Tomb.Pots do
	use[`Pot{i}`] = function(now)
		if now.moved[i] > 0 then
			return
		end
		now.moved[i] = now.now
		now.prompts[`Pot{i}`].Enabled = false
		now.folder:SetAttribute(`Pot{i}`, clock())
		local block = now.site.pots[i]
		block.CanCollide = false
		task.delay(Tomb.Slide, function()
			block.CFrame += now.site.at:VectorToWorldSpace(Tomb.Plates[i] - Tomb.Pots[i])
			block.CanCollide = true
		end)
	end
end

for i = 1, #Tomb.Patterns[1] do
	use[`Mirror{i}`] = function(now)
		if now.vault or now.now - now.turned[i] < REST then
			return
		end
		now.turned[i] = now.now
		now.turns[i] = (now.turns[i] + 3) % 4
		now.folder:SetAttribute(`Turn{i}`, now.turns[i])
	end
end

-- Opens at once for the eye, and for the body when it is out of the way.
local function lift(now: Job, name: string, block: Part, takes: number)
	now.folder:SetAttribute(name, clock())
	task.delay(takes, function()
		block.CanCollide, block.CanQuery = false, false
	end)
end

-- Something in here falls over and goes to pieces. Clients act it out like everything else that breaks, see SmashController.
local FALLS = 3 -- seconds between two things that the shaking takes down
local TIDY = 4
local BUMP = 18 -- running into light things at this speed is enough
local function topple(now: Job, index: number, way: Vector3)
	local one = table.remove(now.loose, index)
	local flat = way * Vector3.new(1, 0, 1)
	flat = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
	local home, at = one.home :: Instance, now.site.at * one.spot
	for _, core in home:GetDescendants() do
		if core:IsA("BasePart") then
			core.CanCollide, core.CanQuery, core.CanTouch = false, false, false
			for _, tag in core:GetTags() do -- its fire goes out
				core:RemoveTag(tag)
			end
		elseif core:IsA("Light") then
			core.Enabled = false
		end
	end
	home:SetAttribute("Kind", one.kind)
	home:SetAttribute("At", at)
	home:SetAttribute("Size", Vector3.new(math.max(one.size.X, one.size.Z), one.size.Y, math.min(one.size.X, one.size.Z)))
	home:SetAttribute("Land", at)
	home:SetAttribute("Way", now.site.at:VectorToWorldSpace(flat))
	home:SetAttribute("How", "Burst")
	home:SetAttribute("Broken", clock())
	task.delay(TIDY, home.ClearAllChildren, home)
end

-- Whatever stands within reach of this spot. light: only what a push can move.
local function push(now: Job, spot: Vector3, reach: number, way: Vector3, light: boolean)
	for i = #now.loose, 1, -1 do
		local one = now.loose[i]
		local off = spot - one.spot
		if (one.light or not light) and math.abs(off.X) < one.size.X / 2 + reach and math.abs(off.Z) < one.size.Z / 2 + reach and off.Y > -2 and off.Y < one.size.Y + 2 then
			topple(now, i, way)
		end
	end
end

local function wake(now: Job)
	now.fallAt = now.now
	now.shakeAt = now.now + FALLS
	now.nextAt = now.now + 1.6
	now.folder:SetAttribute("FallAt", clock())
	tell(now, "TombWakes")
end

-- A contract ----------------------------------------------------------------------------------------------------------

function PyramidService.Unload()
	job = nil
	CreatureService.Landed = nil
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Sheltered", nil)
		player:SetAttribute("Sand", nil)
	end
end

local function spawn(now: Job, kind: string, spot: Vector3, reward: number, turn: number): any
	return StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * reward + 0.5), now.site.at * CFrame.new(spot + Vector3.new(0, LootArt.height(kind) / 2, 0)) * CFrame.Angles(0, turn, 0))
end

-- After StorageService has its floor. reward: what loot is worth at this depth.
function PyramidService.Load(map: any, seed: number, reward: number)
	PyramidService.Unload()
	local site = map.tomb
	if not site then
		return
	end
	local count = #site.data.turns
	local new: Job = {
		site = site, folder = site.folder, now = 0, random = Random.new(seed + 5), pressed = table.create(#Tomb.Plates, false),
		moved = table.create(#Tomb.Pots, 0), turns = table.clone(site.data.turns), turned = table.create(count, 0), armed = {}, volleys = {}, nextAt = 0, shut = false,
		prompts = {}, map = map, shots = 0, loose = table.clone(site.loose or {}), shakeAt = 0, before = {}, passing = {}, asked = {},
	}
	local words: { [string]: { any } } = { Door = { "Enter", EASY, 10, "Pyramid" }, Out = { "Leave", EASY, 10, "Daylight" } }
	for i = 1, #Tomb.Pots do
		words[`Pot{i}`] = { "Push", 1.6, 7, "Heavy pot" }
	end
	for i = 1, count do
		words[`Mirror{i}`] = { "Turn", 0.15, 9, "Mirror" }
	end
	for name, row in words do
		local prompt, hook = Instance.new("ProximityPrompt"), site.hooks[name] :: Part
		prompt.Name, prompt.ActionText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.ObjectText, prompt.RequiresLineOfSight = name, row[1], row[2], row[3], row[4], false
		local function may(player: Player): boolean
			return job == new and new.opened ~= nil and prompt.Enabled and Body.near(player, hook.Position, row[3] + 4) and not busy(player)
		end
		prompt.Triggered:Connect(function(player)
			if may(player) then
				use[name](new, player)
			end
		end)
		if name == "Door" or name == "Out" then
			prompt.PromptButtonHoldBegan:Connect(function(player)
				if may(player) and os.clock() - (new.asked[player] or -ASK) >= ASK then
					new.asked[player] = os.clock()
					ahead(player, other(new, name).Position)
				end
			end)
		end
		prompt.Parent = hook
		new.prompts[name] = prompt
	end
	new.item = spawn(new, IDOL, Tomb.Idol + Vector3.new(0, 4.25, 0), reward, 0)
	for i, one in Tomb.Loot do
		spawn(new, one.kind, Vector3.new(one.x, one.y, one.z), reward, i)
	end
	CreatureService.Landed = function(position, player) -- a good throw brings down a brazier
		if job == new and new.opened then
			local at = site.at:PointToObjectSpace(position)
			local root = player and Body.root(player)
			if Tomb.inside(at.X, at.Y, at.Z) then
				push(new, at, 1.6, if root then at - site.at:PointToObjectSpace(root.Position) else Vector3.zAxis, true)
			end
		end
	end
	job = new
end

function PyramidService.Open(now: number)
	if job then
		job.now, job.opened = now, now
	end
end

-- Nothing in here takes the last bit of health. But whoever goes down in here anyway lies in front of the pyramid a moment later: the way
-- in is closed to somebody with a teammate in both arms, and nobody has to find a body in the dark.
local function rescue(now: Job, player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or Body.root(player) or not root:FindFirstChild("Carry") or root:FindFirstChild("Carried") then
		return -- up and well, or CarryService has not laid them down yet, or somebody has them
	end
	local at = now.site.at:PointToObjectSpace(root.Position)
	if Tomb.inside(at.X, at.Y, at.Z) or Tomb.lost(at.X, at.Y, at.Z) then
		CarryService.Down(player, other(now, "Out"))
	end
end

local function fallen(now: Job, player: Player)
	stand(player, now.site.at * CFrame.new(Tomb.Landing + Vector3.new(now.random:NextNumber(-3, 3), 0, 0)))
end

function PyramidService.Step(time: number)
	local now = job
	if not now or not now.opened then
		return
	end
	now.now = time
	local people: { { player: Player, at: Vector3 } } = {}
	for _, player in Players:GetPlayers() do
		local at = within(now, player)
		local root = Body.root(player)
		if not root then
			rescue(now, player)
		elseif not at then
			local out = now.site.at:PointToObjectSpace(root.Position)
			if Tomb.lost(out.X, out.Y, out.Z) then
				fallen(now, player)
			end
		end
		if player:GetAttribute("Sheltered") ~= (if at then true else nil) then
			player:SetAttribute("Sheltered", if at then true else nil)
		end
		local slow = if at and now.fallAt and at.Z < Tomb.Vault then Tomb.Wade else nil
		if player:GetAttribute("Sand") ~= slow then
			player:SetAttribute("Sand", slow)
		end
		if at then
			table.insert(people, { player = player, at = at })
		end
	end

	-- Whoever falls into the chasm is back in front of the bridge, a little poorer.
	for _, one in people do
		if one.at.Y < Tomb.Pit / 2 then
			fallen(now, one.player)
			hurt(one.player, Tomb.Hurts.Pit, "Spikes")
		end
	end

	-- Somebody runs into something light. And while the tomb shakes, one thing after the other gives way: with a warning, because the stones
	-- that fall there are only for the eye.
	for _, one in people do
		local before = now.before[one.player]
		local way = if before then (one.at - before) * Vector3.new(1, 0, 1) else Vector3.zero
		now.before[one.player] = one.at
		local root = Body.root(one.player)
		if root and way.Magnitude < 8 and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= BUMP and one.player:GetAttribute("Gait") == "Sprint" then
			push(now, one.at, 1.8, way, true)
		end
	end
	if now.fallAt and time >= now.shakeAt and #now.loose > 0 then
		now.shakeAt = time + FALLS
		topple(now, now.random:NextInteger(1, #now.loose), Vector3.new(now.random:NextNumber(-1, 1), 0, now.random:NextNumber(-1, 1)))
	end

	-- Both plates lift the gate. A pot is heavy enough, and so is a person.
	if not now.bars then
		local all = true
		for i, plate in Tomb.Plates do
			local down = now.moved[i] > 0 and time >= now.moved[i] + Tomb.Slide
			for _, one in people do
				down = down or (math.abs(one.at.X - plate.X) < 2.8 and math.abs(one.at.Z - plate.Z) < 2.8 and one.at.Y > 0 and one.at.Y < 6)
			end
			if down ~= now.pressed[i] then
				now.pressed[i] = down
				now.folder:SetAttribute(`Plate{i}`, down)
			end
			all = all and down
		end
		if all then
			now.bars = time
			lift(now, "Bars", now.site.gate, Tomb.Lift)
			tell(now, "TombBars")
		end
	end
	if not now.vault and Tomb.lit(now.turns) > #now.turns then -- the light meets the sun
		now.vault = time
		lift(now, "Vault", now.site.vault, Tomb.Sink)
		for i = 1, #now.turns do
			now.prompts[`Mirror{i}`].Enabled = false
		end
		tell(now, "TombFree")
	end

	-- Loose stones click, and then the walls answer.
	for _, one in people do
		local stone = Tomb.stone(one.at.X, one.at.Z)
		if stone and now.site.data.loose[stone] and one.at.Y > 0 and one.at.Y < 4.6 and time >= (now.armed[stone] or 0) then
			now.armed[stone] = time + Tomb.Again
			now.folder:SetAttribute(`Stone{stone}`, clock())
			volley(now, (stone - 1) // #Tomb.Columns + 1, Tomb.Fuse)
		end
	end
	for i = #now.volleys, 1, -1 do
		local shot = now.volleys[i]
		if time >= shot.at then
			table.remove(now.volleys, i)
			for _, one in people do
				if math.abs(one.at.Z - Tomb.Rows[shot.row]) < Tomb.Tile + 0.2 and one.at.Y > 0 and one.at.Y < 7 then
					hurt(one.player, Tomb.Hurts.Dart, "Darts")
				end
			end
		end
	end

	-- Somebody took the cat.
	if now.item and not now.fallAt then
		local at = StorageService.Where(now.item)
		if not at or (at - now.site.at * (Tomb.Idol + Vector3.new(0, 5.8, 0))).Magnitude > 2.4 then
			wake(now)
		end
	elseif now.fallAt and not now.shut then
		if time >= now.fallAt + Tomb.Shut then
			now.shut = true
			now.prompts.Out.HoldDuration, now.prompts.Out.ActionText = HARD, "Push open"
			now.folder:SetAttribute("Shut", clock())
			tell(now, "TombShut")
		elseif time >= now.nextAt then
			now.nextAt = time + Tomb.Volley
			volley(now, now.random:NextInteger(1, #Tomb.Rows), 1)
		end
	end
end

function PyramidService.Look(): any -- for tests
	return job and { job = job, use = function(name: string, player: Player)
		use[name](job :: Job, player)
	end }
end

return PyramidService
