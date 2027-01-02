--!strict
-- Shows the Ledger in the world: loot on the floor, in hands and on cargo shelves. Every change goes through the Ledger first.
local Stop = require(script.Parent.Parent.LunchClock)
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local Ledger = require(script.Parent.Parent.Ledger)
local Glide = require(ReplicatedStorage.Run.Glide)
local Items = require(ReplicatedStorage.Common.Items)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Mutations = require(ReplicatedStorage.Common.Mutations)
local Rows = require(ReplicatedStorage.Common.Rows)
local Pen = require(ReplicatedStorage.Run.Pen)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)
local Tally = require(script.Parent.Parent.Tally)

local LootLife = require(ReplicatedStorage.Run.LootLife)
local Treasures = require(ReplicatedStorage.Run.Treasures)
local DepthMap = require(script.Parent.Parent.DepthMap)
local StorageService = {}
local ledger: Ledger.Ledger = Ledger.new(RunConfig)
-- Extra pockets from the shop, by user ID. The last answer is remembered for somebody who is just leaving.
local seen: { [any]: number } = {}
local pockets: { [any]: number } = setmetatable({}, {
	__index = function(_, id: any): number
		local player = game:GetService("Players"):GetPlayerByUserId(id)
		if player then
			seen[id] = player:GetAttribute("PerkHands") or 0
		end
		return seen[id] or 0
	end,
}) :: any
local World = require(script.Parent.DepthWorld)
local context: any
local beat: { [number]: number } = {}
local taken: { [number]: boolean } = {}

-- What this contract says about finds. born: the items it brought. cracked, told: what happens to each of them only once.
local finds = { place = nil :: string?, depth = 1, tags = {} :: { [string]: boolean }, count = 0, random = Random.new() }
local born: { [number]: boolean }, cracked: { [number]: boolean }, told: { [number]: boolean } = {}, {}, {}

StorageService.Sound = nil :: ((Vector3, number) -> ())?

local function noise(at: Vector3, loud: number)
	if StorageService.Sound then
		StorageService.Sound(at, loud)
	end
end

local function words(sheet: any): { string }
	local spec, list = sheet and sheet.spec, {}
	for _, word in { spec and spec.location, spec and spec.target, sheet and sheet.monster and sheet.monster.id } do
		table.insert(list, word)
	end
	for _, twist in sheet and sheet.twists or {} do
		table.insert(list, twist)
	end
	return list
end

-- The red pen wrote another word, so what is found from now on is made for that one.
function StorageService.Retag(sheet: any)
	finds.tags = Mutations.tags(words(sheet))
end

-- Before anything lies on the floor of a new contract. The sheet says where it is and what else is there.
local function newFinds()
	table.clear(born)
	table.clear(cracked)
	table.clear(told)
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local text = state and state:GetAttribute("Sheet")
	local sheet: any = if type(text) == "string" then HttpService:JSONDecode(text) else nil
	local spec = sheet and sheet.spec
	finds = { place = spec and spec.location, depth = sheet and sheet.depth or 1, tags = Mutations.tags(words(sheet)), count = 0, random = if sheet and sheet.daily then Random.new(sheet.seed) else Random.new() } -- the contract of the day has the same things for everybody
end

-- Something this contract brought, so what is awkward about it still counts.
local function fresh(id: number): boolean
	return born[id] == true
end

-- nil starts and ends a contract without locks, side jobs and trouble.
function StorageService.Depth(ctx: any)
	context = ctx
	newFinds()
	if ctx then
		ctx.old = {}
		for _, item in ledger.items do
			ctx.old[item.id] = true
		end
	end
	table.clear(beat)
	table.clear(taken)
end

-- longest: how long it may be where it stands.
local function make(item: Ledger.Item, longest: number?): BasePart
	Rows.show({ item.kind })
	local body = LootArt.make(item.kind, item.m, longest)
	body:SetAttribute("Kind", item.kind)
	if item.m then -- every client gives it its look, see LootController
		body:SetAttribute("Mutations", table.concat(item.m, ","))
		CollectionService:AddTag(body, "Mutated")
	end
	if (item :: any).gilded then -- it only looks golden, see MutationLook.of
		body:SetAttribute("Gilded", true)
		CollectionService:AddTag(body, "Mutated")
	end
	local data = Treasures.Rows[item.kind]
	if data and (data.trait == "Glow" or data.catch == "Watch" or data.catch == "Crown") then
		local lamp = Instance.new("PointLight")
		lamp.Range, lamp.Brightness, lamp.Color, lamp.Parent = 12, 1.2, RunConfig.Loot[item.kind].color, body
	end
	return body
end

local function high(item: Ledger.Item): number
	return LootArt.height(item.kind, item.m)
end

-- What it is called, with everything that is odd about it.
local function title(item: Ledger.Item): string
	local name = Mutations.title(RunConfig.Loot[item.kind].name, item.m)
	return if StorageService.Tag and item.place == "World" then `{StorageService.Tag} · {name}` else name
end

StorageService.Tag = nil :: string? -- one word on the label of everything that lies around
StorageService.Landed = nil :: ((Vector3, Player) -> ())?
StorageService.Bonus = { mutation = 0, luck = {} :: { [string]: number } } -- what the index of the crew is good for, see Index.crew
StorageService.Barred = nil :: ((Player) -> string?)? -- why somebody cannot pick anything up right now, as a notice
StorageService.Grabbed = nil :: ((Player, Ledger.Item, Vector3) -> ())? -- somebody picked up something that nobody had yet, see LootLifeService
StorageService.Dropped = nil :: ((Vector3) -> ())? -- something hit the floor, so somebody may have heard it

