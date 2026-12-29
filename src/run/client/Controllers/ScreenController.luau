--!strict
-- The two screens on the capsule's back wall: contract board and status.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ScreenController = {}
local text, box = Kit.text, Kit.box
local DAMAGE = { "GOOD AS NEW", "SCRATCHED", "DENTED", "HELD BY TAPE" }

local function surface(part: BasePart): SurfaceGui
	return Ui.make("SurfaceGui", { Name = "Screen", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 0, MaxDistance = 70 }, part)
end

local function board(part: BasePart): () -> ()
	local gui = surface(part)
	text(gui, "CONTRACT", 14, 10, 190, 26, 24, Kit.YELLOW)
	local lines = {}
	for i = 1, 6 do
		lines[i] = text(gui, "", 14, 10 + i * 38, 190, 36, 22, if i == 1 then Kit.IVORY else Kit.WHITE)
		lines[i].TextWrapped, lines[i].TextScaled = true, true
		Ui.make("UITextSizeConstraint", { MaxTextSize = if i == 1 then 28 else 22 }, lines[i])
	end
	return function()
		local sheet = State.list("Sheet")
		if not sheet or State.get("Phase") == "Reveal" then -- the paper comes first
			for i, line in lines do
				line.Text = if i == 1 then "NOT WRITTEN YET" elseif i == 2 then "That is your job." else ""
			end
			return
		end
		lines[1].Text = `{sheet.spec.objective:upper()} THE {RunText.name(sheet.spec.target):upper()}`
		lines[2].Text = RunText.name(sheet.spec.location)
		lines[3].Text = `Pay {RunText.money(sheet.pay)}`
		lines[4].Text = `Time {RunText.clock(sheet.seconds)}`
		for i = 1, 2 do
			local twist = sheet.twists[i]
			lines[4 + i].Text, lines[4 + i].TextColor3 = if twist then RunText.Twists[twist].name else "", Kit.YELLOW
		end
	end
end

local function status(part: BasePart): () -> ()
	local gui = surface(part)
	text(gui, "DEPTH", 14, 10, 100, 26, 24, Kit.YELLOW)
	local depth = text(gui, "", 120, 4, 84, 40, 40, Kit.IVORY, Enum.TextXAlignment.Right)
	text(gui, "DANGER", 14, 54, 190, 22, 18, Kit.MINT)
	local bars = {}
	for i = 1, 5 do
		bars[i] = box(gui, 14 + (i - 1) * 39, 80, 33, 22, Kit.RED, 4)
	end
	text(gui, "LOOT AT RISK", 14, 118, 190, 22, 18, Kit.MINT)
	local risk = text(gui, "", 14, 140, 190, 46, 42, Kit.YELLOW)
	text(gui, "CAPSULE", 14, 202, 190, 22, 18, Kit.MINT)
	local shape = text(gui, "", 14, 224, 190, 26, 21, Kit.IVORY)
	return function()
		local now, sheet = State.get("Depth") or 1, State.list("Sheet")
		depth.Text = tostring(now)
		local danger = math.clamp((sheet and sheet.threats or 0) + (sheet and #sheet.twists or 0), 0, 5)
		for i, bar in bars do
			bar.BackgroundTransparency = if i <= danger then 0 else 0.8
		end
		risk.Text = RunText.money((State.get("Risk") or 0) + (State.get("Pot") or 0))
		shape.Text = DAMAGE[math.min(State.get("Damage") or 0, 3) + 1]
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
