--!strict
-- The two screens on the capsule's back wall: contract board and status.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Jobs = require(ReplicatedStorage.Run:WaitForChild("Jobs"))
local Kit = require(Client:WaitForChild("Kit"))
local Objectives = require(ReplicatedStorage.Run:WaitForChild("Objectives"))
local Meets = require(ReplicatedStorage.Run:WaitForChild("Meets"))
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
	-- Every word of the contract, also those that head office or the dice picked: a small heading and what it is.
	local function put(x: number, y: number, w: number, h: number, size: number, color: Color3): TextLabel
		local line = text(paper, "", x, y, w, h, size, color)
		line.TextWrapped, line.TextScaled, line.ZIndex = true, true, 5
		Ui.make("UITextSizeConstraint", { MaxTextSize = size }, line)
		return line
	end
	local title = put(12, 18, W - 64, 42, 23, Hardware.INK)
	local rows = {}
	for i, at in { { "WHERE", 62, 20, 17, Hardware.INK }, { "MONSTER", 84, 36, 17, RED }, { "PROBLEM", 122, 52, 17, RED }, { "PAY", 182, 20, 17, Hardware.INK }, { "TIME", 203, 20, 17, Hardware.INK } } do
		local head = put(12, at[2] + 2, 50, 16, 11, Kit.SLATE)
		rows[i] = { head = head, words = at[1], value = put(64, at[2], W - 116, at[3], at[4], at[5]) }
		rows[i].value.TextYAlignment = Enum.TextYAlignment.Top
	end
	local small = put(12, 150, W - 64, 25, 10, Kit.SLATE) -- the small print really is small
	local rule = box(paper, 12, 177, W - 64, 2, Hardware.INK)
	rule.ZIndex = 5
	return function()
		local sheet = State.list("Sheet")
		local ready = sheet ~= nil and State.get("Phase") ~= "Reveal" -- the paper comes first
		rule.Visible, small.Text = ready, ""
		rows[3].value.Size = UDim2.fromOffset(W - 116, 52)
		for _, row in rows do
			row.head.Text, row.value.Text = if ready then row.words else "", ""
		end
		if not ready then
			title.Text = "NOT WRITTEN YET. That is your job."
			return
		end
		title.Text = if sheet.extra and sheet.extra.goal then sheet.extra.goal else Objectives.title(sheet.task, RunText.name(sheet.spec.target):upper())
		local monsters, problems = {}, {}
		if sheet.monster then
			local size = sheet.monster.size
			table.insert(monsters, `{if size and size ~= "Usual" then size .. " " else ""}{RunText.name(sheet.monster.id)}`)
		end
		for _, id in sheet.company or {} do
			table.insert(monsters, RunText.name(id))
		end
		for _, twist in sheet.twists do
			local row = Meets.get(twist, sheet.spec.location)
			table.insert(problems, RunText.Twists[twist].name .. (if row then "  " .. row.line else ""))
		end
		rows[1].value.Text = RunText.name(sheet.spec.location)
		rows[2].value.Text = if #monsters > 0 then table.concat(monsters, " + "):upper() else "Nobody. Suspicious."
		rows[3].value.Text = if #problems > 0 then table.concat(problems, " + ") else "None"
		local jobs, phase = State.list("SmallPrint"), State.get("Phase")
		if jobs and #jobs > 0 and (phase == "Travel" or phase == "Contract") then
			local words = {}
			for _, job in jobs do
				table.insert(words, Jobs.List[job.id].title)
			end
			small.Text = `Small print: {table.concat(words, ". ")}.`
			rows[3].value.Size = UDim2.fromOffset(W - 116, 27)
		end
		rows[4].value.Text = RunText.money(sheet.pay)
		rows[5].value.Text = if sheet.extra and (sheet.extra.free or sheet.extra.lasting) then "–" else RunText.clock(sheet.seconds)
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
	local risk = text(window(132, 48, "LOOT ABOARD"), "", 0, 0, W - 48, 42, 36, Kit.YELLOW, CENTER)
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
	State.on({ "Phase", "Depth", "Sheet", "Risk", "Pot", "Damage", "SmallPrint" }, function()
		for _, draw in draws do
			draw()
		end
	end)
end

return ScreenController
