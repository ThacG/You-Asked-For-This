--!strict
-- The two pages of the inventory beside MY LOOT. MY ITEMS: everything that was bought, with the two slots for what comes along on the next
-- run. ABILITIES: the same for those, with a second slot from level 20. The shop only sells, things are taken along here (Thac, 1 January 2027).
-- The same cardboard box as MY LOOT, after assets/previews/ui/Concept_Stuff_A.png. It only draws and reports presses, the server decides.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Gear"))
local Rows = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Rows"))
local Shop = require(ReplicatedStorage.Common:WaitForChild("Shop"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Shelf = require(Client:WaitForChild("Shelf"))
local Ui = require(Client:WaitForChild("Ui"))

local BagView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local WORDS = OfficeText.Kit
local COLUMNS, WIDE, HIGH = 5, 91, 92
local FILTERS = { "All", "Supplies", "Gear", "Looks" }

export type Seen = { owned: { [string]: number }, supplies: { [string]: number }, kit: { [string]: string }, skills: { [string]: string }, equipped: { [string]: string }, passes: { [string]: boolean }, [string]: any }
export type Act = { tab: (string) -> (), close: () -> (), shop: () -> (), item: (slot: number, id: string | false) -> (), skill: (slot: number, id: string | false) -> (), wear: (slot: string, id: string | false) -> () }
export type View = { panel: Frame, show: (boolean) -> (), draw: (Seen?) -> (), busy: (boolean) -> (), say: (string, boolean) -> () }
type Slot = { base: Frame, key: TextButton, edge: Frame, stage: Frame, word: TextLabel, count: TextLabel }

-- Everything of the shop that is theirs, things for runs first. What is used up stays as long as it lies in a slot, so that one sees why it is empty.
function BagView.list(seen: Seen, filter: string): { Shop.Item }
	local groups: { { Shop.Item } } = { {}, {}, {} }
	local all = table.clone(Shop.List)
	for _, thing in Rows.goods(seen.owned) do
		table.insert(all, thing)
	end
	for _, item in all do
		if (item.section == "Abilities") ~= (filter == "Skills") then
			continue -- they have a page of their own
		end
		local kind = if item.section == "Supplies" or item.section == "Items" or item.section == "Abilities" then 1 elseif item.section == "Gear" then 2 else 3
		local waits = false
		for _, id in seen.kit do
			waits = waits or id == item.id
		end
		local mine = Shop.has(seen :: any, item.id) > 0 or (kind == 1 and waits) or (item.pass ~= nil and seen.passes[item.pass] == true)
		if mine and (filter == "All" or filter == "Skills" or filter == ({ "Supplies", "Gear", "Looks" })[kind]) then
			table.insert(groups[kind], item)
		end
	end
	local list = groups[1]
	for i = 2, 3 do
		table.move(groups[i], 1, #groups[i], #list + 1, list)
	end
	return list
end

-- page: "Items" or "Skills"
function BagView.new(gui: ScreenGui, page: string, act: Act): View
	local desk = Kit.desk(gui, page)
	local panel = desk.panel
	local skills = page == "Skills"
	local seen: Seen? = nil
	local things: { Shop.Item } = {}
	local filter, chosen, waiting = "All", "", false
	local draw: () -> ()
	local function bag(now: Seen): { [string]: string } -- what lies in the slots of this page
		return (if skills then now.skills else now.kit) or {}
	end
	local function fits(item: Shop.Item): boolean -- can it lie in one of them
		return if skills then item.section == "Abilities" else item.section == "Supplies" or item.section == "Items"
	end
	local put = if skills then act.skill else act.item
	local function opened(i: number): boolean
		return not skills or ((Players.LocalPlayer and Players.LocalPlayer:GetAttribute("Level") or 1) :: number) >= Shop.Fits.Skills[i]
	end

	-- From the back to the front: the boss, the tabs, the box, its papers.
	Kit.art(panel, "CrewMonster", 474, -20, 112, 77)
	local tabs = Kit.tabs(panel, 688, 66, Kit.Own, act.tab)
	tabs.set(page)
	local cardboard = Kit.art(panel, "Box", 4, 38, 706, 406)
	cardboard.BackgroundTransparency, cardboard.BackgroundColor3 = if cardboard.Image == "" then 0 else 1, CUT.Brown
	local title = make("Frame", { Name = "Title", Size = UDim2.new(), BackgroundTransparency = 1 }, panel)
	Kit.scraps(title, if skills then WORDS.Skills else WORDS.Items, 146, 4, 48)
	Kit.art(panel, "Fragile", 58, 14, 62, 59).Rotation = -7
	local tag = Kit.piece(panel, "Scrap", 588, 12, 140, 38, CUT.White, 2, 0, 4)
	tag.base.Visible = not skills
	Kit.box(tag.face, 9, 14, 10, 10, CUT.Coral, 5)
	local count = Kit.text(tag.face, "", 24, 0, 112, 38, 18, CUT.Red, CENTER, Kit.COMIC)
	Kit.close(panel, 768, 2, act.close)

	-- The slots: a strip of paper over the shelf
	Kit.piece(panel, "Paper", 202, 76, 488, 112, Kit.WHITE, 0.2, 0, 4)
	Kit.text(panel, if skills then WORDS.Skills else WORDS.Along, 394, 84, 284, 22, 17, CUT.Ink, CENTER, Kit.COMIC)
	local hint = Kit.text(panel, if skills then WORDS.SkillText else "", 398, 108, 276, 70, 15, CUT.Ink, CENTER, Kit.PLAIN)
	hint.TextWrapped, hint.TextTruncate = true, Enum.TextTruncate.None
	local slots: { Slot } = {}
	for i = 1, if skills then #Shop.Fits.Skills else Shop.Fits.Items do
		local base = make("Frame", { Name = `Slot{i}`, Position = UDim2.fromOffset(216 + (i - 1) * 90, 84), Size = UDim2.fromOffset(82, 96), BackgroundTransparency = 1 }, panel)
		local edge = Kit.box(base, 0, 0, 82, 74, CUT.White, if skills then 37 else 9)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, edge)
		Kit.box(edge, 4, 4, 74, 66, Color3.fromHex("E9DDC6"), if skills then 33 else 7)
		local stage = make("Frame", { Name = "Stage", Size = UDim2.fromOffset(82, 74), BackgroundTransparency = 1, ZIndex = 2 }, base)
		local word = Kit.text(base, "", -6, 75, 94, 20, 14, CUT.Ink, CENTER, Kit.COMIC)
		local number = Kit.text(base, "", 46, 52, 32, 20, 16, CUT.Pine, Enum.TextXAlignment.Right, Kit.COMIC)
		number.ZIndex = 3
		local key = make("TextButton", { Name = "Key", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo(), ZIndex = 5 }, base)
		key.Activated:Connect(function()
			local now = seen
			if not now or waiting or not opened(i) then
				return
			end
			local there, item = bag(now)[tostring(i)], Shop.get(chosen)
			if item and fits(item) and there ~= item.id and Shop.has(now :: any, item.id) > 0 then
				put(i, item.id)
			elseif there and there ~= chosen then
				chosen = there
				draw()
			elseif there then
				put(i, false)
			end
		end)
		slots[i] = { base = base, key = key, edge = edge, stage = stage, word = word, count = number }
	end

	-- The list
	Kit.piece(panel, "Paper", 202, 226, 488, 200, Kit.WHITE, 0, 0, 4)
	local chips: { [string]: Kit.Press } = {}
	for i, id in if skills then {} else FILTERS do
		chips[id] = Kit.press(panel, (WORDS.Filters :: any)[id], 208 + (i - 1) * 118, 191, 110, 32, CUT.White, CUT.Ink, 16, function()
			filter = id
			draw()
		end, nil, if i % 2 == 0 then 1 else -1)
		chips[id].key.Name = id
	end
	local empty = Kit.text(panel, if skills then WORDS.NoSkills else "", 214, 258, 464, 110, 24, CUT.Ink, CENTER, Kit.HAND)
	empty.TextWrapped, empty.TextTruncate = true, Enum.TextTruncate.None

	-- The page on the left
	local X, W = 28, 164
	Kit.piece(panel, "Paper", X, 78, W, 348, Kit.WHITE, -0.4, 0, 4)
	local left = make("Frame", { Name = "Page", Position = UDim2.fromOffset(X, 78), Size = UDim2.fromOffset(W, 348), BackgroundTransparency = 1 }, panel)
	local stage = make("Frame", { Name = "Stage", Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(W - 20, 104), BackgroundTransparency = 1 }, left)
	local name = Kit.marker(left, "", 2, 114, W - 4, 42, 18)
	local text = Kit.text(left, "", 10, 158, W - 20, 74, 14, CUT.Ink, CENTER, Kit.PLAIN)
	text.TextWrapped, text.TextTruncate, text.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top
	local fact = Kit.text(left, "", 6, 232, W - 12, 22, 16, CUT.Pine, CENTER, Kit.COMIC)
	local main = Kit.press(left, "", 10, 262, W - 20, 60, CUT.Coral, CUT.White, 20, function()
		local now, item = seen, Shop.get(chosen)
		if not now or waiting then
			return
		elseif not item then
			act.shop()
		elseif fits(item) then
			local free: number? = nil
			for i = #slots, 1, -1 do
				local there = bag(now)[tostring(i)]
				if there == item.id then
					put(i, false)
					return
				end
				free = if opened(i) and (there == nil or Shop.has(now :: any, there) < 1) then i else free
			end
			if free then
				put(free, item.id)
			elseif skills then
				put(1, item.id) -- with a single slot the new one takes its place
			else
				script.Parent:SetAttribute("Refused", os.clock())
				hint.Text = WORDS.Full
			end
		elseif item.slot then
			act.wear(item.slot, if now.equipped[item.slot] == item.id then false else item.id)
		end
	end, nil, -0.8)
	main.key.Name = "Main"
	local note = Kit.note(panel, 214, 386, 464)

	local drawn = ""
	local function drawPage()
		local item = Shop.get(chosen)
		if (if item then item.id else "") ~= drawn then
			drawn = if item then item.id else ""
			stage:ClearAllChildren()
			if item then
				Icons.goods(stage, item, UDim2.fromScale(0.5, 0.5), 100)
				if item.rarity then
					Icons.rarity(stage, item.rarity, -4, -2)
				end
			end
		end
		if stage:FindFirstChild("Box") == nil and not item then
			Icons.paper(stage, if skills then "Sparkles" else "Box", UDim2.fromScale(0.5, 0.5), 92).Name = "Box"
		end
		name.Text = if item then item.name:upper() elseif skills then WORDS.Skills else WORDS.Items
		name.TextSize = Kit.size(name.Text, W - 30, 20, 2)
		text.Text = if item then item.text else ""
		fact.Text = ""
		local now = seen
		if not item or not now then
			main.base.Visible = true
			main.set(not waiting, WORDS.Shop, CUT.Coral)
			return
		end
		local have = Shop.has(now :: any, item.id)
		if fits(item) then
			local along, grade = false, Gear.grade(item.id, have)
			for _, id in bag(now) do
				along = along or id == item.id
			end
			fact.Text = if grade and grade.run then WORDS.Once elseif grade and grade.uses then WORDS.Uses:format(grade.uses) elseif grade and grade.wait then WORDS.Wait:format(grade.wait) elseif have > 0 then WORDS.Have:format(have) else WORDS.Out
			main.base.Visible = have > 0 or along
			main.set(not waiting, if along then WORDS.Away else WORDS.Put, if along then CUT.Sky else CUT.Pine)
		elseif item.slot then
			local worn = now.equipped[item.slot] == item.id
			main.base.Visible = true
			main.set(not waiting, if worn then WORDS.Off else WORDS.Wear, if worn then CUT.Sky else CUT.Pine)
		else
			fact.Text = if item.levels then item.levels[math.clamp(have, 1, #item.levels)]:upper() else WORDS.Works
			main.base.Visible = false
		end
		fact.TextSize = Kit.size(fact.Text, W - 16, 17)
		fact.TextColor3 = if have > 0 then CUT.Pine else CUT.Red
		main.key.TextSize = Kit.size(main.key.Text, W - 36, 21)
	end

	local shelf: Shelf.View? = nil
	do
		shelf = Shelf.new(panel, 212, 234, 474, 184, COLUMNS, WIDE, HIGH, function(parent)
			local mine: Shop.Item? = nil
			local base = make("Frame", { Name = "Card", Size = UDim2.fromOffset(WIDE - 7, HIGH - 8), BackgroundTransparency = 1 }, parent)
			Kit.box(base, 2, 4, WIDE - 9, HIGH - 10, CUT.Ink, 6).BackgroundTransparency = 0.72
			local edge = Kit.box(base, 0, 0, WIDE - 7, HIGH - 8, CUT.White, 6)
			Kit.box(edge, 3, 3, WIDE - 13, HIGH - 14, Color3.fromHex("FBF5E8"), 4)
			local picture = make("Frame", { Name = "Picture", Size = UDim2.fromOffset(WIDE - 7, HIGH - 30), BackgroundTransparency = 1 }, edge)
			local strip = Kit.box(edge, 6, HIGH - 29, WIDE - 19, 17, CUT.Grey, 3)
			strip.Rotation = -1
			local words = Kit.text(strip, "", 0, 0, WIDE - 19, 17, 14, CUT.Ink, CENTER, Kit.COMIC)
			words.TextTruncate = Enum.TextTruncate.None
			local key = make("TextButton", { Name = "Key", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo(), ZIndex = 5 }, base)
			key.Activated:Connect(function()
				if mine then
					chosen = mine.id
					draw()
				end
			end)
			return {
				base = base, key = key,
				bind = function(item: Shop.Item)
					local now = seen :: Seen
					if mine ~= item then
						mine = item
						picture:ClearAllChildren()
						Icons.goods(picture, item, UDim2.fromScale(0.5, 0.52), 56)
					end
					local slot: string? = nil
					for number, id in bag(now) do
						slot = if id == item.id then number else slot
					end
					local have = Shop.has(now :: any, item.id)
					local on = item.slot ~= nil and now.equipped[item.slot] == item.id
					words.Text = if Gear.get(item.id) then (if slot then WORDS.Slot:format(tonumber(slot) :: number) else WORDS.Grade:format(have)) elseif item.section == "Supplies" then (if slot then `x{have}  {WORDS.Slot:format(tonumber(slot) :: number)}` else `x{have}`) elseif on then "IN USE" elseif item.section == "Gear" and item.levels and #item.levels > 1 then WORDS.Level:format(have) elseif item.section == "Gear" then WORDS.Works else "YOURS"
					words.TextSize = Kit.size(words.Text, WIDE - 23, 14)
					strip.BackgroundColor3 = if slot or on then CUT.Leaf elseif fits(item) then CUT.Sun elseif item.section == "Gear" then CUT.Sky else CUT.Grey
					edge.BackgroundColor3, edge.Rotation = if item.id == chosen then CUT.Mustard else CUT.White, if item.id == chosen then -2 else 0
				end,
			}
		end)
	end

	function draw()
		local now = seen
		for i, slot in slots do
			slot.stage:ClearAllChildren()
			local opens = if skills then Shop.Fits.Skills[i] else 1
			local open = opened(i)
			local item = if now and open then Shop.get(bag(now)[tostring(i)]) else nil
			local have = if item and now then Shop.has(now :: any, item.id) else 0
			local grade = if item then Gear.grade(item.id, have) else nil
			if item then
				local picture = Icons.goods(slot.stage, item, UDim2.fromScale(0.5, 0.5), 64)
				for _, part in if have < 1 then picture:GetDescendants() else {} do
					if part:IsA("ImageLabel") then
						part.ImageTransparency = 0.6
					end
				end
			elseif open then
				Kit.text(slot.stage, "+", 0, 0, 82, 72, 40, Color3.fromHex("B9AB90"), CENTER, Kit.COMIC)
			else
				Icons.sign(slot.stage, "Lock", UDim2.fromScale(0.5, 0.5), 30, CUT.Ink, Color3.fromHex("E9DDC6"))
			end
			slot.word.Text = if not open then WORDS.Level:format(opens) elseif item and have < 1 then WORDS.Out elseif item then WORDS.Slot:format(i) else WORDS.Empty
			slot.word.TextColor3 = if item and have < 1 then CUT.Red else CUT.Ink
			slot.count.Text = if grade then (if grade.uses then `x{grade.uses}` else "") elseif item and have > 0 then `x{have}` else ""
			slot.edge.BackgroundColor3 = if item and item.id == chosen then CUT.Mustard elseif item then CUT.Leaf else CUT.White
		end
		if shelf and now then
			things = BagView.list(now, if skills then "Skills" else filter)
			local there = false
			for _, item in things do
				there = there or item.id == chosen
			end
			if not there then
				chosen = if things[1] then things[1].id else ""
			end
			shelf.set(things)
			empty.Text = if #things > 0 then "" elseif skills then WORDS.NoSkills else WORDS.None
			hint.Text = if skills then WORDS.SkillText elseif Gear.get(chosen) then (if (Gear.grade(chosen, 1) :: Gear.Grade).run then WORDS.Never else WORDS.Again) else WORDS.OneEach
			local every = #BagView.list(now, "All")
			count.Text = `{every} {WORDS.Things}`
			count.TextSize = Kit.size(count.Text, 108, 18)
		end
		for id, chip in chips do
			chip.set(true, nil, if id == filter then CUT.Sun else CUT.White)
		end
		drawPage()
	end

	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = act.close,
		[Enum.KeyCode.ButtonL1] = function()
			tabs.step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			tabs.step(1)
		end,
	})
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			local first = if shelf then shelf.cell(1) else nil
			return if first and #things > 0 and first.key then first.key elseif skills then tabs.keys.Skills else main.key
		end)
	end
	draw()
	return {
		panel = panel, say = note,
		show = function(on)
			if on then
				filter = "All"
				draw()
			end
			desk.show(on)
		end,
		draw = function(new)
			seen = new or seen
			draw()
		end,
		busy = function(on)
			waiting = on
			drawPage()
		end,
	}
end

-- To look at it without a server: BagView.example(gui, "Items")
function BagView.example(gui: ScreenGui, page: string?): View
	local view: View
	local seen: Seen = {
		owned = { Trainers = 2, AlarmClock = 3, GlowMint = 1, TrailMint = 1, Pocket = 1, BubbleWrap = 2, GrapplingStapler = 1, Overtime = 1, Stamp = 3 }, supplies = { Biscuit = 3, EnergyBar = 1, WakeCall = 2 }, kit = { ["1"] = "Biscuit" }, skills = { ["1"] = "Overtime" },
		equipped = { Glow = "GlowMint" }, passes = {},
	}
	view = BagView.new(gui, page or "Items", {
		tab = function() end, shop = function() end,
		close = function()
			view.show(false)
		end,
		item = function(slot, id)
			for key, there in seen.kit do
				if there == id then
					seen.kit[key] = seen.kit[tostring(slot)]
				end
			end
			seen.kit[tostring(slot)] = id or nil :: any
			view.draw(seen)
		end,
		skill = function(slot, id)
			seen.skills[tostring(slot)] = id or nil :: any
			view.draw(seen)
		end,
		wear = function(slot, id)
			seen.equipped[slot] = id or nil :: any
			view.draw(seen)
		end,
	})
	view.draw(seen)
	view.show(true)
	return view
end

return BagView
