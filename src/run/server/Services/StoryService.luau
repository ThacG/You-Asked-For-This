--!strict
-- Plays one chapter of the mode Story on a map that is built like any other. What happens in it comes from the chapter, see Chapters: pure
-- rules that talk to the game only through the stage below. So a chapter can be played in a test without this file, and nothing of ours
-- has to know a chapter. The server decides everything, every press is checked here, and no device ever hears what comes next.
--
-- play(stage) gives a table with any of these:
--   begin(k)            the doors are open, or the crew is back at checkpoint k. 0 is the start
--   step(now, dt)       ten times a second, now: seconds since the doors opened
--   heard(x, z, loud)   there was a noise
--   struck(id, how)     a hunter got somebody
--   left(id)            somebody is gone for good, or down. What they carried lies on the floor already
--   goals(id)           where this one has to go now: a list of { x, z, high?, text? }. Shown on the compass and as markers, like every task
-- When everybody is down at the same time the stage is cleared and the chapter begins again at its last checkpoint, with a new play(stage).
-- So a chapter never has to clean up, and nothing can be lost or stuck.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Chapters = require(ServerScriptService.Common.Chapters)
local CreatureService = require(script.Parent.CreatureService)
local Difficulty = require(ReplicatedStorage.Run.Difficulty)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Levels = require(ReplicatedStorage.Common.Levels)
local Notes = require(ServerScriptService.Common.Notes)
local Perks = require(ServerScriptService.Common.Perks)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local ShopDress = require(script.Parent.Parent.Maps.ShopDress)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Story = require(script.Parent.Parent.Story)

local StoryService = {}

