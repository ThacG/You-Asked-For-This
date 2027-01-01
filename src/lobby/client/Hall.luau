--!strict
-- The way to the offices and back: asks the server, closes the screen for a moment while the far end arrives, and says what went wrong.
-- Everybody who wants to send the player there calls this. What stands in the hall is drawn by OfficeHallController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local OfficeText = require(Lobby:WaitForChild("OfficeText"))
local Offices = require(Lobby:WaitForChild("Offices"))
local Client = script.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local Ui = require(Client:WaitForChild("Ui"))

local Hall = {}
local me = Players.LocalPlayer
local WAIT = 4 -- seconds at most until the curtain opens again, whatever is still missing behind it

local gui: ScreenGui? = nil
local curtain: Frame, say: (string, boolean) -> ()
local busy = false

-- Is the hall in this place at all?
function Hall.open(): boolean
	return ReplicatedStorage:WaitForChild("Office"):GetAttribute("Hall") == true
end

function Hall.lives(id: number): boolean
	local hall = workspace:FindFirstChild("OfficeHall")
	for n = 1, if hall then Offices.Count else 0 do
		local office = (hall :: Instance):FindFirstChild("Office" .. n)
		if office and office:GetAttribute("Owner") == id then
			return true
		end
	end
	return false
end

-- The layer for the curtain, the notes and the two buttons of the hall.
function Hall.layer(): ScreenGui
	if not gui then
		local new = Kit.gui("HallUI", 14) -- in front of every screen, so that the curtain covers the one it was asked from
		curtain = Ui.make("Frame", { Name = "Curtain", Position = UDim2.fromScale(-0.5, -0.5), Size = UDim2.fromScale(2, 2), BackgroundColor3 = Color3.fromHex("1C1428"), BackgroundTransparency = 1, Visible = false, ZIndex = 20 }, new)
		local strip = Ui.make("Frame", { Name = "Notes", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.16), Size = UDim2.fromOffset(440, 44), BackgroundTransparency = 1, ZIndex = 21 }, new)
		Ui.fit(new, strip, 460, 330, 8, 0)
		say, gui = Kit.note(strip, 0, 4, 440), new
	end
	return gui :: ScreenGui
end

function Hall.say(words: string, good: boolean)
	Hall.layer()
	say(words, good)
end

local function root(): BasePart?
	local character = me.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- What belongs to the hall has arrived, and so have we.
local function there(action: string): boolean
	local body = root()
	if not body then
		return true
	elseif action == "Leave" then
		return not Offices.inside(body.Position)
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, { me.Character :: Instance }, true
	return Offices.inside(body.Position) and workspace:Raycast(body.Position, -Vector3.yAxis * 12, params) ~= nil
end

-- action: "Home", "Visit" with the number of a player, or "Leave".
function Hall.go(action: string, more: any?)
	if busy or not Hall.open() then
		return
	end
	busy = true
	Hall.layer()
	task.spawn(function()
		curtain.Visible = true
		TweenService:Create(curtain, TweenInfo.new(0.18), { BackgroundTransparency = 0 }):Play()
		local remote = ReplicatedStorage:WaitForChild("Office"):WaitForChild("Hall") :: RemoteFunction
		task.wait(0.18)
		local ok, answer = pcall(function()
			return remote:InvokeServer(action, more)
		end)
		if ok and type(answer) == "table" and answer.ok then
			Kit.open(nil)
			Sfx.play("PassageWhoosh", 0.35)
			local limit = os.clock() + WAIT
			while not there(action) and os.clock() < limit do
				task.wait()
			end
			local body, camera = root(), workspace.CurrentCamera
			if body and camera then -- look where they look, or the camera stands in a wall
				camera.CFrame = CFrame.lookAt(body.Position - body.CFrame.LookVector * 10 + Vector3.yAxis * 4, body.Position + Vector3.yAxis)
			end
		else
			local reason = if ok and type(answer) == "table" then answer.reason else "Failed"
			say((OfficeText.Reasons :: any)[reason or ""] or OfficeText.Stuff.Failed, false)
		end
		local lift = TweenService:Create(curtain, TweenInfo.new(0.3), { BackgroundTransparency = 1 })
		lift.Completed:Once(function()
			curtain.Visible = busy
		end)
		busy = false
		lift:Play()
	end)
end

return Hall
