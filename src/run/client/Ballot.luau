--!strict
-- Three slips from the printer in assets/previews/Concept_Paper_A.jpg.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local RunText = require(Shared:WaitForChild("RunText"))
local Objectives = require(Shared:WaitForChild("Objectives"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local State = require(script.Parent:WaitForChild("State"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local Ballot = {}
local CENTER = Enum.TextXAlignment.Center
local levels = { "EASY", "MEDIUM", "HARD" }

local function build()
	local gui = Kit.gui("QuickShift", 7)
	local desk = Kit.box(gui, 0, 0, 780, 338, Kit.CHARCOAL, 14)
	desk.AnchorPoint, desk.Position, desk.Visible = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), false
	local scale = Ui.make("UIScale", {}, desk)
	local header = Kit.text(desk, "", 0, 0, 780, 40, 24, Kit.YELLOW, CENTER)
	local slips: { any } = {}
	for i, level in levels do
		local paper = Kit.box(desk, 0, 0, 244, 280, Kit.IVORY, 5)
		Kit.box(paper, 0, 0, 244, 6, Kit.INK, 3).Size = UDim2.new(1, 0, 0, 6)
		local function row(y: number, size: number, color: Color3): TextLabel
			local label = Kit.text(paper, "", 8, y, 228, 26, size, color, CENTER)
			label.TextScaled = true
			Ui.make("UITextSizeConstraint", { MaxTextSize = size }, label)
			return label
		end
		local title, place, job = row(9, 19, Kit.SLATE), row(37, 25, Kit.INK), row(68, 20, Kit.INK)
		local monster, twists = row(95, 18, Kit.INK), row(123, 17, Kit.INK)
		local rule = Kit.box(paper, 10, 155, 224, 2, Kit.SLATE)
		local terms = row(161, 22, Kit.INK)
		local lamps: { TextLabel } = {}
		for seat = 1, 4 do
			local lamp = Kit.text(paper, tostring(seat), 0, 0, 27, 23, 16, Kit.IVORY, CENTER)
			lamp.BackgroundTransparency = 0
			Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, lamp)
			Ui.make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Kit.INK, Thickness = 1.5 }, lamp)
			lamps[seat] = lamp
		end
		local vote = Kit.button(paper, "VOTE", 12, 218, 220, 56, Kit.YELLOW, Kit.INK, 22, function()
			State.ask("Vote", i)
			Sfx.play("rbxasset://sounds/volume_slider.ogg", 0.7, 1.2)
		end)
		slips[i] = { paper = paper, vote = vote, lamps = lamps, rule = rule,
			title = title, place = place, job = job, monster = monster, twists = twists, terms = terms }
	end

	local function layout()
		local size = gui.AbsoluteSize
		local tall = size.Y > size.X
		local w, h = if tall then 468 else 780, if tall then 554 else 338
		desk.Size, header.Size = UDim2.fromOffset(w, h), UDim2.fromOffset(w, 40)
		scale.Scale = math.min(1.5, (size.X - 12) / w, (size.Y - 12) / h)
		for i, slip in slips do
			slip.paper.Position = if tall then UDim2.fromOffset(10, 40 + (i - 1) * 170) else UDim2.fromOffset(12 + (i - 1) * 256, 42)
			slip.paper.Size = if tall then UDim2.fromOffset(448, 162) else UDim2.fromOffset(244, 284)
			slip.rule.Visible = not tall
			slip.terms.Position = if tall then UDim2.fromOffset(232, 18) else UDim2.fromOffset(8, 161)
			slip.terms.Size = UDim2.fromOffset(if tall then 208 else 228, 26)
			local base = slip.vote.Parent :: Frame
			base.Position = if tall then UDim2.fromOffset(248, 86) else UDim2.fromOffset(12, 218)
			base.Size = UDim2.fromOffset(if tall then 188 else 220, 56)
			for seat, lamp in slip.lamps do
				lamp.Position = UDim2.fromOffset((if tall then 271 else 52) + 37 * (seat - 1), if tall then 51 else 189)
			end
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	Ui.freeMouse("QuickShift", function() return desk.Visible end)
	Ui.focus(desk, function() return slips[1].vote end)
	State.on({ "Phase", "Crew", "Offers" }, function()
		local offers = State.list("Offers")
		desk.Visible = State.get("Phase") == "Ballot" and offers ~= nil
		if not desk.Visible then return end
		local crew, mine = State.list("Crew") or {}, (State.me() or {}).vote
		for i, sheet in offers do
			local slip = slips[i]
			slip.title.Text = `{levels[i]}   {sheet.hard}/10`
			slip.place.Text = RunText.name(sheet.spec.location):upper()
			slip.job.Text = Objectives.title(sheet.task, RunText.name(sheet.spec.target))
			slip.monster.Text = "Hunted by " .. RunText.name(sheet.monster.id)
			local names = {}
			for _, id in sheet.twists do table.insert(names, RunText.Twists[id].name) end
			slip.twists.Text = table.concat(names, " + ")
			slip.terms.Text = `{RunText.money(sheet.pay)}    /    {RunText.clock(sheet.seconds)}`
			slip.vote.Text = if mine == i then "YOUR VOTE" else "VOTE"
			slip.vote.BackgroundColor3 = if mine == i then Kit.MINT else Kit.YELLOW
			for seat, lamp in slip.lamps do
				local mate = crew[seat]
				lamp.Visible = mate ~= nil and mate.here
				local lit = mate and mate.vote == i
				lamp.TextColor3 = if lit then Kit.INK else Kit.IVORY
				lamp.BackgroundColor3 = if lit then Kit.MINT else Kit.SLATE
			end
		end
	end)
	local function countdown()
		header.Text = "QUICK SHIFT    /    VOTE    " .. RunText.clock(State.left() or 0)
	end
	desk:GetPropertyChangedSignal("Visible"):Connect(function()
		if desk.Visible then
			repeat
				countdown()
				task.wait(0.15)
			until not desk.Visible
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