StoryService.Down = 6 -- seconds until somebody wakes up at the checkpoint while the others go on
StoryService.Again = 3 -- and when everybody is down
local LOW = 1.1 -- studs between a thing and the lower edge of the tag of its prompt
local REACH, REST = 9, 0.3 -- how far away something can be pressed, and the pause between two presses
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local HAND = Font.new("rbxasset://fonts/families/PatrickHand.json")
-- No hands free, or somewhere else altogether.
local BUSY = { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Pillowed", "Frog", "Turtle" }

type Thing = { part: BasePart, x: number, z: number, high: number, name: string, by: number?, prompt: ProximityPrompt? }
type Sign = { text: string, color: string, part: BasePart?, root: BasePart? }
type Live = {
	map: any, sheet: any, chapter: Chapters.Chapter, state: Story.State, folder: Instance, floor: Grid.Floor?, play: any, take: number, opened: number?, last: number, noise: number,
	hands: { [number]: Thing }, later: { { at: number, act: () -> () } }, pressed: { [number]: number }, spot: { x: number, z: number }?, signs: { [number]: Sign }, torches: { [number]: { off: any } }, home: boolean, hid: boolean, over: boolean, showing: boolean, wiped: boolean,
}
local live: Live? = nil
local getRun: () -> any = function()
	return nil
end
StoryService.Home = nil :: (() -> ())? -- the job is done, LEAVE works. Set by ContractService
StoryService.Hit = nil :: ((Player, number, string) -> ())? -- something fell on somebody. Set by ContractService

function StoryService.Bind(get: () -> any)
	getRun = get
end

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function story(): Story.State?
	local run = getRun()
	return if run then run.story else nil
end

local function crew(): { Player }
	local run, list = getRun(), {}
	for _, mate in if run then run.crew else {} do
		local player = if mate.here then Players:GetPlayerByUserId(mate.id) else nil
		if player then
			table.insert(list, player)
		end
	end
	return list
end

-- For the rules of a run, see Run ---------------------------------------------------------------------------------

function StoryService.Checks(number: any): number?
	local chapter = Chapters.get(number)
	return if chapter then chapter.checks else nil
end

-- The contract of a chapter. It is printed already, its map is always the same one, and nothing of ours gets mixed into it.
-- lasting: no clock and nobody loses anything, but there is something to do before LEAVE works.
function StoryService.Sheet(state: Story.State): any
	local chapter = Chapters.get(state.n) :: Chapters.Chapter
	local lines = {}
	for i, line in chapter.lines do
		lines[i] = table.clone(line)
	end
	local monster = if chapter.monster then table.clone(chapter.monster) else nil
	if monster then
		monster.form, monster.scale, monster.size = monster.form or "Whole", monster.scale or 1, monster.size or "Usual"
	end
	return {
		depth = 1, pay = 0, seed = chapter.seed, seconds = RunConfig.ContractTime, threats = 0, loot = 0, hard = chapter.hard, lines = lines, task = "Catch", size = 1, twists = {}, company = {},
		story = chapter.number, monster = monster,
		spec = { objective = "Catch", target = chapter.target or "Duck", location = chapter.place, modifier = "Normal", hazard = "Quiet" },
		extra = { names = chapter.names, goal = chapter.goal, tips = table.clone(chapter.tips), lasting = true, place = chapter.lives },
	}
end

-- A chapter can bring a map of its own. Nothing for all the others.
function StoryService.Build(threshold: CFrame, sheet: any): any
	local chapter = Chapters.get(sheet.story)
	return if chapter and chapter.build then chapter.build(threshold, sheet) else nil
end

-- What one player gets for their time, on top of anything else, the experience, and what their profile hears about the chapter.
function StoryService.Wages(state: Story.State, id: number): (number, number, any)
	local chapter = Chapters.get(state.n)
	if not chapter then
		return 0, 0, nil
	end
	local worth = Story.worth(state, id, chapter.minutes, chapter.checks)
	local full = RunConfig.ContractPay * math.max(Difficulty.Least, 2 ^ ((chapter.hard - Difficulty.Middle) / Difficulty.Double))
	return math.floor(full * worth * (chapter.bonus or 1) + 0.5), math.floor(Levels.contract(chapter.hard, 1, true) * worth + 0.5), Story.report(state, id)
end

-- Somebody came aboard. Whoever has finished this chapter before gets less for it.
function StoryService.Join(player: Player)
	local state = story()
	if state and state.again[tostring(player.UserId)] == nil and player:GetAttribute("ProfileReady") then
		Story.join(state, player.UserId, Chapters.done(Chapters.clean((Perks.profile(player) :: any).story), state.n) > 0)
	end
end

-- For the result screen: whether it is finished, and whether another chapter follows. Nothing about what is in it.
function StoryService.Result(state: Story.State): any
	return { won = state.won == true, more = state.won == true and Chapters.get(state.n + 1) ~= nil }
end

-- The next run on this server: the chapter after one that was finished, or the same one again. The last one starts over.
function StoryService.Next(state: Story.State): any
	for _, player in Players:GetPlayers() do
		player:SetAttribute("NewToWear", nil)
	end
	if not state.won then
		return { n = state.n, k = state.k }
	end
	return { n = if Chapters.get(state.n + 1) then state.n + 1 else state.n, k = 0 }
end

-- What there is to wear for it is theirs. It stands on the pay slip once, after it was saved.
function StoryService.Dress(player: Player, state: Story.State)
	local chapter = Chapters.get(state.n)
	if chapter and state.won and not state.again[tostring(player.UserId)] and (Perks.profile(player).owned[chapter.wear] or 0) > 0 then
		player:SetAttribute("NewToWear", chapter.goods[chapter.wear].name)
	end
end

-- Films ------------------------------------------------------------------------------------------------------------

local function film(when: string, state: Story.State, over: (() -> ())?): number
	local chapter = Chapters.get(state.n)
	local list = crew()
	local ids = {}
	for i, player in list do
		ids[i] = player.UserId
	end
	local capsule = CapsuleService.Parts().model
	local ok, shown, models = pcall(function(): (any, any)
		return (chapter :: Chapters.Chapter).film(when, { capsule = capsule and capsule:GetAttribute("Capsule") or "Stapler", people = ids, memory = state.data, from = state.from })
	end)
	if not ok or type(shown) ~= "table" or #list == 0 then -- a chapter goes on without its films
		if not ok then
			warn("[StoryService] a film could not be shown:", shown)
		end
		if over then
			over()
		end
		return 0
	end
	Notes.reel(list, shown, over, models)
	return tonumber(shown.length) or 0
end

-- On the way there. Gives how long the film takes, and calls done as soon as everybody has seen or skipped it. Once in a run.
function StoryService.Ride(state: Story.State, done: () -> ()): number
	if state.saw then
		return 0
	end
	state.saw = true
	return film("before", state, done)
end

-- The stage -----------------------------------------------------------------------------------------------------------

local function grid(now: Live): Grid.Floor
	if not now.floor then
		now.floor = Grid.new(now.map.layout, now.map.plan, now.map.layout.Body.Player)
	end
	return now.floor :: Grid.Floor
end

local function let(now: Live, id: number, x: number?, z: number?)
	local thing = now.hands[id]
	if not thing then
		return
	end
	now.hands[id], thing.by = nil, nil
	local player = Players:GetPlayerByUserId(id)
	local root = if player then Body.root(player) else nil
	if player then
		player:SetAttribute("Carrying", nil)
		StorageService.Refresh(player)
	end
	local weld = thing.part:FindFirstChild("Held")
	if weld then
		weld:Destroy()
	end
	local px, pz = x, z
	if not px or not pz then
		px, pz = thing.x, thing.z
		if root then
			px, pz = Floor.map(root.Position)
		end
		local at = Grid.nearest(grid(now), px :: number, pz :: number) -- never inside a wall, and never behind one
		if at then
			local free = Grid.at(grid(now), at)
			px, pz = free.x, free.z
		end
	end
	thing.x, thing.z = px :: number, pz :: number
	thing.part.Anchored = true
	thing.part.CFrame = now.map.place(Vector3.new(thing.x, thing.high + thing.part.Size.Y / 2, thing.z))
	if thing.prompt then
		thing.prompt.Enabled = true
	end
end

local function person(player: Player): any
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if not root or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local x, z = Floor.map(root.Position)
	local lookX, lookZ = CreatureService.Facing(player)
	local long = math.max(math.sqrt(lookX * lookX + lookZ * lookZ), 0.01)
	local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	local toX, toZ = Floor.map(root.Position + root.AssemblyLinearVelocity * Vector3.new(1, 0, 1))
	return {
		moveX = toX - x, moveZ = toZ - z, -- studs a second, also what a moving floor does to them
		id = player.UserId, name = player.DisplayName, x = x, z = z, lookX = lookX / long, lookZ = lookZ / long, speed = speed, gait = player:GetAttribute("Gait") or "Walk",
		high = math.max(0, root.Position.Y - Floor.at(root.Position) - humanoid.HipHeight - root.Size.Y / 2), -- how far their feet are above the ground
		loud = speed > 4 and player:GetAttribute("Gait") == "Sprint", aboard = CapsuleService.Contains(root.Position),
	}
end

local function may(now: Live, take: number, player: Player, at: Vector3): boolean
	local state, id = story(), player.UserId
	if live ~= now or now.take ~= take or not now.opened or now.over or not state or not state.here[tostring(id)] then
		return false
	end
	for _, name in BUSY do
		if player:GetAttribute(name) then
			return false
		end
	end
	local humanoid = Body.humanoid(player)
	if not humanoid or humanoid.Health <= 0 or not Body.near(player, at, REACH + 3) or clock() - (now.pressed[id] or 0) < REST then
		return false
	end
	now.pressed[id] = clock()
	return true
end

-- The torches of everybody, out or back to what they were.
local function torches(now: Live, on: boolean)
	for _, player in crew() do
		local was = now.torches[player.UserId]
		if not on and was == nil then
			now.torches[player.UserId] = { off = player:GetAttribute("TorchOff") }
			player:SetAttribute("TorchOff", true)
		elseif on and was then
			player:SetAttribute("TorchOff", was.off)
		end
	end
	if on then
		table.clear(now.torches)
	end
end

local function stage(now: Live): any
	local take, self = now.take, {} :: any
	local function gone(): boolean -- a chapter that was cleared away can do nothing any more
		return live ~= now or now.take ~= take
	end
	local function list(to: any): { Player }
		if to == nil then
			return crew()
		end
		local player = Players:GetPlayerByUserId(to)
		return if player then { player } else {}
	end

	-- What there is
	self.plan, self.layout, self.memory, self.random = now.map.plan, now.map.layout, now.state.data, Random.new(now.sheet.seed + now.state.k)
	function self.people(): { any } -- whoever is on their feet, also in the capsule
		local all = {}
		for _, player in crew() do
			table.insert(all, person(player))
		end
		return all
	end
	function self.hunters(): { any }
		return CreatureService.Hunters()
	end
	function self.sees(ax: number, az: number, bx: number, bz: number): boolean
		return Grid.sees(grid(now), { x = ax, z = az }, { x = bx, z = bz })
	end
	function self.free(x: number, z: number): (number, number) -- the next spot where somebody can stand
		local at = Grid.nearest(grid(now), x, z)
		if at then
			local free = Grid.at(grid(now), at)
			return free.x, free.z
		end
		return x, z
	end

	-- What they hear and read. to: one player, or everybody
	function self.line(name: string, text: string, seconds: number?, to: number?)
		if not gone() then
			Notes.all({ kind = "Line", name = name, text = text, seconds = seconds or 4 }, list(to))
		end
	end
	function self.paper(title: string, text: string, seconds: number?, to: number?, back: string?)
		if not gone() then
			Notes.all({ kind = "Paper", title = title, text = text, back = back, seconds = seconds or 10, beside = true }, list(to))
		end
	end
	function self.sound(sound: string, x: number?, z: number?, loud: number?, far: number?)
		if not gone() then
			Notes.all({ kind = "Sound", sound = sound, loud = loud or 0.7, far = far or 90, at = if x and z then now.map.place(Vector3.new(x, 3, z)).Position else nil }, crew())
		end
	end
	function self.goal(goal: string, ...: string) -- and tips, which take turns
		if not gone() then
			now.sheet.extra.goal, now.sheet.extra.tips = goal, { ... }
		end
	end
	function self.tune(name: string?)
		if not gone() then
			now.map.folder:SetAttribute("Tune", name)
		end
	end
	function self.dark(on: boolean)
		if not gone() then
			now.map.folder:SetAttribute("PowerCut", if on then true else nil)
			CreatureService.Dark(on)
		end
	end

	function self.torches(on: boolean) -- out for a moment in which nobody is supposed to see anything, and then as they were. Everybody can still switch theirs on
		if not gone() then
			torches(now, on)
		end
	end

	-- Things. Everything stands still, and nobody bumps into it unless solid is given
	function self.block(name: string, size: Vector3, x: number, z: number, high: number, color: string, props: { [string]: any }?): BasePart
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, now.map.place(Vector3.new(x, high + size.Y / 2, z)), Color3.fromHex(color)
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Material = true, false, false, false, Enum.Material.SmoothPlastic
		for key, value in props or {} :: { [string]: any } do
			if key == "turn" then -- degrees
				part.CFrame *= CFrame.Angles(0, math.rad(value), 0)
			elseif key == "solid" then
				part.CanCollide, part.CanQuery = value, value
			else
				(part :: any)[key] = value
			end
		end
		part.Parent = if gone() then nil else now.folder
		return part
	end
	function self.move(part: BasePart, x: number, z: number, high: number, turn: number?, seconds: number?) -- at once, or slowly
		if gone() or not part.Parent then
			return
		end
		local at = now.map.place(Vector3.new(x, high + part.Size.Y / 2, z)) * CFrame.Angles(0, math.rad(turn or 0), 0)
		if seconds then
			CollectionService:AddTag(part, "Glide")
			TweenService:Create(part, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = at }):Play()
		else
			part.CFrame = at
		end
	end
	function self.clear(x: number, z: number, w: number, d: number) -- what only lies on the ground there for its looks goes, so that something can stand there
		local litter = if gone() then nil else now.map.folder:FindFirstChild("Litter", true)
		for _, item in if litter then litter:GetChildren() else {} do
			if item:IsA("PVInstance") then
				local ix, iz = Floor.map(item:GetPivot().Position)
				if math.abs(ix - x) < w / 2 and math.abs(iz - z) < d / 2 then
					item:Destroy()
				end
			end
		end
	end
	function self.model(name: string, x: number, z: number, high: number, turn: number?, scale: number?): boolean -- one of the models of our maps. False when it is missing
		if gone() or not ShopDress.Has(name) then
			return false
		end
		ShopDress.Parts(now.folder, name, now.map.place(Vector3.new(x, high, z)) * CFrame.Angles(0, math.rad(turn or 0), 0), if scale then Vector3.one * scale else nil)
		return true
	end
	function self.words(on: BasePart, face: string, text: string, color: string, hand: boolean?): any -- gives a function that writes something else
		local gui, label = Instance.new("SurfaceGui"), Instance.new("TextLabel")
		gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance = "Words", (Enum.NormalId :: any)[face], 40, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.2, 110
		label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.92, 0.9), UDim2.fromScale(0.04, 0.05), 1
		label.Text, label.TextColor3, label.TextScaled, label.TextWrapped, label.FontFace = text, Color3.fromHex(color), true, true, if hand then HAND else FONT
		if face == "Top" then -- lines run from side to side and not along Z. Turned by 180 degrees, whoever comes from the capsule reads it
			label.AnchorPoint, label.Position, label.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 90
			label.Size = UDim2.fromOffset(on.Size.X * 40 * 0.92, on.Size.Z * 40 * 0.9)
		end
		label.Parent, gui.Parent = gui, on
		return function(new: string, ink: string?)
			label.Text = new
			if ink then
				label.TextColor3 = Color3.fromHex(ink)
			end
		end
	end
	function self.light(on: BasePart, color: string, range: number): PointLight
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Shadows, light.Parent = Color3.fromHex(color), range, false, on
		return light
	end
	function self.hum(on: BasePart, sound: string?, loud: number?, far: number?) -- it sounds for as long as it is there, or until it is told to stop
		CollectionService:RemoveTag(on, "Humming")
		if sound and not gone() then
			on:SetAttribute("Sound", sound)
			on:SetAttribute("Loud", loud or 0.5)
			on:SetAttribute("Far", far or 80)
			CollectionService:AddTag(on, "Humming")
		end
	end
	-- Under water: air is where air(x, z) says so and nowhere else, and whoever has none left is brought to refuge().
	function self.air(rule: ((number, number) -> boolean)?, refuge: (() -> { x: number, z: number })?)
		if not gone() then
			now.map.air, now.map.refuge = rule, refuge
		end
	end
	-- needs: an attribute of a player, such as Carrying. Only who has it gets to see the prompt, and with a value only who has exactly that. With a minus
	-- in front only who does not have it. See PromptController.
	function self.prompt(on: BasePart, object: string, action: string, hold: number, act: (number) -> (), needs: string?, value: string?): any
		local item = Instance.new("ProximityPrompt")
		item.ObjectText, item.ActionText, item.HoldDuration, item.MaxActivationDistance, item.RequiresLineOfSight = object, action, hold, REACH, false
		item.Triggered:Connect(function(player: Player)
			if needs then -- the same as PromptController shows it
				local has = player:GetAttribute((string.gsub(needs, "^-", "")))
				if not (if string.sub(needs, 1, 1) == "-" then has == nil else has ~= nil and (value == nil or has == value)) then
					return
				end
			end
			if item.Enabled and may(now, take, player, on.Position) then
				act(player.UserId)
			end
		end)
		-- The tag of a prompt stands on its point, so that lies below the thing: whatever is written on it can still be read.
		local low = on:FindFirstChild("Below") :: Attachment?
		if not low then
			local new = Instance.new("Attachment")
			new.Name, new.CFrame, new.Parent = "Below", on.CFrame:ToObjectSpace(CFrame.new(on.Position - Vector3.yAxis * (on.Size.Y / 2 + LOW))), on
			low = new
		end
		if needs then
			item:SetAttribute("Needs", needs)
			item:SetAttribute("NeedsValue", value)
			item:GetPropertyChangedSignal("Enabled"):Connect(function() -- every device has an Enabled of its own, so it is told what this one is
				item:SetAttribute("On", item.Enabled)
			end)
			CollectionService:AddTag(item, "NeedsPrompt")
		end
		item.Parent = low
		return item
	end

	-- Something somebody can carry in both arms. It is always out there: who goes down or leaves lets go of it
	function self.thing(part: BasePart, name: string): any
		local x, z = Floor.map(part.Position)
		return { part = part, x = x, z = z, high = 0, name = name, by = nil, prompt = nil } :: Thing
	end
	function self.take(id: number, thing: Thing): boolean
		local player = Players:GetPlayerByUserId(id)
		local root = if player then Body.root(player) else nil
		if gone() or not player or not root or thing.by or now.hands[id] or player:GetAttribute("Carrying") then
			return false
		end
		now.hands[id], thing.by = thing, id
		if thing.prompt then
			thing.prompt.Enabled = false
		end
		thing.part.CFrame = root.CFrame * CFrame.new(0, 0.1, -1.1 - thing.part.Size.Z / 2)
		local weld = Instance.new("WeldConstraint")
		weld.Name, weld.Part0, weld.Part1, weld.Parent = "Held", root, thing.part, thing.part
		thing.part.Anchored, thing.part.Massless = false, true
		player:SetAttribute("Carrying", thing.name)
		StorageService.Refresh(player)
		return true
	end
	function self.put(id: number, x: number?, z: number?) -- without a place: in front of their feet
		if not gone() then
			let(now, id, x, z)
		end
	end
	function self.holds(id: number): Thing?
		return now.hands[id]
	end

	-- A sign somebody wears in front and on the back, for everybody to read. Without a text it is gone.
	function self.sign(id: number, text: string?, color: string?)
		if gone() then
			return
		end
		local old = now.signs[id]
		if old and old.part then
			old.part:Destroy()
		end
		now.signs[id] = if text then { text = text, color = color or "FFF9EC" } else nil
	end

	-- Whoever hunts, and the animals
	function self.hunt(id: string, far: number?)
		if not gone() and #CreatureService.Hunters() == 0 then
			CreatureService.Bring({ id = id, form = "Whole", scale = 1, size = "Usual" } :: any, now.sheet.seed + 5, false, { far = far or 60 })
		end
	end
	function self.calm() -- it goes home
		if not gone() then
			CreatureService.Dismiss()
		end
	end
	function self.call(x: number, z: number, loud: number) -- a noise that it comes to look at
		if not gone() then
			CreatureService.Noise("Clatter", now.map.place(Vector3.new(x, 2, z)).Position, loud)
		end
	end
	function self.unwrap(id: number, far: number, wait: number): boolean -- a clown in his present does not wait for this one to come close
		return not gone() and CreatureService.Unwrap(id, far, wait)
	end
	function self.unseen(rule: ((number) -> boolean)?) -- whom hunters do not see, by their id. What they hear stays what it is
		if not gone() then
			now.hid = rule ~= nil
			CreatureService.Unseen = if rule then function(_mind: any, person: any): boolean
				return rule(person.id)
			end else nil
		end
	end
	function self.hurt(id: number, damage: number, why: string?) -- something of the chapter fell on them. why: one of RunText.Notices. The same short mercy as after every other hit
		local player = Players:GetPlayerByUserId(id)
		if not gone() and not now.home and player and person(player) and StoryService.Hit then
			StoryService.Hit(player, damage, why or "Stomp")
		end
	end
	function self.set(id: number, x: number, z: number) -- puts them down somewhere else
		local player = Players:GetPlayerByUserId(id)
		local root = if player then Body.root(player) else nil
		if not gone() and player and player.Character and root and person(player) then
			local fx, fz = self.free(x, z)
			local _, turn = now.map.place(Vector3.zero):ToObjectSpace(root.CFrame):ToOrientation()
			Body.unseat(player.Character)
			player.Character:PivotTo(now.map.place(Vector3.new(fx, 3.2, fz)) * CFrame.Angles(0, turn, 0))
		end
	end
	function self.flock(count: number, x: number, z: number): { any } -- more of the animal this chapter has, that nobody can catch
		return if gone() then {} else CreatureService.Fake(count, x, z)
	end
	function self.animals(): { { x: number, z: number } }
		return CreatureService.Flock()
	end

	-- How it goes on
	function self.after(seconds: number, act: () -> ())
		table.insert(now.later, { at = clock() + seconds, act = act })
	end
	function self.checkpoint(k: number, x: number?, z: number?) -- from now on they wake up here
		if gone() then
			return
		end
		if x and z then
			local fx, fz = self.free(x, z)
			now.spot = { x = fx, z = fz }
		end
		if Story.reach(now.state, k, now.chapter.minutes, now.chapter.checks) then
			for _, player in crew() do
				StateService.Tell(player, "Checkpoint")
			end
			if StoryService.Saved then
				StoryService.Saved()
			end
		end
	end
	function self.home() -- everything is done out there. They walk back and leave when they like
		if not gone() and not now.home then
			now.home = true
			if StoryService.Home then
				StoryService.Home()
			end
		end
	end
	function self.finish() -- the chapter ends here and now
		if not gone() then
			now.over = true
		end
	end
	return self
