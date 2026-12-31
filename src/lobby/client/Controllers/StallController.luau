--!strict
-- The buyer: MY STUFF in its selling mode, and the raccoon behind the counter. Nothing is sold before the server says so.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local Career = require(Client:WaitForChild("Career"))
local Kit = require(Client:WaitForChild("Kit"))
local Sfx = require(Client:WaitForChild("Sfx"))
local StuffView = require(Client:WaitForChild("StuffView"))
local Ui = require(Client:WaitForChild("Ui"))

local StallController = {}
local WORDS = OfficeText.Stuff
local AWAY = 7 -- studs from where it was opened, then it closes
local WAIT = 12 -- seconds for an answer
local MOST = 5000 -- things in one sale, as in StallService

local openedAt = Vector3.zero
local nod = -10 -- when the raccoon last bought something

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- The raccoon breathes, looks at whoever comes close and nods when it has bought something.
local function keeper()
	local parts: { [string]: { model: PVInstance, home: CFrame, pivot: CFrame } } = {}
	local PIVOTS = { BuyerBody = Vector3.zero, BuyerHead = Vector3.new(3.1, 6.2, 0.4), BuyerArm = Vector3.new(1.4, 5.6, 0.5) } :: { [string]: Vector3 }
	local function add(item: Instance)
		if item:IsA("Model") and PIVOTS[item.Name] then
			parts[item.Name] = { model = item, home = item:GetPivot(), pivot = CFrame.new(PIVOTS[item.Name] * item:GetScale()) }
		end
	end
	for _, item in CollectionService:GetTagged("BuyerKeeper") do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal("BuyerKeeper"):Connect(add)
	local turn, tilt = 0, 0
	RunService.PreRender:Connect(function(dt)
		local head, camera = parts.BuyerHead, workspace.CurrentCamera
		if not head or not camera or (head.home.Position - camera.CFrame.Position).Magnitude > 150 then
			return
		end
		local still = Ui.calm()
		local now = os.clock()
		local goalTurn, goalTilt = 0, 0
		local body = root()
		if body then
			local to = (head.home * head.pivot):PointToObjectSpace(body.Position + Vector3.yAxis * 1.5)
			if to.Magnitude < 45 and to.Z > 0 then
				goalTurn, goalTilt = math.clamp(math.atan2(to.X, to.Z), -0.75, 0.75), math.clamp(-math.atan2(to.Y, math.max(to.Z, 4)), -0.2, 0.3)
			end
		end
		local ease = 1 - math.exp(-5 * dt)
		turn += (goalTurn - turn) * ease
		tilt += (goalTilt - tilt) * ease
		local breath = if still then 0 else math.sin(now * 1.7)
		local since = now - nod
		local dip = if since < 0.9 and not still then math.sin(since / 0.9 * math.pi * 2) ^ 2 * 0.28 else 0
		local pose: { [string]: CFrame } = {
			BuyerBody = CFrame.new(0, breath * 0.03, 0),
			BuyerHead = CFrame.new(0, breath * 0.05, 0) * CFrame.Angles(tilt + dip, turn, breath * 0.012),
			BuyerArm = CFrame.new(0, breath * 0.04, 0) * CFrame.Angles(breath * 0.025 - dip * 0.6, 0, 0),
		}
		for name, part in parts do
			part.model:PivotTo(part.home * part.pivot * pose[name] * part.pivot:Inverse())
		end
	end)
end

function StallController.Start()
	local remote = ReplicatedStorage:WaitForChild("Stall") :: RemoteEvent
	local view: StuffView.View
	local going: { number }? = nil -- what was sent and is not answered yet
	local function fetch(again: boolean)
		task.spawn(function()
			local list = Career.stash(again)
			view.draw(list or {})
			if not list then
				view.say(WORDS.Failed, false)
			end
		end)
	end
	local function answered()
		going = nil
		view.busy(false)
	end
	view = StuffView.new(Kit.gui("BuyerUI", 12), {
		tab = function() end,
		lock = function() end,
		close = function()
			Kit.open(nil)
		end,
		sell = function(numbers)
			if going then
				return
			end
			local mine = if #numbers > MOST then table.move(numbers, 1, MOST, 1, {}) else numbers
			going = mine
			view.busy(true)
			remote:FireServer("Sell", mine)
			task.delay(WAIT, function() -- never stay stuck when no answer comes
				if going == mine then
					answered()
					view.say(WORDS.Failed, false)
					fetch(true)
				end
			end)
		end,
	})
	view.selling(true)
	local function rate() -- the same sum as in StallService: good manners, and full pages of the index
		local mine = Career.now()
		local manners = Players.LocalPlayer:GetAttribute("PerkHaggle")
		view.rate((if type(manners) == "number" then manners else 1) * (1 + (if mine and mine.bonus then mine.bonus.sell or 0 else 0)))
	end
	rate()
	Career.follow(rate)
	Players.LocalPlayer:GetAttributeChangedSignal("PerkHaggle"):Connect(rate)
	Kit.follow("Sell", function(on)
		view.show(on)
		if on then
			local body = root()
			openedAt = if body then body.Position else Vector3.zero
			fetch(false)
		end
	end)
	remote.OnClientEvent:Connect(function(what: string, _: any, _: number?, earned: number?, count: number?)
		if what == "Open" then
			Kit.open(if view.panel.Visible then nil else "Sell")
		elseif what == "Failed" then
			answered()
			view.say(WORDS.Failed, false)
		elseif what == "Sold" then
			local sent = going
			answered()
			view.clear()
			if sent and count == #sent then
				Career.drop(sent)
				fetch(false)
			else
				fetch(true) -- something was not there any more
			end
			if earned and count and count > 0 then
				view.say(WORDS.Sold:format(count, Kit.money(earned)), true)
				nod = os.clock()
				Sfx.play("CoinJingle", 0.7)
			end
		end
	end)
	Ui.freeMouse("BuyerPointer", function()
		return view.panel.Visible
	end)
	task.spawn(keeper)
	while true do
		local body = root()
		if view.panel.Visible and (not body or (body.Position - openedAt).Magnitude > AWAY) then
			Kit.open(nil)
		end
		task.wait(0.25)
	end
end

return StallController
