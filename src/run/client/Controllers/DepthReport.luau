--!strict
-- The receipt while the crew votes: what this stop brought. It hangs where the small print hung before, and names only what brought money.
local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Jobs = require(script.Parent:WaitForChild("JobController"))
local Kit = require(Client:WaitForChild("Kit"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Text = require(game:GetService("ReplicatedStorage").Run:WaitForChild("RunText"))
local Report = {}
local WIDE, ROW = 196, 24
local ROWS = { { "Target", "Contract" }, { "Jobs", "Side jobs" }, { "Loot", "Loot aboard" }, { "Treasure", "Treasure" }, { "Trophies", "Trophies" } }

-- The HUD calls this once its screen is there. Not Start, because the loader calls that by itself.
function Report.Attach(gui: ScreenGui)
	local board, sheet = Jobs.Board(gui, "Receipt", UDim.new(1, -12), 72), nil :: Frame?
	State.on({ "Phase", "DepthReport", "Review" }, function()
		if sheet then
			sheet:Destroy()
			sheet, board.Visible = nil, false
		end
		local report = State.list("DepthReport")
		if not report or State.get("Phase") ~= "Vote" then
			return
		end
		local lines, sum = {}, 0
		for i, row in ROWS do
			local money = report[row[1]] or 0
			sum += money
			if i == 1 or money > 0 then
				table.insert(lines, { row[2], money })
			end
		end
		local review = State.list("Review")
		if review and review.tip > 0 then
			sum += review.tip
			table.insert(lines, { "Tip", review.tip })
		end
		local row = if #lines > 3 and gui.AbsoluteSize.Y < 500 then 18 else ROW -- a long one stays clear of the vote on a phone
		local high = 34 + row * #lines + 30
		board.Size, board.Visible = UDim2.fromOffset(WIDE, high), true
		local all = Ui.make("Frame", { Name = "Sheet", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, board)
		sheet = all
		local paper = Hardware.paper(all, 0, 0, WIDE, high, 12)
		Hardware.clip(all, WIDE * 0.68, 6, 36)
		local function put(name: string, money: number, y: number, size: number, color: Color3)
			Kit.text(paper, name, 11, y, WIDE - 86, ROW, 14, color, nil, Kit.BOLD).ZIndex = 5
			Kit.text(paper, Text.money(money), WIDE - 90, y, 80, ROW, size, color, Enum.TextXAlignment.Right, Kit.BOLD).ZIndex = 5
		end
		Kit.text(paper, "RECEIPT", 38, 9, 90, 18, 13, Kit.SLATE, nil, Kit.BOLD).ZIndex = 5
		for i, line in lines do
			put(line[1], line[2], 28 + (i - 1) * row, 14, Hardware.INK)
		end
		local y = 31 + #lines * row
		Kit.box(paper, 11, y, WIDE - 22, 2, Hardware.INK).ZIndex = 5
		put("This stop", sum, y + 4, 17, Hardware.INK)
	end)
end
return Report