end
StoryService.Saved = nil :: (() -> ())? -- a checkpoint was reached. Set by RunDirector

-- Hunters see everybody again, and the place has its own air.
local function plain(now: Live)
	now.map.air, now.map.refuge = nil, nil
	if now.hid then
		now.hid, CreatureService.Unseen = false, nil
	end
end

local said: { [string]: boolean } = {} -- which parts of the chapter have had an error

-- Everybody reads on their own screen what their sign says, see SignController.
local function tell(now: Live?)
	for _, player in Players:GetPlayers() do
		local sign = if now then now.signs[player.UserId] else nil
		player:SetAttribute("SignText", if sign then sign.text else nil)
		player:SetAttribute("SignColor", if sign then Color3.fromHex(sign.color) else nil)
	end
end

-- Hangs the signs on whoever should wear one. Somebody who got up again has a new body.
local function hang(now: Live)
	tell(now)
	for id, sign in now.signs do
		local player = Players:GetPlayerByUserId(id)
		local root = if player then Body.root(player) else nil
		if root == sign.root and (not root or (sign.part and sign.part.Parent)) then
			continue
		end
		if sign.part then
			sign.part:Destroy()
		end
		sign.part, sign.root = nil, root
		if root then
			local part = Instance.new("Part")
			part.Name, part.Size, part.Color, part.Material = "Sign", Vector3.new(1.9, 0.8, 1.5), Color3.fromHex(sign.color), Enum.Material.SmoothPlastic
			part.CanCollide, part.CanTouch, part.CanQuery, part.Massless, part.CastShadow = false, false, false, true, false
			part.CFrame = root.CFrame * CFrame.new(0, 0.5, 0)
			part:SetAttribute("Wearer", id) -- hidden on their own screen, where it would fill the lower part of it
			CollectionService:AddTag(part, "WornSign")
			for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
				local gui, label = Instance.new("SurfaceGui"), Instance.new("TextLabel")
				gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.MaxDistance = "Words", face, 50, Enum.SurfaceGuiSizingMode.PixelsPerStud, 70
				label.Size, label.BackgroundTransparency, label.Text, label.TextColor3, label.TextScaled, label.FontFace = UDim2.fromScale(1, 1), 1, sign.text, Color3.fromHex("20202A"), true, HAND
				label.Parent, gui.Parent = gui, part
			end
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = root, part, part
			part.Parent, sign.part = now.folder, part
		end
	end
