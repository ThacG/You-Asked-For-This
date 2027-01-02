--!strict
-- The staff shop as an open catalogue: the goods on the left page, the one that is looked at on the right with its coupon. The last tab holds
-- the game passes, and a gift key beside each that turns the pages to GiftPage. After assets/previews/ui/Concept_Shop_A.png. It only draws and reports presses, the server sells.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Passes = require(Common:WaitForChild("Passes"))
local Quests = require(Common:WaitForChild("Quests"))
local Rows = require(Common:WaitForChild("Rows"))
local Shop = require(Common:WaitForChild("Shop"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local GiftPage = require(Client:WaitForChild("GiftPage"))
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local ShopView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local ROBUX = utf8.char(0xE002)

export type Seen = { cash: number, owned: { [string]: number }, supplies: { [string]: number }, kit: { [string]: string }, equipped: { [string]: string }, passes: { [string]: boolean }, stats: Shop.Stats, [string]: any }
export type Act = {
	buy: (id: string, have: number) -> (), wear: (slot: string, id: string | false) -> (), items: () -> (), -- to the inventory, where things are taken along
	pass: (id: string) -> (), close: () -> (),
	passes: () -> (), -- the page with the passes was opened
	people: (id: string) -> (), -- the gift page of this pass was opened, or wants its list once more
	find: (text: string) -> (), give: (id: string, person: GiftPage.Person) -> (),
}
export type View = {
	panel: Frame, show: (boolean) -> (), draw: (Seen) -> (), prices: ({ [string]: number }) -> (),
	pick: (section: string, id: string?) -> (), say: (words: string, good: boolean) -> (), busy: (boolean) -> (),
	openGift: () -> (), gift: GiftPage.View, giftPrice: (id: string, robux: number) -> (), -- 0: the gift is not on sale
}
type Card = { id: string, key: TextButton, edge: Frame, face: Frame, sticker: TextLabel, strip: ImageLabel, veil: Frame? }

local TABS = {
	{ id = "Gear", name = "GEAR", color = CUT.Sun }, { id = "Supplies", name = "SUPPLIES", color = CUT.Leaf }, { id = "Capsule", name = "CAPSULE", color = CUT.Sky },
	{ id = "Style", name = "STYLE", color = CUT.Lilac }, { id = "Office", name = "OFFICE", color = CUT.Orange }, { id = "Passes", name = "PASSES", color = CUT.Mustard, gap = 12 },
}

-- The kinds within a page, in the order they are shown: the slot or the section, and the heading. A kind without a heading here goes to the first.
local KINDS = {
	{ "Items", "ITEMS" }, { "Abilities", "ABILITIES" }, { "Gear", "GEAR" },
	{ "Trail", "TRAILS" }, { "Torch", "LAMPS" }, { "Steps", "FOOTPRINTS" }, { "Cheer", "CHEERS" }, { "Mug", "MUGS" }, { "Title", "TITLES" },
	{ "Glow", "LAMPS" }, { "Desk", "DESKS" }, { "Wall", "WALLS" },
	{ "OfficeWall", "WALLS" }, { "OfficeFloor", "FLOORS" }, { "OfficeDesk", "DESKS" }, { "OfficeLamp", "LAMPS" },
}

function ShopView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "Shop")
	local panel = desk.panel
	local seen: Seen? = nil
	local robux: { [string]: number }, gifts: { [string]: number } = {}, {}
	local section, chosen, waiting = "Gear", "", false
	local cards: { Card } = {}
	local pick: (string, string?) -> ()
	local openGift: () -> ()

	-- From the back to the front: covers, reader and tabs, the pages, the scissors.
	Kit.piece(panel, "Scrap", 26, 74, 676, 364, CUT.Mustard, 0.6, 0, 7)
	Kit.piece(panel, "Scrap", 16, 82, 680, 364, CUT.Coral, -0.4, 0, 5)
	Kit.art(panel, "Reader", 512, 2, 126, 87)
	local tabs = Kit.tabs(panel, 684, 72, TABS, function(id)
		pick(id)
	end)
	Kit.piece(panel, "Paper", 22, 78, 672, 360, Kit.WHITE, 0, 0, 4)
	local fold = Kit.box(panel, 440, 84, 22, 348, CUT.Brown)
	make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 1) }) }, fold)
	Kit.scraps(panel, "STAFF SHOP", 128, 18, 53)
	local purse = Kit.piece(panel, "Scrap", 636, 14, 126, 42, CUT.White, 3, 0, 4)
	Kit.box(purse.face, 9, 16, 10, 10, CUT.Coral, 5)
	local cash = Kit.text(purse.face, "", 22, 0, 98, 42, 22, CUT.Red, CENTER, Kit.COMIC)
	Kit.close(panel, 768, 2, act.close)

	local roll = make("ScrollingFrame", { Name = "Goods", Position = UDim2.fromOffset(32, 92), Size = UDim2.fromOffset(414, 334), BackgroundTransparency = 1, ScrollBarThickness = 9, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false, ScrollingDirection = Enum.ScrollingDirection.Y }, panel)

	-- The right page
	local X, W = 464, 218
	local stage = make("Frame", { Name = "Stage", Position = UDim2.fromOffset(X, 90), Size = UDim2.fromOffset(W, 110), BackgroundTransparency = 1 }, panel)
	local name = Kit.marker(panel, "", X - 4, 202, W + 8, 36, 19)
	local text = Kit.text(panel, "", X + 4, 241, W - 8, 74, 15, CUT.Ink, CENTER, Kit.PLAIN)
	text.TextWrapped, text.TextTruncate, text.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top
	local dots = make("Frame", { Name = "Levels", Position = UDim2.fromOffset(X, 292), Size = UDim2.fromOffset(W, 18), BackgroundTransparency = 1 }, panel)
	local fact = Kit.text(panel, "", X, 309, W, 32, 16, CUT.Pine, CENTER, Kit.COMIC)
	fact.TextWrapped, fact.TextTruncate = true, Enum.TextTruncate.None
	Kit.coupon(panel, X - 2, 340, W + 4, 86)
	local scissors = Kit.art(panel, "Scissors", 408, 388, 66, 61)
	local main: Kit.Press
	local side: Kit.Press
	local present: Kit.Press
	local gift: GiftPage.View
	local note = Kit.piece(panel, "Strip", X - 6, 308, W + 12, 34, CUT.Red, -1, 0, 3)
	local noteText = Kit.text(note.face, "", 10, 0, W - 8, 34, 15, CUT.White, CENTER, Kit.PLAIN)
	noteText.TextWrapped, note.base.Visible, note.base.ZIndex = true, false, 5

	local function item(): Shop.Item?
		return Shop.get(chosen)
	end
	local function mine(what: Shop.Item, now: Seen): boolean
		return if what.pass then now.passes[what.pass] == true else (now.owned[what.id] or 0) > 0
	end

	-- What the little strip on a card says, and its colour.
	local function sticker(id: string, now: Seen): (string, Color3)
		if section == "Passes" then
			local pass = Passes.get(id) :: Passes.Pass
			if now.passes[id] then
				return "YOURS", CUT.Leaf
			elseif pass.number == 0 or robux[id] == 0 then
				return "SOON", CUT.Grey
			end
			return `{ROBUX}{robux[id] or pass.robux}`, CUT.Sun
		end
		local what = Shop.get(id) :: Shop.Item
		if Shop.Waiting[id] then
			return "SOON", CUT.Grey
		elseif what.slot and now.equipped[what.slot] == id then
			return "WORN", CUT.Leaf
		elseif what.section == "Supplies" then
			local count = now.supplies[id] or 0
			return if count > 0 then `YOU HAVE {count}` else Kit.money(what.price[1]), if count > 0 then CUT.Leaf else CUT.Sun
		elseif what.pass then
			return if mine(what, now) then "YOURS" else "PASS", if mine(what, now) then CUT.Leaf else CUT.Lilac
		end
		local price = Shop.next(now :: any, id)
		if not price then
			return if what.slot then "YOURS" else "MAX", CUT.Leaf
		end
		local why = Shop.refuse(now :: any, math.huge, id, Shop.has(now :: any, id))
		if why == "Level" then
			return OfficeText.Kit.Level:format(Shop.from(what, Shop.has(now :: any, id), now :: any)), CUT.Grey
		elseif why == "Quest" then
			return OfficeText.Kit.Quest, CUT.Lilac
		elseif why == "Locked" then
			return "LOCKED", CUT.Grey
		end
		return Kit.money(price), CUT.Sun
	end

	local function mainPress()
		local now, what = seen, item()
		if not now or waiting then
			return
		elseif section == "Passes" then
			act.pass(chosen)
		elseif what and what.slot and mine(what, now) then
			act.wear(what.slot, if now.equipped[what.slot] == what.id then false else what.id)
		elseif what and what.pass then
			pick("Passes", what.pass)
		elseif what then
			act.buy(what.id, Shop.has(now :: any, what.id))
		end
	end
	main = Kit.press(panel, "", X + 9, 351, W - 18, 60, CUT.Coral, CUT.White, 27, mainPress, nil, -1)
	main.key.Name = "Buy"
	side = Kit.press(panel, "", X + 118, 351, 91, 60, CUT.Leaf, CUT.Ink, 17, function()
		if not waiting then
			act.items()
		end
	end, nil, 1)
	side.key.Name = "Inventory"
	present = Kit.press(panel, "", X + 149, 351, 60, 60, CUT.Sun, CUT.Ink, 17, function()
		if not waiting then
			openGift()
		end
	end, nil, 2)
	present.key.Name = "GiftOpen"
	Icons.sign(present.face, "Gift", UDim2.fromScale(0.5, 0.5), 38, CUT.Ink, CUT.Sun)
	-- How many gifts of this pass are paid for and wait for somebody.
	local badge = Kit.box(present.base, 40, -13, 30, 30, CUT.Coral, 15)
	badge.Name = "Badge"
	make("UIStroke", { Color = CUT.White, Thickness = 3 }, badge)
	local waits = Kit.text(badge, "", 0, 0, 30, 30, 20, CUT.White, CENTER, Kit.COMIC)

	local function drawPage()
		local now = seen
		if not now or gift.pass() then
			return
		end
		stage:ClearAllChildren()
		dots:ClearAllChildren()
		local paid = if section == "Passes" then GiftPage.count(now.credits, chosen) else 0
		side.base.Visible = section == "Supplies"
		present.base.Visible = section == "Passes" and (paid > 0 or (gifts[chosen] or 0) > 0 or RunService:IsStudio())
		badge.Visible, waits.Text = paid > 0, if paid > 9 then "9+" else tostring(paid)
		main.base.Size = UDim2.fromOffset(if section == "Supplies" then 100 elseif present.base.Visible then 130 else W - 18, 60)
		-- The paper of a button is made for one width, so all of its layers follow.
		for _, layer in main.base:GetDescendants() do
			if layer:IsA("ImageLabel") then
				layer.Size = UDim2.new(1, if layer.Name == "Face" then 0 else 6, 1, if layer.Name == "Face" then 0 elseif layer.Name == "Edge" then 6 else 5)
			end
		end
		fact.Text = ""
		local middle = UDim2.fromScale(0.5, 0.5)
		if section == "Passes" then
			local pass = Passes.get(chosen) :: Passes.Pass
			Icons.pass(stage, chosen, middle, 112)
			name.Text, text.Text, text.Size = pass.name:upper(), pass.text, UDim2.fromOffset(W - 8, 98)
			local has = now.passes[chosen] == true
			local soon = pass.number == 0 or robux[chosen] == 0
			main.set(not has and not soon and not waiting, if has then "YOU HAVE IT" elseif soon then OfficeText.Soon else `GET {ROBUX}{robux[chosen] or pass.robux}`)
			main.key.TextSize = if has or soon then 22 elseif present.base.Visible then 25 else 27
			return
		end
		local what = item()
		if not what then
			return
		end
		Icons.goods(stage, what, middle, 108)
		if what.rarity then
			Icons.rarity(stage, what.rarity, 0, 0)
		end
		name.Text, text.Text, text.Size = what.name:upper(), what.text, UDim2.fromOffset(W - 8, 54)
		local have, price = Shop.has(now :: any, what.id), Shop.next(now :: any, what.id)
		local why = Shop.refuse(now :: any, now.cash, what.id, have)
		local quest = if (why == "Quest" or why == "Level") and have < 1 then what.quest else nil
		if quest then -- how far they are with it, where the grades stand later
			local did, need = Quests.progress(now.quests, what.id)
			local groove = Kit.box(dots, 14, 0, W - 28, 18, CUT.White, 9)
			groove.Name = "Quest"
			make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, groove)
			if did > 0 then
				Kit.box(groove, 0, 0, math.max(18, math.floor((W - 28) * did / need)), 18, CUT.Leaf, 9)
			end
			Kit.text(groove, Quests.text(now.quests, what.id), 0, 0, W - 28, 18, 14, CUT.Ink, CENTER, Kit.COMIC).ZIndex = 3
		elseif what.levels and #what.levels > 1 then
			for i = 1, #what.levels do
				local dot = Kit.box(dots, W / 2 + (i - (#what.levels + 1) / 2) * 26 - 8, 1, 16, 16, if i <= have then CUT.Leaf else CUT.White, 8)
				make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, dot)
			end
		end
		if what.slot and mine(what, now) then
			local worn = now.equipped[what.slot] == what.id
			fact.Text = if worn then "IN USE" else "YOURS"
			main.set(not waiting, if worn then "TAKE OFF" else "USE IT", if worn then CUT.Sky else CUT.Pine)
			main.key.TextSize = 27
			return
		end
		if what.needs then
			fact.Text = `{(OfficeText.Stats :: any)[what.needs.stat]}: {(now.stats :: any)[what.needs.stat] or 0} of {what.needs.at}`
		elseif what.section == "Supplies" then
			fact.Text = if have > 0 then `In your inventory: {have}` else "One is used up each run."
		elseif what.levels then
			fact.Text = if price then `Next: {what.levels[have + 1]}` else `All of it: {what.levels[#what.levels]}`
		end
		fact.Text = if quest then (if why == "Level" then OfficeText.Kit.OrQuest:format(quest.ask) else quest.ask) else fact.Text:upper()
		fact.TextSize = Kit.size(fact.Text, W - 8, 16, if #fact.Text > 24 then 2 else 1)
		fact.TextColor3 = if quest then CUT.Plum elseif why == "Locked" or why == "Level" then CUT.Red else CUT.Pine
		local words, large = "", false
		if why == "Soon" then
			words = OfficeText.Soon
		elseif why == "PassOnly" then
			words = "SEE THE PASS"
		elseif why == "Owned" then
			words = "ALL YOURS"
		elseif why == "Full" then
			words = "SHELF FULL"
		elseif why == "Locked" then
			words = "LOCKED"
		elseif why == "Level" then
			words = `FROM {OfficeText.Kit.Level:format(Shop.from(what, have, now :: any))}`
		elseif why == "Quest" then
			words = OfficeText.Kit.QuestFirst
		else
			words, large = `BUY {Kit.money(price or 0)}`, true
			if why == "Money" then
				fact.Text, fact.TextColor3 = `{Kit.money((price or 0) - now.cash)} SHORT. GO TO WORK.`, CUT.Red
			end
		end
		main.set((why == nil or why == "PassOnly") and not waiting, words, if why == "PassOnly" then CUT.Plum else CUT.Coral)
		main.key.TextSize = if section == "Supplies" then 20 elseif large then 27 else 22
		if section == "Supplies" then
			side.set(have > 0 and not waiting, "MY ITEMS", if have > 0 then CUT.Leaf else CUT.White)
		end
	end

	local function drawCards()
		for _, card in cards do
			local on = card.id == chosen
			card.edge.BackgroundColor3 = if on then CUT.Mustard else CUT.White
			card.face.Rotation = if on then -2 else 0
			card.key.ZIndex = if on then 2 else 1
			if seen then
				card.sticker.Text, card.strip.ImageColor3 = sticker(card.id, seen)
				card.strip.BackgroundColor3 = card.strip.ImageColor3
				if card.veil then -- out of reach for now
					local have = Shop.has(seen :: any, card.id)
					local why = Shop.refuse(seen :: any, math.huge, card.id, have)
					card.veil.Visible = have < 1 and (why == "Level" or why == "Quest")
				end
			end
		end
	end

	local function look(id: string)
		if chosen ~= id then
			chosen = id
			note.base.Visible = false
			drawCards()
			drawPage()
		end
	end

	-- A long page is sorted by kind, with a heading over each and a row of small tabs above the page that leads there.
	local chips: { { key: TextButton, y: number } } = {}
	local heads: { TextLabel } = {}
	local length = 0 -- of the page, before the screen scales it
	local function here()
		local at, top, tall = 1, roll.CanvasPosition.Y, roll.AbsoluteCanvasSize.Y
		local scale = if length > 0 and tall > 0 then tall / length else 1
		local last = top > 0 and top + roll.AbsoluteWindowSize.Y >= tall - 2 -- the end of the page: the last kinds cannot reach the top
		for i, chip in chips do
			if last or top + 12 >= chip.y * scale then
				at = i
			end
		end
		for i, chip in chips do
			chip.key.BackgroundColor3 = if i == at then CUT.Ink else CUT.White
			chip.key.TextColor3 = if i == at then CUT.White else CUT.Ink
		end
	end

	roll:GetPropertyChangedSignal("CanvasPosition"):Connect(here)

	local function fill()
		tabs.set(section)
		for _, chip in chips do
			chip.key:Destroy()
		end
		for _, head in heads do
			head:Destroy()
		end
		table.clear(chips)
		table.clear(heads)
		for _, card in cards do
			card.key:Destroy()
		end
		table.clear(cards)
		local passes = section == "Passes"
		local ids = {}
		local all = table.clone((if passes then Passes.List else Shop.List) :: { any })
		for _, thing in if passes or not seen then {} else Rows.goods((seen :: any).owned) do -- rewards that are in no list, only for those who have them
			table.insert(all, thing)
		end
		for _, thing in all do
			local hidden = not passes and thing.earned and not (seen and mine(thing, seen)) -- a reward is only there for those who have it
			if not hidden and (passes or (Shop.Tabs[thing.section] or thing.section) == section) then
				table.insert(ids, thing.id)
			end
		end
		local across, w, h = if passes then 3 else 4, if passes then 124 else 92, if passes then 158 else 146
		local kinds, known = {} :: { { name: string, ids: { string } } }, {} :: { [string]: { string } }
		for _, kind in if passes then {} else KINDS do
			known[kind[1]] = {}
			table.insert(kinds, { name = kind[2], ids = known[kind[1]] })
		end
		for _, id in if passes then {} else ids do
			local thing = Shop.get(id) :: Shop.Item
			table.insert(known[thing.slot or thing.section] or kinds[1].ids, id)
		end
		for i = #kinds, 1, -1 do
			if #kinds[i].ids == 0 then
				table.remove(kinds, i)
			end
		end
		local many = #kinds > 1
		roll.Position, roll.Size = UDim2.fromOffset(32, if many then 124 else 92), UDim2.fromOffset(414, if many then 302 else 334)
		local spots, y = {} :: { [string]: Vector2 }, 6
		if many then
			table.clear(ids)
			local left, letters = 34, 0 -- every tab is as wide as its word, and what is left of the page is shared out
			for _, kind in kinds do
				letters += #kind.name
			end
			local room = math.min(36, (407 - letters * 7.4) / #kinds - 5)
			for _, kind in kinds do
				local head = Kit.text(roll, kind.name, 8, y, 380, 22, 17, CUT.Ink, Enum.TextXAlignment.Left, Kit.COMIC)
				table.insert(heads, head)
				local key = make("TextButton", { Name = "To" .. kind.name, Position = UDim2.fromOffset(left, 88), Size = UDim2.fromOffset(#kind.name * 7.4 + room, 33), BackgroundColor3 = CUT.White, FontFace = Kit.COMIC, Text = kind.name, TextSize = 14, TextColor3 = CUT.Ink, AutoButtonColor = true, SelectionImageObject = Kit.halo() }, panel)
				make("UICorner", { CornerRadius = UDim.new(0, 6) }, key)
				make("UIStroke", { Color = CUT.Ink, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, key)
				left += #kind.name * 7.4 + room + 5
				local top = y
				key.Activated:Connect(function()
					local scale = roll.AbsoluteCanvasSize.Y / math.max(1, length)
					roll.CanvasPosition = Vector2.new(0, math.max(0, top - 4) * scale)
					look(kind.ids[1])
				end)
				table.insert(chips, { key = key, y = top })
				y += 26
				for n, id in kind.ids do
					spots[id] = Vector2.new(6 + (n - 1) % across * (w + 8), y + (n - 1) // across * (h + 8))
					table.insert(ids, id)
				end
				y += math.ceil(#kind.ids / across) * (h + 8) + 6
			end
		else
			for n, id in ids do
				spots[id] = Vector2.new(6 + (n - 1) % across * (w + 8), y + (n - 1) // across * (h + 8))
			end
			y += math.ceil(#ids / across) * (h + 8)
		end
		for _, id in ids do
			local key = make("TextButton", { Name = id, Position = UDim2.fromOffset(spots[id].X, spots[id].Y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, SelectionImageObject = Kit.halo() }, roll)
			local face = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, key)
			Kit.box(face, 2, 4, w, h, CUT.Ink, 7).BackgroundTransparency = 0.72
			local edge = Kit.box(face, 0, 0, w, h, CUT.White, 7)
			Kit.box(edge, 4, 4, w - 8, h - 8, Color3.fromHex("FBF3E2"), 5)
			if passes then
				Icons.pass(face, id, UDim2.fromOffset(w / 2, 50), 90)
				local label = Kit.text(face, (Passes.get(id) :: Passes.Pass).name:upper(), 6, 95, w - 12, 34, 15, CUT.Ink, CENTER, Kit.COMIC)
				label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.None
			else
				Icons.goods(face, Shop.get(id) :: Shop.Item, UDim2.fromOffset(w / 2, 60), 84)
			end
			local veil = if passes then nil else Kit.box(face, 4, 4, w - 8, h - 8, Color3.fromHex("DAD5CB"), 5)
			if veil then
				veil.Name, veil.BackgroundTransparency, veil.Visible = "Veil", 0.3, false
			end
			local words, strip = Kit.marker(face, "", 5, h - 29, w - 10, 23, 15)
			words.Position, words.Size, words.TextWrapped = UDim2.new(), UDim2.fromScale(1, 1), false
			key.Activated:Connect(function()
				look(id)
				if GuiService.SelectedObject == key then
					GuiService.SelectedObject = main.key
				end
			end)
			key.SelectionGained:Connect(function()
				look(id)
			end)
			table.insert(cards, { id = id, key = key, edge = edge, face = face, sticker = words, strip = strip, veil = veil })
		end
		roll.CanvasSize, roll.CanvasPosition = UDim2.fromOffset(0, y + 2), Vector2.zero
		length = y + 2
		here()
	end

	-- Turns both pages to the people and back. What belongs to the shop only waits underneath, nothing is covered.
	local shop = { roll, stage, name.Parent :: GuiObject, text, dots, fact, main.base, scissors } :: { GuiObject }
	local function turn(id: string?)
		local selected = GuiService.SelectedObject
		local inside = selected ~= nil and selected:IsDescendantOf(panel)
		if id then
			gift.open(id)
		else
			gift.close()
		end
		note.base.Visible = false
		if inside then
			GuiService.SelectedObject = if id then gift.first() else present.key
		end
		for _, item in shop do
			item.Visible = id == nil
		end
		if id then
			side.base.Visible, present.base.Visible = false, false
			act.people(id)
		else
			drawPage()
		end
	end
	function openGift()
		if section == "Passes" and not gift.pass() then
			turn(chosen)
		end
	end
	local function goBack() -- one step
		if not gift.pass() then
			act.close()
		elseif gift.typing():IsFocused() then
			gift.typing():ReleaseFocus()
		else
			turn(nil)
		end
	end
	gift = GiftPage.new(panel, {
		find = act.find, send = act.give, back = goBack,
		again = function()
			act.people(gift.pass() or chosen)
		end,
	})
	-- A keyboard on the screen covers the lower half, so the catalogue moves up until the box can be seen.
	local lifted = 0
	local function dodge()
		local up, box = 0, gift.typing()
		if UserInputService.OnScreenKeyboardVisible and box:IsFocused() then
			up = math.max(0, box.AbsolutePosition.Y + box.AbsoluteSize.Y + lifted + 12 - UserInputService.OnScreenKeyboardPosition.Y)
		end
		if up ~= lifted then
			lifted = up
			panel.Position = UDim2.new(0.5, 0, 0.5, -up)
		end
	end
	for _, what in { "OnScreenKeyboardVisible", "OnScreenKeyboardPosition" } do
		UserInputService:GetPropertyChangedSignal(what):Connect(dodge)
	end
	gift.typing().Focused:Connect(dodge)
	gift.typing().FocusLost:Connect(dodge)

	function pick(where, id)
		if gift.pass() then
			turn(nil)
		end
		local selected = GuiService.SelectedObject
		local inside = selected ~= nil and selected:IsDescendantOf(panel)
		section = where
		fill()
		chosen = id or cards[1].id
		note.base.Visible = false
		drawCards()
		drawPage()
		if inside then
			GuiService.SelectedObject = tabs.keys[where]
		end
		if where == "Passes" then
			act.passes()
		end
	end
	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = goBack,
		[Enum.KeyCode.ButtonL1] = function()
			tabs.step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			tabs.step(1)
		end,
	})
	pick("Gear")
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return if gift.pass() then gift.first() else cards[1].key
		end)
	end

	local said = 0
	return {
		panel = panel, pick = pick, openGift = openGift, gift = gift,
		show = function(on)
			if not on and gift.pass() then
				turn(nil)
			end
			desk.show(on)
		end,
		giftPrice = function(id, price)
			gifts[id] = price
			gift.price(id, price)
			drawPage()
		end,
		draw = function(now)
			seen = now
			gift.credits(now.credits or {})
			cash.Text, cash.TextSize = Kit.money(now.cash), if now.cash >= 1e6 then 16 else 22
			drawCards()
			drawPage()
		end,
		prices = function(list)
			robux = list
			drawCards()
			drawPage()
		end,
		busy = function(on)
			waiting = on
			drawPage()
		end,
		say = function(words, good)
			if gift.pass() then
				gift.say(words, good)
				return
			end
			said += 1
			local mineNow = said
			noteText.Text = words
			noteText.TextColor3 = if good then CUT.Ink else CUT.White
			note.face.ImageColor3 = if good then CUT.Leaf else CUT.Red
			note.face.BackgroundColor3 = note.face.ImageColor3
			note.base.Visible = words ~= ""
			task.delay(4, function()
				if mineNow == said then
					note.base.Visible = false
				end
			end)
		end,
	}
end

-- To look at it without a server: ShopView.example(gui, "Style", "DeepEnd"). say shows a refusal on top.
-- giving opens the gift page of that pass in one of the states of STATES, such as ShopView.example(gui, "Passes", "NightShift", nil, "Chosen").
type Look = (View, GiftPage.Person) -> ()
local STATES: { [string]: Look } = {
	Loading = function(view)
		view.gift.people(nil, nil)
	end,
	List = function() end,
	Chosen = function(view)
		view.gift.choose(11)
	end,
	Alone = function(view)
		view.gift.people({}, nil)
	end,
	NoList = function(view)
		view.gift.people(nil, nil)
		view.gift.people(nil, OfficeText.Reasons.Failed)
	end,
	Finding = function(view)
		view.gift.finding()
	end,
	Found = function(view, person)
		view.gift.found(person)
	end,
	FoundHas = function(view, person)
		for _, pass in Passes.List do
			person.has[tostring(pass.number)] = true
		end
		view.gift.found(person)
	end,
	NotFound = function(view)
		view.gift.found(nil, OfficeText.Reasons.GiftNobody or OfficeText.Reasons.Failed)
	end,
	Paid = function(view)
		view.gift.credits({ [tostring((Passes.get(view.gift.pass()) :: Passes.Pass).number)] = 1 })
		view.gift.choose(11)
	end,
	Shut = function(view)
		view.giftPrice(view.gift.pass() :: string, 0)
	end,
	Sending = function(view)
		view.gift.choose(11)
		view.gift.stage("sending")
	end,
	Window = function(view)
		view.gift.choose(11)
		view.gift.stage("window")
	end,
	Way = function(view)
		view.gift.choose(11)
		view.gift.stage("way")
	end,
	Sent = function(view, person)
		view.gift.found(person)
		view.gift.stage("sent")
	end,
	Refused = function(view)
		view.gift.choose(11)
		view.gift.say(OfficeText.Reasons.GiftAsk or OfficeText.Reasons.Failed, false)
	end,
	Kept = function(view)
		view.gift.credits({ [tostring((Passes.get(view.gift.pass()) :: Passes.Pass).number)] = 1 })
		view.gift.choose(11)
		view.gift.say(OfficeText.Gift.Kept, true)
	end,
}
function ShopView.example(gui: ScreenGui, section: string?, id: string?, say: string?, giving: string?): View
	local view = ShopView.new(gui, {
		buy = function() end, wear = function() end, bag = function() end, pass = function() end, close = function() end,
		passes = function() end, people = function() end, find = function() end, give = function() end,
	})
	local coffee = tostring((Passes.get("CrewCoffee") :: Passes.Pass).number)
	view.draw({
		cash = 1240, owned = { Trainers = 2, AlarmClock = 3, GlowMint = 1, Coffee = 1, TrailMint = 1 }, supplies = { Biscuit = 3, EnergyBar = 1 }, kit = { ["1"] = "Biscuit" },
		equipped = { Glow = "GlowMint", Title = "Coffee" }, passes = { NightShift = true }, stats = { depth = 3, contracts = 14, objectives = 9, bestRun = 420, runs = 11, wins = 6 },
		credits = { [coffee] = 1 },
	})
	view.pick(section or "Gear", id)
	if giving then
		local pass = Passes.get(id) or Passes.List[2]
		view.pick("Passes", pass.id)
		view.giftPrice(pass.id, pass.robux)
		view.openGift()
		view.gift.credits({})
		view.gift.people({
			{ id = 11, name = "pickle_in_a_jar", display = "Pickle", has = {} }, { id = 12, name = "LongestNamePossible1", display = "WWWMMMWWWMMMWWWMMMWW", has = {} },
			{ id = 13, name = "sockpuppet", display = "Sock", has = { [tostring(pass.number)] = true } }, { id = 14, name = "mintcondition", display = "Mint Condition", has = {} },
			{ id = 15, name = "Pim_1999", display = "Pim", has = {} },
		}, nil);
		(STATES[giving] or STATES.List)(view, { id = 99, name = "SomebodyFarAway", display = "Somebody Far Away", has = {} })
	end
	if say then
		view.say(OfficeText.Reasons[say] or say, OfficeText.Reasons[say] == nil)
	end
	view.show(true)
	return view
end

return ShopView