local SHELF = 1.7 -- studs from one slot of the cargo shelf to the next. Nothing huge looks larger than that there.
local REACH = 11 -- a little more than the prompts, to forgive lag
local bodies: { [number]: BasePart } = {} -- on the floor and on cargo shelves
local hands: { [Player]: { id: any, character: Model, body: BasePart } } = {} -- the one thing each player shows
local heavy: { [Player]: boolean } = {} -- whose arms are full because of loot
local floor: { [number]: CFrame } = {} -- where loose items lie
local dropped: { [number]: boolean } = {} -- loose items that somebody put down
local hung: { [number]: boolean } = {} -- loose items that were put into the air on purpose: a bubble, a claw
local moving: { [number]: number } = {} -- what something carries or pushes along, and when it did so last
local REST = 1.2 -- seconds without a step, and it lies still again

-- 0 means empty hands: everything stays in the pockets.
local function slotOf(player: Player): number
	return player:GetAttribute("Slot") or 0
end

-- Shows what a player holds: the thing in the slot they are using. Heavy loot takes both arms and stays out until it is put down.
local function hold(player: Player)
	local big = Ledger.heavy(ledger, player.UserId)
	if big then
		player:SetAttribute("Slot", big.slot)
	end
	if (big ~= nil) ~= (heavy[player] == true) then
		heavy[player] = if big then true else nil
		player:SetAttribute("Carrying", if big then title(big) else nil)
	end
	local item = Ledger.at(ledger, "Hand", player.UserId, slotOf(player))
	if item and not big and player:GetAttribute("Carrying") then -- a teammate or the chicken is in the way
		item = nil
	end
	-- A borrowed tool takes up a pocket. It is in the hand while that one is in use, and hangs from the belt otherwise, see RackService.
	local kitSlot = if ledger.kits then ledger.kits[player.UserId] else nil
	if player:GetAttribute("KitSlot") ~= kitSlot then
		player:SetAttribute("KitSlot", kitSlot)
	end
	local kit = if not item and kitSlot and kitSlot == slotOf(player) and not player:GetAttribute("Carrying") then player:GetAttribute("Kit") else nil
	local kind: string?, id: any = if item then item.kind elseif kit then "Tool" .. kit else nil, if item then item.id else kit
	player:SetAttribute("Holding", kind)
	local root, character = Body.root(player), player.Character
	local now = hands[player]
	if now and kind and now.id == id and now.character == character and now.body.Parent then
		return
	elseif now then
		now.body:Destroy()
		hands[player] = nil
	end
	if not kind or not root or not character then
		return
	end
	local body = if item then make(item) else LootArt.make(kind)
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local weld = Instance.new("Weld")
	if big or not hand then
		weld.Part0, weld.C0 = root, CFrame.new(0, -0.25, -1.2 - body.Size.Z / 2)
	else
		weld.Part0, weld.C0 = hand :: BasePart, CFrame.new(0, -(hand :: BasePart).Size.Y / 2 - 0.1, -0.1) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, body.Size.Y * 0.35, -body.Size.Z * 0.2)
	end
	weld.Part1, weld.Parent = body, body
	body.Anchored = false
	body.Parent = character
	hands[player] = { id = id, character = character, body = body }
end

-- How high the next solid thing is below this point: a floor, a table, the ground. Nobody's head counts.
local function under(at: Vector3): number?
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local people: { Instance } = {}
	for _, player in Players:GetPlayers() do
		table.insert(people, player.Character)
	end
	params.FilterDescendantsInstances = people
	local hit = workspace:Raycast(at, Vector3.yAxis * -200, params)
	return if hit then hit.Position.Y else nil
end

local function hangs(item: Ledger.Item, spot: CFrame): boolean
	local solid = under(spot.Position)
	return solid == nil or solid < spot.Y - high(item) / 2 - 0.6
end

-- Something moves it in steps from now on. Every screen draws that smoothly, see the client's Motion.
local function glides(id: number, body: BasePart)
	if not moving[id] then
		CollectionService:AddTag(body, Glide.Moves)
	end
	moving[id] = os.clock()
	if body:GetAttribute("Toss") then -- whatever it was falling from, this is stronger
		body:SetAttribute("Toss", nil)
	end
end

-- It is let go of here and ends up where it lies already. Only for the eye: whoever is quick picks it up in the air.
local function tosses(id: number, from: Vector3, hop: number?)
	local body, to = bodies[id], floor[id]
	if body and to and (from - to.Position).Magnitude > 0.5 then
		body:SetAttribute("TossFrom", from)
		body:SetAttribute("TossTo", to)
		body:SetAttribute("TossTime", Glide.toss(from, to.Position, workspace.Gravity, hop))
		body:SetAttribute("Toss", workspace:GetServerTimeNow()) -- last, because screens wait for it
		CollectionService:AddTag(body, Glide.Falls)
	end
end

