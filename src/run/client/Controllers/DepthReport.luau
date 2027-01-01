--!strict
local Input = game:GetService("UserInputService")
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Text = require(game:GetService("ReplicatedStorage").Run:WaitForChild("RunText"))
local Report = {}
local open = false
local page: Frame
local tab: TextButton
local rows: { TextLabel } = {}
local labels = { "Target and bonus", "Loot aboard", "Side jobs", "Trophies aboard", "Treasure aboard", "CREW TOTAL" }
local keys = { "Target", "Loot", "Jobs", "Trophies", "Treasure" }

function Report.Draw()
	local report, phase = State.list("DepthReport"), State.get("Phase")
	local show = report ~= nil and (phase == "Vote" or phase == "Ended")
	if not show then
		open = false
	end
	local base = tab.Parent :: Frame
	base.Visible = show
	page.Visible = show and open
	tab.Text = if open then "CLOSE  ◀" else "REPORT  ◀"
	if not page.Visible then
		return
	end
	local sum = 0
	for i, k in keys do
		rows[i].Text = Text.money(report[k])
		sum += report[k]
	end
	rows[6].Text = Text.money(sum)
end

-- The HUD calls this once its screen is there. Not Start, because the loader calls that by itself.
function Report.Attach(gui: ScreenGui)
	local screen = Kit.gui("ContractReport", 7)
	local function toggle()
		open = not open
		Report.Draw()
	end
	tab = Kit.button(screen, "REPORT", 0, 0, 128, 48, Kit.YELLOW, Kit.CHARCOAL, 16, toggle)
	local base = tab.Parent :: Frame
	base.AnchorPoint, base.Position = Vector2.new(1, 0), UDim2.new(1, -8, 0, 8)
	page = Instance.new("Frame")
	page.Name, page.BackgroundTransparency, page.Size = "Receipt", 1, UDim2.fromOffset(360, 274)
	page.Position, page.AnchorPoint, page.Parent = UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), screen
	Kit.fit(screen, page)
	Kit.plate(page, 0, 0, 360, 274, Kit.IVORY)
	Kit.text(page, "CONTRACT RECEIPT", 18, 10, 310, 32, 24, Kit.CHARCOAL)
	for i, label in labels do
		Kit.text(page, label, 18, 26 + i * 29, 228, 26, 17, Kit.CHARCOAL)
		rows[i] = Kit.text(page, "", 244, 26 + i * 29, 96, 26, 18, Kit.CHARCOAL, Enum.TextXAlignment.Right)
	end
	Kit.text(page, "This stop only. Goods are paid for at home.", 18, 232, 328, 24, 14, Kit.SLATE, nil, Kit.BOLD)
	State.on({ "Phase", "DepthReport" }, Report.Draw)
	Input.InputBegan:Connect(function(key, used)
		if not used and base.Visible and (key.KeyCode == Enum.KeyCode.DPadLeft or key.KeyCode == Enum.KeyCode.J) then
			toggle()
		end
	end)
	gui.Destroying:Once(function()
		screen:Destroy()
	end)
end
return Report
