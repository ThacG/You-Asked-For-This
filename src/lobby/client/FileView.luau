--!strict
-- STAFF FILE: the yellow folder about one player. Photo, rank, level and awards on the left, every number on the right. The same folder
-- opens for a colleague, then without the tabs. After assets/previews/ui/Concept_Profile_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = ReplicatedStorage:WaitForChild("Common")
local Awards = require(Common:WaitForChild("Awards")) :: any
local Items = require(Common:WaitForChild("Items")) :: any
local Levels = require(Common:WaitForChild("Levels")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Stats = require(Common:WaitForChild("Stats")) :: any
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Avatars = require(Client:WaitForChild("Avatars"))
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local FileView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local WORDS = OfficeText.File

export type Profile = {
	id: number, name: string, level: number, stars: number, rank: string, title: string?, stats: { [string]: any }, awards: { [string]: number },
	index: { have: number, of: number },
}
export type Act = { tab: (string) -> (), close: () -> (), visit: ((id: number) -> ())?, lives: ((id: number) -> boolean)? } -- lives: has this player an office here
export type View = { panel: Frame, show: (boolean) -> (), draw: (profile: Profile?, way: { into: number, need: number }?, why: string?) -> () } -- way: only for one's own file

local ICONS: { [string]: string } = {
	time = "Clock", lobbyTime = "Burger", runTime = "Run", streakBest = "Calendar", runs = "Steps", wins = "Cup", contracts = "Contract", lost = "Spill", rowBest = "Flame", depth = "Mountain", objectives = "Paw", objective = "Heart",
	jobs = "Wrench", place = "Map", money = "Coins", earned = "Coins", spent = "Bag", bestRun = "Crown", home = "Box", best = "Sparkles", mutation = "Ghost", index = "Contract",
	walked = "Steps", downs = "Heart", rescues = "Lifebuoy", met = "Monster", monster = "Crown", broken = "Broken", photos = "Camera", tools = "Wrench", awards = "Cup",
}
local GROUPS = { CUT.Sky, CUT.Leaf, CUT.Sun, hex("F2A0B4"), CUT.Lilac }

function FileView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "File")
	local panel = desk.panel

	Kit.art(panel, "CrewMonster", 498, 16, 104, 71)
	local tabs = Kit.tabs(panel, 688, 124, Kit.Own, act.tab)
	tabs.set("File")
	Kit.piece(panel, "Scrap", 6, 72, 702, 374, CUT.Mustard, 0, 0, 7)
	Kit.piece(panel, "Paper", 16, 82, 322, 354, Kit.WHITE, -0.2, 0, 3)
	Kit.piece(panel, "Paper", 366, 82, 332, 354, Kit.WHITE, 0.2, 0, 3)
	Kit.box(panel, 341, 76, 22, 366, hex("D9A24B"), 3)
	for _, y in { 100, 406 } do
		local pin = Kit.box(panel, 345, y, 14, 14, CUT.Grey, 7)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, pin)
	end
	Kit.scraps(panel, WORDS.Title, 96, 14, 52)
	Kit.close(panel, 768, 4, act.close)

	-- The left page
	local frame = Kit.piece(panel, "Scrap", 52, 94, 206, 156, CUT.White, -2, 0, 4)
	local back = Kit.box(frame.face, 11, 11, 184, 130, CUT.Teal)
	back.ClipsDescendants = true
	local photo = make("ImageLabel", { Name = "Photo", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.fromOffset(142, 142), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit }, back)
	Kit.art(panel, "Paperclip", 62, 74, 34, 54).Rotation = -12
	local name = Kit.marker(panel, "", 74, 236, 188, 36, 22);
	(name.Parent :: ImageLabel).Rotation = -3
	local plate = Kit.piece(panel, "Scrap", 48, 276, 178, 34, hex("EADFC6"), 0.4, 0, 3)
	for _, x in { 8, 160 } do
		Kit.box(plate.face, x, 12, 10, 10, hex("8C8A80"), 5)
	end
	local rank = Kit.text(plate.face, "", 20, 0, 138, 34, 20, CUT.Ink, CENTER, Kit.COMIC)
	local stamp = Kit.art(panel, "Ink", 236, 236, 88, 88)
	stamp.Rotation = -9
	local level = Kit.text(stamp, "", 8, 14, 72, 46, 36, CUT.Red, CENTER, Kit.COMIC)
	Kit.text(stamp, WORDS.Level, 8, 52, 72, 18, 15, CUT.Red, CENTER, Kit.COMIC)
	local medals = make("Frame", { Name = "Medals", Position = UDim2.fromOffset(30, 316), Size = UDim2.fromOffset(294, 62), BackgroundTransparency = 1 }, panel)
	local way = Kit.piece(panel, "Scrap", 26, 380, 302, 50, CUT.Leaf, 0, 0, 2)
	local wayText = Kit.text(way.face, "", 8, 3, 286, 20, 17, CUT.Ink, CENTER, Kit.COMIC)
	local rim = Kit.box(way.face, 16, 25, 270, 16, CUT.White, 8)
	make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, rim)
	local bar = Kit.box(rim, 0, 0, 0, 16, CUT.Pine, 8)

	-- The right page: numbers or awards
	local X, W, ROW = 376, 312, 38
	local pages: { [string]: ScrollingFrame } = {}
	local chips: { [string]: Kit.Press } = {}
	local at = "Numbers"
	local function turn(to: string)
		at = to
		for id, page in pages do
			page.Visible = id == to
			chips[id].set(true, nil, if id == to then CUT.Sun else CUT.White)
		end
	end
	for i, id in { "Numbers", "Awards" } do
		chips[id] = Kit.press(panel, (WORDS :: any)[id], X + 4 + (i - 1) * 154, 90, 146, 32, CUT.White, CUT.Ink, 17, function()
			turn(id)
		end, nil, if i == 1 then -0.6 else 0.6)
		chips[id].key.Name = id
		pages[id] = make("ScrollingFrame", {
			Name = id, Position = UDim2.fromOffset(X, 128), Size = UDim2.fromOffset(W, 300), BackgroundTransparency = 1, ScrollBarThickness = 10, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35,
			ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), Selectable = false,
		}, panel) :: ScrollingFrame
	end
	local values: { [string]: TextLabel } = {}
	local y = 0
	for g, group in Stats.Groups do
		local head = Kit.art(pages.Numbers, "Strip", 4, y + 3, 150, 25, GROUPS[g])
		Kit.text(head, group:upper(), 0, 0, 150, 25, 16, CUT.Ink, CENTER, Kit.COMIC)
		y += 32
		for _, row in Stats.List do
			if row.group == group then
				local line = make("Frame", { Name = row.id, Position = UDim2.fromOffset(4, y), Size = UDim2.fromOffset(W - 20, ROW), BackgroundTransparency = 1, Selectable = true, SelectionImageObject = Kit.halo() }, pages.Numbers)
				Icons.paper(line, ICONS[row.id] or "Contract", UDim2.fromOffset(18, 18), 32)
				local wide = row.kind == "Word" or row.kind == "Item"
				local split = if wide then 146 else 176
				local label = Kit.text(line, row.name, 40, 0, split - 42, ROW, Kit.size(row.name, split - 46, 16, 2), CUT.Ink, LEFT, Kit.PLAIN)
				label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.None
				Kit.box(line, split, 3, 1.5, ROW - 6, hex("B9AB90"))
				values[row.id] = Kit.text(line, "", split + 4, 0, W - 24 - split, ROW, 19, CUT.Ink, CENTER, Kit.COMIC)
				Kit.box(line, 0, ROW - 1.5, W - 20, 1.5, hex("CDBFA4"))
				y += ROW
			end
		end
		y += 6
	end
	pages.Numbers.CanvasSize = UDim2.fromOffset(0, y)
	local empty = Kit.text(panel, "", X, 200, W, 120, 24, CUT.Ink, CENTER, Kit.HAND)
	empty.TextWrapped, empty.TextTruncate = true, Enum.TextTruncate.None
	turn("Numbers")

	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = act.close,
		[Enum.KeyCode.ButtonL1] = function()
			if tabs.keys.File.Visible then
				tabs.step(-1)
			end
		end,
		[Enum.KeyCode.ButtonR1] = function()
			if tabs.keys.File.Visible then
				tabs.step(1)
			end
		end,
	})
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return chips[at].key
		end)
	end
	local id = 0
	local knock = Kit.press(panel, WORDS.Visit, 714, 376, 108, 50, CUT.Coral, CUT.White, 22, function()
		if act.visit then
			act.visit(id)
		end
	end, nil, -1)
	knock.key.Name, knock.base.Visible = "Visit", false
	local all: { GuiObject } = { frame.base, name.Parent :: GuiObject, plate.base, stamp, medals, way.base }
	return {
		panel = panel,
		show = function(on)
			if on then
				turn("Numbers")
				pages.Numbers.CanvasPosition = Vector2.zero
			end
			desk.show(on)
		end,
		draw = function(profile, own, why) -- no profile: on its way, or why it stays shut
			for _, item in all do
				item.Visible = profile ~= nil
			end
			pages.Numbers.Visible, pages.Awards.Visible = profile ~= nil and at == "Numbers", profile ~= nil and at == "Awards"
			chips.Numbers.base.Visible, chips.Awards.base.Visible = profile ~= nil, profile ~= nil
			empty.Text = if profile then "" else why or WORDS.Loading
			for _, key in tabs.keys do
				key.Visible = not profile or own ~= nil
			end
			knock.base.Visible = profile ~= nil and own == nil and act.visit ~= nil and act.lives ~= nil and act.lives(profile.id)
			if not profile then
				return
			end
			id = profile.id
			photo.Image = Avatars.photo(profile.id)
			name.Text = profile.name:upper()
			name.TextSize = Kit.size(name.Text, 162, 23)
			rank.Text = Levels.Ranks[1].name:upper()
			for _, one in Levels.Ranks do
				if one.id == profile.rank then
					rank.Text = one.name:upper()
				end
			end
			rank.TextSize = Kit.size(rank.Text, 134, 21)
			level.Text = tostring(profile.level)
			level.TextSize = Kit.size(level.Text, 76, 38)
			if own then
				wayText.Text = `{Stats.text("runs", own.into)} / {Stats.text("runs", own.need)} XP`
			else
				wayText.Text = `INDEX {profile.index.have} / {profile.index.of}`
			end
			if profile.stars > 0 then
				wayText.Text ..= `   +{profile.stars} {WORDS.Star}`
			end
			wayText.TextSize = Kit.size(wayText.Text, 280, 18)
			local share = if own then own.into / math.max(1, own.need) else profile.index.have / math.max(1, profile.index.of)
			bar.Size, bar.Visible = UDim2.fromOffset(math.max(16, 270 * math.min(1, share)), 16), share > 0

			for id, value in values do
				local raw = profile.stats[id]
				if id == "best" then
					local row = type(raw) == "table" and Items.Rows[raw.k]
					value.Text = if row then `{Mutations.title(row.name, Mutations.clean(raw.m))} {Kit.money(raw.v)}` else WORDS.None
				else
					value.Text = Stats.text(id, raw):upper()
				end
				local room = value.Size.X.Offset - 4
				local long = #value.Text * 0.62 * 14 > room
				value.TextWrapped, value.TextTruncate = long, if long then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd
				value.TextSize = if long then Kit.size(value.Text, room, 15, 2) else Kit.size(value.Text, room, 20)
			end

			local list = {}
			for id, times in profile.awards do
				if Awards.Rows[id] and times > 0 then
					table.insert(list, { id = id, times = times })
				end
			end
			table.sort(list, function(a, b)
				return if a.times ~= b.times then a.times > b.times else a.id < b.id
			end)
			medals:ClearAllChildren()
			for i = 1, math.min(5, #list) do
				Icons.award(medals, list[i].id, UDim2.fromOffset(147 + (i - (math.min(5, #list) + 1) / 2) * 56, 31), 60)
			end
			pages.Awards:ClearAllChildren()
			for i, one in list do
				local award = Awards.Rows[one.id]
				local line = make("Frame", { Name = one.id, Position = UDim2.fromOffset(4, (i - 1) * 60), Size = UDim2.fromOffset(W - 20, 60), BackgroundTransparency = 1, Selectable = true, SelectionImageObject = Kit.halo() }, pages.Awards)
				Icons.award(line, one.id, UDim2.fromOffset(24, 29), 52)
				Kit.text(line, award.name, 54, 5, 190, 22, Kit.size(award.name, 188, 18), CUT.Ink, LEFT, Kit.COMIC)
				local why_ = Kit.text(line, award.line, 54, 26, 190, 30, Kit.size(award.line, 188, 15, 2), hex("5B5548"), LEFT, Kit.PLAIN)
				why_.TextWrapped, why_.TextTruncate = true, Enum.TextTruncate.None
				Kit.text(line, `x{one.times}`, 244, 0, 46, 58, 21, CUT.Red, CENTER, Kit.COMIC)
				Kit.box(line, 0, 58.5, W - 20, 1.5, hex("CDBFA4"))
			end
			if #list == 0 then
				local none = Kit.text(pages.Awards, WORDS.NoAwards, 0, 70, W - 14, 110, 24, CUT.Ink, CENTER, Kit.HAND)
				none.TextWrapped, none.TextTruncate = true, Enum.TextTruncate.None
			end
			pages.Awards.CanvasSize = UDim2.fromOffset(0, #list * 60)
		end,
	}
end

-- To look at it without a server: FileView.example(gui, true) shows one's own.
function FileView.example(gui: ScreenGui, own: boolean?, id: number?): View
	local view: View
	view = FileView.new(gui, {
		tab = function() end,
		close = function()
			view.show(false)
		end,
	})
	local stats: { [string]: any } = {
		time = 66000, lobbyTime = 14000, runTime = 52000, streakBest = 12, runs = 41, wins = 30, contracts = 96, lost = 11, rowBest = 14, depth = 14, objectives = 104, objective = "Catch it", jobs = 77, place = "Supermarket",
		money = 18250, earned = 1284500, spent = 1266250, bestRun = 34100, home = 612, best = { k = "CityTreasure", v = 3400, m = { "Golden" } }, mutation = "Rainbow", index = 160, walked = 340000, downs = 58, rescues = 31, met = 22,
		monster = "Kaiju", broken = 1870, photos = 9, tools = 45, awards = 63,
	}
	view.draw({
		id = id or 1, name = "Pickle", level = 42, stars = if own then 0 else 3, rank = "Senior", stats = stats, awards = { Runner = 12, Breaker = 9, Rescuer = 7, Napper = 4, Untouched = 3, Lucky = 1, Snacker = 2 }, index = { have = 160, of = 410 },
	}, if own then { into = 1240, need = 2000 } else nil)
	view.show(true)
	return view
end

return FileView
