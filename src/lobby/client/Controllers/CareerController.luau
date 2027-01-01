--!strict
-- The three screens about oneself: MY STUFF, the index and the staff file, and the file of a colleague. Kit.open says which one is up.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Levels = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Levels")) :: any
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local Career = require(Client:WaitForChild("Career"))
local FileView = require(Client:WaitForChild("FileView"))
local Hall = require(Client:WaitForChild("Hall"))
local IndexView = require(Client:WaitForChild("IndexView"))
local Kit = require(Client:WaitForChild("Kit"))
local StuffView = require(Client:WaitForChild("StuffView"))
local Ui = require(Client:WaitForChild("Ui"))

local CareerController = {}
local me = Players.LocalPlayer

local function why(answer: Career.Answer): string
	return OfficeText.Reasons[answer.reason or "Failed"] or OfficeText.Stuff.Failed
end
local function close()
	Kit.open(nil)
end

local function startStuff()
	local view: StuffView.View
	local busy = false
	local function ask(change: () -> Career.Answer, done: (Career.Answer) -> ())
		if busy then
			return
		end
		busy = true
		view.busy(true)
		task.spawn(function()
			local answer = change()
			busy = false
			view.busy(false)
			if answer.ok then
				done(answer)
				view.draw(Career.stash())
			else
				view.say(why(answer), false)
			end
		end)
	end
	local function each(act: (any) -> ())
		for _, one in Career.stash() or {} do
			act(one)
		end
	end
	view = StuffView.new(Kit.gui("StuffUI", 12), {
		tab = Kit.open :: any,
		close = close,
		sell = function() end,
		office = if Hall.open() then function()
			Hall.go("Home")
		end else nil,
		lock = function(i, on)
			ask(function()
				return Career.call("Lock", { i }, on)
			end, function()
				each(function(one)
					if one.i == i then
						one.lock = on or nil
					end
				end)
			end)
		end,
		show = function(i, on)
			local stand: number? = nil
			if on then -- the first free place in the office
				local taken, most = {}, Levels.stands((Career.now() or { level = 1 }).level)
				each(function(one)
					if one.s then
						taken[one.s] = true
					end
				end)
				for n = 1, most do
					stand = stand or (if taken[n] then nil else n)
				end
				if not stand then
					view.say(OfficeText.Stuff.NoStand:format(most), false)
					return
				end
			end
			ask(function()
				return Career.call("Show", i, stand or false)
			end, function()
				each(function(one)
					if one.i == i then
						one.s = stand
					elseif stand and one.s == stand then
						one.s = nil
					end
				end)
				view.say(if on then OfficeText.Stuff.Up else OfficeText.Stuff.Down, true)
			end)
		end,
	})
	Kit.follow("Stuff", function(on)
		view.show(on)
		if on then
			task.spawn(function()
				local list = Career.stash()
				view.draw(list or {})
				if not list then
					view.say(OfficeText.Reasons.Failed, false)
				end
			end)
		end
	end)
	return view.panel
end

local function startIndex()
	local view: IndexView.View
	local pages: { [string]: any } = {}
	local rev = -1
	local function turn(id: string)
		if pages[id] or id == IndexView.Dark then
			task.defer(function()
				view.draw(pages[id])
			end)
			return
		end
		task.spawn(function()
			task.wait(0.15) -- somebody who leafs through quickly only asks for the page they stop at
			for _ = 1, 4 do
				if view.at() ~= id or not view.panel.Visible then
					return
				end
				local answer = Career.call("Page", id)
				if answer.ok and type(answer.page) == "table" then
					pages[id] = answer.page
					break
				end
				task.wait(1.5) -- asked too often, or the store takes a breath
			end
			if view.at() == id then
				view.draw(pages[id])
			end
		end)
	end
	view = IndexView.new(Kit.gui("IndexUI", 12), { tab = Kit.open :: any, close = close, page = turn })
	Career.follow(function(career)
		if career.rev ~= rev then
			rev = career.rev
			table.clear(pages)
			task.spawn(function()
				local answer = Career.call("Leaves")
				if answer.ok and type(answer.leaves) == "table" then
					view.leaves(answer.leaves)
				end
			end)
		end
		view.totals(career.index, career.bonus)
	end)
	Kit.follow("Index", function(on)
		view.show(on)
		if on then
			turn(view.at())
		end
	end)
	return view.panel
end

-- The attribute OfficeFile names the player whose file it is. Nothing: one's own.
local function startFile()
	local view = FileView.new(Kit.gui("FileUI", 12), {
		tab = Kit.open :: any, close = close, lives = Hall.lives,
		visit = function(id)
			Hall.go("Visit", id)
		end,
	})
	local turn = 0
	Kit.follow("File", function(on)
		local who = me:GetAttribute("OfficeFile") or me.UserId
		turn += 1
		local now = turn
		if not on then
			me:SetAttribute("OfficeFile", nil)
			view.show(false)
			return
		end
		view.draw(nil)
		view.show(true)
		task.spawn(function()
			local answer = Career.call("Profile", who)
			if now ~= turn then
				return
			end
			local career = Career.now()
			if answer.ok and type(answer.profile) == "table" then
				view.draw(answer.profile, if who == me.UserId and career then { into = career.into, need = career.need } else nil)
			else
				view.draw(nil, nil, why(answer))
			end
		end)
	end)
	return view.panel
end

-- Whoever stands close to a colleague can read their file.
local function files(player: Player)
	if player == me then
		return
	end
	local function body(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 20)
		if root then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.ObjectText = "File", OfficeText.File.Read, player.DisplayName
			prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonY
			prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight, prompt.Exclusivity = 7, 0.25, false, Enum.ProximityPromptExclusivity.OnePerButton
			prompt.Triggered:Connect(function()
				me:SetAttribute("OfficeFile", player.UserId)
				Kit.open("File")
			end)
			prompt.Parent = root
		end
	end
	player.CharacterAdded:Connect(body)
	if player.Character then
		task.spawn(body, player.Character)
	end
end

function CareerController.Start()
	Career.start()
	local panels = { startStuff(), startIndex(), startFile() }
	Ui.freeMouse("CareerPointer", function()
		for _, panel in panels do
			if panel.Visible then
				return true
			end
		end
		return false
	end)
	Players.PlayerAdded:Connect(files)
	for _, player in Players:GetPlayers() do
		files(player)
	end
end

return CareerController