end

-- Where everybody has to go now, in the same words as any other task, see ObjectiveService.Sync.
local function point(now: Live?)
	for _, player in Players:GetPlayers() do
		local list = {}
		local act = if now and now.play and not now.over and not now.wiped and person(player) then now.play.goals else nil
		if act then
			local ok, goals = pcall(act, player.UserId)
			if not ok and not said.goals then
				said.goals = true
				warn(`[StoryService] goals of chapter {(now :: Live).chapter.number}:`, goals)
			end
			for _, goal in if ok and type(goals) == "table" then goals else {} do
				local at = (now :: Live).map.place(Vector3.new(goal.x, goal.high or 3, goal.z)).Position
				table.insert(list, { x = math.round(at.X), y = math.round(at.Y), z = math.round(at.Z), l = "Story", t = goal.text })
			end
		end
		local text = if #list > 0 then HttpService:JSONEncode(list) else nil
		if player:GetAttribute("TaskGoals") ~= text then
			player:SetAttribute("TaskGoals", text)
		end
	end
end

-- Everything of the chapter goes, and it starts at the last checkpoint.
local function begin(now: Live)
	for id in table.clone(now.hands) do
		let(now, id)
	end
	now.take += 1
	now.folder:ClearAllChildren()
	table.clear(now.later)
	table.clear(now.signs)
	torches(now, true)
	now.wiped = false
	plain(now)
	CreatureService.Crumble(function()
		return true
	end)
	CreatureService.Dark(false)
	now.map.folder:SetAttribute("PowerCut", nil)
	now.map.folder:SetAttribute("Tune", now.chapter.tune)
	now.sheet.extra.goal, now.sheet.extra.tips = now.chapter.goal, table.clone(now.chapter.tips)
	now.play = now.chapter.play(stage(now))
	if now.take > 1 and now.sheet.monster then -- it went when everybody was down, and comes back far from them
		CreatureService.Bring(now.sheet.monster, now.sheet.seed + now.take, false, { far = 60 })
	end
	if now.play.begin then
		now.play.begin(now.state.k)
	end
