--!strict
-- The ballot of a Quick shift: three contracts hang out of the printer, each with a photo of the place and who waits there. After
-- assets/previews/Concept_Ballot_A.png.
local TweenService = game:GetService("TweenService")
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Art = require(Common:WaitForChild("Art"))
local RunText = require(Shared:WaitForChild("RunText"))
local Objectives = require(Shared:WaitForChild("Objectives"))
local PlacePhotos = require(Shared:WaitForChild("PlacePhotos"))
local Hardware = require(script.Parent:WaitForChild("Hardware"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local State = require(script.Parent:WaitForChild("State"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local Ballot = {}
local make = Ui.make
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local TEXT = RunText.Ballot
local STAMPS = { Color3.fromHex("1E7A4B"), Color3.fromHex("8A6400"), Color3.fromHex("B3261E") }
local BADGES = { Kit.BLUE, Color3.fromHex("F07A22"), Color3.fromHex("8B5CD6"), Color3.fromHex("1E8F5A") } -- the number on the locker counts, not the colour
local TILT = { 1.4, 0, -1.4 }
local PRINTED = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLICK = "rbxasset://sounds/volume_slider.ogg"

-- "FEED THE Dog" is for the plate at the top of the screen. On paper it is a sentence.
local function sentence(words: string): string
	return words:sub(1, 1):upper() .. words:sub(2):lower()
end

local function photo(parent: Instance, id: string)
	local i = table.find(PlacePhotos, id)
	local file = `RunPlaces{((i or 1) - 1) // 24 + 1}.png`
	if not i or not Art.known(file) then
		return
	end
	make("ImageLabel", {
		Name = "Photo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Art.of(file), ScaleType = Enum.ScaleType.Crop,
		ImageRectSize = Vector2.new(256, 160), ImageRectOffset = Vector2.new((i - 1) % 4 * 256, (i - 1) % 24 // 4 * 160),
	}, parent)
end

type Slip = {
	paper: Frame, vote: TextButton, base: Frame, frame: Frame, picture: Frame, stamp: Frame, pins: { TextLabel }, name: TextLabel, job: TextLabel, twist: TextLabel,
	jobIcon: Frame, twistIcon: Frame, pay: TextLabel, clock: TextLabel, clockIcon: Frame, line: Frame, torn: { GuiObject }, shown: string?, home: UDim2,
}

local function slipOf(desk: Frame, i: number): Slip
	local paper = Hardware.paper(desk, 0, 0, 236, 336, 14)
	local face = paper:FindFirstChild("Face") :: Frame
	local torn = {}
	for _, item in paper:GetChildren() do
		if item ~= face and item:IsA("GuiObject") and item.Rotation == 45 then
			table.insert(torn, item)
		end
	end
	local frame = Kit.box(face, 0, 0, 10, 10, Kit.WHITE, 3)
	make("UIStroke", { Color = Color3.fromHex("B9AD93"), Thickness = 1.5 }, frame)
	local picture = make("Frame", { Name = "Picture", Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), BackgroundColor3 = Kit.SLATE }, frame)
	make("Frame", { Name = "Tape", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.56, 0), Size = UDim2.fromOffset(58, 17), Rotation = 3 - i * 2, BackgroundColor3 = Color3.fromHex("F4D26A"), BackgroundTransparency = 0.15, ZIndex = 4 }, frame)
	local stamp = make("Frame", { Name = "Stamp", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(68, 68), Rotation = -14, BackgroundColor3 = Kit.IVORY, BackgroundTransparency = 0.08, ZIndex = 6 }, face)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, stamp)
	make("UIStroke", { Color = STAMPS[i], Thickness = 3 }, stamp)
	local inner = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -11, 1, -11), BackgroundTransparency = 1 }, stamp)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, inner)
	make("UIStroke", { Color = STAMPS[i], Thickness = 1.5 }, inner)
	Kit.text(stamp, TEXT.Levels[i], 0, 0, 68, 68, Kit.size(TEXT.Levels[i], 58, 19), STAMPS[i], CENTER)
	local function words(size: number, align: Enum.TextXAlignment?): TextLabel
		local label = Kit.text(face, "", 0, 0, 10, 10, size, Kit.INK, align)
		label.TextTruncate, label.TextWrapped = Enum.TextTruncate.None, true
		return label
	end
	local jobIcon = make("Frame", { Name = "Job", Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1 }, face)
	local twistIcon = Hardware.sign(face, UDim2.new(), 26, "warn")
	local line = make("Frame", { Name = "Line", BackgroundTransparency = 1 }, face)
	for dash = 0, 17 do
		make("Frame", { Position = UDim2.fromScale(dash / 18, 0), Size = UDim2.new(1 / 30, 0, 0, 2), BackgroundColor3 = Kit.SLATE }, line)
	end
	local clockIcon = make("Frame", { Name = "Clock", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Kit.YELLOW }, face)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, clockIcon)
	make("UIStroke", { Color = Kit.INK, Thickness = 2 }, clockIcon)
	for _, hand in { { 0.5, 0.33, 2, 8 }, { 0.64, 0.5, 7, 2 } } do
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(hand[1], hand[2]), Size = UDim2.fromOffset(hand[3], hand[4]), BackgroundColor3 = Kit.INK }, clockIcon)
	end
	local pins: { TextLabel } = {}
	for seat = 1, 4 do
		local pin = Kit.text(paper, tostring(seat), 0, 0, 30, 30, 18, Kit.WHITE, CENTER)
		pin.Name, pin.BackgroundTransparency, pin.BackgroundColor3, pin.ZIndex, pin.Visible = "Pin", 0, BADGES[seat], 8, false
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, pin)
		make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Kit.INK, Thickness = 2 }, pin)
		pins[seat] = pin
	end
	local vote = Kit.button(face, TEXT.Vote, 0, 0, 200, 50, Kit.YELLOW, Kit.INK, 24, function()
		State.ask("Vote", i)
		Sfx.play(CLICK, 0.7, 1.2)
	end)
	return {
		paper = paper, vote = vote, base = vote.Parent :: Frame, frame = frame, picture = picture, stamp = stamp, pins = pins, torn = torn, home = UDim2.new(),
		name = words(28, CENTER), job = words(18), twist = words(18), jobIcon = jobIcon, twistIcon = twistIcon,
		pay = words(32), clock = words(21, RIGHT), clockIcon = clockIcon, line = line,
	}
