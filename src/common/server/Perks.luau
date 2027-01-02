--!strict
-- A player's profile while they are here, in the lobby and on a run. Reads it when they arrive and turns it into attributes, so that no
-- other code has to know what a shop or a pass is: Perk... (helps), Set... (settings), Equip... (looks), Pass... and Bag... (supplies).
-- It also takes changed settings, and tells the client about its own profile. The list of attributes is in docs/plans/LOBBY_SYSTEM.md.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bank = require(script.Parent.Bank)
local Career = require(script.Parent.Career)
local Clock = require(script.Parent.Clock)
local GiftDesk = require(script.Parent.GiftDesk)
local PassDesk = require(script.Parent.PassDesk)
local Profile = require(script.Parent.Profile)
local Daily = require(ReplicatedStorage.Common.Daily)
local Gear = require(ReplicatedStorage.Common.Gear)
local Levels = require(ReplicatedStorage.Common.Levels)
local Passes = require(ReplicatedStorage.Common.Passes)
local Rows = require(ReplicatedStorage.Common.Rows)
local Settings = require(ReplicatedStorage.Common.Settings)
local Shop = require(ReplicatedStorage.Common.Shop)
local TimeCard = require(ReplicatedStorage.Common.TimeCard)
local Vault = require(script.Parent.Vault)
local Watcher = require(script.Parent.Watcher)

local Perks = {}

type Guest = {
	userId: number, profile: Shop.Profile, coins: number, loaded: boolean,
	run: string?, packed: boolean, packing: boolean, -- which run they are on, and whether the bag has been unpacked for it
	pending: { [string]: any }, dueAt: number, saving: boolean, -- settings that are not saved yet
	asked: { number }, visit: string, since: number, -- this stay in the lobby, for the time in their profile
	watch: Clock.Watch, ready: number, keepAt: number, -- the time clock: how many parcels and stamps wait, and when to save its time again
}
local guests: { [Player]: Guest } = {}
local where, started = "Lobby", false
local office: Folder?
local writes = 0 -- on their way to Roblox

local WAIT = 4 -- seconds a changed setting waits for others before it is saved
local HURT, SNACK = 35, 45 -- the biscuit is eaten below this health, and gives this much

-- The folder both sides talk through. Made when somebody first asks for it.
function Perks.office(): Folder
	if not office then
		local folder = Instance.new("Folder")
		folder.Name = "Office"
		for _, name in { "Settings", "News" } do
			local remote = Instance.new("RemoteEvent")
			remote.Name, remote.Parent = name, folder
		end
		folder.Parent = ReplicatedStorage
		office = folder
	end
	return office :: Folder
end

local function news(player: Player, what: string, value: any)
	if player.Parent then
		(Perks.office():FindFirstChild("News") :: RemoteEvent):FireClient(player, what, value)
	end
end

-- What the owner may see of their own profile.
function Perks.view(player: Player): { [string]: any }
	local guest = guests[player]
	local profile = if guest then guest.profile else Shop.fill(nil)
	local passes = PassDesk.owned(player)
	local coins = if guest then guest.coins else 0
	return { cash = Profile.purse(profile, coins), earned = Profile.earned(profile, coins), owned = profile.owned, supplies = profile.supplies, kit = profile.kit, skills = profile.skills, equipped = Shop.worn(profile, passes), passes = passes, stats = profile.stats, credits = profile.credits, best = profile.best, daily = profile.daily, quests = profile.quests, level = Shop.level(profile) }
end

-- Their own way up: level, index, bonuses and what is new. See docs/plans/PROGRESSION.md.
function Perks.career(player: Player): { [string]: any }
	return Career.view(Perks.profile(player))
end

-- As it was last read or written. An empty one until then.
function Perks.profile(player: Player): Shop.Profile
	local guest = guests[player]
	return if guest then guest.profile else Shop.fill(nil)
end

-- What the Bank has paid them.
function Perks.coins(player: Player): number
	local guest = guests[player]
	return if guest then guest.coins else 0
