--!strict
-- What a day brings: the time clock with its stamp and its parcels, and the contract of the day. The server decides everything, see
-- CareerService. This only asks, shows and counts the seconds in between.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings"))
local Client = script.Parent.Parent
local Career = require(Client:WaitForChild("Career"))
local ClockView = require(Client:WaitForChild("ClockView"))
local DailyView = require(Client:WaitForChild("DailyView"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))
local Click = require(Client:WaitForChild("Shared"):WaitForChild("ClickController"))

local TodayController = {}
local me = Players.LocalPlayer

local function why(answer: Career.Answer): string
	return OfficeText.Reasons[answer.reason or "Failed"] or OfficeText.Stuff.Failed
end
local function close()
	Kit.open(nil)
end

local function startClock(): Frame
	local view: ClockView.View
	local state: ClockView.State? = nil
	local at, busy = 0, false
	local function fetch()
		local answer = Career.call("Clock")
		if answer.ok then
			state, at = answer :: any, os.clock()
			view.draw(state)
		elseif not state then
			view.say(why(answer), false)
		end
	end
	local function take(words: string, action: string, number: number?)
		if busy then
			return
		end
		busy = true
		view.busy(true)
		task.spawn(function()
			local answer = Career.call(action, number)
			fetch()
			busy = false
			view.busy(false)
			if answer.ok then
				view.pop(number)
				Click.Say(if number then "ParcelOpen" else "CardPunch")
				if number then
					task.delay(0.3, Click.Say, "RewardPop")
				else -- the card, the stamp on the calendar, and more for somebody who came yesterday too
					task.delay(0.55, Click.Say, "DailyStamp")
					task.delay(1, Click.Say, if state and state.card.at > 1 then "StreakReward" else "RewardPop")
				end
				view.say(words:format(ClockView.words(answer.reward or { money = 0 })), true)
			else
				view.say(why(answer), false)
			end
		end)
	end
	view = ClockView.new(Kit.gui("ClockUI", 12), {
		close = close,
		punch = function()
			take(OfficeText.Clock.Punched, "Punch")
		end,
		parcel = function(number)
			take(OfficeText.Clock.Opened, "Parcel", number)
		end,
	})
	Kit.follow("Clock", function(on)
		view.show(on)
		if on then
			task.spawn(fetch)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			local now = state
			if view.panel.Visible and now and not busy then
				local gone = os.clock() - at
				view.tick(now.left - gone, now.played + gone)
				local due = false
				for _, parcel in now.parcels do
					due = due or (parcel.state == "wait" and now.played + gone >= parcel.need)
				end
				if (due or now.left < gone) and gone > 3 then
					fetch()
				end
			end
		end
	end)
	-- Once a day it opens by itself: when a stamp is waiting, nothing else is up and the player has had a moment to look around
	task.spawn(function()
		while not me:GetAttribute("ClockPunch") do
			me:GetAttributeChangedSignal("ClockPunch"):Wait()
		end
		task.wait(4)
		while me:GetAttribute("MemoDue") or me:GetAttribute("InCinematic") or me:GetAttribute("PartyForm") or me:GetAttribute("OfficeScreen") or me:GetAttribute("Party") or me.PlayerGui:FindFirstChild("Loading") do
			task.wait(1)
		end
		if me:GetAttribute("ClockPunch") and Settings.of(me, "ClockCard") ~= false then
			Kit.open("Clock")
		end
	end)
	return view.panel
end

local function startDaily(): Frame
	local view: DailyView.View
	local left, at = 0, 0
	local function fetch()
		local answer = Career.call("Daily")
		if answer.ok then
			left, at = answer.left, os.clock()
			view.draw(answer :: any)
			me:SetAttribute("DailyDone", answer.done)
		else
			view.say(why(answer), false)
		end
	end
	view = DailyView.new(Kit.gui("DailyUI", 12), {
		close = close,
		play = function() -- to a free capsule, where the form is already on today's contract
			me:SetAttribute("WantDaily", true)
			close();
			(ReplicatedStorage:WaitForChild("RoomState"):WaitForChild("Request") :: RemoteEvent):FireServer("Daily")
		end,
	})
	Kit.follow("Daily", function(on)
		view.show(on)
		if on then
			task.spawn(fetch)
		end
	end)
	task.spawn(function()
		fetch() -- for the dot on the button
		while true do
			task.wait(1)
			if view.panel.Visible and left > 0 then
				view.tick(left - (os.clock() - at))
				if left < os.clock() - at then
					fetch()
				end
			end
		end
	end)
	return view.panel
end

function TodayController.Start()
	local panels = { startClock(), startDaily() }
	Ui.freeMouse("TodayPointer", function()
		return panels[1].Visible or panels[2].Visible
	end)
end

return TodayController