end

-- Calls a part of the chapter. An error in it is told once and never stops the run.
local function ask(now: Live, what: string, ...: any)
	local act = now.play and now.play[what]
	if act then
		local ok, problem = pcall(act, ...)
		if not ok and not said[what] then
			said[what] = true
			warn(`[StoryService] {what} of chapter {now.chapter.number}:`, problem)
		end
	end
end

-- For ContractService ------------------------------------------------------------------------------------------------

function StoryService.Load(map: any, sheet: any, prey: Model?)
	StoryService.Unload()
	local state, chapter = story(), Chapters.get(sheet.story)
	assert(state and chapter, "there is no such chapter")
	table.clear(said)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Extra", map.folder
	map.folder:SetAttribute("Tune", chapter.tune)
	if prey then -- it may be there, but it is not what this is about
		for _, item in prey:GetDescendants() do
			if item:IsA("ProximityPrompt") then
				item.Enabled = false
			end
		end
		if not chapter.target then
			CreatureService.Confine()
			prey:SetAttribute("Mute", true)
			prey.Parent = nil
		end
	end
	live = {
		map = map, sheet = sheet, chapter = chapter, state = state, folder = folder, floor = nil, play = nil, take = 0, opened = nil, last = 0, noise = math.huge,
		hands = {}, later = {}, pressed = {}, spot = nil, signs = {}, torches = {}, home = false, hid = false, over = false, showing = false, wiped = false,
	}
