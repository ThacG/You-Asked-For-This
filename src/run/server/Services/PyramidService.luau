--!strict
-- What happens in the pyramid of the desert. The rules are in shared/Tomb. Everything counts here and nowhere else: who stands on what,
-- what is open, who gets hurt. Clients read the attributes of the folder and move the stones, see PyramidController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.CreatureService)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tomb = require(ReplicatedStorage.Run.Tomb)

local PyramidService = {}
PyramidService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)? -- set by ContractService, never deadly

local IDOL = "CatIdol"
local EXTRA = { "Pineapple", "Briefcase", "Plush" }
local EASY, HARD = 1.2, 3 -- seconds of pushing at the door, before and after somebody took the cat

type Volley = { row: number, at: number }
type Job = {
	site: any, folder: Folder, reward: number, now: number, opened: number?, random: Random,
	door: boolean, bars: boolean, cage: boolean, pressed: { boolean }, moved: { number }, turns: { number }, armed: { [number]: number },
	volleys: { Volley }, item: any?, statue: BasePart?, fallAt: number?, nextAt: number, shut: boolean, prompts: { [string]: ProximityPrompt },
	map: any, shots: number,
}
local job: Job?

local function spot(now: Job, player: Player): Vector3?
	local root = Body.root(player)
	return if root then now.site.at:PointToObjectSpace(root.Position) else nil
end

local function within(now: Job, player: Player): Vector3?
	local at = spot(now, player)
	return if at and Tomb.inside(at.X, at.Y, at.Z) then at else nil
end

local function tell(now: Job, why: string, detail: any?)
	for _, player in Players:GetPlayers() do
		if within(now, player) then
			StateService.Tell(player, why, detail)
		end
	end
end

local function noise(now: Job, at: Vector3, loud: number)
	CreatureService.Noise("Clatter", now.site.at * at, loud)
end

local function door(now: Job, open: boolean)
	now.door = open
	now.site.door.CanCollide, now.site.door.CanQuery = not open, not open
	now.folder:SetAttribute("Door", open)
	now.prompts.Door.Enabled = not open
	now.prompts.Door.HoldDuration = if now.fallAt then HARD else EASY
end

local function volley(now: Job, row: number, wait: number)
	table.insert(now.volleys, { row = row, at = now.now + wait })
	now.shots += 1
	now.folder:SetAttribute("Volley", Vector3.new(row, now.shots, wait)) -- so that every one of them is news
end

local function hurt(player: Player, damage: number, why: string)
	if PyramidService.Hit then
		PyramidService.Hit(player, damage, why, nil)
	end
end

local use: { [string]: (Job, Player) -> () } = {}

function use.Door(now)
	door(now, true)
	noise(now, Tomb.Door, Tomb.Loud.Door)
end

for i = 1, 2 do
	use[`Pot{i}`] = function(now)
		if now.moved[i] > 0 then
			return
		end
		now.moved[i] = now.now
		now.prompts[`Pot{i}`].Enabled = false
		now.folder:SetAttribute(`Pot{i}`, true)
		noise(now, Tomb.Pots[i], Tomb.Loud.Pot)
		local block = now.site.pots[i]
		block.CanCollide = false
		task.delay(Tomb.Slide, function()
			block.CFrame += now.site.at:VectorToWorldSpace(Tomb.Plates[i] - Tomb.Pots[i])
			block.CanCollide = true
		end)
	end
	use[`Mirror{i}`] = function(now)
		if now.cage then
			return
		end
		now.turns[i] = (now.turns[i] + 3) % 4
		now.folder:SetAttribute(`Turn{i}`, now.turns[i])
	end
end

-- The bars are up: the light can be turned now, and once both beams meet the sun the cat is free.
local function free(now: Job)
	now.cage = true
	now.site.cage.CanCollide, now.site.cage.CanQuery = false, false
	now.folder:SetAttribute("Cage", true)
	for i = 1, 2 do
		now.prompts[`Mirror{i}`].Enabled = false
	end
	if now.statue then
		now.statue:Destroy()
		now.statue = nil
	end
	local top = now.site.at * CFrame.new(Tomb.Idol + Vector3.new(0, 4.25 + LootArt.height(IDOL) / 2, 0))
	now.item = StorageService.Spawn(IDOL, math.floor(RunConfig.Loot[IDOL].value * now.reward + 0.5), top)
	tell(now, "TombFree")
end

local function wake(now: Job)
	now.fallAt = now.now
	now.nextAt = now.now + 1.6
	now.folder:SetAttribute("FallAt", workspace:GetServerTimeNow())
	noise(now, Tomb.Idol, Tomb.Loud.Fall)
	tell(now, "TombWakes")
end

local function clear(player: Player)
	player:SetAttribute("Sheltered", nil)
	player:SetAttribute("Sand", nil)
end

function PyramidService.Unload()
	job = nil
	for _, player in Players:GetPlayers() do
		clear(player)
	end
end

