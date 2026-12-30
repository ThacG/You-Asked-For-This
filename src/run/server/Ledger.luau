--!strict
-- Pure item rules. Every item has one ID and exactly one place, so it can never exist twice.
-- Places: World, Hand, Locker, Cargo, Banked, Lost. The last two are final.
local Ledger = {}

export type Place = "World" | "Hand" | "Locker" | "Cargo" | "Banked" | "Lost"
export type Item = { id: number, kind: string, value: number, place: Place, owner: any?, slot: number? }
export type Rules = { HandSlots: number, LockerSlots: number, CargoSlots: number, Loot: { [string]: any } }
export type Ledger = { rules: Rules, items: { Item } }
export type Pay = { own: number, share: number, total: number }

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

local function move(item: Item, place: Place, owner: any?, slot: number?)
	item.place, item.owner, item.slot = place, owner, slot
end

function Ledger.add(ledger: Ledger, kind: string, value: number): Item
	local item: Item = { id = #ledger.items + 1, kind = kind, value = value, place = "World", owner = nil, slot = nil }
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

-- Into the slot they are using when that is free, otherwise into the first free one. With empty hands (0) also the first free one. Full arms cannot pick up anything.
local function pocket(ledger: Ledger, item: Item, who: any, want: number?): (boolean, string?)
	if Ledger.heavy(ledger, who) then
		return false, "ArmsFull"
	end
	local slot = if want and want >= 1 and not Ledger.at(ledger, "Hand", who, want) then want else nil
	for free = 1, ledger.rules.HandSlots do
		slot = slot or (if Ledger.at(ledger, "Hand", who, free) then nil else free)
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

-- From one carried slot onto a shelf. Without a shelf slot it takes the first free one. When there is no room, the item stays where it is.
function Ledger.store(ledger: Ledger, who: any, from: number, place: any, slot: any?): (boolean, string?)
	local item = Ledger.at(ledger, "Hand", who, from)
	if not item then
		return false, "NothingHeld"
	elseif place ~= "Locker" and place ~= "Cargo" then
		return false, "NoSuchShelf"
	end
	local owner = if place == "Locker" then who else nil
	local size = if place == "Locker" then ledger.rules.LockerSlots else ledger.rules.CargoSlots
	if slot ~= nil then
		if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > size then
			return false, "NoSuchShelf"
		elseif Ledger.at(ledger, place, owner, slot) then
			return false, "Taken"
		end
		move(item, place, owner, slot)
		return true, nil
	end
	for free = 1, size do
		if not Ledger.at(ledger, place, owner, free) then
			move(item, place, owner, free)
			return true, nil
		end
	end
	return false, "Full"
end

-- Off a shelf. Lockers only open for their owner.
function Ledger.take(ledger: Ledger, id: any, who: any, want: number?): (boolean, string?)
	local item = Ledger.get(ledger, id)
	if not item or (item.place ~= "Locker" and item.place ~= "Cargo") then
		return false, "Gone"
	elseif item.place == "Locker" and item.owner ~= who then
		return false, "NotYours"
	end
	return pocket(ledger, item, who, want)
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

-- Turns everything aboard into pay. Lockers and hands belong to their owner. Cargo and pot are split equally between the payees.
function Ledger.bank(ledger: Ledger, payees: { any }, pot: number): { [any]: Pay }
	local pay: { [any]: Pay } = {}
	local shared = pot
	for _, who in payees do
		pay[who] = { own = 0, share = 0, total = 0 }
	end
	for _, item in ledger.items do
		if aboard(item) then
			if item.place == "Cargo" then
				shared += item.value
			else
				pay[item.owner] = pay[item.owner] or { own = 0, share = 0, total = 0 }
				pay[item.owner].own += item.value
			end
			move(item, "Banked")
		end
	end
	for index, who in payees do
		pay[who].share = shared // #payees + (if index <= shared % #payees then 1 else 0)
	end
	for _, entry in pay do
		entry.total = entry.own + entry.share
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
