--!strict
-- Shows the Ledger in the world: loot on the floor, in hands and on cargo shelves. Every change goes through the Ledger first.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Ledger = require(script.Parent.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)

local StorageService = {}

StorageService.Barred = nil :: ((Player) -> string?)? -- why somebody cannot pick anything up right now, as a notice
StorageService.Dropped = nil :: ((Vector3) -> ())? -- something hit the floor, so somebody may have heard it

local REACH = 11 -- a little more than the prompts, to forgive lag
local ledger: Ledger.Ledger = Ledger.new(RunConfig)
local bodies: { [number]: BasePart } = {} -- on the floor and on cargo shelves
local hands: { [Player]: { id: number, character: Model, body: BasePart } } = {} -- the one thing each player shows
local heavy: { [Player]: boolean } = {} -- whose arms are full because of loot
local floor: { [number]: CFrame } = {} -- where loose items lie
local dropped: { [number]: boolean } = {} -- loose items that somebody put down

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
		player:SetAttribute("Carrying", if big then RunConfig.Loot[big.kind].name else nil)
	end
	local item = Ledger.at(ledger, "Hand", player.UserId, slotOf(player))
	if item and not big and player:GetAttribute("Carrying") then -- a teammate or the chicken is in the way
		item = nil
	end
	player:SetAttribute("Holding", if item then item.kind else nil)
	local root, character = Body.root(player), player.Character
	local now = hands[player]
	if now and item and now.id == item.id and now.character == character and now.body.Parent then
		return
	elseif now then
		now.body:Destroy()
		hands[player] = nil
	end
	if not item or not root or not character then
		return
	end
	local body = LootArt.make(item.kind)
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local weld = Instance.new("Weld")
	if big or not hand then
		weld.Part0, weld.C0 = root, CFrame.new(0, 0.1, -1.2 - body.Size.Z / 2)
	else
		weld.Part0, weld.C0 = hand :: BasePart, CFrame.new(0, -(hand :: BasePart).Size.Y / 2 - 0.1, -0.1) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, body.Size.Y * 0.35, -body.Size.Z * 0.2)
	end
	weld.Part1, weld.Parent = body, body
	body.Anchored = false
	body.Parent = character
	hands[player] = { id = item.id, character = character, body = body }
end

local function show(item: Ledger.Item)
	if bodies[item.id] then
		bodies[item.id]:Destroy()
		bodies[item.id] = nil
	end
	if item.place == "World" then
		local body = LootArt.make(item.kind)
		body:SetAttribute("Item", item.id)
		body.CFrame = floor[item.id]
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = `{RunConfig.Loot[item.kind].name} · {RunText.money(item.value)}`, if RunConfig.Loot[item.kind].heavy then "Lift" else "Pick up"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = if RunConfig.Loot[item.kind].heavy then 0.5 else 0, 8, false
		prompt.Parent = body
		prompt.Triggered:Connect(function(player)
			StorageService.Grab(player, item.id)
		end)
		local glow = Instance.new("Highlight")
		glow.FillTransparency, glow.OutlineColor, glow.DepthMode = 1, Color3.fromHex("FFC93A"), Enum.HighlightDepthMode.Occluded
		glow.Parent = body
		body.Parent = workspace:FindFirstChild("ContractMap") or workspace
		bodies[item.id] = body
	elseif item.place == "Cargo" then
		local body = LootArt.make(item.kind)
		body.CFrame = CapsuleService.Parts().slots[item.slot :: number] * CFrame.new(0, body.Size.Y / 2, 0)
		body.Parent = CapsuleService.Parts().model
		bodies[item.id] = body
	end
end

local function publish()
	local list = {}
	for _, item in ledger.items do
		if item.place == "Hand" or item.place == "Locker" or item.place == "Cargo" then
			table.insert(list, { id = item.id, kind = item.kind, value = item.value, place = item.place, owner = item.owner, slot = item.slot })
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
	ledger = new
	table.clear(floor)
	table.clear(dropped)
	for _, item in ledger.items do
		show(item)
	end
	publish()
end

function StorageService.Ledger(): Ledger.Ledger
	return ledger
end

-- What would survive if the run stopped now. Loose loot belongs to the contract, so it does not count.
function StorageService.Snapshot(): { Ledger.Item }
	local copy = Ledger.save(ledger)
	for _, item in copy do
		if item.place == "World" then
			item.place = "Lost"
		end
	end
	return copy
end

function StorageService.Spawn(kind: string, value: number, at: CFrame): (Ledger.Item, BasePart?)
	local item = Ledger.add(ledger, kind, value)
	floor[item.id] = at
	show(item)
	return item, bodies[item.id]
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
	if not item or item.place ~= "World" or not Body.near(player, floor[item.id].Position, REACH) then
		return false
	end
	return StorageService.Pocket(player, item, Ledger.grab)
end

-- From the floor or a shelf. Whatever they pick up is what they hold next.
function StorageService.Pocket(player: Player, item: Ledger.Item, how: (Ledger.Ledger, any, any, number?) -> (boolean, string?)): boolean
	if player:GetAttribute("Carrying") then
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

