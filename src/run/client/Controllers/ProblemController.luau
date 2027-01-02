--!strict
-- What a contract's problems do to this screen and to your own legs: water on the floor, gusts, mirrored controls, music that stops, and
-- the sign that says what is coming. The moments come from Problems, the same for everybody. ProblemService does what has to be fair.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Ailments = require(Client:WaitForChild("Ailments"))
local Bonds = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Bonds"))
local Candles = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Candles"))
local Fx = require(Client:WaitForChild("Fx"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Problems = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Problems"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local State = require(Client:WaitForChild("State"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local StormController = require(script.Parent:WaitForChild("StormController"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local ProblemController = {}

local FLAT = Vector3.new(1, 0, 1)
local WAVES = { "Backwards", "Wind", "Freeze", "Swap", "Earthquake", "Dance", "Lag", "TrafficLight", "Loudspeaker", "Quiz" }
local CUES = { Loudspeaker = { "Warn", "CallBell" }, Quiz = { "Warn", "OfferChime" }, Backwards = { "Warn", "ProblemFlip" }, Wind = { "Warn", "ProblemGust" }, Freeze = { "On", "ProblemWhistle" }, Swap = { "On", "ProblemSwap" }, Earthquake = { "Warn", "SurpriseRumble" }, Dance = { "On", "ProblemMusic" }, Lag = { "Warn", "ProblemSwap" }, TrafficLight = { "On", "ProblemWhistle" } } :: { [string]: { string } }
local DEEP = 1.7 -- how high the water stands

local player = Players.LocalPlayer
local controls: any
local sign: Frame, words: TextLabel, bar: Frame
local steps: { [string]: string } = {}
local music: AudioPlayer?
local water: BasePart?
local streaks: ParticleEmitter?
local splash, yawnAt = Vector3.zero, 0

local function map(): Instance?
	return workspace:FindFirstChild("ContractMap")
end

local function body(): (BasePart?, Humanoid?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return root, if humanoid and humanoid.Health > 0 then humanoid else nil
end

local function aboard(at: Vector3): boolean
	local capsule: any = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	if not floor then
		return false
	end
	local spot = floor.CFrame:PointToObjectSpace(at)
	return math.abs(spot.X) < floor.Size.X / 2 and math.abs(spot.Z) < floor.Size.Z / 2
end

-- What a problem on this map is doing right now. Nil when the map does not have it.
local function wave(folder: Instance, id: string): Problems.Now?
	local open = folder:GetAttribute("OpenAt") :: number?
	if not folder:GetAttribute(id) or not open or State.get("Phase") ~= "Contract" then
		return nil
	end
	return Problems.wave(id, folder:GetAttribute("Seed") :: number, workspace:GetServerTimeNow() - open)
end

-- What the thumbs or keys ask for, as a direction in the world.
local function wish(humanoid: Humanoid): Vector3
	if not controls then
		local scripts = player:FindFirstChild("PlayerScripts")
		local module = scripts and scripts:FindFirstChild("PlayerModule")
		if module then
			local ok, found = pcall(function()
				return (require :: any)(module):GetControls()
			end)
			controls = if ok then found else nil
		end
	end
	if not controls then
		return humanoid.MoveDirection
	end
	local move = controls:GetMoveVector() :: Vector3
	local _, turn = workspace.CurrentCamera.CFrame:ToOrientation()
	local way = CFrame.Angles(0, turn, 0):VectorToWorldSpace(move) * FLAT
	return if way.Magnitude > 1 then way.Unit else way
end

local function blow(folder: Instance, now: Problems.Now): Vector3
	local turn = Problems.gust(folder:GetAttribute("Seed") :: number, now.index)
	return Vector3.new(math.sin(turn), 0, math.cos(turn))
end

local function sheltered(root: BasePart, way: Vector3): boolean
	local rules = RaycastParams.new()
	rules.FilterDescendantsInstances, rules.FilterType, rules.RespectCanCollide = { player.Character :: Instance }, Enum.RaycastFilterType.Exclude, true
	return workspace:Raycast(root.Position, -way * Problems.Shelter, rules) ~= nil
end

-- Where the ribbon of this player goes: to a friend, or to where they put something down.
local function anchor(who: Player): Vector3?
	local partner = who:GetAttribute("Ribbon") :: number?
	if partner then
		local other = Players:GetPlayerByUserId(partner)
		local root = other and other.Character and other.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		return if root then root.Position else nil
	end
	return who:GetAttribute("RibbonAt") :: Vector3?
end

-- Ribbons for everybody who is tied, and a sign over whoever is it. Only made and destroyed when that changes.
local ribbons: { [Player]: BasePart } = {}
local signs: { [Player]: BillboardGui } = {}
local function bonds()
	for _, who in Players:GetPlayers() do
		local root = who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local to = if root then anchor(who) else nil
		local ribbon = ribbons[who]
		if root and to and (to - root.Position).Magnitude > 1 then
			if not ribbon then
				local part = Instance.new("Part")
				part.Name, part.Color, part.Material = "Ribbon", Color3.fromHex("FF6FA5"), Enum.Material.Neon
				part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
				part.Parent, ribbons[who], ribbon = workspace, part, part
			end
			local gap = (to - root.Position).Magnitude
			ribbon.Size = Vector3.new(0.18, if Bonds.pull(gap) > 0 then 0.18 else 0.5, gap)
			ribbon.CFrame = CFrame.lookAt((root.Position + to) / 2, to)
		elseif ribbon then
			ribbon:Destroy()
			ribbons[who] = nil
		end
		local sign = signs[who]
		if who:GetAttribute("It") and root then
			if not sign or sign.Parent ~= root then
				if sign then
					sign:Destroy()
				end
				Sfx.at(root.Position, "TagYou", 0.8, 60)
				local gui = Instance.new("BillboardGui")
				gui.Name, gui.Size, gui.StudsOffset, gui.LightInfluence = "ItSign", UDim2.fromScale(3, 1.4), Vector3.new(0, 4.6, 0), 0
				local label = Instance.new("TextLabel")
				label.Size, label.TextScaled, label.Text = UDim2.fromScale(1, 1), true, "IT!"
				label.BackgroundColor3, label.TextColor3, label.FontFace = Kit.YELLOW, Hardware.INK, Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
				Sticker.plain(label, Sticker.SUN)
				label.Parent, gui.Parent, signs[who] = gui, root, gui
			end
		elseif sign then
			sign:Destroy()
			signs[who] = nil
		end
	end
	for _, list in { ribbons :: any, signs :: any } do
		for who, thing in list do
			if not who.Parent then
				thing:Destroy()
				list[who] = nil
			end
		end
	end
end

-- A candle on every head. It is only made and destroyed when that changes, and it remembers who was lit for the song.
local candles: { [Player]: Model } = {}
local burning: { [Player]: boolean } = {}
local function candleFor(head: BasePart, lit: boolean): Model
	local model = Instance.new("Model")
	model.Name = "BirthdayCandle"
	local function piece(size: Vector3, high: number, color: string, material: Enum.Material): Part
		local part = Instance.new("Part")
		part.Size, part.Color, part.Material = size, Color3.fromHex(color), material
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = false, false, false, false, false, true
		part.CFrame = head.CFrame * CFrame.new(0, head.Size.Y / 2 + high, 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = head, part, part
		part.Parent = model
		return part
	end
	-- The hat: a hoop over the ears with a candle on top. Its flame is a part of its own.
	-- It goes around the hair as well, within reason, so that the candle always stands on top.
	local wide, top = head.Size.X, head.Size.Y / 2
	for _, worn in (head.Parent :: Instance):GetChildren() do
		local handle = worn:IsA("Accessory") and worn:FindFirstChild("Handle") :: BasePart?
		local hangs = handle and handle:FindFirstChild("HairAttachment")
		if handle and hangs then
			local at = head.CFrame:ToObjectSpace(handle.CFrame)
			wide = math.max(wide, math.min(handle.Size.X * 0.92, head.Size.X * 1.7))
			top = math.max(top, math.min(at.Y + handle.Size.Y / 2, head.Size.Y * 1.05))
		end
	end
	local hat = Props.make("BirthdayHat", math.clamp(wide / 1.62, 0.5, 3), Color3.fromHex("FF6FA5"))
	local flame: BasePart?
	if #hat.pieces > 1 then
		Props.put(hat, head.CFrame * CFrame.new(0, top - 1.62 * hat.scale, 0) * CFrame.Angles(0, math.pi, 0))
		for _, one in hat.pieces do
			local part = one.part
			local glows = string.find((part:GetAttribute("Surface") or "") :: string, "^Glow") ~= nil
			if glows and not lit then
				part:Destroy()
				continue
			end
			part.Anchored, part.Massless = false, true
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = head, part, part
			part.Parent = model
			flame = if glows then part else flame
		end
	else -- stand-in when the models are not in the place
		Props.drop(hat)
		piece(Vector3.new(0.25, 0.9, 0.25), 0.45, "FF6FA5", Enum.Material.SmoothPlastic)
		flame = if lit then piece(Vector3.new(0.2, 0.4, 0.2), 1.15, "FFC933", Enum.Material.Neon) else nil
	end
	if flame then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFC933"), 7, 0.7, false, flame
	end
	model.Parent = head.Parent
	return model
end

local function birthday()
	for _, who in Players:GetPlayers() do
		local head = who.Character and who.Character:FindFirstChild("Head") :: BasePart?
		local lit = who:GetAttribute("Candle") :: boolean?
		local old = candles[who]
		if old and (lit == nil or not head or old.Parent ~= head.Parent or burning[who] ~= lit) then
			old:Destroy()
			candles[who], old = nil, nil
		end
		if head and lit ~= nil and not old then
			if burning[who] and not lit then
				Sfx.at(head.Position, "CallBell", 0.9, 130, 1.4) -- everybody gets to hear it
			end
			candles[who] = candleFor(head, lit)
		end
		burning[who] = lit
	end
	for who, model in candles do
		if not who.Parent then
			model:Destroy()
			candles[who], burning[who] = nil, nil
		end
	end
end

-- The old music boxes that blow the bubbles. The server says where they stand.
local horns: { Props.Prop } = {}
local hornsOf: Instance?, hornsAt: string?
local function boxes(folder: Instance?)
	local places = folder and folder:GetAttribute("BubbleHorns") :: string?
	if hornsOf == folder and hornsAt == places then
		return
	end
	for _, horn in horns do
		Props.drop(horn)
	end
	table.clear(horns)
	hornsOf, hornsAt = folder, places
	for _, words in if places then string.split(places, ";") else {} do
		local at = string.split(words, ",")
		local x, y, z = tonumber(at[1]), tonumber(at[2]), tonumber(at[3])
		if x and y and z then
			local horn = Props.make("BubbleHorn", 1, Color3.fromHex("8CC7A6"))
			Props.put(horn, CFrame.new(x, y, z) * CFrame.Angles(0, x + z, 0))
			table.insert(horns, horn)
		end
	end
end

-- A bubble carries you: up to where it says, along with the wind, and softly down again once it has burst.
local soft = 0
local function float()
	local root, humanoid = body()
	if not root or not humanoid then
		return
	end
	local high = player:GetAttribute("BubbleHigh") :: number?
	if player:GetAttribute("Bubble") and high then
		local way = (player:GetAttribute("BubbleWay") or Vector3.zero) :: Vector3
		root.AssemblyLinearVelocity = Vector3.new(way.X, math.clamp((high - root.Position.Y) * 3, -6, 10), way.Z)
		soft = os.clock() + 4
	elseif os.clock() < soft then
		local speed = root.AssemblyLinearVelocity
		if speed.Y < -14 then
			root.AssemblyLinearVelocity = Vector3.new(speed.X, -14, speed.Z)
		end
		if humanoid.FloorMaterial ~= Enum.Material.Air then
			soft = 0
		end
	end
end

-- Backwards legs become normal at the door of the capsule. Whoever walks through keeps the legs they came with until they let go or turn
-- the stick: otherwise the key that took them in takes them straight out again, and nobody gets past the door.
local stride = { inside = false, flipped = false, way = nil :: Vector3? }
local function backwards(inside: boolean, on: boolean, want: Vector3): boolean
	local flipped = on and not inside
	local way = if want.Magnitude > 0.1 then workspace.CurrentCamera.CFrame:VectorToObjectSpace(want).Unit else nil
	if inside ~= stride.inside and on and way then
		stride.way = way -- over the sill in the middle of a step
	elseif not on or not way or (stride.way and stride.way:Dot(way) < 0.6) then
		stride.way = nil
	end
	stride.inside = inside
	if not stride.way then
		stride.flipped = flipped
	end
	return stride.flipped
end

-- Runs right after the controls, in the same way as SlipController.
local function legs()
	local folder = map()
	local root, humanoid = body()
	if not folder or not root or not humanoid or humanoid.Sit then
		return
	end
	local flip, inside = wave(folder, "Backwards"), aboard(root.Position)
	local turned = backwards(inside, flip ~= nil and flip.step == "On", wish(humanoid))
	if inside then
		if turned then
			humanoid:Move(-wish(humanoid), false)
		end
		return
	end
	local wind = wave(folder, "Wind")
	local move: Vector3? = nil
	if flip and flip.step == "On" then
		move = if turned then -wish(humanoid) else nil
	elseif wind and wind.step == "On" then
		local way = blow(folder, wind)
		if not sheltered(root, way) then
			move = wish(humanoid) + way * Problems.Gust
		end
	end
	if player:GetAttribute("HeadSize") then -- a big head does not pass a narrow door upright
		move = Ailments.walk(root, move or wish(humanoid)) or move
	end
	local drawn = StormController.Pull(root, humanoid.WalkSpeed)
	if drawn then
		move = (move or wish(humanoid)) + drawn
	end
	local tied = anchor(player)
	if tied then
		local way = (tied - root.Position) * FLAT
		local strong = Bonds.pull(way.Magnitude)
		if strong > 0 then
			move = (move or wish(humanoid)) + way.Unit * strong
		end
	end
	if player:GetAttribute("Laced") then -- shoes tied together: hops are all there is
		local want = move or wish(humanoid)
		if want.Magnitude > 0.1 and humanoid.FloorMaterial ~= Enum.Material.Air then
			humanoid.Jump = true
			move = Vector3.zero
		else
			move = want * 0.7
		end
	end
	if move then
		humanoid:Move(move, false)
	end
end

local storey = 0 -- how high the floor is that the water stands on now
-- A sheet of water over the whole floor. It starts at the doors and rises when they open.
local function flood(folder: Instance?, dt: number)
	if not folder or not folder:GetAttribute("Flood") then
		if water then
			water:Destroy()
			water = nil
		end
		return
	end
	local door = folder:GetAttribute("Turn") :: CFrame?
	if not door then
		return
	end
	local sheet = water
	if not sheet then
		local new = Instance.new("Part")
		new.Name, new.Size, new.Color, new.Material, new.Transparency = "Flood", Vector3.new(420, 0.1, 420), Color3.fromHex("3E9FB0"), Enum.Material.SmoothPlastic, 0.45
		new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
		new.CFrame, new.Parent = door * CFrame.new(0, -0.4, 212), workspace
		water, sheet, storey = new, new, 0
	end
	local high = if folder:GetAttribute("OpenAt") then DEEP else 0.3
	local mine = 0 -- in a building with more floors the water stands on the one you are on
	local bases, body = folder:GetAttribute("Bases") :: string?, player.Character and player.Character.PrimaryPart
	if bases and body then
		local feet, best = body.Position.Y - door.Y - 2.5, nil :: number?
		for _, number in string.split(bases, " ") do
			local high = tonumber(number) or 0
			if feet > high - 1 and (not best or high > best) then
				best = high
			end
		end
		mine = best or 0
	end
	if mine ~= storey then -- on another floor it stands as high as here
		(sheet :: BasePart).CFrame += Vector3.yAxis * (mine - storey)
		storey = mine
	end
	local now = (sheet :: BasePart).Position.Y - door.Y - mine
	local t = os.clock();
	(sheet :: BasePart).CFrame = door * CFrame.new(0, mine + now + (high + math.sin(t * 0.9) * 0.07 - now) * (1 - math.exp(-0.8 * dt)), 212)
	for _, other in Players:GetPlayers() do -- everybody splashes, but only close ones are worth a sound
		local character = other.Character
		local root = character and character.PrimaryPart
		if root and other == player and not aboard(root.Position) and (root.Position - splash).Magnitude > (if player:GetAttribute("Gait") == "Sneak" then 9 else 5.5) then
			splash = root.Position
			local quiet = player:GetAttribute("Gait") == "Sneak"
			Sfx.at(root.Position - Vector3.yAxis * 2, "ProblemSplash", if quiet then 0.12 else 0.55, 60, 0.9 + math.random() * 0.25)
			if not quiet then
				Fx.Splash(Vector3.new(root.Position.X, door.Y + mine + now, root.Position.Z))
			end
		end
	end
end

-- Lines of dust that show which way it blows.
local function gust(folder: Instance?)
	local now = if folder then wave(folder, "Wind") else nil
	local on = now ~= nil and now.step ~= "Calm"
	if not on then
		if streaks then
			(streaks.Parent :: Instance):Destroy()
			streaks = nil
		end
		return
	end
	local way = blow(folder :: Instance, now :: Problems.Now)
	local lines = streaks
	if not lines then
		local box = Instance.new("Part")
		box.Name, box.Size, box.Transparency = "Gust", Vector3.new(46, 14, 6), 1
		box.Anchored, box.CanCollide, box.CanTouch, box.CanQuery, box.CastShadow = true, false, false, false, false
		lines = Fx.Wind(box)
		box.Parent = workspace
		streaks = lines
	end
	local eye = workspace.CurrentCamera.CFrame.Position;
	((lines :: ParticleEmitter).Parent :: BasePart).CFrame = CFrame.lookAlong(eye - way * 22, way)
	local strong = if (now :: Problems.Now).step == "On" then 1 else 0.3;
	(lines :: ParticleEmitter).Rate = 90 * strong * Obey.look().particles * (if Ui.calm() then 0.4 else 1)
end

local function tune(folder: Instance?)
	local now = if folder then wave(folder, "Freeze") else nil
	local plays = now ~= nil and now.step ~= "On"
	if plays and not music then
		local new = Sfx.make("ProblemMusic", 0.32 * math.max(Sfx.share("Music"), 0.4), "Music") -- it must be heard to freeze in time
		new.Looping = true
		new:Play()
		music = new
	elseif not plays and music then
		music:Destroy()
		music = nil
	end
	if music and now then -- it gets tired just before it stops
		music.PlaybackSpeed = if now.step == "Warn" then 0.6 + 0.4 * math.clamp(now.left / 1.6, 0, 1) else 1
	end
end

local function show(folder: Instance?)
	local inTomb = Players.LocalPlayer:GetAttribute("Sheltered") == true -- nothing of this happens in there
	local text, color, share = nil, Kit.YELLOW, 1
	for _, id in WAVES do
		local now = if folder and not inTomb then wave(folder, id) else nil
		local step = if now then now.step else "Calm"
		if steps[id] ~= step then
			steps[id] = step
			if CUES[id][1] == step then
				Sfx.play(CUES[id][2], 0.7)
			end
		end
		if now and step ~= "Calm" then
			local whole = (Problems.Kinds[id].wave :: any)[if step == "Warn" then "warn" else "lasts"]
			text, color, share = RunText.Signals[id][step], if step == "Warn" then Kit.YELLOW else Kit.RED, math.clamp(now.left / whole, 0, 1)
		end
	end
	local ailing, left = Ailments.draw(if inTomb then nil else folder)
	if ailing and not text then
		text, color, share = ailing, Kit.YELLOW, left
	end
	local root = body()
	local wax = player:GetAttribute("Wax") :: number?
	if not text then -- the quieter things, when nothing louder is going on
		if player:GetAttribute("Laced") then
			text, color = "SHOES TIED: HOP", Kit.YELLOW
		elseif player:GetAttribute("Bubble") then
			text, color = "JUMP TO POP", Kit.YELLOW
		elseif player:GetAttribute("SnowPace") then
			text, color = "DEEP SNOW. FIND A PATH.", Kit.YELLOW
		elseif player:GetAttribute("Candle") == false then
			text, color, share = "CANDLE OUT", Kit.RED, 0
		elseif player:GetAttribute("Candle") and wax and wax <= 20 then
			text, color, share = "CANDLE LOW", Kit.YELLOW, math.clamp(wax / Candles.Birthday.wax, 0, 1)
		end
	end
	sign.Visible = text ~= nil and root ~= nil and not inTomb
	if text then
		words.Text, bar.Size, bar.BackgroundColor3 = text, UDim2.new(share, -16, 0, 7), color
		words.TextColor3 = if color == Kit.RED then Kit.WHITE else Kit.YELLOW
	end
end

-- The floor shakes, whoever fell sits on it, and everybody dances. The server has decided all of it, these screens only show it.
local lamp: SpotLight?
local function party(folder: Instance?)
	local clock = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	local quake = folder and wave(folder, "Earthquake")
	if quake and quake.step ~= "Calm" and not Ui.calm() and camera then
		local by = if quake.step == "On" then 0.35 else 0.1
		camera.CFrame *= CFrame.new((math.random() - 0.5) * by, (math.random() - 0.5) * by, 0)
	end
	for _, who in Players:GetPlayers() do
		local character = who.Character
		if not character then
			continue
		end
		if ((who:GetAttribute("Fallen") or 0) :: number) > clock then
			Poses.apply(character, Poses.Ball, 0.8)
		elseif ((who:GetAttribute("Dancing") or 0) :: number) > clock then
			Poses.apply(character, Poses.Hero, 0.5 + 0.5 * math.sin(clock * 7), Poses.Surf)
		end
		local head = character:FindFirstChild("Head") :: BasePart?
		local shine = head and head:FindFirstChild("Spotlight") :: SpotLight?
		local lit = ((who:GetAttribute("Spotlit") or 0) :: number) > clock
		if head and lit and not shine then
			local new = Instance.new("SpotLight")
			new.Name, new.Face, new.Range, new.Angle, new.Brightness, new.Parent = "Spotlight", Enum.NormalId.Top, 16, 60, 3, head
		elseif shine and not lit then
			shine:Destroy()
		end
	end
end

-- The picture stutters: a few bars jump across it. With reduced motion they stand still and are faint.
local bars: ScreenGui?
local function stutter(folder: Instance?)
	local lag = folder and wave(folder, "Lag")
	local on = lag ~= nil and lag.step == "Warn" and not player:GetAttribute("Sheltered")
	if on and not bars then
		local screen = Instance.new("ScreenGui")
		screen.Name, screen.IgnoreGuiInset, screen.DisplayOrder, screen.ResetOnSpawn = "Stutter", true, 4, false
		for i = 1, 6 do
			local strip = Instance.new("Frame")
			strip.Name, strip.BorderSizePixel, strip.BackgroundColor3 = `Bar{i}`, 0, if i % 2 == 0 then Kit.YELLOW else Kit.WHITE
			strip.Size, strip.Position = UDim2.fromScale(1, 0.02), UDim2.fromScale(0, i / 7)
			strip.BackgroundTransparency, strip.Parent = 0.75, screen
		end
		screen.Parent = player:WaitForChild("PlayerGui")
		bars = screen
	elseif not on and bars then
		(bars :: ScreenGui):Destroy()
		bars = nil
	end
	if bars and not Ui.calm() then
		for _, strip in bars:GetChildren() do
			(strip :: Frame).Position = UDim2.fromScale((math.random() - 0.5) * 0.06, math.random())
		end
	end
end

local function draw(dt: number)
	local folder = map()
	bonds()
	birthday()
	stutter(folder)
	boxes(folder)
	party(folder)
	show(folder)
	flood(folder, dt)
	gust(folder)
	tune(folder)
	if folder and folder:GetAttribute("Sleepy") and folder:GetAttribute("OpenAt") and os.clock() > yawnAt then
		local root = body()
		if yawnAt > 0 and root then
			Sfx.at(root.Position, "ProblemYawn", 0.5, 50, 0.9 + math.random() * 0.3)
		end
		yawnAt = os.clock() + 18 + math.random() * 25
	end
end

function ProblemController.Start()
	local gui = Kit.gui("RunProblem", 6)
	sign = Ui.make("Frame", { Name = "Sign", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(360, 64), BackgroundTransparency = 1, Visible = false }, gui)
	local edge = Kit.box(sign, 0, 0, 360, 62, Kit.YELLOW, 10)
	Hardware.hazard(edge, 15)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, edge)
	local plate = Kit.box(sign, 8, 8, 344, 46, Kit.WELL, 6)
	words = Kit.text(plate, "", 0, 2, 344, 30, 25, Kit.YELLOW, Enum.TextXAlignment.Center)
	bar = Kit.box(plate, 8, 34, 328, 7, Kit.YELLOW, 4)
	Kit.fit(gui, sign)
	local scale = sign:FindFirstChildOfClass("UIScale") :: UIScale
	local function below() -- the clock, the compass and a message
		sign.Position = UDim2.new(0.5, 0, 0, 8 + 190 * scale.Scale)
	end
	scale:GetPropertyChangedSignal("Scale"):Connect(below)
	below()
	RunService:BindToRenderStep("Problem", Enum.RenderPriority.Input.Value + 4, legs)
	RunService.PreSimulation:Connect(float)
	UserInputService.JumpRequest:Connect(function() -- a jump pops your own bubble, and the server decides
		if player:GetAttribute("Bubble") then
			State.ask("Pop")
		end
	end)
	RunService.PreRender:Connect(draw)
end

return ProblemController