end

local function put(item: GuiObject, x: number, y: number, w: number, h: number)
	item.Position, item.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
end

local function build()
	local gui = Kit.gui("QuickShift", 7)
	local desk = make("Frame", { Name = "Desk", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = make("UIScale", {}, desk)
	local slips: { Slip } = {}
	for i = 1, 3 do
		slips[i] = slipOf(desk, i)
	end
	local machine = make("Frame", { Name = "Printer", BackgroundTransparency = 1, ZIndex = 5 }, desk)
	local time: TextLabel
	local tall: boolean, chosen: number? = false, nil

	local function stand(instant: boolean?)
		for i, slip in slips do
			local mine = chosen == i
			local turn = if mine or tall then 0 else TILT[i]
			local at = slip.home + UDim2.fromOffset(0, if mine and not tall then 12 else 0)
			if instant or Ui.calm() then
				slip.paper.Position, slip.paper.Rotation = at, turn
			else
				TweenService:Create(slip.paper, PRINTED, { Position = at, Rotation = turn }):Play()
			end
		end
	end

	local function layout()
		local size = gui.AbsoluteSize
		tall = size.Y > size.X
		local w, h = if tall then 440 else 800, if tall then 610 else 424
		desk.Size = UDim2.fromOffset(w, h)
		scale.Scale = math.min(1.5, (size.X - 12) / w, (size.Y - 12) / h)
		machine:ClearAllChildren()
		local steel = Hardware.steel(machine, 3, 3, w - 6, 56, 12)
		local across = if tall then 380 else 400
		local plate = Kit.box(steel, (w - 6 - across) / 2, 7, across, 42, Hardware.STEEL_DARK, 8)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, plate)
		Kit.text(plate, TEXT.Title, 14, 0, across - 114, 42, 25, Kit.YELLOW)
		time = Kit.text(Hardware.window(plate, across - 92, 5, 84, 32), "", 0, 0, 78, 26, 21, Kit.WHITE, CENTER)
		if not tall then
			for side = 0, 1 do
				for vent = 0, 3 do
					make("UICorner", { CornerRadius = UDim.new(0, 3) }, Kit.box(steel, 62 + side * 620 + vent * 13, 15, 6, 26, Hardware.INK))
				end
			end
		end
		for i, slip in slips do
			local wide, high = if tall then 416 else 240, if tall then 170 else 344
			slip.home = if tall then UDim2.fromOffset(12, 60 + (i - 1) * 182) else UDim2.fromOffset(14 + (i - 1) * 266, 54)
			slip.paper.Size = UDim2.fromOffset(wide, high)
			for _, tooth in slip.torn do
				tooth.Size = UDim2.fromOffset(wide / 14 * 0.7, wide / 14 * 0.7)
			end
			slip.stamp.Position = if tall then UDim2.fromOffset(38, 42) else UDim2.fromOffset(38, 48)
			if tall then
				put(slip.frame, 12, 14, 186, 120)
				put(slip.name, 206, 8, 204, 30)
				put(slip.jobIcon, 206, 38, 34, 34)
				put(slip.job, 246, 38, 164, 34)
				slip.twistIcon.Position = UDim2.fromOffset(223, 87)
				put(slip.twist, 246, 72, 164, 30)
				put(slip.line, 12, 999, 10, 2)
				put(slip.pay, 16, 138, 96, 28)
				slip.clockIcon.Position = UDim2.fromOffset(128, 152)
				put(slip.clock, 112, 139, 84, 26)
				put(slip.base, 210, 110, 196, 52)
			else
				put(slip.frame, 14, 18, 212, 136)
				put(slip.name, 8, 156, 224, 32)
				put(slip.jobIcon, 12, 188, 34, 34)
				put(slip.job, 52, 187, 182, 36)
				slip.twistIcon.Position = UDim2.fromOffset(29, 240)
				put(slip.twist, 52, 222, 182, 34)
				put(slip.line, 12, 260, 218, 2)
				put(slip.pay, 16, 262, 120, 32)
				slip.clockIcon.Position = UDim2.fromOffset(165, 278)
				put(slip.clock, 140, 265, 86, 26)
				put(slip.base, 18, 294, 204, 50)
			end
			slip.line.Visible = not tall
			for seat, pin in slip.pins do
				pin.Position = UDim2.fromOffset(wide - 34 * seat - 4, if tall then -6 else 8)
			end
		end
		stand(true)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	Ui.freeMouse("QuickShift", function()
		return desk.Visible
	end)
	Ui.focus(desk, function()
		return slips[1].vote
	end)

	local function fill(slip: Slip, sheet: any)
		local key = `{sheet.seed} {sheet.spec.location}`
		if slip.shown == key then
			return
		end
		slip.shown = key
		slip.picture:ClearAllChildren()
		slip.jobIcon:ClearAllChildren()
		photo(slip.picture, sheet.spec.location)
		local head = Icons.being(slip.picture, sheet.monster.id, UDim2.new(1, -28, 1, -30), 84)
		if head then
			head.ZIndex = 3
		end
		if not Icons.being(slip.jobIcon, sheet.spec.target, UDim2.fromScale(0.5, 0.5), 38) then
			Hardware.icon(slip.jobIcon, "Go", UDim2.fromScale(0.5, 0.5), 20, Kit.INK)
		end
		local place = RunText.name(sheet.spec.location):upper()
		slip.name.Text, slip.name.TextSize = place, Kit.size(place, slip.name.Size.X.Offset - 4, 28)
		local job = sentence(Objectives.title(sheet.task, RunText.name(sheet.spec.target)))
		slip.job.Text, slip.job.TextSize = job, Kit.size(job, 178, 18, 2)
		local names = {}
		for _, id in sheet.twists do
			table.insert(names, sentence(RunText.Twists[id].name))
		end
		local twists = table.concat(names, " + ")
		slip.twist.Text, slip.twist.TextSize = twists, Kit.size(twists, 178, 18, 2)
		slip.pay.Text, slip.clock.Text = RunText.money(sheet.pay), RunText.clock(sheet.seconds)
	end

	local asked = false
	State.on({ "Phase", "Crew", "Offers" }, function()
		local offers = State.list("Offers")
		local open = State.get("Phase") == "Ballot" and offers ~= nil
		if not open then
			if asked and State.get("Phase") == "Reveal" then -- torn off and stamped: this job it is
				Sfx.play("BaChosen", 0.7)
			end
			asked = asked and State.get("Phase") == "Ballot" -- the offers may go before the phase does
			desk.Visible = false
			return
		end
		asked = true
		local crew, mine = State.list("Crew") or {}, (State.me() or {}).vote
		for i, sheet in offers :: { any } do
			local slip = slips[i]
			fill(slip, sheet)
			slip.vote.Text = if mine == i then TEXT.Mine else TEXT.Vote
			slip.vote.BackgroundColor3 = if mine == i then Kit.MINT else Kit.YELLOW
			for seat, pin in slip.pins do
				local mate = crew[seat]
				pin.Visible = mate ~= nil and mate.here and mate.vote == i
			end
		end
		local moved = chosen ~= mine
		chosen = mine
		if not desk.Visible then
			Sfx.play("BaPrint", 0.6) -- one file with all three slips
			if not Ui.calm() then -- out of the printer, one after the other
				for i, slip in slips do
					slip.paper.Position, slip.paper.Rotation = slip.home - UDim2.fromOffset(0, if tall then 60 else 150), 0
					task.delay(i * 0.16, function()
						TweenService:Create(slip.paper, PRINTED, { Position = slip.home, Rotation = if tall then 0 else TILT[i] }):Play()
					end)
				end
			else
				stand(true)
			end
			desk.Visible = true
		elseif moved then
			stand()
		end
	end)
	desk:GetPropertyChangedSignal("Visible"):Connect(function()
		while desk.Visible do
			local left = State.left()
			time.Text = if left then RunText.clock(left) else TEXT.Wait
			task.wait(0.15)
		end
	end)
end

function Ballot.start()
	local made = false
	State.on({ "Mode" }, function()
		if not made and State.get("Mode") == "Quick" then
			made = true
			build()
		end
	end)
end

return Ballot
