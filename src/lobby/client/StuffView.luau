--!strict
-- MY STUFF: the cardboard box with everything somebody owns. One list without an end, searched and sorted, the chosen thing large on the
-- left. The buyer uses the same box to sell: there the left page counts what is picked. After assets/previews/ui/Concept_Stuff_A.png.
-- It only draws and reports presses, the server decides.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = ReplicatedStorage:WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local OfficeText = require(Lobby:WaitForChild("OfficeText"))
local Pile = require(Lobby:WaitForChild("Pile"))
local Client = script.Parent
local ItemCard = require(Client:WaitForChild("ItemCard"))
local Kit = require(Client:WaitForChild("Kit"))
local Shelf = require(Client:WaitForChild("Shelf"))
local Ui = require(Client:WaitForChild("Ui"))

local StuffView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local WORDS = OfficeText.Stuff
local COLUMNS, WIDE, HIGH = 6, 76, 88

export type Act = { tab: (string) -> (), close: () -> (), lock: (i: number, on: boolean) -> (), show: ((i: number, on: boolean) -> ())?, sell: (list: { number }) -> (), office: (() -> ())? } -- office: takes them to their office
export type View = {
	panel: Frame, show: (boolean) -> (), selling: (boolean) -> (), rate: (factor: number) -> (), -- rate: what the buyer pays on top, 1 is nothing
	draw: (list: { Pile.Thing }?) -> (), -- nil while they are still being fetched
	busy: (boolean) -> (), say: (words: string, good: boolean) -> (), clear: () -> (),
}

