--!strict
-- Pure item rules. Every item has one ID and exactly one place, so it can never exist twice.
-- Places: World, Hand, Locker, Cargo, Banked, Lost. The last two are final.
local Ledger = {}

export type Place = "World" | "Hand" | "Locker" | "Cargo" | "Banked" | "Lost"
export type Item = { id: number, kind: string, value: number, place: Place, owner: any?, slot: number?, m: { string }?, first: any? } -- m: its mutations. The value contains them already. first: who picked it up before anybody else
export type Rules = { HandSlots: number, LockerSlots: number, CargoSlots: number, Loot: { [string]: any } }
export type Ledger = { rules: Rules, items: { Item }, hands: { [any]: number }?, kits: { [any]: number }? } -- hands: extra pockets somebody has, from the shop. kits: the pocket that a borrowed tool takes up
export type Goods = { { k: string, v: number, m: { string }? } } -- kind, value and mutations, the way they are saved
export type Pay = { own: number, share: number, total: number, goods: Goods } -- own: what the goods they bring home are worth. total: money only

function Ledger.new(rules: Rules): Ledger
	return { rules = rules, items = {} }
end

function Ledger.save(ledger: Ledger): { Item }
	local copy = {}
	for index, item in ledger.items do
		copy[index] = table.clone(item)
	end
	return copy
end

function Ledger.load(rules: Rules, saved: { Item }): Ledger
	return { rules = rules, items = Ledger.save({ rules = rules, items = saved }) }
end

-- How many pockets somebody has.
function Ledger.hands(ledger: Ledger, who: any): number
	return ledger.rules.HandSlots + (if ledger.hands then ledger.hands[who] or 0 else 0)
end

local function move(item: Item, place: Place, owner: any?, slot: number?)
	item.place, item.owner, item.slot = place, owner, slot
end

function Ledger.add(ledger: Ledger, kind: string, value: number, mutations: { string }?): Item
	local item: Item = { id = #ledger.items + 1, kind = kind, value = value, place = "World", owner = nil, slot = nil, m = if mutations and #mutations > 0 then mutations else nil }
	table.insert(ledger.items, item)
	return item
end

function Ledger.get(ledger: Ledger, id: any): Item?
	return if type(id) == "number" then ledger.items[id] else nil
end

-- Everything somebody carries, in slot order.
function Ledger.carried(ledger: Ledger, who: any): { Item }
	local list = {}
	for _, item in ledger.items do
		if item.place == "Hand" and item.owner == who then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		return (a.slot :: number) < (b.slot :: number)
	end)
	return list
end

-- The one thing that takes both arms, if they carry one.
function Ledger.heavy(ledger: Ledger, who: any): Item?
	for _, item in Ledger.carried(ledger, who) do
		if ledger.rules.Loot[item.kind].heavy then
			return item
		end
	end
	return nil
end

function Ledger.at(ledger: Ledger, place: Place, owner: any?, slot: number): Item?
	for _, item in ledger.items do
		if item.place == place and item.slot == slot and item.owner == owner then
			return item
		end
	end
	return nil
end

local function free(ledger: Ledger, place: Place, owner: any?, slot: number): boolean
	return not Ledger.at(ledger, place, owner, slot) and not (place == "Hand" and ledger.kits ~= nil and ledger.kits[owner] == slot)
end

-- A borrowed tool is no loot, but it takes up a pocket like everything else. Gives the pocket, or nothing when all are full.
function Ledger.reserve(ledger: Ledger, who: any, want: number?): number?
	for slot = 0, Ledger.hands(ledger, who) do
		local try = if slot == 0 then want else slot
		if try and try >= 1 and try <= Ledger.hands(ledger, who) and free(ledger, "Hand", who, try) then
			ledger.kits = ledger.kits or {};
			(ledger.kits :: any)[who] = try
			return try
		end
	end
	return nil
end

function Ledger.release(ledger: Ledger, who: any)
	if ledger.kits then
		ledger.kits[who] = nil
	end
end

-- Into the slot they are using when that is free, otherwise into the first free one. With empty hands (0) also the first free one. Full arms cannot pick up anything.
local function pocket(ledger: Ledger, item: Item, who: any, want: number?): (boolean, string?)
	if Ledger.heavy(ledger, who) then
		return false, "ArmsFull"
	end
	local slot = if want and want >= 1 and free(ledger, "Hand", who, want) then want else nil
	for i = 1, Ledger.hands(ledger, who) do
		slot = slot or (if free(ledger, "Hand", who, i) then i else nil)
	end
	if not slot then
		return false, "HandsFull"
	end
	move(item, "Hand", who, slot)
	return true, nil