end

-- What they have collected, see Index.
function Perks.book(player: Player): { [string]: { number } }
	return Perks.profile(player).index
end

-- What is in their stash, for everybody: how much, and what stands in their office.
function Perks.stash(player: Player, account: Bank.Account)
	if player.Parent then
		player:SetAttribute("Stash", #account.stash)
		local kinds = {}
		for _, thing in account.stash do
			table.insert(kinds, thing.k)
		end
		Rows.show(kinds)
		local shown = Bank.shown(account, Career.view(Perks.profile(player)).stands)
		player:SetAttribute("Shown", if #shown > 0 then HttpService:JSONEncode(shown) else nil)
	end
end

local function money(player: Player, guest: Guest)
	if where == "Lobby" and player.Parent then
		local stats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
		local cash = stats:FindFirstChild("Cash") or Instance.new("IntValue")
		stats.Name, cash.Name = "leaderstats", "Cash";
		(cash :: IntValue).Value = Profile.purse(guest.profile, guest.coins)
		cash.Parent, stats.Parent = stats, player
	end
end

local RAINBOW = { "FF6B6B", "FFC14D", "F8F272", "6BE88A", "62B8FF", "B78CFF" }
local function colours(item: Shop.Item): ColorSequence
	if item.color == "Rainbow" then
		local points = {}
		for index, hex in RAINBOW do
			points[index] = ColorSequenceKeypoint.new((index - 1) / (#RAINBOW - 1), Color3.fromHex(hex))
		end
		return ColorSequence.new(points)
	end
	local first = Color3.fromHex(item.color :: string)
	return ColorSequence.new(first, if item.color2 then Color3.fromHex(item.color2) else first)
end

-- The ribbon behind somebody. Every client may hide it by its tag.
local function dress(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local item = Shop.get(player:GetAttribute("EquipTrail"))
	local old = root:FindFirstChild("StyleTrail")
	if old and old:GetAttribute("Item") == (item and item.id) then
		return
	end
	for _, name in { "StyleTrail", "StyleTrailTop", "StyleTrailLow" } do
		local piece = root:FindFirstChild(name)
		if piece then
			piece:Destroy()
		end
	end
	if not item then
		return
	end
	local top, low, trail = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
	top.Name, top.Position, top.Parent = "StyleTrailTop", Vector3.new(0, 0.7, 0.5), root
	low.Name, low.Position, low.Parent = "StyleTrailLow", Vector3.new(0, -0.9, 0.5), root
	trail.Name, trail.Attachment0, trail.Attachment1, trail.Color = "StyleTrail", top, low, colours(item)
	trail.Lifetime, trail.MinLength, trail.LightEmission, trail.LightInfluence, trail.FaceCamera = 0.7, 0.15, 0.25, 0.6, false
	trail.Transparency = NumberSequence.new(0.35, 1)
	trail.WidthScale = NumberSequence.new(1, 0.25)
	trail:SetAttribute("Item", item.id)
	trail:SetAttribute("Owner", player.UserId)
	trail:AddTag("StyleTrail")
	trail.Parent = root
end

local function source(player: Player, guest: Guest): Shop.Source
	local pack = guest.profile.pack
	return { profile = guest.profile, passes = PassDesk.owned(player), pack = if guest.run and pack and pack.run == guest.run then pack else nil }
end

local function set(on: Instance, name: string, value: any)
	if on:GetAttribute(name) ~= value then
		on:SetAttribute(name, value)
	end
end

-- What of Gear they have with them on this run, by slot. In Studio the Workspace attribute DevGear puts other things in, such as
-- "BubbleWrap,GrapplingStapler:3,Overtime,Stamp:2", a number for the grade.
local function packed(player: Player): { [string]: { id: string, grade: number } }
	local guest = guests[player]
	local wish = if Vault.IsStandIn then workspace:GetAttribute("DevGear") else nil
	if type(wish) ~= "string" then
		return if guest then Shop.loadout(guest.profile) else {}
	end
	local list, items, skills = {}, 0, 0
	for id, grade in string.gmatch(wish, "(%a+):?(%d*)") do
		local row = Gear.get(id)
		if row and row.ready then
			if row.kind == "Item" then
				items += 1
			else
				skills += 1
			end
			list[if row.kind == "Item" then `Item{items}` else `Skill{skills}`] = { id = id, grade = math.clamp(tonumber(grade) or 1, 1, #row.grades) }
		end
	end
	return list
end

Perks.Lent = nil :: ((Player) -> { [string]: string })? -- what they have found in this run, by slot, see GearService

-- The grade at which somebody handles this thing: their own, or the first.
function Perks.skill(player: Player, id: string): number
	local guest, row = guests[player], Gear.get(id)
	return if guest and row then math.clamp(guest.profile.owned[id] or 1, 1, #row.grades) else 1
end

-- What is in their slots: what they brought along, and in the empty ones what they have found.
function Perks.loadout(player: Player): { [string]: { id: string, grade: number } }
	local list = packed(player)
	for slot, id in if Perks.Lent then Perks.Lent(player) else {} do
		if not list[slot] then
			list[slot] = { id = id, grade = Perks.skill(player, id) }
		end
	end
	return list
end

-- An open slot for something found, or nil. The second answer: their bag is not packed yet, so nobody knows.
function Perks.free(player: Player, kind: string): (string?, boolean?)
	local guest = guests[player]
	if not guest or not guest.loaded or not guest.run or not guest.packed then
		return nil, true
	end
	local along, pack = Perks.loadout(player), guest.profile.pack
	if kind == "Item" then
		for slot = 1, Shop.Fits.Items do
			local id = guest.profile.kit[tostring(slot)]
			local left = if id and pack and pack.run == guest.run then pack.items[id] or 0 else 0
			if not along[`Item{slot}`] and left <= 0 then
				return `Item{slot}`
			end
		end
	else
		for slot, opens in Shop.Fits.Skills do
			if not along[`Skill{slot}`] and Shop.level(guest.profile) >= opens then
				return `Skill{slot}`
			end
		end
	end
	return nil
end

-- Writes down everything that follows from who is here and what they have. Cheap, so it is done for everybody after every change.
local function apply()
	local crew, order = {}, {}
	for player, guest in guests do
		if where == "Run" then
			table.insert(crew, source(player, guest))
		end
		table.insert(order, player)
	end
	for player, guest in guests do
		local me = source(player, guest)
		for name, value in Shop.perks(me, if where == "Run" then crew else { me }) do
			set(player, name, value)
		end
		local worn = Shop.worn(guest.profile, me.passes)
		for _, slot in Shop.Slots do
			if not table.find(Shop.Cabin, slot) then
				set(player, "Equip" .. slot, worn[slot])
			end
		end
		for pass, has in me.passes do
			set(player, "Pass" .. pass, if has then true else nil)
		end
		for _, id in Shop.Moments do
			set(player, "Bag" .. id, if me.pack and (me.pack.items[id] or 0) > 0 then me.pack.items[id] else nil)
		end
		local along = if guest.run then Perks.loadout(player) else {}
		for slot = 1, Shop.Fits.Items do -- the item slots on the screen of a run: what it is, and 0 once it is used up
			local id, active = guest.profile.kit[tostring(slot)], along[`Item{slot}`]
			local left = if id and me.pack then me.pack.items[id] else nil
			set(player, "Item" .. slot, if active then active.id elseif left then id else nil)
			set(player, "ItemGrade" .. slot, if active then active.grade else nil)
			if not active then -- an item of Gear has uses in each contract, GearService counts them
				set(player, "ItemLeft" .. slot, left)
			end
		end
		for slot = 1, #Shop.Fits.Skills do
			local active = along[`Skill{slot}`]
			set(player, "Skill" .. slot, if active then active.id else nil)
			set(player, "SkillGrade" .. slot, if active then active.grade else nil)
		end
		set(player, "ProfileReady", guest.loaded or nil)
		if guest.loaded then
			local state = Career.state(guest.profile)
			set(player, "Level", state.level)
			set(player, "Stars", state.stars)
			set(player, "Rank", Levels.Ranks[state.rank].id)
		end
		dress(player)
	end
	if where == "Run" then -- the lowest seat with something for a spot decides
		table.sort(order, function(a, b)
			local x, y = a:GetAttribute("Seat") or 99, b:GetAttribute("Seat") or 99
			return if x == y then a.UserId < b.UserId else x < y
		end)
		for _, slot in Shop.Cabin do
			local choice: string?
			for _, player in order do
				choice = choice or Shop.worn(guests[player].profile, PassDesk.owned(player))[slot]
			end
			set(Perks.office(), "Cabin" .. slot, choice)
		end
	end
end

Perks.refit = apply -- after something was found or used up

local function showSettings(player: Player, guest: Guest)
	for id, value in Settings.all(guest.profile.settings) do
		local mine = guest.pending[id]
		set(player, "Set" .. id, if mine == nil then value else mine)
	end
end

local lunch: (Player, Guest) -> ()

-- The time clock ------------------------------------------------------------------------------------------------------------------------

-- They pressed something, so they are not asleep.
function Perks.press(player: Player)
	if guests[player] then
		Clock.press(guests[player].watch)
	end
end

function Perks.awake(player: Player): boolean
	return guests[player] ~= nil and Clock.awake(guests[player].watch)
end

-- ClockReady, ClockNext and ClockPunch, for the button in the lobby. Returns how many things wait.
local function chime(player: Player, guest: Guest): number
	if where ~= "Lobby" or not guest.loaded then
		return 0
	end
	local state, today = Clock.live(guest.profile.clock, guest.visit, guest.watch), Clock.day()
	local count, left = TimeCard.waiting(state, today)
	set(player, "ClockPunch", if today > state.day then true else nil)
	set(player, "ClockReady", count)
	local at = if left then workspace:GetServerTimeNow() + left else nil -- moves on with the time while they are asleep
	local old = player:GetAttribute("ClockNext")
	if (at == nil) ~= (old == nil) or (at and old and math.abs(at - old) > 2) then
		player:SetAttribute("ClockNext", at)
	end
	return count
end

function Perks.clock(player: Player): { [string]: any }
	local guest = guests[player]
	local view = TimeCard.view(if guest then Clock.live(guest.profile.clock, guest.visit, guest.watch) else TimeCard.clean(nil), Clock.day())
	view.left = Daily.left(os.time())
	return view
end

-- Yields. what: nil for the stamp, or the number of a parcel. Returns the reward and the money instead of things without room, or nil and why not.
function Perks.take(player: Player, what: number?): (TimeCard.Reward?, string?, number)
	local guest = guests[player]
	if not guest or not guest.loaded or where ~= "Lobby" then
		return nil, "Busy", 0
	end
	local reward, why, profile, instead = Profile.clock(guest.userId, what, Clock.day(), guest.visit, guest.watch.days, Perks.ticket())
	Perks.update(player, profile)
	if reward then
		local card = TimeCard.clean(profile.clock)
		Watcher.clock(player, if what then "Parcel" else "Punch", what or card.at, card.full)
	end
	return reward, why, instead
end

-- A newer state of somebody's profile, right after it was saved. A slower answer must not bring back the past, nor a supply that was
-- used a moment ago.
function Perks.update(player: Player, profile: Shop.Profile?, coins: number?)
	local guest = guests[player]
	if not guest then
		return
	end
	if profile and profile.rev >= guest.profile.rev then
		local old, new = guest.profile.pack, profile.pack
		if old and new and old.run == new.run then
			for id, left in old.items do
				new.items[id] = math.min(new.items[id] or 0, left)
			end
		end
		local given = profile.extra - guest.profile.extra
		guest.profile = profile
		for id in profile.owned do
			Rows.show({ id })
		end
		if guest.loaded and given > 0 then
			Watcher.money(player, given, Profile.purse(profile, math.max(guest.coins, coins or 0)), "Gameplay", "Rewards")
		end
		PassDesk.gifted(player, Shop.gifted(profile))
	end
	guest.coins = math.max(guest.coins, coins or 0)
	money(player, guest)
	apply()
	guest.ready = chime(player, guest)
	lunch(player, guest)
end

function Perks.tell(player: Player)
	news(player, "View", Perks.view(player))
	news(player, "Career", Perks.career(player))
end

-- Reads money and profile again and tells the client. Yields. Returns what the bank holds, or nil when Roblox did not answer.
function Perks.refresh(player: Player): Bank.Account?
	local ok, account = pcall(Bank.read, player.UserId)
	local good, profile = pcall(Profile.read, player.UserId)
	if ok and good then
		Perks.update(player, profile, account.coins)
		Perks.tell(player)
		return account
	end
	return nil
end

-- Settings --------------------------------------------------------------------------------------------------------------------------

local function save(guest: Guest): boolean
	if guest.saving or not next(guest.pending) then
		return false
	end
	local list = guest.pending
	guest.pending, guest.saving = {}, true
	writes += 1
	local ok, result = pcall(Profile.settings, guest.userId, list)
	writes -= 1
	guest.saving = false
	if ok then
		if result.rev > guest.profile.rev then
			guest.profile.settings = result.settings
		end
	else
		warn("[Perks] settings could not be saved:", result)
		for id, value in list do
			if guest.pending[id] == nil then -- a newer choice wins
				guest.pending[id] = value
			end
		end
		guest.dueAt = os.clock() + 15
	end
	return ok
end

-- The time of this visit. In a run the run counts it.
local function stay(guest: Guest): Shop.Profile?
	if where == "Lobby" and guest.loaded then
		writes += 1
		local ok, profile = pcall(Profile.stayed, guest.userId, guest.visit, os.clock() - guest.since, guest.watch.days)
		writes -= 1
		return if ok then profile else nil
	end
	return nil
end

local KEEP = 600 -- seconds after which the time is saved without a reason, for a server that falls over

-- Once a second. The time is saved when a parcel gets ready, when a day ends and now and then, so a crash costs little.
local function tick(player: Player, guest: Guest)
	local watch, today = guest.watch, Clock.day()
	Clock.look(watch, player)
	if not guest.loaded or where ~= "Lobby" then
		return
	end
	local over = false
	for day in watch.days do
		over = over or day < today
	end
	local before, now = guest.ready, os.clock()
	guest.ready = chime(player, guest)
	if guest.keepAt == 0 then
		guest.keepAt = now + KEEP
	elseif (guest.ready > before and now > guest.keepAt - KEEP + 30) or (over and now > guest.keepAt - KEEP + 30) or now >= guest.keepAt then
		guest.keepAt = now + KEEP
		task.spawn(function()
			local profile = stay(guest)
			if profile and guests[player] == guest then
				for day in table.clone(watch.days) do -- what was over before this save is in it
					watch.days[day] = if day < today then nil else watch.days[day]
				end
				local more = profile.extra > guest.profile.extra
				Perks.update(player, profile)
				if more then -- parcels of yesterday
					Perks.tell(player)
				end
			end
		end)
	end
end

local function onSetting(player: Player, id: any, value: any)
	local guest = guests[player]
	if not guest then
		return
	end
	local now = os.clock()
	while guest.asked[1] and now - guest.asked[1] > 2 do
		table.remove(guest.asked, 1)
	end
	local good = Settings.clean(id, value)
	if #guest.asked >= 80 or good == nil then
		return
	end
	table.insert(guest.asked, now)
	Clock.press(guest.watch)
	guest.pending[id] = good
	guest.dueAt = now + WAIT
	set(player, "Set" .. id, good)
end

-- Before a teleport, so that the next place reads what was just chosen. Yields, but never long.
function Perks.flush(players: { Player })
	local open = 0
	for _, player in players do
		local guest = guests[player]
		if guest and (guest.saving or next(guest.pending)) then
			open += 1
			task.spawn(function()
				while guest.saving do
					task.wait(0.1)
				end
				save(guest)
				open -= 1
			end)
		end
	end
	local limit = os.clock() + 5
	while open > 0 and os.clock() < limit do
		task.wait(0.05)
	end
end

-- Supplies ---------------------------------------------------------------------------------------------------------------------------

local function fetch(player: Player, guest: Guest, runId: string)
	guest.packing = true
	for try = 1, 3 do
		local ok, result = pcall(Profile.pack, player.UserId, runId, PassDesk.owned(player))
		if guests[player] ~= guest or guest.run ~= runId then
			break
		elseif ok then
			guest.packed = true
			Perks.update(player, result)
			news(player, "View", Perks.view(player))
			break
		end
		warn("[Perks] the bag could not be packed:", result)
		task.wait(try * 10)
	end
	guest.packing = false
end

-- A pass that arrives in the middle of a run brings its supply along at once.
function lunch(player: Player, guest: Guest)
	local pack, passes = guest.profile.pack, PassDesk.owned(player)
	for _, pass in if guest.run and guest.packed and not guest.packing and pack then Passes.List else {} do
		if pass.supply and passes[pass.id] and pack.items[pass.supply] == nil then
			task.spawn(fetch, player, guest, guest.run)
			return
		end
	end
end

-- The player is aboard this run: their bag comes along. Yields. Asking again for the same run changes nothing.
function Perks.pack(player: Player, runId: string)
	while started and player.Parent and not (guests[player] and PassDesk.known(player)) do -- a packed lunch comes with a pass
		task.wait(0.2)
	end
	local guest = guests[player]
	if not guest or (guest.run == runId and guest.packed) then
		return
	end
	guest.run, guest.packed = runId, false
	fetch(player, guest, runId)
end

-- Uses up one supply. True only once. Does not yield: the save follows, and if it is lost the player keeps a snack, which hurts nobody.
function Perks.use(player: Player, id: string): boolean
	local guest = guests[player]
	local run = guest and guest.run
	if not guest or not run or not guest.packed or not Shop.use(guest.profile, run, id) then
		return false
	end
	apply()
	news(player, "Used", id)
	writes += 1
	task.spawn(function()
		local ok, problem = pcall(Profile.use, player.UserId, run, id)
		writes -= 1
		if not ok then
			warn("[Perks] a used supply could not be written down:", problem)
		end
	end)
	return true
end

local function snack(player: Player, humanoid: Humanoid)
	humanoid.HealthChanged:Connect(function(health)
		if where == "Run" and health > 0 and health < HURT and (player:GetAttribute("BagBiscuit") or 0) > 0 and Perks.use(player, "Biscuit") then
			humanoid.Health = math.min(humanoid.MaxHealth, health + SNACK)
		end
	end)
end

-- Coming and going -------------------------------------------------------------------------------------------------------------------

Perks.Loaded = nil :: ((Player, Shop.Profile, number) -> ())? -- called once per player with what they own, when their profile has been read

-- What somebody can spend now. nil until their profile has been read.
function Perks.purse(player: Player): number?
	local guest = guests[player]
	return if guest and guest.loaded then Profile.purse(guest.profile, guest.coins) else nil
end

local function arrive(player: Player)
	if guests[player] then
		return
	end
	local guest: Guest = { userId = player.UserId, profile = Shop.fill(nil), coins = 0, loaded = false, run = nil, packed = false, packing = false, pending = {}, dueAt = 0, saving = false, asked = {}, visit = Perks.ticket(), since = os.clock(), watch = Clock.new(), ready = 0, keepAt = 0 }
	guests[player] = guest
	showSettings(player, guest)
	apply()
	local function character(model: Model)
		local humanoid = model:WaitForChild("Humanoid", 20)
		if humanoid and humanoid:IsA("Humanoid") then
			snack(player, humanoid)
		end
		if model:WaitForChild("HumanoidRootPart", 20) then
			dress(player)
		end
	end
	player.CharacterAdded:Connect(character)
	if player.Character then
		task.spawn(character, player.Character)
	end
	task.spawn(function()
		if PassDesk.check(player) then
			apply()
			lunch(player, guest)
			news(player, "View", Perks.view(player))
		end
	end)
	local gift = if Vault.IsStandIn then workspace:GetAttribute("DevCoins") else nil -- Studio only
	if type(gift) == "number" then
		Bank.pay(player.UserId, "DevCoins", gift)
	end
	local wish = if Vault.IsStandIn then workspace:GetAttribute("DevLevel") else nil
	if type(wish) == "number" then
		Profile.practice(player.UserId, wish)
	end
	local quests = if Vault.IsStandIn then workspace:GetAttribute("DevQuests") else nil -- such as "LunchBreak:2,Promotion:12"
	for id, count in if type(quests) == "string" then string.gmatch(quests, "(%a+):(%d+)") else string.gmatch("", "x") do
		Profile.practiceQuest(player.UserId, id, tonumber(count) :: number)
	end
	while guests[player] == guest do
		local ok, account = pcall(Bank.read, player.UserId)
		local good, profile = pcall(Profile.read, player.UserId)
		if guests[player] ~= guest then
			return
		elseif ok and good then
			local kept, better = pcall(Profile.welcome, player.UserId, account.stash, profile) -- levels and the index, for what they had before
			if guests[player] ~= guest then
				return
			end
			profile = if kept then better else profile
			Perks.update(player, profile, account.coins)
			guest.loaded = true
			apply()
			showSettings(player, guest)
			Perks.tell(player)
			if where == "Lobby" then
				Perks.stash(player, account)
			end
			task.spawn(GiftDesk.greet, player, profile)
			if Perks.Loaded then
				task.spawn(Perks.Loaded, player, profile, Profile.purse(profile, account.coins))
			end
			return
		end
		warn("[Perks] the profile of", player.UserId, "could not be read:", if ok then profile else account)
		task.wait(10)
	end
end

local function leave(player: Player)
	local guest = guests[player]
	guests[player] = nil
	PassDesk.forget(player)
	if guest then
		apply()
		while guest.saving do
			task.wait(0.1)
		end
		for _ = 1, 2 do
			if not save(guest) and next(guest.pending) then
				task.wait(3)
			end
		end
		stay(guest)
	end
end

-- Once per server. place: "Lobby" or "Run".
function Perks.start(place: string)
	if started then
		return
	end
	started, where = true, place;
	(Perks.office():FindFirstChild("Settings") :: RemoteEvent).OnServerEvent:Connect(onSetting)
	GiftDesk.start(place, function(player, profile) -- a gift came, went or was kept
		Perks.update(player, profile)
		Perks.tell(player)
	end, news)
	PassDesk.start(function(player, bought)
		apply()
		if guests[player] then
			lunch(player, guests[player])
		end
		news(player, "View", Perks.view(player))
		if bought then
			news(player, "Pass", bought)
		end
	end)
	Players.PlayerAdded:Connect(arrive)
	Players.PlayerRemoving:Connect(leave)
	for _, player in Players:GetPlayers() do
		task.spawn(arrive, player)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			for player, guest in guests do
				tick(player, guest)
				if next(guest.pending) and os.clock() >= guest.dueAt then
					task.spawn(save, guest)
				end
			end
		end
	end)
	game:BindToClose(function()
		for _, guest in guests do
			task.spawn(save, guest)
			task.spawn(stay, guest)
		end
		task.wait(0.5)
		local limit = os.clock() + 20
		while writes > 0 and os.clock() < limit do
			task.wait(0.1)
		end
	end)
end

-- For purchases and other tickets that must never repeat.
function Perks.ticket(): string
	return HttpService:GenerateGUID(false)
end

return Perks
