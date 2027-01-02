--!strict
-- Active items and abilities in a contract. A client only says which slot it pressed and where it looks. Everything else is decided here:
-- what lies in the slot, whether it is ready, whether somebody is able to use it, and then by the rules of the thing itself in Gears.
-- The numbers are in Common.Gear, what the screens do with it is in GearController and GearShow.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Gear = require(ReplicatedStorage.Common.Gear)
local Finds = require(ReplicatedStorage.Run.GearFinds)
local Gears = script.Parent.Parent.Gears
local Guard = require(script.Parent.Parent.Guard)
local Perks = require(ServerScriptService.Common.Perks)
local Reach = require(Gears.Reach)
local Rules = require(ReplicatedStorage.Run.GearRules)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local Tally = require(script.Parent.Parent.Tally)

local GearService = {}

-- use: returns why not, or nil when it happened. step: some times a second. drop: this person went down or left. clear: the contract is over.
-- early: it may also be used while it waits, and decides by itself what then works. use gives true behind it when this was free.
-- holds: this person is in the middle of it, so a press always gets through, also when that was the last one.
type Act = { early: boolean?, holds: ((Player) -> boolean)?, use: (Reach.Ask, boolean?) -> (string?, boolean?), step: (number) -> (), drop: (Player, number) -> (), clear: () -> () }
local Clause = require(Gears.ImmortalityClause)
local Termination = require(Gears.Termination)
local BubbleWrap = require(Gears.BubbleWrap)
local ACTS: { [string]: Act } = {
	BubbleWrap = BubbleWrap :: any, CompanyMagnet = require(Gears.CompanyMagnet) :: any, CtrlZ = require(Gears.CtrlZ) :: any, DeskFan = require(Gears.DeskFan) :: any, EmergencySlide = require(Gears.EmergencySlide) :: any, FireDrill = require(Gears.FireDrill) :: any, FinalDeadline = require(Gears.FinalDeadline) :: any, FirmHandshake = require(Gears.FirmHandshake) :: any, GlueBottle = require(Gears.GlueBottle) :: any, GoingUp = require(Gears.GoingUp) :: any, GrapplingStapler = require(Gears.GrapplingStapler) :: any, HundredHits = require(Gears.HundredHits) :: any, InflatableBoss = require(Gears.InflatableBoss) :: any, LetterOpener = require(Gears.LetterOpener) :: any, Overtime = require(Gears.Overtime) :: any, PaperStorm = require(Gears.PaperStorm) :: any, PersonalSpace = require(Gears.PersonalSpace) :: any, RevolvingDoors = require(Gears.RevolvingDoors) :: any, Stamp = require(Gears.Stamp) :: any, StaffEntrance = require(Gears.StaffEntrance) :: any, StaplerScroll = require(Gears.StaplerScroll) :: any, StickyNote = require(Gears.StickyNote) :: any, LunchBreak = require(Gears.LunchBreak) :: any, SwapShift = require(Gears.SwapShift) :: any, TripleEspresso = require(Gears.TripleEspresso) :: any,
	ConflictOfInterest = require(Gears.ConflictOfInterest) :: any, ImmortalityClause = Clause :: any, OutOfOffice = require(Gears.OutOfOffice) :: any, Promotion = require(Gears.Promotion) :: any, Termination = Termination :: any,
}

local hands: { [number]: Rules.Hand } = {}
local lent: { [number]: { [string]: Finds.Loan } } = {} -- what somebody has found in this run, by user and slot, so it waits for whoever comes back
local taken: { [string]: boolean } = {} -- the contracts of this run whose find is gone, by depth. One that starts again has no second one
local open = false

local function handOf(player: Player): Rules.Hand
	local hand = hands[player.UserId] or Rules.hand()
	hands[player.UserId] = hand
	return hand
end

