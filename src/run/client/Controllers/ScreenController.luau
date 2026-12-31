--!strict
-- The two screens on the capsule's back wall: contract board and status.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Objectives = require(ReplicatedStorage.Run:WaitForChild("Objectives"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ScreenController = {}
local text, box = Kit.text, Kit.box
local CENTER = Enum.TextXAlignment.Center
local DAMAGE = { { "GOOD AS NEW", "good" }, { "SCRATCHED", "good" }, { "DENTED", "warn" }, { "HELD BY TAPE", "danger" } }
local W, H = 216, 300 -- 3.6 x 5 studs with 60 pixels each
local RED = Color3.fromHex("A8232B")

local function surface(part: BasePart): SurfaceGui
	return Ui.make("SurfaceGui", { Name = "Screen", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 0, Brightness = 0.9, MaxDistance = 70, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, part)
end

-- Left: the contract as a paper on a steel board
local function board(part: BasePart): () -> ()
	local gui = surface(part)
	Hardware.steel(gui, 3, 3, W - 6, H - 12)
	local paper = Hardware.paper(gui, 20, 34, W - 40, H - 62, 11)
	Hardware.clip(gui, W / 2, 38, 76)
	local lines = {}
	for i, at in { { 14, 58, 25 }, { 78, 24, 19 }, { 110, 24, 18 }, { 134, 24, 18 }, { 168, 26, 17 }, { 196, 26, 17 } } do
		local line = text(paper, "", 12, at[1] + 6, W - 64, at[2], at[3], if i > 4 then RED else Hardware.INK)
		line.TextWrapped, line.TextScaled, line.ZIndex = true, true, 5
		Ui.make("UITextSizeConstraint", { MaxTextSize = at[3] }, line)
		lines[i] = line
	end
	local rule = box(paper, 12, 109, W - 64, 2, Hardware.INK)
	rule.ZIndex = 5
	return function()
		local sheet = State.list("Sheet")
		rule.Visible = sheet ~= nil
		if not sheet or State.get("Phase") == "Reveal" then -- the paper comes first
			rule.Visible = false
			for i, line in lines do
				line.Text = if i == 1 then "NOT WRITTEN YET" elseif i == 2 then "That is your job." else ""
			end
			return
		end
		lines[1].Text = Objectives.title(sheet.task, RunText.name(sheet.spec.target):upper())
		lines[2].Text = RunText.name(sheet.spec.location)
		lines[3].Text = `Pay {RunText.money(sheet.pay)}`
		lines[4].Text = `Time {RunText.clock(sheet.seconds)}`
		local worries = {}
		for _, twist in sheet.twists do
			table.insert(worries, RunText.Twists[twist].name)
		end
		for _, id in sheet.company or {} do
			table.insert(worries, `{RunText.name(id):upper()} TOO`)
		end
		for i = 1, 2 do -- there is room for two
			lines[4 + i].Text = if i == 2 and #worries > 2 then `! AND {#worries - 1} MORE` elseif worries[i] then `! {worries[i]}` else ""
		end
	end
end

-- Right: the instruments of the capsule
local function status(part: BasePart): () -> ()
	local gui = surface(part)
	local desk = Hardware.steel(gui, 3, 3, W - 6, H - 12)
	local function window(y: number, h: number, words: string): Frame
		text(desk, words, 18, y, W - 42, 20, 16, Kit.IVORY, CENTER)
		return Hardware.window(desk, 18, y + 20, W - 42, h)
	end
	local depth = text(window(6, 46, "DEPTH"), "", 0, 0, W - 48, 40, 38, Kit.YELLOW, CENTER)
	local rail, lamps = window(76, 32, "DANGER"), {}
	for i = 1, 5 do
		lamps[i] = Hardware.lamp(rail, UDim2.new(i / 5 - 0.1, 0, 0.5, 0), 20)
	end
	local risk = text(window(132, 48, "LOOT AT RISK"), "", 0, 0, W - 48, 42, 36, Kit.YELLOW, CENTER)
	text(desk, "CAPSULE", 18, 204, W - 42, 20, 16, Kit.IVORY, CENTER)
	local tag = Hardware.tag(desk, 14, 228, W - 34, 38, 10, 3, 2)
	local lamp = Hardware.lamp(tag, UDim2.fromOffset(28, 18), 22)
	local shape = text(tag, "", 44, 0, W - 84, 34, 17, Hardware.INK)
	shape.TextScaled, shape.ZIndex = true, 5
	Ui.make("UITextSizeConstraint", { MaxTextSize = 17 }, shape)
	return function()
		local now, sheet = State.get("Depth") or 1, State.list("Sheet")
		depth.Text = tostring(now)
		local danger = if sheet then math.clamp(math.round((sheet.hard or 1) / 2), 1, 5) else 0 -- the difficulty of the contract, two points a lamp
		for i, item in lamps do
			item.set(if i <= danger then Kit.RED else Hardware.STEEL_DARK, if i <= danger then "Bang" else nil)
		end
		risk.Text = RunText.money(State.get("Risk") or 0) -- what the contracts paid is safe
		local state = DAMAGE[math.min(State.get("Damage") or 0, 3) + 1]
		shape.Text = state[1]
		lamp.set(Kit.Signal[state[2]], if state[2] == "good" then "Tick" else "Bang")
	end
end

function ScreenController.Start()
	local draws: { () -> () } = {}
	local function attach(model: Instance)
		draws = { board(model:WaitForChild("ContractBoard") :: BasePart), status(model:WaitForChild("StatusScreen") :: BasePart) }
		for _, draw in draws do
			draw()
		end
	end
	workspace.ChildAdded:Connect(function(child)
		if child.Name == "Capsule" then
			attach(child)
		end
	end)
	local now = workspace:FindFirstChild("Capsule")
	if now then
		attach(now)
	end
	State.on({ "Phase", "Depth", "Sheet", "Risk", "Pot", "Damage" }, function()
		for _, draw in draws do
			draw()
		end
	end)
end

return ScreenController