end

function StoryService.Open(now: number)
	local one = live
	if one then
		one.opened, one.last = now, now
		one.noise = CreatureService.Noises(math.huge, now, {})
		local ok, problem = pcall(begin, one)
		if not ok then
			warn("[StoryService] the chapter could not begin:", problem)
		end
		if one.state.k > 0 then -- the crew is already further than the doors
			for _, player in crew() do
				StoryService.Land(player)
			end
		end
	end
end

-- "won" once it is over and everybody has seen the last film.
function StoryService.Step(now: number): string?
	local one = live
	if not one or not one.opened then
		return nil
	elseif one.showing then
		return if one.over then nil else "won"
	end
	local state, dt = one.state, math.clamp(now - one.last, 0, 1)
	one.last = now
	local here, up = {}, 0
	for _, player in crew() do
		table.insert(here, player.UserId)
		up += if person(player) then 1 else 0
	end
	Story.watch(state, here, now)
	for id in table.clone(one.hands) do
		local player = Players:GetPlayerByUserId(id)
		if not player or not person(player) or player:GetAttribute("Turtle") then
			let(one, id)
			ask(one, "left", id)
		end
	end
	if #here > 0 and up == 0 then -- everybody is down: back to the last checkpoint, and nobody hunts meanwhile
		if not one.wiped and not one.over then
			one.wiped = true
			CreatureService.Dismiss()
			point(one)
			for _, player in crew() do
				StateService.Tell(player, "BackAgain")
			end
		end
		return nil
	elseif one.wiped then
		local ok, problem = pcall(begin, one)
		if not ok then
			warn("[StoryService] the chapter could not go on:", problem)
		end
	end
	for i = #one.later, 1, -1 do
		local entry = one.later[i]
		if entry and now >= entry.at then
			table.remove(one.later, i)
			local ok, problem = pcall(entry.act)
			if not ok then
				warn("[StoryService] something for later:", problem)
			end
		end
	end
	local heard = {}
	one.noise = CreatureService.Noises(one.noise, now, heard)
	for _, noise in heard do
		ask(one, "heard", noise.x, noise.z, noise.loud)
	end
	ask(one, "step", now - one.opened :: number, dt)
	hang(one)
	point(one)
	if one.over then
		StoryService.Win()
	end
	return nil