local function set(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- The found copy in this slot, when that is what Perks sees there.
local function loanOf(player: Player, slot: string, id: string): Finds.Loan?
	local loan = (lent[player.UserId] or {})[slot]
	return if loan and loan.id == id then loan else nil
end

Perks.Lent = function(player: Player): { [string]: string }
	local list = {}
	for slot, loan in lent[player.UserId] or {} :: { [string]: Finds.Loan } do
		list[slot] = loan.id
	end
	return list
end

local function left(player: Player, slot: string, one: any, hand: Rules.Hand): number?
	local loan, rest = loanOf(player, slot, one.id), Rules.left(hand, one.id, one.grade)
	return if not loan then rest elseif loan.spent then 0 else math.min(1, rest or 1) -- found things work once
end

-- For the slots on the screen: how many uses are left, and when it works again.
local function show(player: Player)
	local along, hand = Perks.loadout(player), handOf(player)
	for _, slot in Rules.Slots do
		local one = along[slot]
		local ready = if one then hand.ready[one.id] else nil
		set(player, "Ready" .. slot, ready)
		if one or string.sub(slot, 1, 4) ~= "Item" then -- an item slot without one of these may hold a snack, which Perks counts
			set(player, Rules.leftName(slot), if one then left(player, slot, one, hand) else nil)
		end
	end
end

Reach.Again = function(player, id)
	local hand = handOf(player)
	hand.ready[id] = nil
	hand.used[id], hand.run[id] = math.max(0, (hand.used[id] or 0) - 1), math.max(0, (hand.run[id] or 0) - 1) -- it did not count
	local loan = Finds.holds(lent[player.UserId], id)
	if loan then
		loan.spent = nil
	end
	show(player)
end

-- Found copies that were used leave their slots. now: nil for all of them at once.
local function sweep(now: number?)
	local changed = false
	for id, loans in lent do
		local player = Players:GetPlayerByUserId(id)
		for slot, loan in table.clone(loans) do
			local act = ACTS[loan.id]
			if loan.spent and (not now or now - loan.spent > Finds.Linger and not (player and act and act.holds and act.holds(player))) then
				loans[slot], changed = nil, true
			end
		end
	end
	if changed then
		Perks.refit()
	end
end

-- Somebody picks up the single copy of this depth. Returns why not, or nil when it lies in one of their slots.
function GearService.Lend(player: Player, id: string, depth: any): string?
	local row, hand = Gear.get(id), handOf(player)
	if not open or taken[tostring(depth)] or not row or not row.ready or row.rarity == "Mythic" then
		return "GearNot"
	end
	for _, one in Perks.loadout(player) do
		if one.id == id then
			return "GearTwin"
		end
	end
	local slot, early = Perks.free(player, row.kind)
	if not slot then
		return if early then "GearSoon" elseif row.kind == "Item" then "GearFull" else "GearHead"
	elseif Rules.left(hand, id, Perks.skill(player, id)) == 0 then -- a find counts like any other use
		return "GearOver"
	end
	local loans = lent[player.UserId] or {}
	loans[slot], lent[player.UserId], taken[tostring(depth)] = { id = id }, loans, true
	Perks.refit()
	show(player)
	Tally.open(player, "G" .. id)
	return nil
end

function GearService.Taken(depth: any): boolean
	return taken[tostring(depth)] == true
end

-- Everything that is going on ends. What lies in the slots stays.
function GearService.Rest()
	open = false
	for id, act in ACTS do
		Guard.run(`End {id}`, act.clear)
	end
	for _, player in Players:GetPlayers() do
		set(player, "Pulled", nil)
	end
	sweep()
end

function GearService.Unload()
	GearService.Rest()
	Reach.Load(nil)
end

-- A new run: nobody has used or found anything. saved: a run that goes on after its server was lost, from GearService.Save.
function GearService.Fresh(saved: any)
	table.clear(hands)
	table.clear(lent)
	table.clear(taken)
	local old = if type(saved) == "table" then saved else {}
	for id, one in old.hands or {} do
		local who = tonumber(id)
		if who then
			local hand = Rules.hand()
			hand.run, lent[who] = Finds.clean(one)
			hands[who] = hand
		end
	end
	for depth in old.taken or {} do
		taken[depth] = true
	end
	if Perks.refit then
		Perks.refit()
	end
end

-- For the saved run: what counts for the whole of it, and the found copies that still work.
function GearService.Save(): { [string]: any }
	local list = {}
	for id, hand in hands do
		local loans = {}
		for slot, loan in lent[id] or {} :: { [string]: Finds.Loan } do
			loans[slot] = if loan.spent then nil else loan.id
		end
		if next(hand.run) or next(loans) then
			list[tostring(id)] = { run = table.clone(hand.run), lent = loans }
		end
	end
	return { hands = list, taken = table.clone(taken) }
end

-- A new contract: everything is full again that does not count for the whole run.
function GearService.Load(map: any)
	GearService.Unload()
	Reach.Load(map)
	StateService.Set("Door", CapsuleService.Threshold.Position) -- for the colour of the aim
	for id, hand in hands do
		hands[id] = Rules.refill(hand)
	end
	for _, player in Players:GetPlayers() do
		show(player)
	end
end

-- ends: when the doors shut, which can change.
function GearService.Open(ends: (() -> ...number)?)
	open = true
	if ends then
		Reach.Left = function(now)
			return (ends()) - now
		end
	end
end

function GearService.Step(now: number)
	if not open then
		return
	end
	SmashService.Mild = true -- colleagues are never hurt by it
	for id, act in ACTS do
		Guard.run(id, act.step, now)
	end
	SmashService.Mild = false
	sweep(now)
	for _, player in Players:GetPlayers() do
		show(player)
	end
end

-- Went down, or is gone.
function GearService.Drop(player: Player)
	local now = workspace:GetServerTimeNow()
	for id, act in ACTS do
		Guard.run(`Drop {id}`, act.drop, player, now)
	end
end

-- A hit is about to hurt somebody. True when something of theirs takes it.
function GearService.Takes(player: Player, away: Vector3?): boolean
	return player:GetAttribute("AwayTill") ~= nil or workspace:GetServerTimeNow() < (player:GetAttribute("ClauseSafe") or 0)
		or player:GetAttribute("LunchBy") ~= nil or (open and BubbleWrap.pops(player, away))
end

-- Check before TakeDamage so the crew never sees a downed colleague.
function GearService.Damage(player: Player, humanoid: Humanoid, amount: number)
	local now = workspace:GetServerTimeNow()
	if player:GetAttribute("AwayTill") or now < (player:GetAttribute("ClauseSafe") or 0) then return end
	if now < (player:GetAttribute("ClauseTill") or 0) then amount *= 0.5 end
	local id, root = "ImmortalityClause", Body.root(player)
	if open and amount >= humanoid.Health and humanoid.Health > 0 and root and not CapsuleService.Contains(root.Position) and Gear.Rows[id].ready then
		local hand = handOf(player)
		for _, one in Perks.loadout(player) do
			if one.id == id and not Rules.refuse(hand, id, one.grade, now) then
				Rules.spend(hand, id, one.grade, now)
				humanoid.Health = humanoid.MaxHealth
				show(player)
				Tally.open(player, "G" .. id)
				Clause.save({ player = player, root = root, from = root.Position, way = Vector3.zero, now = now, level = one.grade, grade = Gear.grade(id, one.grade) })
				return
			end
		end
	end
	humanoid:TakeDamage(amount)
end

-- Why this person cannot use anything right now, or nil.
local function unable(player: Player, kind: string, now: number): string?
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if not root or not humanoid then
		return "GearNot"
	elseif CapsuleService.Contains(root.Position) then
		return "GearInside"
	elseif not Reach.able(player, now) then
		return "GearNot"
	elseif kind == "Item" and player:GetAttribute("Carrying") and not player:GetAttribute("Light") then
		return "GearArms"
	end
	return nil
end

-- A press. slot: one of Rules.Slots. yaw, pitch: where they look. Only called while the contract runs, see RunDirector.
local function press(player: Player, slot: any, yaw: any, pitch: any, name: string?)
	local now, way = workspace:GetServerTimeNow(), Rules.way(yaw, pitch)
	if not open or type(slot) ~= "string" or not way then
		return
	end
	local one, hand = Perks.loadout(player)[slot], handOf(player)
	local act, row = one and ACTS[one.id], one and Gear.get(one.id)
	local grade = one and Gear.grade(one.id, one.grade)
	if (name and (not one or one.id ~= "Termination")) or not one or not act or not row or not row.ready or not grade or now - hand.asked < Rules.Every then
		return
	end
	hand.asked = now
	local loan = loanOf(player, slot, one.id)
	local why, free = if loan and loan.spent then "GearGone" else Rules.refuse(hand, one.id, one.grade, now), false :: boolean?
	if one.id == "ImmortalityClause" then why = "GearItself" end
	local waits = why == "GearWait" or (why ~= nil and act.holds ~= nil and act.holds(player))
	why = (if waits and act.early then nil else why) or unable(player, row.kind, now)
	if not why then
		local root = Body.root(player) :: BasePart
		local ask: Reach.Ask = { player = player, root = root, from = root.Position + Reach.Eyes, way = way, now = now, grade = grade, level = one.grade }
		if name then
			why = Termination.answer(ask, name)
		else
			why, free = act.use(ask, waits)
		end
	end
	if why then
		StateService.Gear:FireClient(player, { kind = one.id, what = "No", by = player.UserId, slot = slot, why = why, when = now, level = one.grade })
		if why ~= "GearWait" then -- that one the slot shows by itself
			StateService.Tell(player, why)
		end
		return
	end
	if not free then
		Rules.spend(hand, one.id, one.grade, now)
		if loan then
			loan.spent = now
		end
	end
	if not free or (one.id ~= "Termination" and one.id ~= "FinalDeadline") then Tally.open(player, "G" .. one.id) end
	show(player)
end

function GearService.Use(player: Player, slot: any, yaw: any, pitch: any)
	press(player, slot, yaw, pitch, nil)
end

function GearService.Answer(player: Player, slot: any, name: any)
	if type(name) == "string" and #name > 0 and #name <= 64 then
		press(player, slot, 0, 0, name)
	end
end

return GearService