local function show(item: Ledger.Item)
	if bodies[item.id] then
		bodies[item.id]:Destroy()
		bodies[item.id] = nil
	end
	moving[item.id] = nil
	local spot = floor[item.id]
	if item.place == "World" and spot then
		hung[item.id] = hangs(item, spot)
		local body = make(item)
		body:SetAttribute("Item", item.id)
		body:PivotTo(spot)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText =
			if item.kind == Pen.Kind then title(item) else `{title(item)} · {RunText.money(item.value)}`, if RunConfig.Loot[item.kind].heavy then "Lift" else "Pick up"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = if RunConfig.Loot[item.kind].heavy then 0.5 else 0, 8, false
		local data, life = Treasures.Rows[item.kind], LootLife.Rows[item.kind]
		if life and life.hint then
			prompt.ActionText = life.hint
		end
		if data then
			prompt.ActionText = if life and life.hint then life.hint else data.hint
			if data.catch then
				prompt.HoldDuration = if taken[item.id] then 0 else Treasures.Hold[data.catch] or 0.7
			end
		end
		prompt.Parent = body
		local function grab(player: Player)
			if bodies[item.id] == body then
				StorageService.Grab(player, item.id)
			end
		end
		if context and StorageService.Weight(item.id) then
			World.guard(context, body, prompt, grab)
		else
			prompt.Triggered:Connect(grab)
		end
		local glow, rarity = Instance.new("Highlight"), Items.rarity(item.kind)
		glow.FillTransparency, glow.OutlineColor, glow.DepthMode = 1, if rarity then rarity.color else Color3.fromHex("FFC93A"), Enum.HighlightDepthMode.Occluded
		if item.kind == Pen.Kind then
			CollectionService:AddTag(body, "RedPen") -- it glints from far away, see PenController
		end
		CollectionService:AddTag(glow, "LootGlow") -- every client shows only the near ones, see PromptController
		glow.Parent = body
		body.Parent = workspace:FindFirstChild("ContractMap") or workspace
		bodies[item.id] = body
	elseif item.place == "Cargo" then
		local body = make(item, SHELF)
		body:PivotTo(CapsuleService.Parts().slots[item.slot :: number] * CFrame.new(0, body.Size.Y / 2, 0))
		body.Parent = CapsuleService.Parts().model
		bodies[item.id] = body
	end
end

local function publish()
	local list = {}
	for _, item in ledger.items do
		if item.place == "Hand" or item.place == "Locker" or item.place == "Cargo" then
			table.insert(list, { id = item.id, kind = item.kind, value = item.value, place = item.place, owner = item.owner, slot = item.slot, m = item.m })
		end
	end
	StateService.SetTable("Items", list)
	for _, player in Players:GetPlayers() do
		hold(player)
	end
	StateService.Set("Risk", Ledger.risk(ledger))
end

function StorageService.Use(new: Ledger.Ledger)
	for id, body in bodies do
		body:Destroy()
		bodies[id] = nil
	end
	ledger, new.hands = new, pockets
	table.clear(floor)
	table.clear(dropped)
	table.clear(hung)
	table.clear(moving)
	table.clear(born)
	for _, item in ledger.items do
		if item.m then -- a save may be older or newer than this server
			local known = Mutations.clean(item.m)
			item.m = if #known > 0 then known else nil
		end
		show(item)
	end
	publish()
end

-- Brought along from an earlier contract, so not found on this map.
function StorageService.Old(id: number): boolean
	return context ~= nil and context.old[id] == true
end

function StorageService.Publish()
	publish()
end

function StorageService.Ledger(): Ledger.Ledger
	return ledger
end

-- What would survive if the run stopped now. Loose loot belongs to the contract, so it does not count.
function StorageService.Snapshot(): { Ledger.Item }
	local copy = Ledger.save(ledger)
	for _, item in copy do
		if item.place == "World" or item.kind:sub(1, 4) == "Tool" then
			item.place = "Lost"
		end
	end
	return copy
end

-- Is there room for something this large? The floor does not count.
local function roomy(at: CFrame, size: Vector3): boolean
	local box = Vector3.new(size.X, math.max(0.2, size.Y - 0.5), size.Z)
	for _, part in workspace:GetPartBoundsInBox(at + Vector3.yAxis * 0.25, box) do
		if part.CanCollide then
			return false
		end
	end
	return true
end

-- Testing in Studio: the Workspace attribute DevItem is a kind, DevMutations a list such as "Golden,Huge", or "All" for one after the other.
local function forced(name: string): string?
	local value = RunService:IsStudio() and workspace:GetAttribute(name)
	return if type(value) == "string" and value ~= "" then value else nil
end