end

-- The chapter is done. Its last film, and then the doors shut.
function StoryService.Win()
	local one = live
	if not one or one.showing then
		return
	end
	one.over, one.showing = true, true
	point(nil)
	local here = {}
	for _, player in crew() do
		table.insert(here, player.UserId)
	end
	Story.win(one.state, one.chapter.minutes, one.chapter.checks, here)
	if StoryService.Saved then
		StoryService.Saved()
	end
	for id in table.clone(one.hands) do
		let(one, id)
	end
	CreatureService.Dismiss()
	film("after", one.state, function()
		one.over = false
	end)
end

-- Puts somebody where the crew is: at the last checkpoint. False when that is the capsule.
function StoryService.Land(player: Player): boolean
	local one = live
	local character = player.Character
	if not one or not one.opened or not one.spot or not character or one.showing then
		return false
	end
	local seat = (player:GetAttribute("Seat") or 1) :: number
	local x, z = one.spot.x + ({ -1.8, 1.8, -1.8, 1.8 })[seat] or 0, one.spot.z + (if seat > 2 then 1.8 else -1.8)
	local floor = grid(one)
	local at = Grid.nearest(floor, x, z)
	if at then
		local free = Grid.at(floor, at)
		x, z = free.x, free.z
	end
	Body.unseat(character)
	character:PivotTo(one.map.place(Vector3.new(x, 3.2, z)))
	return true
end

-- How long somebody is down, and whether nobody is left standing.
function StoryService.Rest(player: Player): (number, boolean)
	for _, other in crew() do
		if other ~= player and person(other) then
			return StoryService.Down, false
		end
	end
	return StoryService.Again, true
end

-- The DROP button.
function StoryService.PutDown(player: Player): boolean
	local one = live
	if one and one.hands[player.UserId] then
		let(one, player.UserId)
		ask(one, "left", player.UserId)
		return true
	end
	return false
end

function StoryService.Struck(player: Player, how: string)
	if live then
		ask(live, "struck", player.UserId, how)
	end
end

function StoryService.Unload()
	local one = live
	live = nil
	if one then
		point(nil)
		tell(nil)
		torches(one, true)
		plain(one)
		for id in table.clone(one.hands) do
			let(one, id)
		end
		one.folder:Destroy()
	end
end

return StoryService
