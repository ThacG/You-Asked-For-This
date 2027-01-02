--!strict
-- How snow, the loudspeaker, the quiz and the meeting look and sound, and the two buttons for them. What they do is decided in BotherService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Run = ReplicatedStorage:WaitForChild("Run")
local Bothers = require(Run:WaitForChild("Bothers"))
local Fx = require(Client:WaitForChild("Fx"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Obey = require(Client:WaitForChild("Obey"))
local Problems = require(Run:WaitForChild("Problems"))
local Props = require(Client:WaitForChild("Props"))
local Quiz = require(Run:WaitForChild("Quiz"))
local RunConfig = require(Run:WaitForChild("RunConfig"))
local RunText = require(Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local SnowCover = require(Client:WaitForChild("SnowCover"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local BotherController = {}

local INK, PAPER, YELLOW, MINT, RED, BLUE = Color3.fromHex("202A3A"), Color3.fromHex("F6F1E4"), Color3.fromHex("FFC93A"), Color3.fromHex("4FD6A0"), Color3.fromHex("E03A30"), Color3.fromHex("3D7BD9")
local WHITE = Color3.fromHex("F4F9FF")
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local CENTER = Enum.TextXAlignment.Center
local me = Players.LocalPlayer

local function part(name: string, size: Vector3, at: CFrame, color: Color3, parent: Instance, shape: Enum.PartType?): Part
	local item = Instance.new("Part")
	item.Name, item.Size, item.CFrame, item.Color, item.Material = name, size, at, color, Enum.Material.SmoothPlastic
	item.Shape = shape or Enum.PartType.Block
	item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
	item.Parent = parent
	return item
end

local function label(on: BasePart, name: string, high: number, size: UDim2): TextLabel
	local board, words, round = Instance.new("BillboardGui"), Instance.new("TextLabel"), Instance.new("UICorner")
	board.Name, board.Size, board.StudsOffsetWorldSpace, board.LightInfluence, board.MaxDistance, board.Adornee = name, size, Vector3.yAxis * high, 0, RunConfig.LabelReach.Speech, on
	words.Name, words.Size, words.TextScaled, words.FontFace, words.BackgroundColor3, words.TextColor3 = "Words", UDim2.fromScale(1, 1), true, FONT, PAPER, INK
	round.CornerRadius, round.Parent = UDim.new(0.25, 0), words
	words.Parent, board.Parent = board, on
	Sticker.bubble(words)
	return words
end

local function root(who: Player): BasePart?
	return who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Everything of one contract, so that nothing stays behind.
local stage: Folder?
local function clear()
	if stage then
		stage:Destroy()
		stage = nil
	end
end

-- Snow ---------------------------------------------------------------------------------------------------------------------------------
local flakes: ParticleEmitter? = nil
local trod = Vector3.zero -- where the last step was heard

local function snow(folder: Instance, on: Instance)
	local body, camera = root(me), workspace.CurrentCamera
	local deep = folder:GetAttribute("SnowDeep")
	if type(deep) ~= "number" or not body or not camera then
		return
	end
	local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if not flakes then
		local box = part("Flakes", Vector3.new(50, 1, 50), CFrame.new(), WHITE, on)
		box.Transparency = 1
		local new = Instance.new("ParticleEmitter")
		new.Texture, new.Color, new.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(if folder:GetAttribute("Ash") then Color3.fromHex("827D83") else WHITE), 0.3
		new.Size, new.Lifetime, new.Speed, new.EmissionDirection = NumberSequence.new(0.34), NumberRange.new(4, 6), NumberRange.new(3, 5), Enum.NormalId.Bottom
		new.SpreadAngle, new.Drag, new.Parent = Vector2.new(25, 25), 0.2, box
		flakes = new
	end
	local lines = flakes :: ParticleEmitter
	lines.Rate = (40 + deep * 12) * Obey.look().particles * (if Ui.calm() then 0.4 else 1);
	(lines.Parent :: BasePart).CFrame = CFrame.new(camera.CFrame.Position + Vector3.yAxis * 9)
	if humanoid then
		local gone = (body.Position - trod) * Vector3.new(1, 0, 1)
		if gone.Magnitude > 4.5 then
			trod = body.Position
			if deep > 0 and SnowCover.lies(folder, body.Position) and gone.Magnitude < 12 and humanoid.FloorMaterial ~= Enum.Material.Air then
				Sfx.play(`doubleg_bossdesk/SnowStep{math.random(4)}`, 0.25 + 0.03 * deep, 0.94 + math.random() * 0.12)
			end
		end
		SnowCover.step(folder, on, body.Position.Y - body.Size.Y / 2 - humanoid.HipHeight, body.Position)
	end
end

-- "x,y,z;x,y,z;number": a ball flies.
local function throw(folder: Instance)
	local list = {}
	for number in string.gmatch(tostring(folder:GetAttribute("Ball") or ""), "%-?[%d%.]+") do
		table.insert(list, tonumber(number) :: number)
	end
	local on = stage
	if #list < 6 or not on then
		return
	end
	local from, to = Vector3.new(list[1], list[2], list[3]), Vector3.new(list[4], list[5], list[6])
	local ball = part("Ball", Vector3.one * 0.9, CFrame.new(from), WHITE, on, Enum.PartType.Ball)
	local real = if Props.has("Snowball") then Props.make("Snowball", 0.8, WHITE) else nil
	if real then
		ball.Transparency = 1
	end
	Sfx.at(from, "ProblemGust", 0.3, 40, 1.8)
	local lasts = math.clamp((to - from).Magnitude / 60, 0.15, 0.8)
	local t = 0
	while t < 1 and ball.Parent do
		t = math.min(1, t + task.wait() / lasts)
		ball.Position = from:Lerp(to, t) + Vector3.yAxis * 2.5 * 4 * t * (1 - t)
		if real then
			Props.put(real, ball.CFrame * CFrame.Angles(-t * 9, 0, 0) * CFrame.new(0, -0.45, 0)) -- it stands on its foot, and turns round its middle
		end
	end
	if real then
		Props.drop(real)
	end
	if ball.Parent then
		ball:Destroy()
		Fx.Step(to, 0.8)
		Sfx.at(to, "SnowballHit", 0.8, 60)
	end
end

-- The loudspeaker ------------------------------------------------------------------------------------------------------------------------
local function horn(mark: BasePart, on: Instance)
	local at = mark.CFrame
	local foot = at * CFrame.new(0, -3.1, 0)
	local ready = Props.has("OfficeHornBell") and Props.stand(mark, "OfficeHornPole", foot) ~= nil
	local real = if ready then Props.make("OfficeHornBell", 1, YELLOW) else nil
	for _, one in if real then real.pieces else {} do
		one.part.Parent = mark
	end
	local bell = if real then nil else part("Bell", Vector3.new(1.6, 2, 2), at * CFrame.new(0, 3.4, 0), YELLOW, mark, Enum.PartType.Cylinder)
	if bell then
		part("Pole", Vector3.new(0.35, 7, 0.35), at * CFrame.new(0, 0.4, 0), INK, mark)
	end
	local words = label(mark, "HornSign", 5.6, UDim2.fromScale(7, 1.6))
	local function update()
		local turned = mark:GetAttribute("Turned") == true
		if real then
			Props.put(real, foot * CFrame.Angles(0, if turned then math.pi * 0.85 else 0, 0))
		elseif bell then
			bell.CFrame = at * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, if turned then math.pi * 0.85 else 0, 0.3)
		end
		words.Text = if turned then "TURNED ROUND" else "LOUDSPEAKER"
		words.BackgroundColor3 = if turned then MINT else PAPER
		if turned then
			Sfx.at(at.Position, "LeverPull", 0.8, 50)
		end
	end
	mark:GetAttributeChangedSignal("Turned"):Connect(update)
	update()
end

local banner: Frame, bannerWords: TextLabel
local bannerTurn = 0
local function announced(line: string, folder: Instance)
	bannerTurn += 1
	local turn = bannerTurn
	bannerWords.Text, banner.Visible = line, true
	Sfx.play("SpeakerChime", 0.6)
	for _, mark in folder:GetChildren() do
		if mark.Name == "Horn" and mark:IsA("BasePart") then
			task.delay(1.8, Sfx.at, mark.Position, "AlienChatter", 0.7, 120, 0.8) -- after the chime
		end
	end
	task.delay(6, function()
		if bannerTurn == turn then
			banner.Visible = false
		end
	end)
end

-- The quiz -------------------------------------------------------------------------------------------------------------------------------
local board: Frame, ask: TextLabel, show: TextLabel, clockBar: Frame
local cards: { { all: Frame, big: TextLabel, small: TextLabel } } = {}
local pads: { Part } = {}
local lastQuestion, lastOver = nil :: string?, nil :: string?

local function card(x: number, arrow: string): { all: Frame, big: TextLabel, small: TextLabel }
	local all = Kit.box(board, x, 92, 168, 78, PAPER, 8)
	Ui.make("UIStroke", { Color = INK, Thickness = 2 }, all)
	local left = arrow == "◀"
	Kit.text(all, arrow, if left then 4 else 132, 20, 32, 36, 30, BLUE, CENTER)
	local big = Kit.text(all, "", if left then 36 else 4, 6, 128, 42, 32, INK, CENTER)
	local small = Kit.text(all, "", if left then 36 else 4, 50, 128, 20, 16, INK, CENTER)
	return { all = all, big = big, small = small }
end

local jingle: AudioPlayer? -- the clock of the question ticks until it is over
local function hush()
	if jingle then
		jingle:Destroy()
		jingle = nil
	end
end

local function quiz(folder: Instance, on: Instance, now: Problems.Now?)
	local at, way = me:GetAttribute("QuizAt") :: Vector3?, me:GetAttribute("QuizWay") :: Vector3?
	local index = folder:GetAttribute("Question") :: number?
	local question = if index then Quiz.List[index] else nil
	local open = now ~= nil and now.step == "On" and question ~= nil and at ~= nil and way ~= nil
	board.Visible = open
	if open and question and at and way and now then
		local key = `{now.index}:{index}`
		local onRight = folder:GetAttribute("QuizRight") == true
		if lastQuestion ~= key then
			lastQuestion = key
			ask.Text, show.Text = question.ask, question.show
			local left, right = if onRight then question.wrong else question.right, if onRight then question.right else question.wrong
			for i, answer in { left, right } do
				cards[i].big.Text, cards[i].small.Text = answer[1], answer[2]
			end
			for _, pad in pads do
				pad:Destroy()
			end
			table.clear(pads)
			for i, side in { -1, 1 } do
				local spot = at + way * side * 4 - Vector3.yAxis * 2.9
				local pad = part("Pad", Vector3.new(0.12, 5, 5), CFrame.new(spot) * CFrame.Angles(0, 0, math.pi / 2), BLUE, on, Enum.PartType.Cylinder)
				pad.Material = Enum.Material.Neon
				label(pad, "PadSign", 5, UDim2.fromScale(5, 1.8)).Text = if i == 1 then `◀ {left[1]}` else `{right[1]} ▶`
				pads[i] = pad
			end
			hush()
			local new = Sfx.make("QuizQuestion", 0.6)
			new:Play()
			jingle = new
		end
		clockBar.Size = UDim2.new(math.clamp(now.left / 8, 0, 1), -16, 0, 7)
		local body = root(me)
		local side = if body then (body.Position - at):Dot(way) else 0
		for i, sign in { -1, 1 } do -- where you stand now
			local mine = side * sign >= Bothers.Quiz.steps
			cards[i].all.BackgroundColor3 = if mine then YELLOW else PAPER
			if pads[i] then
				pads[i].Color = if mine then YELLOW else BLUE
			end
		end
	elseif #pads > 0 then
		hush()
		for _, pad in pads do
			pad:Destroy()
		end
		table.clear(pads)
	end
end

local function over(result: string)
	hush()
	if result:match("^Right") then
		Sfx.play("DoubleGiggle", 0.5)
		Sfx.play("Win", 0.6)
		local body = root(me)
		if body then
			Fx.Confetti(body.Position + Vector3.yAxis * 4, Vector3.yAxis)
		end
	elseif not result:match("^None") then
		Sfx.play("PurchaseDenied", 0.8, 0.7)
	end
end

-- The meeting ----------------------------------------------------------------------------------------------------------------------------
local phone: Frame, phoneTitle: TextLabel, phoneLine: TextLabel
local main: TextButton, second: TextButton
local rang: { [Player]: string } = {}
local boss: AudioPlayer? -- his voice on the line, for as long as the call lasts

local function phones(on: Instance, clock: number)
	for _, who in Players:GetPlayers() do
		local body = root(who)
		local call = who:GetAttribute("Call")
		local buzz = ((who:GetAttribute("Buzz") or 0) :: number) > clock
		local state = if call then tostring(call) elseif buzz then `Buzz{who:GetAttribute("Buzz")}` else ""
		if rang[who] ~= state then
			rang[who] = state
			local old = body and body:FindFirstChild("PhoneSign")
			if old then
				old:Destroy()
			end
			if body and state ~= "" then
				label(body, "PhoneSign", 5, UDim2.fromScale(5, 1.5)).Text = if state == "Talk" then "ON THE PHONE" else "RING RING"
				if state ~= "Talk" then -- louder every time
					local ring = tonumber(state:match("^Ring(%d)")) or 2
					Sfx.at(body.Position, "PhoneRing", 0.4 + 0.15 * ring, Bothers.Call.loud[ring] or 70)
				end
			end
		end
	end
	local call = me:GetAttribute("Call")
	phone.Visible = call ~= nil
	if call ~= "Talk" and boss then
		boss:Destroy()
		boss = nil
	end
	if not call then
		return
	end
	local cue = ((me:GetAttribute("Cue") or 0) :: number) > clock
	local said = (me:GetAttribute("Said") or 0) :: number
	if call == "Talk" then
		phoneTitle.Text = if cue then "SAY MM-HM NOW" else `BOSS  {said}/{Bothers.Call.says}`
		phoneLine.Text = if cue then "..." else RunText.Call[1 + math.floor(clock / 2.5) % #RunText.Call]
		local voice = boss
		if not voice then
			voice = Sfx.make("BossPhone", 0.5)
			voice.Looping = true
			boss = voice
		end
		if voice.IsPlaying == cue then -- he waits for the answer
			if cue then
				voice:Stop()
			else
				voice:Play()
			end
		end
	else
		phoneTitle.Text, phoneLine.Text = "YOUR PHONE RINGS", "Stand still to answer it."
	end
	phoneTitle.TextColor3 = if cue then RED else INK
end

local function press(hangUp: boolean)
	State.ask("Bother", hangUp)
end

-- What the two buttons do now, if anything.
local function buttons()
	local keys = UserInputService.PreferredInput
	local open = State.get("Phase") == "Contract" and not me:GetAttribute("Watching") and not me:GetAttribute("SettingsOpen")
	local talks, ball = me:GetAttribute("Call") ~= nil, me:GetAttribute("Snowball") == true
	local function named(words: string, key: string, pad: string): string
		return words .. (if keys == Enum.PreferredInput.KeyboardAndMouse then ` {key}` elseif keys == Enum.PreferredInput.Gamepad then ` {pad}` else "")
	end
	local a, b = main.Parent :: GuiObject, second.Parent :: GuiObject
	a.Visible = open and (me:GetAttribute("Call") == "Talk" or not talks and ball)
	b.Visible = open and talks
	main.Text = named(if talks then "MM-HM" else "THROW", Keys.name("KeyMain"), Keys.sign("PadMain"))
	second.Text = named("HANG UP", Keys.name("KeyHang"), Keys.sign("PadSide"))
end

local function build()
	local gui = Kit.gui("RunBother", 6)
	board = Kit.plate(gui, 0, 0, 380, 208, BLUE) :: Frame
	board.Name, board.AnchorPoint, board.Visible = "Quiz", Vector2.new(0.5, 0), false
	ask = Kit.text(board, "", 10, 8, 360, 26, 21, WHITE, CENTER)
	show = Kit.text(board, "", 10, 38, 360, 44, 36, YELLOW, CENTER)
	cards = { card(16, "◀"), card(196, "▶") }
	clockBar = Kit.box(board, 8, 182, 364, 7, YELLOW, 4)
	banner = Kit.plate(gui, 0, 0, 460, 62, PAPER) :: Frame
	banner.Name, banner.AnchorPoint, banner.Visible = "Announcement", Vector2.new(0.5, 0), false
	Kit.text(banner, "ATTENTION PLEASE", 10, 4, 440, 16, 13, RED, CENTER)
	bannerWords = Kit.text(banner, "", 10, 22, 440, 28, 19, INK, CENTER)
	bannerWords.TextScaled = true
	Ui.make("UITextSizeConstraint", { MaxTextSize = 19 }, bannerWords)
	phone = Kit.plate(gui, 0, 0, 380, 74, PAPER) :: Frame
	phone.Name, phone.AnchorPoint, phone.Visible = "Phone", Vector2.new(0.5, 0), false
	phoneTitle = Kit.text(phone, "", 10, 6, 360, 28, 23, INK, CENTER)
	phoneLine = Kit.text(phone, "", 10, 38, 360, 22, 16, INK, CENTER)
	main = Kit.button(gui, "THROW", 0, 0, 170, 60, YELLOW, INK, 21, function()
		press(false)
	end)
	second = Kit.button(gui, "HANG UP", 0, 0, 130, 60, Kit.CHARCOAL, Kit.IVORY, 17, function()
		press(true)
	end)
	local a, b = main.Parent :: GuiObject, second.Parent :: GuiObject
	a.Visible, b.Visible = false, false
	for _, item in { board, banner, phone, a, b } do
		Kit.fit(gui, item)
		local scale = item:FindFirstChildOfClass("UIScale") :: UIScale
		local function put()
			if (item == a or item == b) and phone.Visible then -- right under what the phone says, never on it
				item.AnchorPoint = Vector2.new(if item == a then 0 else 1, 0)
				item.Position = UDim2.new(0.5, if item == a then 8 else -8, 0, 8 + (234 + 82) * scale.Scale)
				return
			end
			item.AnchorPoint = if item == a or item == b then Vector2.new(if item == a then 0 else 1, 1) else Vector2.new(0.5, 0)
			item.Position = if item == a then UDim2.new(0.5, 8, 1, -4 - 215 * scale.Scale) elseif item == b then UDim2.new(0.5, -8, 1, -4 - 215 * scale.Scale) else UDim2.new(0.5, 0, 0, 8 + (if item == banner then 246 else 234) * scale.Scale) -- under the clock, a message and the sign
		end
		scale:GetPropertyChangedSignal("Scale"):Connect(put)
		phone:GetPropertyChangedSignal("Visible"):Connect(put)
		put()
	end
	local context = Instance.new("InputContext")
	context.Name = "BotherInput"
	for name, keys in { Main = { "KeyMain", "PadMain" }, Second = { "KeyHang", "PadSide" } } do
		local action = Instance.new("InputAction")
		action.Name, action.Type = name, Enum.InputActionType.Bool
		for _, key in keys do
			Keys.attach(action, key)
		end
		action.Pressed:Connect(function()
			if (if name == "Main" then a else b).Visible then
				press(name == "Second")
			end
		end)
		action.Parent = context
	end
	context.Parent = gui
end

function BotherController.Start()
	build()
	local horns: { [Instance]: boolean } = {}
	local heard: { [string]: any } = {}
	local kind = "" -- which of them go on
	local function wipe()
		if stage then
			clear()
			flakes = nil
			SnowCover.clear()
			table.clear(pads)
			table.clear(rang)
			table.clear(horns)
			table.clear(heard)
			lastQuestion, kind = nil, ""
			banner.Visible, board.Visible, phone.Visible = false, false, false
			hush()
			if boss then
				boss:Destroy()
				boss = nil
			end
			for _, who in Players:GetPlayers() do
				local body = root(who)
				local sign = body and body:FindFirstChild("PhoneSign")
				if sign then
					sign:Destroy()
				end
			end
		end
	end
	RunService.Heartbeat:Connect(function()
		local folder = workspace:FindFirstChild("ContractMap")
		local clock = workspace:GetServerTimeNow()
		buttons()
		if not folder or State.get("Phase") ~= "Contract" or me:GetAttribute("Sheltered") then
			wipe()
			return
		end
		local has = ""
		for _, name in { "Snow", "Loudspeaker", "Quiz", "Meeting" } do
			has ..= if folder:GetAttribute(name) then name else ""
		end
		if kind ~= has then -- the red pen wrote another problem
			wipe()
			kind = has
		end
		if has == "" then
			return
		end
		local on = stage
		local fresh = on == nil
		if not on then
			local new = Instance.new("Folder")
			new.Name, new.Parent = "Bothers", workspace
			stage, on = new, new
		end
		for name, act in { Ball = throw, Announced = announced, QuizOver = over } :: { [string]: any } do
			local value = folder:GetAttribute(name)
			if heard[name] ~= value then
				heard[name] = value
				if value and not fresh then -- a late joiner does not hear what is over
					task.spawn(act, if name == "Ball" then folder else value, folder)
				end
			end
		end
		if folder:GetAttribute("Snow") then
			snow(folder, on :: Folder)
		end
		if folder:GetAttribute("Loudspeaker") then
			for _, mark in folder:GetChildren() do
				if mark.Name == "Horn" and mark:IsA("BasePart") and not horns[mark] then
					horns[mark] = true
					horn(mark, on :: Folder)
				end
			end
		end
		if folder:GetAttribute("Quiz") then
			local open = folder:GetAttribute("OpenAt") :: number?
			quiz(folder, on :: Folder, if open then Problems.wave("Quiz", folder:GetAttribute("Seed") :: number, clock - open) else nil)
		end
		if folder:GetAttribute("Meeting") then
			phones(on :: Folder, clock)
		end
	end)
end

return BotherController