function StuffView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "Stuff")
	local panel = desk.panel
	local all: { Pile.Thing }? = nil
	local seen: { Pile.Thing } = {}
	local picked: { [number]: boolean } = {}
	local order, chosen, sell, waiting = "Price", 0, false, false
	local factor = 1

	-- From the back to the front: the boss, the tabs, the box, its papers.
	Kit.art(panel, "CrewMonster", 474, -20, 112, 77)
	local tabs = Kit.tabs(panel, 688, 112, Kit.Own, act.tab)
	tabs.set("Stuff")
	local box = Kit.art(panel, "Box", 4, 38, 706, 406)
	box.BackgroundTransparency, box.BackgroundColor3 = if box.Image == "" then 0 else 1, CUT.Brown
	local titles = {}
	for i, words in { WORDS.Title, WORDS.SellTitle } do
		local all_ = make("Frame", { Name = `Title{i}`, Size = UDim2.new(), BackgroundTransparency = 1, Visible = i == 1 }, panel)
		Kit.scraps(all_, words, 146, 4, 48)
		titles[i] = all_
	end
	Kit.art(panel, "Fragile", 58, 14, 62, 59).Rotation = -7
	local tag = Kit.piece(panel, "Scrap", 588, 12, 140, 38, CUT.White, 2, 0, 4)
	Kit.box(tag.face, 9, 14, 10, 10, CUT.Coral, 5)
	local count = Kit.text(tag.face, "", 24, 0, 112, 38, 18, CUT.Red, CENTER, Kit.COMIC)
	Kit.close(panel, 768, 2, act.close)

	-- The list
	local field = Kit.piece(panel, "Scrap", 208, 78, 196, 34, CUT.White, -0.3, 0, 3)
	Kit.art(field.face, "Magnifier", 6, 3, 25, 28)
	local search = make("TextBox", {
		Name = "Search", Position = UDim2.fromOffset(36, 0), Size = UDim2.fromOffset(154, 34), BackgroundTransparency = 1, Text = "", PlaceholderText = WORDS.Search, TextSize = 15,
		TextColor3 = CUT.Ink, PlaceholderColor3 = Color3.fromHex("7C7A72"), FontFace = Kit.PLAIN, TextXAlignment = LEFT, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, SelectionImageObject = Kit.halo(),
	}, field.face)
	local chips: { [string]: Kit.Press } = {}
	local place: (top: boolean?) -> ()
	for i, id in Pile.Orders do
		chips[id] = Kit.press(panel, (WORDS.Orders :: any)[id], 412 + (i - 1) * 68, 79, 63, 32, CUT.White, CUT.Ink, 15, function()
			order = id
			place(true)
		end, nil, if i % 2 == 0 then 1 else -1)
		chips[id].key.Name = id
	end
	Kit.piece(panel, "Paper", 202, 118, 488, 304, Kit.WHITE, 0, 0, 4)

	-- The page on the left
	local X, W = 28, 164
	Kit.piece(panel, "Paper", X, 78, W, 344, Kit.WHITE, -0.4, 0, 4)
	local page = make("Frame", { Name = "Page", Position = UDim2.fromOffset(X, 78), Size = UDim2.fromOffset(W, 344), BackgroundTransparency = 1 }, panel)
	local view = ItemCard.window(page, 10, 8, W - 20, 116)
	local name = Kit.marker(page, "", 2, 126, W - 4, 44, 18)
	local rarity = Kit.art(page, "Strip", 14, 173, W - 28, 25)
	local rarityText = Kit.text(rarity, "", 0, 0, W - 28, 25, 16, CUT.Ink, CENTER, Kit.COMIC)
	local price = Kit.text(page, "", 10, 199, W - 20, 32, 27, CUT.Pine, CENTER, Kit.COMIC)
	local own = make("Frame", { Name = "Own", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, page)
	local buy = make("Frame", { Name = "Sell", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, page)

	local function thing(): Pile.Thing?
		for _, one in all or {} do
			if one.i == chosen then
				return one
			end
		end
		return nil
	end
	local lock = Kit.press(own, WORDS.Lock, 14, 238, W - 28, 42, CUT.White, CUT.Ink, 20, function()
		local one = thing()
		if one and not waiting then
			act.lock(one.i, not one.lock)
		end
	end, nil, 0.6)
	lock.key.Name = "Lock"
	local shown = Kit.press(own, WORDS.Show, 10, 290, W - 20, 42, CUT.Leaf, CUT.Ink, 16, function()
		local one = thing()
		if one and not waiting and act.show then
			act.show(one.i, one.s == nil)
		end
	end, nil, -0.6)
	shown.key.Name, shown.base.Visible = "Show", act.show ~= nil

	local sum = Kit.text(buy, "", 6, 198, W - 12, 26, 19, CUT.Pine, CENTER, Kit.COMIC)
	local function toggle(good: (Pile.Thing) -> boolean)
		local every = true
		for _, one in seen do
			every = every and (not good(one) or picked[one.i] == true)
		end
		for _, one in seen do
			if good(one) then
				picked[one.i] = if every then nil else true
			end
		end
		place()
	end
	local dull = Kit.press(buy, WORDS.Common, 10, 228, 92, 38, CUT.White, CUT.Ink, 15, function()
		toggle(Pile.dull)
	end, nil, -0.6)
	dull.key.Name = "Common"
	local every = Kit.press(buy, WORDS.All, 108, 228, 46, 38, CUT.White, CUT.Ink, 15, function()
		toggle(Pile.free)
	end, nil, 0.8)
	every.key.Name = "All"
	dull.key:SetAttribute("Sfx", "SelectAll")
	every.key:SetAttribute("Sfx", "SelectAll")
	local trade = Kit.press(buy, WORDS.Sell, 10, 276, W - 20, 56, CUT.Coral, CUT.White, 27, function()
		local _, numbers = Pile.sum(all or {}, picked)
		if #numbers > 0 and not waiting then
			act.sell(numbers)
		end
	end, nil, -0.8)
	trade.key.Name = "Trade"

	local go: Kit.Press? = nil
	if act.office then
		local new = Kit.press(panel, WORDS.Office, 704, 376, 120, 50, CUT.Coral, CUT.White, 19, act.office, nil, -1)
		new.key.Name = "Office"
		go = new
	end

	local note = Kit.piece(panel, "Strip", 214, 382, 464, 34, CUT.Red, -0.6, 0, 3)
	local noteText = Kit.text(note.face, "", 12, 0, 440, 34, 16, CUT.White, CENTER, Kit.PLAIN)
	note.base.Visible, note.base.ZIndex = false, 5
	local said = 0
	local function say(words: string, good: boolean)
		said += 1
		local mine = said
		noteText.Text, note.face.ImageColor3, note.base.Visible = words, if good then CUT.Pine else CUT.Red, true
		note.face.BackgroundColor3 = note.face.ImageColor3
		task.delay(3, function()
			if said == mine then
				note.base.Visible = false
			end
		end)
	end

	local empty = Kit.text(panel, "", 214, 200, 464, 120, 26, CUT.Ink, CENTER, Kit.HAND)
	empty.TextWrapped, empty.TextTruncate = true, Enum.TextTruncate.None

	local drawn = "" -- the picture on the left, so that it is built once
	local function drawPage()
		local one = thing()
		local kind = if one then one.k .. table.concat(one.m or {}, ",") else ""
		if kind ~= drawn then
			drawn = kind
			ItemCard.fill(view, if one then one.k else nil, if one then one.m else nil, 1.12)
		end
		local title = if one then Mutations.title(Pile.name(one), Mutations.clean(one.m)):upper() else ""
		name.Text, name.TextSize = title, Kit.size(title, W - 30, 21, 2);
		(name.Parent :: ImageLabel).Visible = one ~= nil
		local rare = if one then Items.rarity(one.k) else nil
		rarity.Visible = rare ~= nil and not sell
		if rare and one then
			rarityText.Text, rarity.ImageColor3 = rare.id:upper(), ItemCard.paper(one.k)
			rarity.BackgroundColor3 = rarity.ImageColor3
		end
		price.Text = if one then Kit.money(one.v) else ""
		price.Position = UDim2.fromOffset(10, if sell then 169 else 199)
		own.Visible, buy.Visible = not sell and one ~= nil, sell
		if go then
			go.base.Visible = not sell
		end
		lock.key:SetAttribute("Sfx", if one and one.lock then "PadlockOpen" else "PadlockShut")
		shown.key:SetAttribute("Sfx", if one and one.s then "PinOut" else "PinIn")
		lock.set(not waiting, if one and one.lock then WORDS.Unlock else WORDS.Lock, if one and one.lock then CUT.Sun else CUT.White)
		shown.set(not waiting, if one and one.s then WORDS.Hide else WORDS.Show, if one and one.s then CUT.Sky else CUT.Leaf)
		if sell then
			local money, numbers = Pile.sum(all or {}, picked)
			local more = math.floor((factor - 1) * 100 + 0.5)
			sum.Text = if #numbers == 0 then WORDS.Pick elseif more > 0 then `{#numbers} {WORDS.Things} +{more}%` else `{#numbers} {WORDS.Things}`
			sum.TextSize = Kit.size(sum.Text, W - 22, 19)
			trade.set(#numbers > 0 and not waiting, if waiting then WORDS.Busy elseif #numbers > 0 then `{WORDS.Sell} {Kit.money(math.floor(money * factor + 0.5))}` else WORDS.Sell)
			trade.key.TextSize = Kit.size(trade.key.Text, W - 34, 27)
		end
	end

	local shelf: Shelf.View
	shelf = Shelf.new(panel, 212, 126, 474, 288, COLUMNS, WIDE, HIGH, function(parent)
		local mine: Pile.Thing? = nil
		local card: ItemCard.Card
		card = ItemCard.new(parent, WIDE - 7, HIGH - 8, function()
			local one = mine
			if not one or waiting then
				return
			end
			chosen = one.i
			if sell then
				if Pile.free(one) then
					picked[one.i] = if picked[one.i] then nil else true
				else
					say(if one.lock then WORDS.Locked else WORDS.Shown, false)
				end
			end
			shelf.refresh()
			drawPage()
		end)
		return {
			base = card.base, key = card.key,
			bind = function(one: Pile.Thing)
				mine = one
				card.key:SetAttribute("Sfx", if sell then "PencilTick" else nil)
				card.bind(one.k, ItemCard.price(one.v), one.m, { picked = sell and picked[one.i] == true, chosen = one.i == chosen, locked = one.lock == true, shown = one.s ~= nil, dim = sell and not Pile.free(one) })
			end,
			paint = function(one: Pile.Thing)
				card.paint(one.k, one.m)
			end,
		}
	end)

	place = function(top)
		local list = all
		seen = Pile.sorted(Pile.search(list or {}, search.Text), order)
		if not sell or chosen == 0 then
			local there = false
			for _, one in seen do
				there = there or one.i == chosen
			end
			if not there then
				chosen = if seen[1] then seen[1].i else 0
			end
		end
		for id, chip in chips do
			chip.set(true, nil, if id == order then CUT.Sun else CUT.White)
		end
		count.Text = if list then `{#list} {WORDS.Things}` else "..."
		count.TextSize = Kit.size(count.Text, 108, 18)
		empty.Text = if not list then WORDS.Loading elseif #list == 0 then WORDS.Empty elseif #seen == 0 then WORDS.None else ""
		shelf.set(seen, top)
		drawPage()
	end

	local typed = 0
	search:GetPropertyChangedSignal("Text"):Connect(function() -- a short rest, so that typing stays quick with a thousand things
		typed += 1
		local mine = typed
		task.delay(0.15, function()
			if typed == mine then
				place(true)
			end
		end)
	end)
	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = act.close,
		[Enum.KeyCode.ButtonL1] = function()
			if not sell then
				tabs.step(-1)
			end
		end,
		[Enum.KeyCode.ButtonR1] = function()
			if not sell then
				tabs.step(1)
			end
		end,
	})
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			local first = shelf.cell(1)
			return if first and #seen > 0 then first.key else search
		end)
	end
	place(true)
	return {
		panel = panel,
		show = function(on)
			if on then
				search.Text, chosen = "", 0
				table.clear(picked)
				note.base.Visible = false
				place(true)
			end
			desk.show(on)
		end,
		selling = function(on)
			sell = on
			titles[1].Visible, titles[2].Visible = not on, on
			for _, key in tabs.keys do
				key.Visible = not on
			end
			place(true)
		end,
		rate = function(new)
			factor = math.clamp(new, 1, 2) -- as Bank.sell does
			drawPage()
		end,
		draw = function(list)
			all = list
			place()
		end,
		busy = function(on)
			waiting = on
			drawPage()
		end,
		say = say,
		clear = function()
			table.clear(picked)
			place()
		end,
	}