end

-- From the shop floor.
function Ledger.grab(ledger: Ledger, id: any, who: any, want: number?): (boolean, string?)
	local item = Ledger.get(ledger, id)
	if not item or item.place ~= "World" then
		return false, "Gone"
	end
	return pocket(ledger, item, who, want)
end

function Ledger.drop(ledger: Ledger, who: any, slot: number): Item?
	local item = Ledger.at(ledger, "Hand", who, slot)
	if item then
		move(item, "World")
	end
	return item
end

-- Between hands, their own locker and the cargo, for the storage screen. Without a slot it takes the first free one. When something is
-- in that slot already, the two change places. Whoever holds something heavy has no hand free for anything else.
function Ledger.move(ledger: Ledger, who: any, id: any, place: any, slot: any?): (boolean, string?)
	local item = Ledger.get(ledger, id)
	local sizes = { Hand = Ledger.hands(ledger, who), Locker = ledger.rules.LockerSlots, Cargo = ledger.rules.CargoSlots } :: { [any]: number }
	local size = sizes[place]
	if not item or not sizes[item.place] then
		return false, "Gone"
	elseif item.place ~= "Cargo" and item.owner ~= who then
		return false, "NotYours"
	elseif not size or (slot ~= nil and (type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > size)) then
		return false, "NoSuchShelf"
	end
	local owner = if place == "Cargo" then nil else who
	local to: number? = slot
	for i = 1, size do
		to = to or (if free(ledger, place, owner, i) then i else nil)
	end
	if not to then
		return false, if place == "Hand" then "HandsFull" else "Full"
	end
	if place == "Hand" and ledger.kits and ledger.kits[who] == to then -- the tool makes room when it can go where this comes from
		if item.place ~= "Hand" then
			return false, "HandsFull"
		end
		ledger.kits[who] = item.slot :: number
	end
	local other = Ledger.at(ledger, place, owner, to)
	if other == item then
		return true, nil
	end
	local from, fromOwner, fromSlot = item.place, item.owner, item.slot
	if place ~= from and (place == "Hand" or (from == "Hand" and other)) then -- something comes into the hands
		local big = Ledger.heavy(ledger, who)
		if big and big ~= item and big ~= other then
			return false, "ArmsFull"
		end
	end
	move(item, place, owner, to)
	if other then
		move(other, from, fromOwner, fromSlot)
	end
	return true, nil
end

-- Something on the floor is gone for good.
function Ledger.ruin(ledger: Ledger, id: any): Item?
	local item = Ledger.get(ledger, id)
	if item and item.place == "World" then
		move(item, "Lost")
		return item
	end
	return nil
end

-- The doors shut: whatever still lies outside is gone.
function Ledger.sweep(ledger: Ledger): number
	local lost = 0
	for _, item in ledger.items do
		if item.place == "World" then
			move(item, "Lost")
			lost += 1
		end
	end
	return lost
end

local function aboard(item: Item): boolean
	return item.place == "Hand" or item.place == "Locker" or item.place == "Cargo"
end

function Ledger.risk(ledger: Ledger): number
	local total = 0
	for _, item in ledger.items do
		total += if aboard(item) then item.value else 0
	end
	return total
end

-- The run is over and everything aboard comes home. Lockers and hands belong to their owner, who takes the things along and can sell them
-- in the lobby. The company buys the cargo at once, and that money and the pot are split equally between the payees.
function Ledger.bank(ledger: Ledger, payees: { any }, pot: number): { [any]: Pay }
	local pay: { [any]: Pay } = {}
	local shared = pot
	for _, who in payees do
		pay[who] = { own = 0, share = 0, total = 0, goods = {} }
	end
	for _, item in ledger.items do
		if aboard(item) then
			if item.place == "Cargo" then
				shared += item.value
			else
				pay[item.owner] = pay[item.owner] or { own = 0, share = 0, total = 0, goods = {} }
				pay[item.owner].own += item.value
				table.insert(pay[item.owner].goods, { k = item.kind, v = item.value, m = item.m })
			end
			move(item, "Banked")
		end
	end
	for index, who in payees do
		pay[who].share = shared // #payees + (if index <= shared % #payees then 1 else 0)
	end
	for _, entry in pay do
		entry.total = entry.share
	end
	return pay
end

-- The crew failed. Items that were banked before are never touched.
function Ledger.lose(ledger: Ledger)
	for _, item in ledger.items do
		if item.place ~= "Banked" then
			move(item, "Lost")
		end
	end
end

return Ledger