-- After StorageService has its floor. reward: what loot is worth at this depth.
function PyramidService.Load(map: any, seed: number, reward: number)
	PyramidService.Unload()
	local site = map.tomb
	if not site then
		return
	end
	local new: Job = {
		site = site, folder = site.folder, reward = reward, now = 0, random = Random.new(seed + 5), door = false, bars = false, cage = false, pressed = { false, false },
		moved = { 0, 0 }, turns = table.clone(site.data.turns), armed = {}, volleys = {}, nextAt = 0, shut = false, prompts = {}, map = map, shots = 0,
	}
	for name, words in { Door = { "Push", EASY, 9 }, Pot1 = { "Push", 1.6, 6 }, Pot2 = { "Push", 1.6, 6 }, Mirror1 = { "Turn", 0.15, 7 }, Mirror2 = { "Turn", 0.15, 7 } } :: { [string]: { any } } do
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = name, words[1], words[2], words[3], false
		prompt.Enabled = name ~= "Mirror1" and name ~= "Mirror2"
		prompt.Triggered:Connect(function(player)
			if job == new and new.opened and prompt.Enabled and Body.near(player, site.hooks[name].WorldPosition, words[3] + 4)
				and not (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight")) then
				use[name](new, player)
			end
		end)
		prompt.Parent = site.hooks[name]
		new.prompts[name] = prompt
	end
	local statue = LootArt.make(IDOL)
	statue.CFrame = site.at * CFrame.new(Tomb.Idol + Vector3.new(0, 4.25 + statue.Size.Y / 2, 0))
	statue.Parent = site.folder
	new.statue = statue
	for i, kind in EXTRA do
		local at = Vector3.new(({ -7.5, 7, -19.5 })[i], Tomb.High + LootArt.height(kind) / 2, ({ -22, -23.4, -15.5 })[i])
		StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * reward + 0.5), site.at * CFrame.new(at) * CFrame.Angles(0, i, 0))
	end
	job = new
end

function PyramidService.Open(now: number)
	if job then
		job.now, job.opened = now, now
	end
end

function PyramidService.Step(clock: number)
	local now = job
	if not now or not now.opened then
		return
	end
	now.now = clock
	local people: { { player: Player, at: Vector3 } } = {}
	for _, player in Players:GetPlayers() do
		local at = within(now, player)
		if player:GetAttribute("Sheltered") ~= (if at then true else nil) then
			player:SetAttribute("Sheltered", if at then true else nil)
		end
		local slow = if at and now.fallAt and at.Z < Tomb.Front then Tomb.Wade else nil
		if player:GetAttribute("Sand") ~= slow then
			player:SetAttribute("Sand", slow)
		end
		if at then
			table.insert(people, { player = player, at = at })
		end
	end

	-- Whoever falls in is back at the start, a little poorer.
	for _, one in people do
		if one.at.Y < Tomb.Pit + 5 and one.at.Z < Tomb.Edge + 0.5 then
			local character, humanoid = one.player.Character, Body.humanoid(one.player)
			local root = Body.root(one.player)
			if character and root then
				Body.unseat(character)
				character:PivotTo(now.site.at * CFrame.new(Tomb.Landing + Vector3.new(now.random:NextNumber(-3, 3), (if humanoid then humanoid.HipHeight else 2) + root.Size.Y / 2, 0)))
				root.AssemblyLinearVelocity = Vector3.zero
			end
			hurt(one.player, Tomb.Hurts.Pit, "Spikes")
		end
	end

	-- Plates and bars.
	if not now.bars then
		for i, plate in Tomb.Plates do
			local down = now.moved[i] > 0 and clock >= now.moved[i] + Tomb.Slide
			for _, one in people do
				down = down or (math.abs(one.at.X - plate.X) < 2.4 and math.abs(one.at.Z - plate.Z) < 2.4 and one.at.Y < 6)
			end
			if down ~= now.pressed[i] then
				now.pressed[i] = down
				now.folder:SetAttribute(`Plate{i}`, down)
			end
		end
		if now.pressed[1] and now.pressed[2] then
			now.bars = true
			now.site.bars.CanCollide, now.site.bars.CanQuery = false, false
			now.folder:SetAttribute("Bars", true)
			noise(now, Vector3.new(0, 4, Tomb.Rim), Tomb.Loud.Door)
			for i = 1, 2 do
				now.prompts[`Mirror{i}`].Enabled = true
			end
			tell(now, "TombBars")
		end
	elseif not now.cage and now.turns[1] == 0 and now.turns[2] == 0 then
		free(now)
	end

	-- Loose stones click, and then the wall answers.
	for _, one in people do
		local stone = Tomb.stone(one.at.X, one.at.Z)
		if stone and now.site.data.loose[stone] and one.at.Y > 0 and one.at.Y < 4.6 and clock >= (now.armed[stone] or 0) then
			now.armed[stone] = clock + Tomb.Again
			now.folder:SetAttribute(`Stone{stone}`, workspace:GetServerTimeNow())
			noise(now, one.at, Tomb.Loud.Dart)
			volley(now, (stone - 1) // 3 + 1, Tomb.Fuse)
		end
	end
	for i = #now.volleys, 1, -1 do
		local shot = now.volleys[i]
		if clock >= shot.at then
			table.remove(now.volleys, i)
			for _, one in people do
				if math.abs(one.at.Z - Tomb.Rows[shot.row]) < 1.7 and one.at.Y > 0 and one.at.Y < 7 then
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
	elseif now.fallAt then
		if not now.shut and clock >= now.fallAt + Tomb.Shut then
			now.shut = true
			door(now, false)
			tell(now, "TombShut")
		elseif not now.shut and clock >= now.nextAt then
			now.nextAt = clock + Tomb.Volley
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
