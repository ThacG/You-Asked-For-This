--!strict
-- Reads the leaderboards when somebody looks at them, and hangs them on the large screen in the lobby.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local BoardView = require(Client:WaitForChild("BoardView"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local BoardController = {}
local KEEP = 60 -- seconds before a list is asked for again

function BoardController.Start()
	local office = ReplicatedStorage:WaitForChild("Office")
	local function hang(part: Instance)
		if part:IsA("BasePart") then
			BoardView.world(part, function(board)
				return office:GetAttribute("Board" .. board)
			end)
		end
	end
	CollectionService:GetInstanceAddedSignal("CrewScreen"):Connect(hang)
	for _, part in CollectionService:GetTagged("CrewScreen") do
		hang(part)
	end

	local remote = office:WaitForChild("Boards") :: RemoteFunction
	local view: BoardView.View
	local lists: { [string]: { at: number, answer: any } } = {}
	local board, circle = "Depth", "Global"
	local function look(newBoard: string, newCircle: string)
		board, circle = newBoard, newCircle
		view.set(board, circle)
		local name = board .. circle
		local old = lists[name]
		local function draw(answer: any)
			if #answer.rows == 0 then
				view.say(OfficeText.Reasons.Empty)
			else
				view.draw(answer.rows, tonumber(answer.me) or 0)
			end
		end
		if old and os.clock() - old.at < KEEP then
			draw(old.answer)
			return
		end
		view.say("Counting. Please look busy.")
		task.spawn(function()
			local ok, answer
			for _ = 1, 4 do -- quick fingers change tabs faster than the server likes
				ok, answer = pcall(remote.InvokeServer, remote, newBoard, newCircle)
				if not (ok and type(answer) == "table" and answer.reason == "Busy") or board ~= newBoard or circle ~= newCircle then
					break
				end
				task.wait(0.7)
			end
			local good = ok and type(answer) == "table" and answer.ok and type(answer.rows) == "table"
			if good then
				lists[name] = { at = os.clock(), answer = answer }
			end
			if board ~= newBoard or circle ~= newCircle then
				return -- they look at another list by now
			elseif good then
				draw(answer)
			else
				local reason = if ok and type(answer) == "table" then answer.reason else nil
				view.say(if reason == "Empty" or reason == "Busy" then OfficeText.Reasons[reason] else "The list is stuck in the printer. Try again soon.")
			end
		end)
	end
	view = BoardView.new(Kit.gui("BoardsUI", 12), {
		pick = look,
		close = function()
			Kit.open(nil)
		end,
	})
	Kit.follow("Boards", function(on)
		view.show(on)
		if on then
			look(board, circle)
		end
	end)
	Ui.freeMouse("BoardPointer", function()
		return view.panel.Visible
	end)
end

return BoardController