-- The player uses another slot, or none with 0. Full arms cannot.
function StorageService.Select(player: Player, slot: any)
	if type(slot) == "number" and slot % 1 == 0 and slot >= 0 and slot <= RunConfig.HandSlots and not player:GetAttribute("Carrying") then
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
	return StorageService.Lose(player.UserId, root.CFrame, slotOf(player))
end

-- Knocks things loose, wherever their owner is or was: one slot, or everything.
function StorageService.Lose(userId: number, at: CFrame, slot: number?): boolean
	local any = false
	for number = slot or 1, slot or RunConfig.HandSlots do
		local item = Ledger.drop(ledger, userId, number)
		if item then
			any = true
			local spread = if slot then Vector3.zero else Vector3.new(math.cos(number * 1.57), 0, math.sin(number * 1.57)) * 1.6
			floor[item.id] = CFrame.new(at.Position + spread + Vector3.yAxis * (LootArt.height(item.kind) / 2 - 2.9))
			dropped[item.id] = true
			show(item)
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
	floor[item.id] = CFrame.new(at.X, at.Y + LootArt.height(item.kind) / 2 - 2.9, at.Z) * at.Rotation
	dropped[item.id] = true
	show(item)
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
function StorageService.Lying(): { { id: number, position: Vector3 } }
	local list = {}
	for _, item in ledger.items do
		if item.place == "World" and floor[item.id] and floor[item.id].Y > -400 then
			table.insert(list, { id = item.id, position = floor[item.id].Position })
		end
	end
	return list
end

-- What lies on the floor and was never picked up, the most common kind first. Heavy things are too good for an offer.
function StorageService.Kinds(): { string }
	local count: { [string]: number }, list = {}, {}
	for _, item in ledger.items do
		if item.place == "World" and not dropped[item.id] and not RunConfig.Loot[item.kind].heavy then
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

-- One kind of loot gets another price while it lies on the floor. Whoever picked it up keeps that price. glow: seen through the shelves.
function StorageService.Offer(kind: string, factor: number, glow: boolean)
	for _, item in ledger.items do
		if item.place == "World" and item.kind == kind and bodies[item.id] and (glow and not dropped[item.id] or bodies[item.id]:GetAttribute("Offer")) then
			item.value = math.floor(item.value * factor + 0.5)
			show(item)
			local body = bodies[item.id]
			body:SetAttribute("Offer", if glow then true else nil)
			local light = body:FindFirstChildOfClass("Highlight")
			if glow and light then
				light.OutlineColor, light.FillColor, light.FillTransparency, light.DepthMode = Color3.fromHex("4FD6A0"), Color3.fromHex("4FD6A0"), 0.55, Enum.HighlightDepthMode.AlwaysOnTop
			end
		end
	end
end

function StorageService.High(kind: string): number
	return LootArt.height(kind)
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

function StorageService.Return(id: number, at: Vector3)
	local item = Ledger.get(ledger, id)
	if item and item.place == "World" then
		floor[id] = CFrame.new(at + Vector3.yAxis * (LootArt.height(item.kind) / 2))
		show(item)
	end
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

-- One slot onto a shelf, for the screen.
function StorageService.Store(player: Player, place: any, slot: any?): boolean
	if not shelfInReach(player, place) then
		return false
	end
	local item = Ledger.at(ledger, "Hand", player.UserId, slotOf(player))
	return after(player, item, Ledger.store(ledger, player.UserId, slotOf(player), place, slot))
end

function StorageService.Take(player: Player, id: any): boolean
	local item = Ledger.get(ledger, id)
	if not item or not shelfInReach(player, item.place) then
		return false
	end
	return StorageService.Pocket(player, item, Ledger.take)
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

-- Call after a capsule is built. One press puts away everything you carry. With nothing to put away, or no room, the shelf opens.
function StorageService.Hook()
	local parts = CapsuleService.Parts()
	local function use(player: Player, place: string)
		local stored, full = false, false
		for _, item in Ledger.carried(ledger, player.UserId) do
			if Ledger.store(ledger, player.UserId, item.slot :: number, place) then
				stored = true
				show(item)
			else
				full = true
			end
		end
		if stored then
			publish()
		else
			StateService.Tell(player, "OpenShelf", place)
		end
		if full then
			StateService.Tell(player, "Full")
		end
	end
	for seat, shelf in parts.lockers do
		shelf.prompt.Triggered:Connect(function(player)
			if player:GetAttribute("Seat") == seat then
				use(player, "Locker")
			else
				StateService.Tell(player, "NotYours")
			end
		end)
	end
	for _, shelf in parts.cargo do
		shelf.prompt.Triggered:Connect(function(player)
			use(player, "Cargo")
		end)
	end
end

function StorageService.Start()
	Players.PlayerRemoving:Connect(function(player)
		hands[player], heavy[player] = nil, nil
	end)
end

return StorageService
