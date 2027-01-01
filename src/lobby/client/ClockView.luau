--!strict
-- TIME CLOCK: the old punch clock of the office. On the left the card that gets one stamp a day, on the right the parcels for the time
-- played today. Rules: src/common/shared/TimeCard.luau. Drawn in the paper of assets/previews/ui/Concept_Shop_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Common = ReplicatedStorage:WaitForChild("Common")
local Shop = require(Common:WaitForChild("Shop"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local ClockView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local WORDS = OfficeText.Clock
local STEEL, DARK, CARD = hex("2F7F80"), hex("17575B"), hex("F7DE9A")

export type Reward = { money: number, xp: number?, supplies: { [string]: number }?, item: string? }
export type Parcel = { need: number, state: "wait" | "ready" | "open", reward: Reward }
export type Card = { at: number, stamped: boolean, full: number } -- at: how many days have a stamp. stamped: today has one. full: finished cards
export type State = { left: number, card: Card, rewards: { Reward }, played: number, parcels: { Parcel } } -- left: seconds of this day. played: seconds today
export type Act = { close: () -> (), punch: () -> (), parcel: (number) -> () }
export type View = {
	panel: Frame, show: (boolean) -> (), draw: (State?) -> (), busy: (boolean) -> (), say: (string, boolean) -> (),
	tick: (left: number, played: number) -> (), -- once a second, between two answers of the server
	pop: (parcel: number?) -> (), -- the stamp, or a parcel that jumps open
}

-- 4:32, or 3 H 12 MIN from one hour on.
function ClockView.span(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return if whole >= 3600 then `{whole // 3600} H {whole % 3600 // 60} MIN` else string.format("%d:%02d", whole // 60, whole % 60)
end

function ClockView.words(reward: Reward): string
	local list = {}
	if reward.money > 0 then
		table.insert(list, `+{Kit.money(reward.money)}`)
	end
	if reward.xp and reward.xp > 0 then
		table.insert(list, `+{reward.xp} XP`)
	end
	for id, count in reward.supplies or {} do
		local item = Shop.get(id)
		table.insert(list, `{count} x {if item then item.name else id}`)
	end
	local item = if reward.item then Shop.get(reward.item) else nil
	if item then
		table.insert(list, item.name)
	end
	return table.concat(list, ", ")
end

-- The picture that says what is inside: the thing if there is one, otherwise coins.
local function picture(parent: Instance, reward: Reward, x: number, y: number, size: number)
	local id = reward.item
	if not id and reward.supplies then
		id = next(reward.supplies)
	end
	local item = if id then Shop.get(id) else nil
	if item then
		Icons.goods(parent, item, UDim2.fromOffset(x, y), size)
	else
		Icons.paper(parent, "Coins", UDim2.fromOffset(x, y), size)
	end
end

function ClockView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "Clock")
	local panel = desk.panel
	local state: State? = nil
	local waiting = false

	-- The machine, with a clock face that shows the time in the player's own town
	Kit.art(panel, "CrewMonster", 596, -4, 112, 77)
	Kit.piece(panel, "Scrap", 8, 74, 330, 116, STEEL, 0, 3, 6)
	Kit.box(panel, 20, 172, 306, 12, DARK, 6)
	local face = Kit.box(panel, 26, 84, 80, 80, CUT.White, 40)
	make("UIStroke", { Color = CUT.Ink, Thickness = 4 }, face)
	for i = 0, 11 do
		local mark = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.sin(i * math.pi / 6) * 0.41, 0.5 - math.cos(i * math.pi / 6) * 0.41), Size = UDim2.fromOffset(if i % 3 == 0 then 4 else 2, 7), Rotation = i * 30, BackgroundColor3 = CUT.Ink }, face)
		mark.Name = "Mark"
	end
	local hands = {}
	for i, look in { { 5, 21 }, { 4, 31 } } do -- each turns around the middle, so it is twice as long and half of it empty
		local arm = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(look[1], look[2] * 2), BackgroundTransparency = 1 }, face)
		Kit.box(arm, 0, 0, look[1], look[2], if i == 1 then CUT.Ink else CUT.Red, 2)
		hands[i] = arm
	end
	Kit.box(face, 36, 36, 8, 8, CUT.Ink, 4)
	local plate = Kit.piece(panel, "Scrap", 122, 92, 200, 34, hex("EADFC6"), 0.4, 0, 3)
	local when = Kit.text(plate.face, "", 6, 0, 188, 34, 17, CUT.Ink, CENTER, Kit.COMIC)
	for i, color in { CUT.Red, CUT.Sun, CUT.Leaf } do
		local lamp = Kit.box(panel, 130 + (i - 1) * 26, 138, 16, 16, color, 8)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, lamp)
	end
	Kit.box(panel, 130, 160, 92, 9, hex("77818A"), 4) -- an old plate
	Kit.box(panel, 134, 163, 82, 2, hex("6C767F"), 1)
	local total = Kit.text(panel, "", 214, 134, 108, 24, 17, CUT.White, RIGHT, Kit.COMIC)

	-- The card, half in the slot
	local card = Kit.piece(panel, "Scrap", 26, 180, 294, 202, CARD, 0, 0, 5)
	card.base.Name = "Card"
	local days: { { base: Frame, stamp: Frame, frame: UIStroke, inside: Frame, words: TextLabel } } = {}
	for i = 1, 7 do
		local column, row = (i - 1) % 4, (i - 1) // 4
		local wide = if i == 7 then 136 else 65
		local slot = Kit.piece(card.face, "Scrap", 10 + column * 70, 12 + row * 94, wide, 86, if i == 7 then CUT.Sun else CUT.White, 0, 0, 2)
		slot.base.Name = `Day{i}`
		local ring = Kit.box(slot.base, 1, 1, wide - 2, 84, CUT.White, 8)
		ring.BackgroundTransparency = 1
		local frame = make("UIStroke", { Color = CUT.Pine, Thickness = 4, Enabled = false }, ring)
		Kit.text(slot.face, WORDS.Day:format(i), 0, 3, wide, 18, 15, CUT.Ink, CENTER, Kit.COMIC)
		local inside = make("Frame", { Name = "Inside", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, slot.face)
		local words = Kit.text(slot.face, "", 0, 65, wide, 18, 16, CUT.Pine, CENTER, Kit.COMIC)
		local stamp = Kit.box(slot.base, wide / 2 - 23, 18, 46, 46, CUT.White, 23)
		stamp.BackgroundTransparency, stamp.Rotation, stamp.Visible, stamp.Name = 0.25, -14, false, "Stamp"
		make("UIStroke", { Color = CUT.Red, Thickness = 4 }, stamp)
		Icons.sign(stamp, "Tick", UDim2.fromScale(0.5, 0.5), 28, CUT.Red)
		days[i] = { base = slot.base, stamp = stamp, frame = frame, inside = inside, words = words }
	end
	local punch = Kit.press(panel, WORDS.Punch, 36, 390, 274, 52, CUT.Coral, CUT.White, 27, function()
		if not waiting then
			act.punch()
		end
	end, nil, -0.6)
	punch.key.Name = "Punch"
	punch.key:SetAttribute("Sfx", "") -- the machine is heard when the server has stamped, see TodayController

	-- The sheet with the parcels
	Kit.scraps(panel, WORDS.Title, 96, 10, 50)
	Kit.piece(panel, "Paper", 352, 76, 410, 366, Kit.WHITE, 0.2, 0, 5)
	Kit.art(panel, "Pin", 546, 62, 24, 30)
	Kit.marker(panel, WORDS.Heading, 372, 92, 168, 36, 24, CUT.Leaf)
	local today = Kit.text(panel, "", 548, 95, 194, 30, 21, CUT.Ink, RIGHT, Kit.COMIC)
	local parcels: { { key: TextButton, box: ImageLabel, gone: ImageLabel, tick: Frame, tag: Kit.Piece, words: TextLabel, glow: Frame, reward: TextLabel, inside: Frame } } = {}
	for i = 1, 8 do
		local x, y = 368 + (i - 1) % 4 * 96, 134 + (i - 1) // 4 * 122
		local key = make("TextButton", { Name = `Parcel{i}`, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(90, 116), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo() }, panel)
		key:SetAttribute("Sfx", "")
		local glow = Kit.box(key, 6, 4, 78, 78, CUT.Sun, 39)
		glow.BackgroundTransparency, glow.Visible = 0.35, false
		local box = Icons.paper(key, "Box", UDim2.fromOffset(45, 43), 78)
		local inside = make("Frame", { Name = "Inside", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, key)
		local gone = Icons.paper(key, "Spill", UDim2.fromOffset(45, 43), 78)
		gone.ImageTransparency, gone.Visible = 0.35, false
		local tick = Icons.sign(key, "Tick", UDim2.fromOffset(45, 43), 38, CUT.Pine)
		tick.Visible = false
		local tag = Kit.piece(key, "Scrap", 6, 84, 78, 27, CUT.White, if i % 2 == 0 then 1.5 else -1.5, 2, 3)
		local words = Kit.text(tag.face, "", 0, 0, 78, 27, 17, CUT.Ink, CENTER, Kit.COMIC)
		local reward = Kit.text(key, "", -4, 62, 98, 22, 16, CUT.White, CENTER, Kit.COMIC)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, reward)
		key.Activated:Connect(function()
			local now = state
			if now and not waiting and now.parcels[i] and now.parcels[i].state == "ready" then
				act.parcel(i)
			end
		end)
		parcels[i] = { key = key, box = box, gone = gone, tick = tick, tag = tag, words = words, glow = glow, reward = reward, inside = inside }
	end
	local groove = Kit.box(panel, 374, 384, 366, 18, CUT.White, 9)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, groove)
	local fill = Kit.box(groove, 0, 0, 0, 18, CUT.Pine, 9)
	fill.Size = UDim2.fromScale(0, 1)
	local foot = Kit.text(panel, "", 366, 407, 382, 26, 16, CUT.Ink, CENTER, Kit.PLAIN)
	Kit.close(panel, 768, 4, act.close)
	local empty = Kit.text(panel, WORDS.Loading, 366, 210, 382, 80, 26, CUT.Ink, CENTER, Kit.HAND)
	empty.TextWrapped, empty.Visible = true, false
	local say = Kit.note(panel, 372, 344, 372)

	Kit.keys(gui, panel, { [Enum.KeyCode.ButtonB] = act.close })
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return punch.key
		end)
	end

	local rewarded: { Reward }? = nil -- what the days show, so that the pictures are built once
	local function clock(left: number, played: number)
		local time = os.date("*t")
		hands[1].Rotation, hands[2].Rotation = (time.hour % 12 + time.min / 60) * 30, time.min * 6
		when.Text = WORDS.Again:format(ClockView.span(left))
		when.TextSize = Kit.size(when.Text, 188, 17)
		today.Text = WORDS.Today:format(if played >= 3600 then ClockView.span(played) else WORDS.Minutes:format(played // 60))
		local now = state
		if not now then
			return
		end
		local before, share, coming = 0, 1, nil :: number?
		for i, parcel in now.parcels do
			if played < parcel.need and not coming then
				coming = parcel.need
				share = (i - 1 + (played - before) / (parcel.need - before)) / #now.parcels
			end
			before = parcel.need
		end
		fill.Size = UDim2.fromScale(math.clamp(share, 0.03, 1), 1)
		local ready = false
		for _, parcel in now.parcels do
			ready = ready or parcel.state == "ready"
		end
		foot.Text = if ready then WORDS.Ready elseif coming then WORDS.Next:format(ClockView.span(coming - played)) else WORDS.All
	end
	local function draw()
		local now = state
		empty.Visible = now == nil
		for _, one in parcels do
			one.key.Visible = now ~= nil
		end
		punch.set(now ~= nil and not now.card.stamped and not waiting, if now and now.card.stamped then WORDS.Done else WORDS.Punch, CUT.Coral)
		punch.key.TextSize = Kit.size(punch.key.Text, 244, 27)
		if not now then
			return
		end
		if rewarded ~= now.rewards then
			rewarded = now.rewards
			for i, one in parcels do
				local reward = if now.parcels[i] then now.parcels[i].reward else nil
				one.inside:ClearAllChildren()
				if reward and reward.supplies then
					picture(one.inside, reward, 45, 38, 40)
				end
			end
			for i, day in days do
				local reward = now.rewards[i]
				day.inside:ClearAllChildren()
				if reward then
					local special = reward.item ~= nil or reward.supplies ~= nil
					if i == 7 and special and reward.money > 0 then
						Icons.paper(day.inside, "Coins", UDim2.fromOffset(40, 43), 46)
						picture(day.inside, reward, 96, 43, 46)
					else
						picture(day.inside, reward, if i == 7 then 68 else 32, 43, 44)
					end
					local _, supplies = next(reward.supplies or {})
					day.words.Text = if reward.money > 0 then Kit.money(reward.money) elseif supplies then `{supplies} x` else ""
				end
			end
		end
		local coming = now.card.at + 1
		for i, day in days do
			day.stamp.Visible = i <= now.card.at
			day.frame.Enabled = i == coming and not now.card.stamped
			day.inside.Visible = true
		end
		total.Text = if now.card.full > 0 then `CARD {now.card.full + 1}` else ""
		for i, one in parcels do
			local parcel = now.parcels[i]
			one.key.Visible = parcel ~= nil
			if parcel then
				local ready, open = parcel.state == "ready", parcel.state == "open"
				one.box.Visible, one.gone.Visible, one.tick.Visible, one.glow.Visible = not open, open, open, ready
				one.box.ImageColor3 = if ready then CUT.White else hex("A9A79F")
				one.tag.face.ImageColor3 = if ready then CUT.Pine else CUT.White
				one.tag.face.BackgroundColor3 = one.tag.face.ImageColor3
				one.words.Text = if ready then WORDS.Open else WORDS.Minutes:format(parcel.need // 60)
				one.words.TextColor3 = if ready then CUT.White else CUT.Ink
				local _, supplies = next(parcel.reward.supplies or {})
				one.inside.Visible = not open
				one.reward.Text = if open then "" elseif parcel.reward.money > 0 then Kit.money(parcel.reward.money) elseif supplies then `{supplies} x` else ""
				if ready then
					one.key:SetAttribute("Off", nil)
				elseif not one.key:GetAttribute("Off") then
					one.key:SetAttribute("Off", os.clock())
				end
			end
		end
		clock(now.left, now.played)
	end

	local function jump(item: GuiObject, from: number, turn: number)
		if Ui.calm() then
			return
		end
		local scale = item:FindFirstChildWhichIsA("UIScale") or make("UIScale", {}, item)
		scale.Scale = from
		local rest = item.Rotation
		item.Rotation = rest + turn
		TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(item, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = rest }):Play()
	end
	draw()
	return {
		panel = panel,
		show = desk.show,
		draw = function(new)
			state = new
			draw()
		end,
		busy = function(on)
			waiting = on
			draw()
		end,
		say = say,
		tick = clock,
		pop = function(parcel)
			local now = state
			if parcel then
				jump(parcels[parcel].gone, 1.6, 0)
				jump(parcels[parcel].tick, 0.2, -30)
			elseif now and days[now.card.at] then
				jump(days[now.card.at].stamp, 2.6, 20)
			end
		end,
	}
end

function ClockView.example(gui: ScreenGui): View
	local view = ClockView.new(gui, { close = function() end, punch = function() end, parcel = function() end })
	local parcels: { Parcel } = {}
	for i, minutes in { 5, 10, 20, 30, 45, 60, 90, 120 } do
		parcels[i] = { need = minutes * 60, state = if i < 3 then "open" elseif i < 5 then "ready" else "wait", reward = { money = 10 + i * 10, xp = 20 } }
	end
	view.show(true)
	view.draw({
		left = 21000, card = { at = 3, stamped = false, full = 1 }, played = 34 * 60 + 12, parcels = parcels,
		rewards = { { money = 60 }, { money = 80 }, { money = 0, supplies = { Biscuit = 1 } }, { money = 120 }, { money = 0, supplies = { EnergyBar = 1 } }, { money = 200 }, { money = 300, supplies = { Doughnuts = 1 } } },
	})
	return view
end

return ClockView