end

-- To look at it without a server: StuffView.example(gui, 200, true) shows two hundred things at the buyer.
function StuffView.example(gui: ScreenGui, many: number?, selling: boolean?): View
	local view: View
	local list: { Pile.Thing } = {}
	local kinds = {}
	for kind in Items.Rows do
		table.insert(kinds, kind)
	end
	table.sort(kinds)
	local random = Random.new(7)
	for i = 1, many or 214 do
		local kind = kinds[random:NextInteger(1, #kinds)]
		local odd = {}
		for _, row in Mutations.List do
			if random:NextNumber() < 0.015 then
				table.insert(odd, row.id)
			end
		end
		odd = Mutations.clean(odd)
		list[i] = { i = i, k = kind, v = Mutations.value(Items.Rows[kind].value, odd), m = odd, lock = i % 23 == 0 or nil, s = if i % 41 == 0 then 1 else nil }
	end
	local function find(i: number): Pile.Thing
		for _, one in list do
			if one.i == i then
				return one
			end
		end
		return list[1]
	end
	view = StuffView.new(gui, {
		tab = function() end,
		close = function()
			view.show(false)
		end,
		lock = function(i, on)
			find(i).lock = on or nil
			view.draw(list)
		end,
		show = function(i, on)
			find(i).s = if on then 1 else nil
			view.draw(list)
		end,
		sell = function(numbers)
			for _, i in numbers do
				table.remove(list, table.find(list, find(i)) :: number)
			end
			view.clear()
			view.draw(list)
			view.say(WORDS.Sold:format(#numbers, "$1"), true)
		end,
	})
	view.draw(list)
	view.selling(selling == true)
	view.show(true)
	return view
end

return StuffView
