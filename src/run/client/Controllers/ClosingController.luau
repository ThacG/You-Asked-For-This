--!strict
-- The doors are about to shut, and nobody may miss it: when somebody has pressed the button to leave, at one minute and at half a minute, and
-- for the last ten seconds. A dark sticker drops down below the clock, counts, and points at the capsule. Its edge flashes red with every
-- second. Everybody gets it, also whoever pressed.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Layer = require(Client:WaitForChild("Layer"))
local RunText = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Sticker = require(Client:WaitForChild("Sticker"))
local Ui = require(Client:WaitForChild("Ui"))

local ClosingController = {}

local LAST = 10 -- it stays for the last seconds
local CALLS = { 60, 30 } -- and shows for a moment at these
local SHOWN = 4.5
local WIDE, HIGH = 420, 62
local REST = 3 -- how wide its edge is between two seconds

local plate: Frame, title: TextLabel, line: TextLabel, digits: TextLabel, needle: Frame, far: TextLabel, edge: UIStroke
local up, untilAt = false, 0
local told: { [number]: boolean } = {}
local beat = -1

local function build(gui: ScreenGui)
	plate = Ui.make("Frame", { Name = "Closing", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false, ZIndex = 8 }, gui)
	Kit.fit(gui, plate)
	plate:AddTag("HudBoard")
	local back = Kit.box(plate, 3, 3, WIDE - 6, HIGH - 6, Hardware.INK, 16)
	edge = Ui.make("UIStroke", { Color = Kit.EDGE, Thickness = REST }, back)
	digits = Kit.text(back, "", 8, 0, 76, HIGH - 6, 44, Sticker.SUN, Enum.TextXAlignment.Center)
	title = Kit.text(back, "", 92, 6, 244, 27, 25, Kit.WHITE)
	title.TextScaled = true
	Ui.make("UITextSizeConstraint", { MaxTextSize = 25 }, title)
	line = Kit.text(back, "", 92, 33, 244, 18, 15, Sticker.CREAM, nil, Kit.PLAIN)
	-- Where the capsule is, seen from where you look. Words and a distance, not only an arrow.
	needle = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(WIDE - 44, 21), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1 }, back)
	Hardware.icon(needle, "Down", UDim2.fromScale(0.5, 0.5), 26, Sticker.MINT).Rotation = 180 -- up is where you look
	far = Kit.text(back, "", WIDE - 74, 38, 60, 14, 13, Kit.WHITE, Enum.TextXAlignment.Center)
end

-- The lower edge of the strip above it, so that it hangs right below on every screen.
function ClosingController.Attach(gui: ScreenGui)
	build(gui)
end

-- So many pixels of the screen it takes right now. The small messages move down by that.
function ClosingController.Takes(): number
	return if up then plate.AbsoluteSize.Y + 10 else 0
end

local function show(on: boolean, top: number)
	if on ~= up then
		up = on
		Ui.show(plate, UDim2.new(Layer.across(plate), UDim.new(0, top)), on, Vector2.new(0, -60))
	end
end

local function aim()
	local capsule: any = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	local camera = workspace.CurrentCamera
	if not floor or not root or not camera then
		return
	end
	local way = (floor.Position - root.Position) * Vector3.new(1, 0, 1)
	local look = camera.CFrame:VectorToObjectSpace(way)
	needle.Rotation = math.deg(math.atan2(look.X, -look.Z))
	far.Text = `{math.floor(way.Magnitude)} m`
end

local function pulse()
	if Ui.calm() then
		edge.Color = Sticker.RED
		return
	end
	edge.Color, edge.Thickness = Sticker.RED, 7
	TweenService:Create(edge, TweenInfo.new(0.45), { Color = Kit.EDGE, Thickness = REST }):Play()
end

-- Called by the HUD ten times a second. top: where it hangs, in pixels.
function ClosingController.Step(top: number)
	local left, now = State.left(), os.clock()
	if State.get("Phase") ~= "Contract" or not left or left <= 0 then
		table.clear(told)
		untilAt, beat = 0, -1
		show(false, top)
		return
	end
	local soon, me = State.get("Soon") == true, State.me()
	local words = RunText.Closing
	if soon and not told[0] then
		told[0], untilAt = true, math.huge
		Sfx.play("StormSiren", 0.5, 1.25)
		Sfx.play("AirHorn", 0.45)
	end
	for _, at in CALLS do
		if not soon and not told[at] and left <= at then
			told[at] = true
			if left > at - 2 then -- not for whoever comes back in the middle
				untilAt = now + SHOWN
				Sfx.play("AirHorn", 0.35)
			end
		end
	end
	local open = soon or left <= LAST or now < untilAt
	if open then
		local aboard = me ~= nil and me.aboard == true
		local seconds = math.ceil(left)
		digits.Text = tostring(seconds)
		digits.TextColor3 = if left <= LAST then Color3.fromHex("FF6A70") else Sticker.SUN
		local who = State.get("LeftBy")
		title.Text = if soon and who then words.Left:format(string.upper(who)) elseif left <= LAST then words.Last elseif left <= 30 then words.Half else words.Minute
		line.Text = if aboard then words.Aboard elseif soon or left <= LAST then words.Run else words.Back
		line.TextColor3 = if aboard then Sticker.MINT else Sticker.CREAM
		if (soon or left <= LAST) and seconds ~= beat then
			beat = seconds
			pulse()
			Sfx.play("SurpriseBeep", 0.5, if left <= 3 then 1.5 else 1)
		elseif beat == -1 then
			beat = seconds
			pulse()
		end
	end
	show(open, top)
end

function ClosingController.Start()
	RunService.PreRender:Connect(function()
		if up then
			aim()
		end
	end)
end

return ClosingController