-- The caller asked for a general item. Now and then something better lies there, or something that only this place has, and anything can be
-- odd in its own way. value: for the kind that was asked for.
-- exact: this very kind, only what is odd about it is still left to chance.
local function find(kind: string, value: number, at: CFrame, exact: boolean?): (string, number, CFrame, { string }?)
	local row, stand = Items.Rows[kind], LootArt.height(kind)
	if not row or row.alone then
		return kind, value, at, nil
	end
	finds.count += 1
	if Items.General[kind] and not exact then
		local state = ReplicatedStorage:FindFirstChild("RunState")
		local arms = row.heavy == true or not (state and state:GetAttribute("Phase") == "Contract") -- what appears during a contract fits into one hand
		local ready = if RunService:IsStudio() then nil else LootArt.ready
		local want = forced("DevItem")
		local other = if want and Items.Rows[want] then want else Items.find(finds.random, kind, finds.place, finds.depth, finds.count, arms, ready, StorageService.Bonus.luck[finds.place or ""])
		if other ~= kind then
			value = math.max(1, math.floor(value * Items.Rows[other].value / row.value + 0.5))
			kind = other
		end
	end
	local odd = Mutations.roll(finds.random, finds.tags, finds.depth, StorageService.Bonus.mutation)
	local wish = forced("DevMutations")
	if wish then
		odd = Mutations.clean(if wish == "All" then { Mutations.List[(finds.count - 1) % #Mutations.List + 1].id } else wish)
	end
	local function put(): CFrame
		return at + Vector3.yAxis * (LootArt.height(kind, odd) - stand) / 2
	end
	local scale = LootArt.scale(kind, odd)
	if scale > 1 and not roomy(put(), LootArt.size(kind) * scale) then
		odd = Mutations.slim(odd)
	end
	return kind, Mutations.value(value, odd), put(), if #odd > 0 then odd else nil
end

function StorageService.Spawn(kind: string, value: number, at: CFrame, scale: boolean?, exact: boolean?): (Ledger.Item, BasePart?)
	-- Keep later cabinets and job objects off occupied loot spots.
	if context and not context.open and #context.sites.free > 24 then
		local mapX, mapZ = Floor.map(at.Position)
		for i, p in context.sites.free do
			if (p.x - mapX) ^ 2 + (p.z - mapZ) ^ 2 < 16 then
				table.remove(context.sites.free, i)
				break
			end
		end
	end
	local odd: { string }? = nil
	if not scale then -- the weights of a lock stay what they are
		kind, value, at, odd = find(kind, value, at, exact)
	end
	local item = Ledger.add(ledger, kind, value, odd)
	floor[item.id], born[item.id] = at, true
	if context and scale then
		context.scaleItems = context.scaleItems or {}
		context.scaleItems[item.id] = true
	end
	show(item)
	return item, bodies[item.id]
end

-- Something else for this one. What was odd about it stays odd, and it is never worth less. What was traded for something from an earlier
-- contract is no find of this one either.
function StorageService.Trade(id: number, kind: string, value: number, at: CFrame)
	local before, old = ledger.items[id], not fresh(id)
	local odd = before.m
	StorageService.Eat(id)
	local item = Ledger.add(ledger, kind, math.max(Mutations.value(value, odd), before.value), odd)
	item.first = before.first
	floor[item.id] = at + Vector3.yAxis * (LootArt.height(kind, odd) - LootArt.height(kind)) / 2
	if not old then
		born[item.id] = true
	elseif context then
		context.old[item.id] = true
	end
	show(item)
end

-- What somebody holds turns into something else. Its mutations and its finder stay.
function StorageService.Become(item: Ledger.Item, kind: string, value: number)
	item.kind, item.value = kind, value
	for player, hand in hands do
		if hand.id == item.id then
			hand.body:Destroy()
			hands[player] = nil
		end
	end
	if item.place == "World" then
		show(item)
	end
	publish()
end

-- It is worth something else from now on, because somebody used it or waited. The label says so at once.
function StorageService.Reprice(item: Ledger.Item, value: number)
	item.value = math.max(1, math.floor(value + 0.5))
	local body = if item.place == "World" then bodies[item.id] else nil
	local prompt = body and body:FindFirstChildOfClass("ProximityPrompt")
	if prompt then -- the same model, so whoever is picking it up can finish
		prompt.ObjectText = `{title(item)} · {RunText.money(item.value)}`
	end
	publish()
end

-- The model of something that lies around, and the one in somebody's hand.
function StorageService.Body(id: number): BasePart?
	return bodies[id]
end

function StorageService.Shown(player: Player): BasePart?
	return if hands[player] then hands[player].body else nil
end

-- What somebody holds turns to gold: another look and another value, but no mutation.
function StorageService.Gild(item: Ledger.Item, value: number)
	(item :: any).gilded = true
	StorageService.Become(item, item.kind, value)
end

-- The weights of a lock belong to its scale and are nothing to trade.
function StorageService.Weight(id: number): boolean
	return context ~= nil and context.scaleItems ~= nil and context.scaleItems[id] == true
end

-- Where this item is right now: on the floor or in somebody's hands. Nil once it is on a shelf or gone.
function StorageService.Where(item: Ledger.Item): Vector3?
	if item.place == "World" then
		return floor[item.id].Position
	elseif item.place == "Hand" then
		local player = Players:GetPlayerByUserId(item.owner)
		local root = player and Body.root(player)
		return if root then root.Position else nil
	end
	return nil
end

local function after(player: Player, item: Ledger.Item?, ok: boolean, why: string?): boolean
	if ok and item then
		show(item)
		publish()
	elseif why and RunText.Notices[why] then
		StateService.Tell(player, why)
	end
	return ok
end

function StorageService.Grab(player: Player, id: any): boolean
	local item = Ledger.get(ledger, id)
	if not item or item.place ~= "World" or not floor[item.id] or not Body.near(player, floor[item.id].Position, REACH) then
		return false
	end
	local data = Treasures.Rows[item.kind]
	local ok = StorageService.Pocket(player, item, Ledger.grab)
	if ok and not told[-id] and fresh(id) then
		told[-id] = true -- the sound, which is for lesser finds too
		local rank = Items.rank(item.kind)
		if item.m and #item.m > 0 or rank >= 4 then -- what its first grab sounds like, see LootController
			player:SetAttribute("FoundSound", `{rank},{if item.m then #item.m else 0},{id}`)
		end
	end
	if ok and not told[id] and fresh(id) and Mutations.news(item.kind, item.m) then
		told[id] = true
		player:SetAttribute("Found", workspace:GetServerTimeNow()) -- every client lets it sparkle, see LootController
		for _, mate in Players:GetPlayers() do
			StateService.Tell(mate, "Find", `{player.DisplayName}: {title(item)}`)
		end
	end
	if ok and not StorageService.Weight(id) then -- all loot counts, also what is no treasure
		Tally.add(player, "QNew", if item.first then 0 else 1)
		if not item.first and StorageService.Grabbed then
			StorageService.Grabbed(player, item, floor[id].Position)
		end
		item.first = item.first or player.UserId -- a best find is theirs, whoever carries it home
		Tally.add(player, "Grab")
	end
	if ok and data then
		local at = floor[id].Position
		if data.trait == "Loud" then
			noise(at, Treasures.Noise)
		end
		if data.catch and not taken[id] and fresh(id) then
			taken[id] = true
			if context then
				context.stolen = true
			end
			beat[id] = workspace:GetServerTimeNow() + (Treasures.Beats[data.catch] or 0)
			StateService.Tell(player, "Treasure", data.hint)
			if data.catch == "Shackle" then
				player:SetAttribute("SlowUntil", workspace:GetServerTimeNow() + 5)
			elseif data.catch == "Alarm" then
				noise(at, Treasures.Alarm)
			elseif data.catch == "Fare" then
				item.value = math.max(1, item.value - 5)
				publish()
			end
		end
	end
	return ok
end

-- From the floor. Whatever they pick up is what they hold next.
function StorageService.Pocket(player: Player, item: Ledger.Item, how: (Ledger.Ledger, any, any, number?) -> (boolean, string?)): boolean
	if Body.full(player) or player:GetAttribute("Carrying") then
		return after(player, nil, false, "ArmsFull")
	end
	local barred = if StorageService.Barred then StorageService.Barred(player) else nil
	if barred then
		return after(player, nil, false, barred)
	end
	local ok, why = how(ledger, item.id, player.UserId, slotOf(player))
	if ok then
		player:SetAttribute("Slot", item.slot)
	end
	return after(player, item, ok, why)
end

function StorageService.Held(player: Player): Ledger.Item?
	return Ledger.at(ledger, "Hand", player.UserId, slotOf(player))
end

function StorageService.Give(player: Player, kind: string): number?
	local item = Ledger.add(ledger, kind, 0)
	if StorageService.Pocket(player, item, Ledger.grab) then
		return item.id
	end
	Ledger.ruin(ledger, item.id)
	return nil
end

-- Is there a pocket left?
function StorageService.Free(player: Player): boolean
	if Body.full(player) then return false end
	local kit = if ledger.kits and ledger.kits[player.UserId] then 1 else 0
	return #Ledger.carried(ledger, player.UserId) + kit < Ledger.hands(ledger, player.UserId) and not Ledger.heavy(ledger, player.UserId)
end

-- A pocket for a borrowed tool, the one in use when it is empty. False when all are full.
function StorageService.Reserve(player: Player): boolean
	if Body.full(player) then return false end
	local slot = Ledger.reserve(ledger, player.UserId, slotOf(player))
	if slot and not player:GetAttribute("Carrying") then
		player:SetAttribute("Slot", slot)
	end
	return slot ~= nil
end

function StorageService.Release(player: Player)
	Ledger.release(ledger, player.UserId)
	hold(player)
end

-- A disconnect aboard must not strand the only evidence camera.
function StorageService.ReleaseTools(p: Player, ctx: any)
	local changed = false
	for _, item in Ledger.carried(ledger, p.UserId) do
		if item.kind:sub(1, 4) ~= "Tool" then
			continue
		end
		local root = p.Character and p.Character.PrimaryPart
		local mapX, mapZ = 0, 0
		if root then
			mapX, mapZ = Floor.map(root.Position)
		end
		local site = DepthMap.near(ctx.sites, mapX, mapZ)
		if site and Ledger.drop(ledger, p.UserId, item.slot :: number) then
			floor[item.id] = ctx.map.place(Vector3.new(site.x, 0.5, site.z))
			show(item)
			changed = true
		end
	end
	if changed then
		publish()
	end
end

function StorageService.Discard(item: Ledger.Item)
	if item.place == "Hand" then
		Ledger.drop(ledger, item.owner, item.slot :: number)
	end
	StorageService.Eat(item.id)
	publish()
end

-- The player uses another slot, or none with 0. Full arms cannot.
function StorageService.Select(player: Player, slot: any)
	if type(slot) == "number" and slot % 1 == 0 and slot >= 0 and slot <= Ledger.hands(ledger, player.UserId) and not player:GetAttribute("Carrying") then
		player:SetAttribute("Slot", slot)
		hold(player)
	end
end

-- Loot can be put down outside, but not on the capsule floor.
function StorageService.Drop(player: Player, slot: any): boolean
	local root = Body.root(player)
	if not root then
		return false
	end
	StorageService.Select(player, slot) -- the screen may be a moment ahead
	if CapsuleService.Contains(root.Position) then
		if #Ledger.carried(ledger, player.UserId) > 0 then
			StateService.Tell(player, "DropInside")
		end
		return false
	end
	local dropped = StorageService.Lose(player.UserId, root.CFrame, slotOf(player))
	Tally.add(player, "Drop", if dropped then 1 else 0)
	return dropped
end

-- Let go of in a jump or up in the wind, it still ends up on something. from: a point over it. It only ever goes down.
local function laid(item: Ledger.Item, at: CFrame, from: Vector3): CFrame
	local solid, half = under(from), high(item) / 2
	return if solid and solid < at.Y - half - 0.3 then at + Vector3.yAxis * (solid - at.Y + half) else at
end

-- Something broke here, so whatever lay on it comes down. What hung in the air before stays up there, see show.
function StorageService.Settle(at: Vector3, reach: number)
	for _, item in ledger.items do
		local spot, body = floor[item.id], bodies[item.id]
		if item.place ~= "World" or not spot or not body or body:GetAttribute("LunchStill") or hung[item.id] or spot.Y < -400 or ((spot.Position - at) * Vector3.new(1, 0, 1)).Magnitude > reach then
			continue
		end
		local to = laid(item, spot, spot.Position)
		if to == spot then
			continue
		end
		floor[item.id] = to
		body:PivotTo(to)
		tosses(item.id, spot.Position, 0)
	end
end

-- Something round goes on for a few studs, but never through a wall, over an edge or into the capsule.
local function rolled(item: Ledger.Item, from: CFrame, at: CFrame): CFrame
	local way = at.LookVector * Vector3.new(1, 0, 1)
	if way.Magnitude < 0.1 then
		return from
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local people: { Instance } = {}
	for _, player in Players:GetPlayers() do
		table.insert(people, player.Character)
	end
	params.FilterDescendantsInstances = people
	local wall = workspace:Raycast(at.Position, way.Unit * 9, params)
	local far = (if wall then wall.Distance else 9) - 1.5
	local spot = at.Position + way.Unit * far
	local ground = if far > 1 then workspace:Raycast(spot, Vector3.yAxis * -7, params) else nil
	if not ground or math.abs(ground.Position.Y - (from.Y - high(item) / 2)) > 1.5 or CapsuleService.Contains(spot) then
		return from
	end
	return CFrame.new(ground.Position + Vector3.yAxis * high(item) / 2)
end

-- Knocks things loose, wherever their owner is or was: one slot, or everything.
function StorageService.Lose(userId: number, at: CFrame, slot: number?): boolean
	local any = false
	for number = slot or 1, slot or Ledger.hands(ledger, userId) do
		local item = Ledger.drop(ledger, userId, number)
		if item then
			any = true
			local spread = if slot then Vector3.zero else Vector3.new(math.cos(number * 1.57), 0, math.sin(number * 1.57)) * 1.6
			floor[item.id] = CFrame.new(at.Position + spread + Vector3.yAxis * (high(item) / 2 - 2.9))
			local data = Treasures.Rows[item.kind]
			if data and fresh(item.id) then
				if data.trait == "Fragile" and not cracked[item.id] then
					cracked[item.id] = true
					item.value = Treasures.drop(item.kind, item.value)
					local owner = Players:GetPlayerByUserId(userId)
					if owner then
						StateService.Tell(owner, "Treasure", `It cracked. Now it is worth {RunText.money(item.value)}.`)
					end
				end
				if data.trait == "Roll" then
					floor[item.id] = rolled(item, floor[item.id], at)
				elseif data.catch == "Haunt" or data.trait == "Loud" then
					noise(at.Position, 175)
				end
			end
			floor[item.id] = laid(item, floor[item.id], Vector3.new(floor[item.id].X, at.Y, floor[item.id].Z))
			dropped[item.id] = true
			show(item)
			tosses(item.id, (at * CFrame.new(0, 0, -1.3)).Position)
		end
	end
	if any then
		publish()
		if StorageService.Dropped then
			StorageService.Dropped(at.Position)
		end
	end
	return any
end

-- What they hold right now goes somewhere else. Nobody hears it from here. Returns its number.
function StorageService.Fling(player: Player, at: CFrame): number?
	local item = Ledger.drop(ledger, player.UserId, slotOf(player))
	if not item then
		return nil
	end
	if StorageService.Landed then
		StorageService.Landed(at.Position, player)
	end
	local root = Body.root(player)
	floor[item.id] = laid(item, CFrame.new(at.X, at.Y + high(item) / 2 - 2.9, at.Z) * at.Rotation, at.Position)
	dropped[item.id] = true
	show(item)
	tosses(item.id, if root then root.Position else at.Position)
	publish()
	return item.id
end

-- Food that players put down. Creatures only trust food that was not on the shelf a minute ago.
-- all: for whoever eats briefcases, too.
function StorageService.Lures(all: boolean?): { { id: number, meat: boolean, position: Vector3 } }
	local list = {}
	for id in dropped do
		local item = Ledger.get(ledger, id)
		if item and item.place == "World" and (all or RunConfig.Loot[item.kind].food) and floor[id].Y > -400 then
			table.insert(list, { id = id, meat = RunConfig.Loot[item.kind].meat == true, position = floor[id].Position })
		end
	end
	return list
end

-- Everything that lies about, for whoever collects it.
function StorageService.Lying(): { { id: number, position: Vector3, heavy: boolean } }
	local list = {}
	for _, item in ledger.items do
		if item.place == "World" and floor[item.id] and floor[item.id].Y > -400 then
			table.insert(list, { id = item.id, position = floor[item.id].Position, heavy = RunConfig.Loot[item.kind] ~= nil and RunConfig.Loot[item.kind].heavy == true })
		end
	end
	return list
end

-- What lies on the floor and was never picked up, the most common kind first. Heavy things are too good for an offer.
function StorageService.Kinds(): { string }
	local count: { [string]: number }, list = {}, {}
	for _, item in ledger.items do
		if item.place == "World" and item.kind ~= Pen.Kind and not dropped[item.id] and not Treasures.special(item.kind) and not RunConfig.Loot[item.kind].heavy then
			if not count[item.kind] then
				table.insert(list, item.kind)
			end
			count[item.kind] = (count[item.kind] or 0) + 1
		end
	end
	table.sort(list, function(a, b)
		return if count[a] ~= count[b] then count[a] > count[b] else a < b
	end)
	return list
end

-- One kind of loot gets another price while it lies on the floor. Whoever picked it up keeps that price. glow: lit up, but not through walls.
function StorageService.Offer(kind: string, factor: number, glow: boolean)
	for _, item in ledger.items do
		if item.place == "World" and item.kind == kind and bodies[item.id] and (glow and not dropped[item.id] or bodies[item.id]:GetAttribute("Offer")) then
			item.value = math.floor(item.value * factor + 0.5)
			show(item)
			local body = bodies[item.id]
			body:SetAttribute("Offer", if glow then true else nil)
			local light = body:FindFirstChildOfClass("Highlight")
			if glow and light then
				light.OutlineColor, light.FillColor, light.FillTransparency, light.DepthMode = Color3.fromHex("4FD6A0"), Color3.fromHex("4FD6A0"), 0.55, Enum.HighlightDepthMode.Occluded
			end
		end
	end
end

-- What the treasure of a place does to whoever carries it.
local function beats(now: number)
	for id, when in beat do
		local item = Ledger.get(ledger, id)
		if not item or item.place ~= "Hand" or now < when then
			continue
		end
		local p = Players:GetPlayerByUserId(item.owner)
		local root = p and Body.exposed(p)
		if not p or not root or CapsuleService.Contains(root.Position) then
			continue
		end
		local catch = Treasures.Rows[item.kind].catch
		beat[id] = now + (Treasures.Beats[catch] or math.huge)
		if catch == "Heat" then
			p:SetAttribute("SlowUntil", now + 2)
		elseif catch == "Melt" then
			item.value = math.max(1, item.value - 2)
			publish()
		elseif catch == "Crack" and p:GetAttribute("Gait") == "Sprint" then
			item.value = math.max(1, item.value - 3)
			publish()
		elseif catch == "Echo" and root.AssemblyLinearVelocity.Magnitude > 2 then
			noise(root.Position, 120)
		elseif catch == "Encore" and p:GetAttribute("Gait") == "Sprint" then
			noise(root.Position, 160)
		elseif catch == "Jingle" or (catch == "Fizz" and root.AssemblyLinearVelocity.Magnitude < 2) or catch == "Spark" then
			noise(root.Position, 140)
		elseif catch == "Pulse" or catch == "Signal" or catch == "Watch" or catch == "Crown" then
			noise(root.Position, if catch == "Crown" then 900 elseif catch == "Pulse" then 100 else 220)
		end
	end
end

function StorageService.Step(now: number)
	if context then
		beats(now)
	end
end

function StorageService.Tall(kind: string): number
	return LootArt.height(kind)
end

-- What somebody has in their pockets that ok allows, the one in their hand first.
function StorageService.Pockets(userId: number, ok: (Ledger.Item) -> boolean): { Ledger.Item }
	local list, player = {}, Players:GetPlayerByUserId(userId)
	local mine = player and slotOf(player)
	for number = 1, Ledger.hands(ledger, userId) do
		local item = Ledger.at(ledger, "Hand", userId, number)
		if item and ok(item) then
			table.insert(list, if number == mine then 1 else #list + 1, item)
		end
	end
	return list
end

-- Like Steal, from any pocket.
function StorageService.Pick(player: Player, slot: number): (number?, string?)
	local item = Ledger.drop(ledger, player.UserId, slot)
	if not item then
		return nil
	end
	floor[item.id] = CFrame.new(0, -500, 0)
	show(item)
	publish()
	return item.id, item.kind
end

-- Where something lies on the floor. Nil: it is in somebody's hands, or gone.
function StorageService.At(id: number): Vector3?
	local item = Ledger.get(ledger, id)
	return if item and item.place == "World" and floor[id] and floor[id].Y > -400 then floor[id].Position else nil
end

-- Where a thing is, also in somebody's pocket. Nil once it is on a shelf or gone.
function StorageService.Trace(id: number): Vector3?
	local item = Ledger.get(ledger, id)
	return if item then StorageService.Where(item) else nil
end

-- Takes the thing out of somebody's hand. It is nowhere until Return puts it down.
function StorageService.Steal(player: Player): (number?, string?)
	local item = Ledger.drop(ledger, player.UserId, slotOf(player))
	if not item then
		return nil
	end
	floor[item.id] = CFrame.new(0, -500, 0)
	show(item)
	publish()
	return item.id, item.kind
end

function StorageService.Hop(id: number)
	local at = StorageService.At(id)
	if at then tosses(id, at + Vector3.yAxis, 3) end
end

-- Keep the World ledger entry for the usual end-of-contract sweep.
function StorageService.File(id: number): boolean
	if not StorageService.At(id) or StorageService.Weight(id) or (bodies[id] and bodies[id]:GetAttribute("LunchStill")) then return false end
	local item = Ledger.get(ledger, id)
	if not item then return false end
	floor[id] = CFrame.new(0, -500, 0)
	show(item)
	return true
end

function StorageService.Return(id: number, at: Vector3)
	if bodies[id] and bodies[id]:GetAttribute("LunchStill") then return end
	local item = Ledger.get(ledger, id)
	if item and item.place == "World" then
		local spot, body = CFrame.new(at + Vector3.yAxis * (high(item) / 2)), bodies[id]
		floor[id] = spot
		if body and moving[id] then -- the end of its way. The same model, so that it does not jump there
			hung[id] = hangs(item, spot)
			body:PivotTo(spot)
			glides(id, body)
		else
			local from = if body and body.Position.Y > -400 then body.Position else nil
			show(item)
			if from and (from - spot.Position).Magnitude < 30 then -- knocked over there, and not conjured up
				tosses(id, from)
			end
		end
	end
end

-- How high its model stands, for whoever lets it sink.
function StorageService.High(id: number): number
	local item = Ledger.get(ledger, id)
	return if item then high(item) else 0
end

-- Something carries it through the air. Its model stays the same one, so whoever is picking it up can finish.
Stop.watch(function(inside)
	local caught = {}
	for _, item in StorageService.Lying() do
		local body = bodies[item.id]
		if body and inside(item.position) then
			body:SetAttribute("LunchStill", true)
			table.insert(caught, body)
		end
	end
	return function()
		for _, body in caught do body:SetAttribute("LunchStill", nil) end
	end
end)

function StorageService.Float(id: number, at: Vector3)
	if bodies[id] and bodies[id]:GetAttribute("LunchStill") then return end
	local item, body = Ledger.get(ledger, id), bodies[id]
	if item and body and item.place == "World" then
		floor[id] = CFrame.new(at + Vector3.yAxis * (high(item) / 2)) * floor[id].Rotation
		body:PivotTo(floor[id])
		glides(id, body)
	end
end

-- Whatever has not been moved for a moment lies still, and no screen has to look at it any more.
function StorageService.Still(now: number)
	for id, last in moving do
		if now - last > REST then
			moving[id] = nil
			if bodies[id] then
				CollectionService:RemoveTag(bodies[id], Glide.Moves)
			end
		end
	end
end

-- Something slides it across the floor and has moved its model already.
function StorageService.Moved(id: number, at: CFrame)
	if bodies[id] and bodies[id]:GetAttribute("LunchStill") and floor[id] then bodies[id]:PivotTo(floor[id]) return end
	if floor[id] then
		floor[id] = at
		if bodies[id] then
			glides(id, bodies[id])
		end
	end
end

function StorageService.Erase(id: number): number?
	if not StorageService.At(id) then return nil end
	local item = Ledger.ruin(ledger, id)
	if not item then return nil end
	show(item)
	publish()
	return item.value
end

function StorageService.Eat(id: number)
	local item = Ledger.ruin(ledger, id)
	if item then
		show(item)
	end
end

local function shelfInReach(player: Player, place: any): boolean
	local parts = CapsuleService.Parts()
	if place == "Locker" then
		local seat = player:GetAttribute("Seat")
		return seat ~= nil and Body.near(player, parts.lockers[seat].part.Position, REACH)
	elseif place == "Cargo" then
		return Body.near(player, parts.cargo[1].part.Position, REACH) or Body.near(player, parts.cargo[2].part.Position, REACH)
	end
	return false
end

local function tool(item: Ledger.Item?): boolean
	return item ~= nil and item.kind:sub(1, 4) == "Tool" -- borrowed for one contract, so it never goes onto a shelf
end

-- From one place on the storage screen to another. Without a slot it takes the first free one, a slot in use means the two change places.
function StorageService.Move(player: Player, id: any, place: any, slot: any?): boolean
	local item = Ledger.get(ledger, id)
	if not item or not Body.root(player) then
		return false
	end
	local from, fromSlot = item.place, item.slot
	for _, shelf in { from :: any, place } do
		if shelf ~= "Hand" and not shelfInReach(player, shelf) then
			return false
		end
	end
	local other = if type(slot) == "number" then Ledger.at(ledger, place, if place == "Cargo" then nil else player.UserId, slot) else nil
	if from ~= place then
		if tool(item) or tool(other) then
			return after(player, nil, false, "ToolStays")
		elseif (place == "Hand" or other) and not Ledger.heavy(ledger, player.UserId) then -- something comes into the hands
			local barred = if Body.full(player) or player:GetAttribute("Carrying") then "ArmsFull" elseif StorageService.Barred then StorageService.Barred(player) else nil
			if barred then
				return after(player, nil, false, barred)
			end
		end
	end
	local using = slotOf(player)
	local ok, why = Ledger.move(ledger, player.UserId, id, place, slot)
	if ok and other and other ~= item then
		show(other)
	end
	if ok and place == "Hand" and (from ~= place or using == fromSlot) then -- they hold what they just took, and keep holding what they held
		player:SetAttribute("Slot", item.slot)
	end
	return after(player, item, ok, why)
end

-- The pneumatic post of the hospital: what they hold goes to the first free place in the capsule's cargo. Small things only. Gives false
-- and why when nothing went.
function StorageService.Post(player: Player): (boolean, string?)
	local item = StorageService.Held(player)
	if not item or tool(item) then
		return false, "NothingToPost"
	elseif RunConfig.Loot[item.kind].heavy then
		return false, "TooBig"
	end
	local ok, why = Ledger.move(ledger, player.UserId, item.id, "Cargo")
	if ok then
		show(item)
		publish()
	end
	return ok, why
end

-- Everything in their pockets onto one shelf.
function StorageService.StoreAll(player: Player, place: any)
	if (place ~= "Locker" and place ~= "Cargo") or not shelfInReach(player, place) then
		return
	end
	for _, item in Ledger.carried(ledger, player.UserId) do
		if not tool(item) then
			local ok, why = Ledger.move(ledger, player.UserId, item.id, place)
			if ok then
				show(item)
			elseif why then
				StateService.Tell(player, why)
				break
			end
		end
	end
	publish()
end

-- A new character, or arms that just became free or full.
function StorageService.Refresh(player: Player)
	hold(player)
end

function StorageService.Sweep(): number
	local lost = Ledger.sweep(ledger)
	for _, item in ledger.items do
		if item.place == "Lost" and bodies[item.id] then
			show(item)
		end
	end
	publish()
	return lost
end

-- Call after a capsule is built. The prompt opens the storage screen, and everything else happens there.
function StorageService.Hook()
	local parts = CapsuleService.Parts()
	for seat, shelf in parts.lockers do
		shelf.prompt.Triggered:Connect(function(player)
			if player:GetAttribute("Seat") == seat then
				StateService.Tell(player, "OpenShelf", "Locker")
			else
				StateService.Tell(player, "NotYours")
			end
		end)
	end
	for _, shelf in parts.cargo do
		shelf.prompt.Triggered:Connect(function(player)
			StateService.Tell(player, "OpenShelf", "Cargo")
		end)
	end
end

function StorageService.Start()
	task.spawn(function() -- without the harder rules nobody calls Step
		while true do
			task.wait(0.25)
			StorageService.Still(os.clock())
			if not context and next(beat) then
				beats(workspace:GetServerTimeNow())
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		hands[player], heavy[player] = nil, nil
	end)
end

return StorageService
