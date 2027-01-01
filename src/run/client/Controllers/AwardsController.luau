--!strict
-- After the pay slip: the awards of the crew and the own level. What it shows comes with the state "Ending" and with the career that the
-- server sends once everything is saved, see RunDirector.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local Client = script.Parent.Parent
local AwardsView = require(Client:WaitForChild("AwardsView"))
local Click = require(script.Parent:WaitForChild("ClickController"))
local Kit = require(Client:WaitForChild("Kit"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local AwardsController = {}
local me = Players.LocalPlayer

function AwardsController.Start()
	local before: number?, now = nil :: number?, 0 -- experience: at the start of this run, and the newest
	task.spawn(function()
		local office = ReplicatedStorage:WaitForChild("Office");
		(office:WaitForChild("News") :: RemoteEvent).OnClientEvent:Connect(function(what: string, value: any)
			if what == "Career" and type(value) == "table" and type(value.xp) == "number" then
				now = value.xp
				before = before or now
			end
		end)
	end)
	local view: AwardsView.View
	local function show(on: boolean)
		view.show(on)
		me:SetAttribute("AwardsOpen", if on then true else nil) -- the pay slip steps aside
	end
	view = AwardsView.new(Kit.gui("AwardsUI", 30), {
		close = function()
			Click.Say("UiClose")
			show(false)
		end,
		sound = Click.Say,
	})
	Ui.freeMouse("AwardsPointer", function()
		return view.panel.Visible
	end)
	local turn = 0
	State.on({ "Phase" }, function()
		turn += 1
		local mine = turn
		if State.get("Phase") ~= "Ended" then
			show(false)
			return
		end
		task.delay(RunConfig.SlipTime, function()
			local ending = State.list("Ending")
			if mine ~= turn or not ending or type(ending.awards) ~= "table" then
				return
			end
			local crew = {}
			for _, mate in State.list("Crew") or {} do
				table.insert(crew, { id = mate.id, name = mate.name })
			end
			local rows = AwardsView.pick(crew, ending.awards)
			if #rows == 0 then
				return
			end
			show(true)
			view.draw(rows, math.min(before or now, now), now)
			before = now
			task.delay(RunConfig.AwardTime, function() -- the choice between another run and the lobby waits behind it
				if mine == turn and view.panel.Visible then
					show(false)
				end
			end)
		end)
	end)
end

return AwardsController
