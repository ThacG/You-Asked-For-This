--!strict
-- The tool in your hand: its button, what it shows and what everybody hears. Works for both kinds, the ones out of a cabinet that lie in
-- a pocket and the ones borrowed from the rack in the capsule, see shared/Tools. The server decides what a press does.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local LootLife = require(Run:WaitForChild("LootLife"))
local Tools = require(Run:WaitForChild("Tools"))
local Pieces = require(Run:WaitForChild("DepthPieces"))
local RunText = require(Run:WaitForChild("RunText"))
local HandsController = require(script.Parent:WaitForChild("HandsController"))
local PhotoController = require(script.Parent:WaitForChild("PhotoController"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Hardware = require(script.Parent.Parent:WaitForChild("Hardware"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local Fx = require(script.Parent.Parent:WaitForChild("Fx"))
local Thumbs = require(script.Parent.Parent:WaitForChild("Thumbs"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Controller = {}

-- What the price tag of a bay says instead of a price. Nil leaves the price.
function Controller.Caption(item: any): string?
	if item.kind:sub(1, 4) == "Tool" then
		return item.kind:sub(5)
	end
	return nil
end
local me = Players.LocalPlayer
local use: TextButton, second: TextButton, third: TextButton
-- The same three as round buttons for a thumb. LOWER and ZOOM take the places of DROP and SNEAK, which are away while the camera is up.
local useTouch: Hardware.Push, lowerTouch: Hardware.Push, zoomTouch: Hardware.Push, count: TextLabel
local aim: TextLabel
local dial: Frame, needle: Frame, warm: TextLabel
local beepAt = 0
local ACTS = { Camera = "AIM", Net = "THROW", Whistle = "WHISTLE", Horn = "HONK" } :: { [string]: string }
-- What everybody around hears when a borrowed one is used, how loud and how far. Silent until the sound is there.
local SOUNDS = { Camera = { "CameraShutter", 0.7, 50 }, Net = { "NetThrow", 0.7, 60 }, Whistle = { "Whistle", 0.7, 90 }, Horn = { "AirHorn", 0.8, 120 }, Cover = { "BasketDrop", 0.4, 30 } } :: { [string]: { any } }
-- The same for those out of a cabinet.
SOUNDS.Jam, SOUNDS.Glove, SOUNDS.Crackers, SOUNDS.Flash = { "NetThrow", 0.7, 60 }, { "NetThrow", 0.5, 40, 1.5 }, { "ClownPop", 0.9, 120 }, { "CameraShutter", 0.7, 50 }
local SHOWS = {} :: { [string]: (Vector3, Vector3, number?) -> () }
local JABS = { Glove = 2.2, Jam = 1.1, Net = 1.1, Crackers = -0.9, Trap = 0.7, Duck = 0.7, Horn = -0.5 } :: { [string]: number }
local WORK = { Wrench = "WrenchTurn", Key = "KeyWind" } :: { [string]: string }

type Held = { name: string, borrowed: boolean, id: any }

-- What was borrowed, and whether it is in the hand or on the belt.
function Controller.Kit(): (string?, boolean)
	local name = me:GetAttribute("Kit") :: string?
	return name, name ~= nil and me:GetAttribute("Holding") == "Tool" .. name
end

local function held(): Held?
	if State.get("Phase") ~= "Contract" or not me:GetAttribute("ToolReady") or me:GetAttribute("Watching") then
		return nil
	end
	local kit, out = Controller.Kit()
	if kit and (out or (kit == "Cover" and me:GetAttribute("Carrying"))) then
		return if Tools.active(kit) then { name = kit, borrowed = true, id = "Kit" } else nil
	elseif me:GetAttribute("Carrying") then
		return nil
	end
	for _, item in State.items("Hand") do
		if item.slot == (me:GetAttribute("Slot") or 0) and item.kind == me:GetAttribute("Holding") and item.kind:sub(1, 4) == "Tool" then
			return { name = item.kind:sub(5), borrowed = false, id = item.id }
		end
	end
	return nil
end

-- Loot with a button of its own, see LootLife. The server says when it is ready, what is left and what a press costs.
local sure = { id = 0, till = 0 } -- a dear one asks once more
local function loot(): (any, LootLife.Use?)
	if State.get("Phase") ~= "Contract" or not me:GetAttribute("LootReady") or me:GetAttribute("Watching") then
		return nil, nil
	end
	for _, item in State.items("Hand") do
		if item.slot == (me:GetAttribute("Slot") or 0) and item.kind == me:GetAttribute("Holding") then
			local row = LootLife.Rows[item.kind]
			return if row and row.use then item else nil, row and row.use
		end
	end
	return nil, nil
end

local function spend(item: any, yaw: number)
	local now = os.clock()
	if (me:GetAttribute("LootReady") or 0) > workspace:GetServerTimeNow() then
		return
	elseif (me:GetAttribute("LootCost") or 0) >= LootLife.Dear and (sure.id ~= item.id or now > sure.till) then
		sure = { id = item.id, till = now + 3 }
		Controller.Draw()
		return
	end
	sure = { id = 0, till = 0 }
	State.ask("UseTool", item.id, yaw)
end

local function camera(tool: Held?): boolean
	return tool ~= nil and tool.borrowed and tool.name == "Camera"
end

local function waits(): number
	return (me:GetAttribute("ToolReady") or 0) - workspace:GetServerTimeNow()
end

local function fire()
	local tool, view = held(), workspace.CurrentCamera
	local thing = loot()
	if not view or not (tool or thing) then
		return
	end
	local look = view.CFrame.LookVector
	if thing then
		spend(thing, math.atan2(look.X, look.Z))
		return
	end
	local yaw, field = math.atan2(look.X, look.Z), nil :: number?
	if camera(tool) then
		if not PhotoController.Raised() then
			PhotoController.Toggle()
			return
		elseif waits() > 0 then
			return
		end
		field = PhotoController.Shutter()
	end
	State.ask("UseTool", tool.id, yaw, field)
end

-- The button on the screen also takes a tool from the belt.
local function press()
	local kit, out = Controller.Kit()
	if kit and not out and not me:GetAttribute("Carrying") and not loot() then
		local slot = me:GetAttribute("KitSlot") or 0
		me:SetAttribute("Slot", slot) -- at once, the server follows
		State.ask("Slot", slot)
	else
		fire()
	end
end

-- Some tools make a hold shorter. Everybody has their own ring, the server counts the same time.
local function shorten()
	local kit = me:GetAttribute("Kit") :: string?
	local row = kit and Tools.List[kit]
	for _, prompt in CollectionService:GetTagged("Task") do
		local full = prompt:GetAttribute("Full")
		if prompt:IsA("ProximityPrompt") and type(full) == "number" then
			local want = full * (if row and row.quick and row.on == prompt:GetAttribute("Work") then row.quick else 1)
			if math.abs(prompt.HoldDuration - want) > 0.01 then
				prompt.HoldDuration = want
			end
		end
	end
end

local function beep()
	local signal = me:GetAttribute("Signal") :: number?
	dial.Visible = signal ~= nil and State.get("Phase") == "Contract"
	if not signal or not dial.Visible then
		return
	end
	needle.Rotation = -70 + 140 * signal
	warm.Text = if signal > 0.85 then "HOT" elseif signal > 0.55 then "WARM" elseif signal > 0 then "COLD" else "NOTHING"
	local every, now = Tools.beep(signal), os.clock()
	if every and now >= beepAt then
		beepAt = now + every
		Sfx.play("DetectorBeep", 0.35, 0.9 + signal * 0.5)
	end
end

-- What the thumb button says. left: how often the tool still works. idle: grey, because a press does nothing now.
local function thumb(words: string, left: number, idle: boolean?)
	useTouch.label.Text, count.Text = words, tostring(left)
	useTouch.label.TextSize = if #words > 6 then 12 else 15
	count.Visible = left > 0
	useTouch.tint(if idle then Kit.IVORY:Lerp(Kit.SLATE, 0.5) else Kit.YELLOW)
end

function Controller.Draw()
	local thing, act = loot()
	local tool = if thing then nil else held()
	local row = tool and Tools.List[tool.name]
	local left = math.ceil(waits())
	local uses = me:GetAttribute("ToolUses") or 0
	local with = Input.PreferredInput
	local pad, mouse = with == Enum.PreferredInput.Gamepad, with == Enum.PreferredInput.KeyboardAndMouse
	local kit, out = Controller.Kit()
	local belt = kit ~= nil and not out and not me:GetAttribute("Carrying") and not me:GetAttribute("Watching") and State.get("Phase") == "Contract"
	local base = use.Parent :: Frame
	local touch = with == Enum.PreferredInput.Touch
	base.Visible = (row ~= nil or belt or thing ~= nil) and not touch
	useTouch.base.Visible = (row ~= nil or belt or thing ~= nil) and touch
	aim.Visible = row ~= nil and (row.source == "Net" or row.source == "Slow" or row.source == "Horn") or act ~= nil and (act.far or act.bowl or act.ahead or act.slick) ~= nil
	aim.Text = if thing then "+" elseif tool and tool.borrowed then "+" else "+\nAIM NET"
	local raised = camera(tool) and PhotoController.Raised()
	for _, extra in { second, third } do
		(extra.Parent :: Frame).Visible = camera(tool) and (raised or extra == second) and not touch
	end
	lowerTouch.base.Visible, zoomTouch.base.Visible = raised and touch, raised and touch
	use.TextSize = 16
	if thing and act then
		local key = if pad then "RT " elseif mouse then "CLICK: " else ""
		local wait, many, cost = math.ceil((me:GetAttribute("LootReady") or 0) - workspace:GetServerTimeNow()), me:GetAttribute("LootUses") or 0, me:GetAttribute("LootCost") or 0
		if wait > 0 then
			use.Text = `Wait {wait}s`
			thumb(`{wait}s`, many, true)
		elseif sure.id == thing.id and os.clock() < sure.till then
			use.Text = `SURE? −{RunText.money(cost)}`
			thumb(`−{RunText.money(cost)}?`, many)
		else
			local more = (if many > 1 then `×{many}  ` else "") .. (if cost > 0 then `−{RunText.money(cost)}` else "")
			use.Text = key .. act.word .. (if more ~= "" then "\n" .. more else "")
			use.TextSize = if mouse and #act.word > 5 then 13 else 16 -- CLICK: takes a good part of the line
			thumb(act.word, many)
		end
	elseif tool and row then
		local key = if pad then "RT " elseif mouse then "CLICK: " else ""
		if tool.name == "Pen" then
			use.Text = key .. "WRITE"
		elseif tool.name == "Cover" then
			use.Text = key .. (if me:GetAttribute("ToolOn") then `OFF {uses}s` elseif uses > 0 then `COVER {uses}s` else "WORN OUT")
		elseif left > 0 and (tool.name ~= "Camera" or raised or not tool.borrowed) then
			use.Text = `Wait {left}s`
		elseif tool.borrowed then
			use.Text = key .. (if raised then "SNAP" else ACTS[tool.name] or "USE") .. (if row.uses > 0 then (if uses > 0 then ` ×{uses}` else " EMPTY") else "")
		else
			use.Text = key .. (if uses > 0 then `USE ×{uses}` else "FLASH")
		end
		if left > 0 and tool.name ~= "Pen" and (tool.name ~= "Camera" or raised or not tool.borrowed) then
			thumb(`{left}s`, uses, true)
		else
			thumb(if raised then "SNAP" elseif tool.name == "Cover" then (if me:GetAttribute("ToolOn") then "OFF" else "COVER") elseif tool.name == "Pen" then "WRITE" else ACTS[tool.name] or "USE", uses, tool.borrowed and row.uses > 0 and uses == 0)
		end
		if camera(tool) then
			second.Text = (if pad then "LT " elseif mouse then "RIGHT: " else "") .. (if raised then "LOWER" else "RAISE")
			third.Text = (if pad then "R3 " elseif mouse then "WHEEL: " else "") .. "ZOOM"
		end
	elseif belt then
		thumb("TAKE", 0)
		use.Text = if mouse then `KEY {Keys.name("KeySlot" .. (me:GetAttribute("KitSlot") or 1))}: TOOL` elseif pad then "RB: TOOL" else "TAKE TOOL"
	end
	shorten()
	beep()
end

local function buildDial(gui: ScreenGui)
	dial = Ui.make("Frame", { Name = "Detector", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.55, 0), Size = UDim2.fromOffset(116, 78), Visible = false, ClipsDescendants = true }, gui)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 14) }, dial)
	Hardware.glass(dial)
	for i, colour in { Kit.BLUE, Kit.YELLOW, Kit.MINT } do
		Kit.box(dial, 10 + (i - 1) * 33, 8, 30, 6, colour, 3)
	end
	needle = Ui.make("Frame", { Name = "Needle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(58, 56), Size = UDim2.fromOffset(4, 72), BackgroundTransparency = 1, Rotation = -70 }, dial) -- turns around its middle, and only the upper half is there
	Kit.box(needle, 0, 0, 4, 36, Kit.RED, 2)
	warm = Kit.text(dial, "", 0, 56, 116, 20, 15, Kit.IVORY, Enum.TextXAlignment.Center)
	warm.ZIndex = 3
end

-- What everybody sees of a tool out of a cabinet. far: how far away it met somebody, nil when it did not.
local function fly(from: Vector3, way: Vector3, far: number?)
	local long = far or 22
	local wall = workspace:Raycast(from, way * long)
	if wall and wall.Instance.CanCollide and not far then
		long = math.max(1, wall.Distance - 1)
	end
	local cast = Pieces.make("ToolNetCast", Vector3.new(4, 0.5, 4), Color3.fromHex("65F5BE"))
	local net = Instance.new("Model")
	cast.Parent, net.PrimaryPart, net.Parent = net, cast, workspace.CurrentCamera
	local seconds, start = math.max(0.12, long / 75), os.clock()
	while true do
		local t = math.min((os.clock() - start) / seconds, 1)
		net:ScaleTo(0.25 + 0.75 * t)
		net:PivotTo(CFrame.new(from + way * (2 + (long - 2) * t) + Vector3.yAxis * math.sin(t * math.pi) * 1.5) * CFrame.Angles(0, t * 9, 0))
		if t >= 1 then
			break
		end
		RunService.PreRender:Wait()
	end
	if not far then -- it drops to the floor and is gone. On whoever it caught the server lays one.
		for i = 1, 12 do
			net:PivotTo(net:GetPivot() - Vector3.yAxis * 0.22)
			RunService.PreRender:Wait()
		end
	end
	net:Destroy()
end

SHOWS.Jam = fly
SHOWS.Glove = function(from: Vector3, way: Vector3, far: number?)
	Fx.Punch(from + way * (far or 5), far ~= nil)
	if far then
		Sfx.at(from + way * far, "GateBonk", 0.7, 60, 1.25)
	end
end
SHOWS.Crackers = function(from: Vector3, way: Vector3)
	Fx.Confetti(from + way * 2, (way + Vector3.yAxis * 0.35).Unit)
end
SHOWS.Flash = function(from: Vector3, way: Vector3)
	Fx.Sparkle(from + way * 3)
end

-- Everybody nearby hears what somebody does with theirs.
local function listen(player: Player)
	player:GetAttributeChangedSignal("ToolUsed"):Connect(function()
		local text = player:GetAttribute("ToolUsed")
		local name = type(text) == "string" and text:match("^%a+") or ""
		local root = player.Character and player.Character.PrimaryPart
		if not root then
			return
		end
		local sound = SOUNDS[name]
		if sound then
			Sfx.at(root.Position, sound[1], sound[2], sound[3], sound[4])
		end
		if player == me then
			HandsController.Jab(JABS[name] or 0)
		end
		local range, yaw = (text :: string):match("^%a+ %d+ (%-?%d+) (%-?%d+)")
		local show = SHOWS[name]
		if show and range and yaw then
			local turn, far = (tonumber(yaw) :: number) / 100, tonumber(range) :: number
			show(root.Position + Vector3.yAxis * 0.6, Vector3.new(math.sin(turn), 0, math.cos(turn)), if far >= 0 then far else nil)
		end
	end)
end

function Controller.Attach(gui: ScreenGui)
	local function key(words: string, y: number, act: () -> ()): TextButton
		local button = Hardware.key(gui, words, 0, 0, 124, 52, 16, act)
		local base = button.Parent :: Frame
		base.AnchorPoint, base.Position, base.Visible = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.55, y), false
		return button
	end
	use = key("USE", 0, press)
	second, third = key("RAISE", -60, PhotoController.Toggle), key("ZOOM", -120, function()
		PhotoController.Zoom()
	end)
	useTouch = Hardware.round(gui, "Use", "Use", Thumbs.SIZE, press)
	lowerTouch = Hardware.round(gui, "Lower", "Down", Thumbs.SIZE, PhotoController.Toggle)
	zoomTouch = Hardware.round(gui, "Zoom", "Lens", Thumbs.SIZE, function()
		PhotoController.Zoom()
	end)
	for spot, push in { Use = useTouch, Drop = lowerTouch, Sneak = zoomTouch } do
		push.base.Visible = false
		Thumbs.place(gui, push.base, spot)
	end
	count = Kit.text(useTouch.base, "", 0, 0, 28, 28, 16, Kit.IVORY, Enum.TextXAlignment.Center)
	count.Name, count.AnchorPoint, count.Position, count.BackgroundColor3, count.BackgroundTransparency, count.ZIndex = "Count", Vector2.new(0.5, 0.5), UDim2.fromScale(0.86, 0.14), Hardware.INK, 0, 8
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, count)
	aim = Kit.text(gui, "+\nAIM NET", 0, 0, 92, 48, 18, Kit.IVORY, Enum.TextXAlignment.Center)
	aim.AnchorPoint, aim.Position = Vector2.new(0.5, 0.25), UDim2.fromScale(0.5, 0.5)
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = Kit.CHARCOAL, 2, aim
	buildDial(gui)
	Controller.Draw()
	task.spawn(function()
		while gui.Parent do
			Controller.Draw()
			task.wait(0.1)
		end
	end)
	Input.InputBegan:Connect(function(input, processed)
		if processed or me:GetAttribute("SettingsOpen") or me:GetAttribute("GearHeld") then -- the same buttons choose an item while L2 is held
			return
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Keys.code("PadTool") then
			fire()
		elseif camera(held()) and (input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Keys.code("PadAim")) then
			PhotoController.Toggle()
		elseif input.KeyCode == Keys.code("PadZoom") then
			PhotoController.Zoom()
		end
	end)
	Input.InputChanged:Connect(function(input, processed)
		if not processed and input.UserInputType == Enum.UserInputType.MouseWheel then
			PhotoController.Zoom(if input.Position.Z > 0 then 1 else -1)
		end
	end)
	ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt, player)
		local kit = me:GetAttribute("Kit") :: string?
		if player == me and kit and WORK[kit] and Tools.List[kit].on == prompt:GetAttribute("Work") then
			Sfx.play(WORK[kit], 0.6)
		end
	end)
	State.Notice.OnClientEvent:Connect(function(reason: string)
		if reason == "TaskStep" and me:GetAttribute("Kit") == "Basket" then
			Sfx.play("BasketDrop", 0.5)
		end
	end)
	Players.PlayerAdded:Connect(listen)
	for _, player in Players:GetPlayers() do
		listen(player)
	end
end
return Controller
