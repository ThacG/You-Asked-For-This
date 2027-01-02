--!strict
-- The trip into a run, seen after the basic loading screen: 11.4 seconds in seven shots. The doors slam, the screen wakes up, the
-- capsule blasts off the boss's desk, tears a hole into space, drifts, lands at the shop on its moon, and the doors open.
-- Everything is a copy on this player's device, far above the real map. The server neither knows nor waits.
-- frame(t) draws any moment from the time alone. Sounds and puffs of smoke are cues that fire once. Skipping jumps ahead in time.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Sets = require(script.Parent:WaitForChild("Sets")) :: any

local Cinematic = {}
local me = Players.LocalPlayer
local STAGE = CFrame.new(0, 3000, 0)
local DESK, SPACE, MOON = STAGE * CFrame.new(-5000, 0, 0), STAGE * CFrame.new(5000, 0, 0), STAGE * CFrame.new(0, 0, 9000)
local WAKE, LAUNCH, RIFT, DRIFT, LANDING, ARRIVE, LENGTH = 1.2, 2.2, 3.95, 5.9, 7.7, 9.9, 11.4 -- when each shot begins
local FADE = 10.85 -- the light takes over here
local TOUCHDOWN = 9.15
local LIMIT = 45
local IVORY, DARK, YELLOW, MINT = Color3.fromHex("EFE6D2"), Color3.fromHex("20262D"), Color3.fromHex("FFCA38"), Color3.fromHex("65F5BE")
local HEAVY = Font.new("rbxasset://fonts/families/FredokaOne.json")
local SIT = { [Enum.HumanoidRigType.R15] = "rbxassetid://2506281703", [Enum.HumanoidRigType.R6] = "rbxassetid://178130996" }

local function smooth(from: number, to: number, t: number): number
	local x = math.clamp((t - from) / (to - from), 0, 1)
	return x * x * (3 - 2 * x)
end

local function look(from: Vector3, to: Vector3): CFrame
	return CFrame.lookAt(from, to)
end

function Cinematic.ready(): boolean
	local capsule = workspace:FindFirstChild("Capsule")
	local room = capsule and capsule:FindFirstChild("Room")
	return room ~= nil and room:FindFirstChild("Floor") ~= nil and ReplicatedStorage:FindFirstChild("RunState") ~= nil
end

-- Only for the trip out. Someone who rejoins in the middle of a job goes straight to it.
function Cinematic.wanted(): boolean
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local phase = state and state:GetAttribute("Phase")
	local writing = phase == "Write" and (state :: any):GetAttribute("EndsAt") ~= nil -- the others have started without you
	return state ~= nil and state:GetAttribute("Mode") ~= "Quick" and state:GetAttribute("Mode") ~= "Monster" and state:GetAttribute("Mode") ~= "Training" and (phase == nil or phase == "Boarding" or phase == "Write") and not writing and (state :: any):GetAttribute("Depth") == 1
end

local function part(parent: Instance, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): Part
	return Sets.part(parent, size, STAGE * at, color, props)
end

-- One burst of a painted effect. The pictures are baked with Flare, see vfx/CapsuleRun and vfx/CapsuleLaunch.
local function burst(parent: Instance, at: CFrame, art: string, count: number, props: { [string]: any })
	local stand = Sets.part(parent, Vector3.one * 0.2, at, Color3.new(), { Transparency = 1 })
	local item = Instance.new("ParticleEmitter") :: any
	item.Texture, item.Enabled, item.Rate, item.LightInfluence = Sets.Art.of(`{art}.png`), false, 0, 0
	for key, value in props do
		item[key] = value
	end
	item.Parent = stand
	item:Emit(if GuiService.ReducedMotionEnabled then math.ceil(count / 2) else count)
	task.delay(6, stand.Destroy, stand)
end

local function grow(from: number, to: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, from, from * 0.2), NumberSequenceKeypoint.new(1, to, to * 0.25) })
end

local FADING = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) })
-- Steam, filmed in 3D with Flare 2.0 (vfx/CapsuleSteam, and the puff of vfx/Tornado). Its light is part of the film, so it is hardly turned.
local SMOKE = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, FlipbookBlendFrames = true, Transparency = FADING, Rotation = NumberRange.new(-16, 16), Drag = 2.8, EmissionDirection = Enum.NormalId.Front }
local function smoke(more: { [string]: any }): { [string]: any }
	local all = table.clone(SMOKE) :: { [string]: any }
	for key, value in more do
		all[key] = value
	end
	return all
end

-- A ring of steam that rolls away over the ground from the middle. The older steam stands in until the film is uploaded.
local function ring(parent: Instance, middle: CFrame, art: string, ways: number, each: number, out: number, more: { [string]: any })
	for i = 1, ways do
		local turn = CFrame.Angles(0, (i + 0.25 * math.sin(i * 7)) / ways * math.pi * 2, 0)
		local one = smoke(more)
		one.Texture = Sets.Art.either(`{art}.png`, "FxSteam.png")
		burst(parent, middle * turn * CFrame.new(0, 0, -out), art, each, one)
	end
end

-- A copy of the real capsule, without anything that could act on the real game.
local function copyCapsule(set: Instance): (Model, CFrame)
	local real = workspace:FindFirstChild("Capsule") :: Model
	local floor = (real :: any).Room.Floor :: BasePart
	local origin = floor.CFrame * CFrame.new(0, 0.5, 0)
	local copy = real:Clone()
	copy.Name = "FilmCapsule"
	for _, item in copy:GetDescendants() do
		if item:IsA("ProximityPrompt") or item:IsA("JointInstance") or item:IsA("WeldConstraint") or item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery = true, false, false, false
		end
	end
	local pane = copy:FindFirstChild("Window")
	local mist = pane and pane:FindFirstChild("Pane")
	if mist then
		mist:Destroy()
	end
	copy:PivotTo(STAGE * origin:ToObjectSpace(real:GetPivot()))
	copy.Parent = set
	return copy, origin
end

local function copyCrew(set: Instance, origin: CFrame)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if character and humanoid and root and humanoid.SeatPart then
			character.Archivable = true
			local copy = character:Clone()
			for _, item in copy:GetDescendants() do
				if item:IsA("LuaSourceContainer") then
					item:Destroy()
				elseif item:IsA("BasePart") then
					item.CanCollide, item.CanTouch, item.CanQuery, item.LocalTransparencyModifier = false, false, false, 0
				end
			end
			(copy :: any).HumanoidRootPart.Anchored = true
			copy:PivotTo(STAGE * origin:ToObjectSpace(root.CFrame))
			copy.Parent = set
			local body = copy:FindFirstChildOfClass("Humanoid") :: Humanoid
			body.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			local animator = body:FindFirstChildOfClass("Animator") or Instance.new("Animator")
			animator.Parent = body
			local animation = Instance.new("Animation")
			animation.AnimationId = SIT[body.RigType]
			pcall(function()
				local track = (animator :: Animator):LoadAnimation(animation)
				track.Looped = true
				track:Play(0)
			end)
		end
	end
end

type Loose = { part: BasePart, rest: CFrame, drift: Vector3, spin: number }

local function looseItems(set: Instance): { Loose }
	local list: { Loose } = {}
	local random = Random.new(7)
	local function add(size: Vector3, at: Vector3, color: string, props: { [string]: any }?)
		local rest = CFrame.new(at) * CFrame.Angles(0, random:NextNumber(0, 6), 0)
		table.insert(list, {
			part = part(set, size, rest, Color3.fromHex(color), props), rest = rest, spin = random:NextNumber(-2.5, 2.5),
			drift = Vector3.new(random:NextNumber(-1.8, 1.8), random:NextNumber(1, 3.4), random:NextNumber(0.4, 4)), -- never as far as the doors
		})
	end
	add(Vector3.new(1.1, 1.1, 1.1), Vector3.new(-6.6, 4.3, 5.3), "C92F2F") -- the mug that hops
	add(Vector3.new(1.1, 1.1, 1.1), Vector3.new(-2.2, 3.7, -5), "FFCA38")
	add(Vector3.new(1.8, 0.7, 0.6), Vector3.new(0.2, 3.5, -4.9), "398AFF")
	for i = 1, 4 do
		add(Vector3.new(0.18, 0.18, 1.6), Vector3.new(i * 0.6 - 0.6, 3.2, -5.6), ({ "FF9979", "65F5BE", "FFCA38", "C92F2F" })[i])
	end
	for i = 1, 7 do
		add(Vector3.new(1.3, 0.04, 1.7), Vector3.new(i - 4, 3.15 + i * 0.05, -5.7), "FFFAF0")
	end
	return list
end

local function overlay(): (ScreenGui, Frame, TextButton)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.ResetOnSpawn, gui.ScreenInsets = "Cinematic", 900, false, Enum.ScreenInsets.None
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, y in { 0, 1 } do
		local bar = Instance.new("Frame")
		bar.AnchorPoint, bar.Position, bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = Vector2.new(0, y), UDim2.fromScale(0, y), UDim2.fromScale(1, 0.08), Color3.new(), 0
		bar.Parent = gui
	end
	local cover = Instance.new("Frame")
	cover.Name, cover.Size, cover.BackgroundTransparency, cover.BorderSizePixel = "Cover", UDim2.fromScale(1, 1), 1, 0
	cover.Parent = gui
	local skip = Instance.new("TextButton")
	skip.Name, skip.AnchorPoint, skip.Position, skip.Size = "Skip", Vector2.one, UDim2.new(1, -28, 1, -20), UDim2.fromOffset(116, 48)
	skip.BackgroundColor3, skip.TextColor3, skip.Text, skip.TextSize, skip.FontFace, skip.BorderSizePixel = Color3.new(1, 1, 1), DARK, "Skip  »", 20, Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold), 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, 8), skip
	skip.Parent = gui
	return gui, cover, skip
end

-- What the status screen shows as it wakes up: a needle and the place it settles on.
local function wakeScreen(copy: Model): (number) -> ()
	local screen = copy:FindFirstChild("StatusScreen")
	if not screen then
		return function() end
	end
	screen:ClearAllChildren()
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 0
	local function text(y: number, h: number, words: string, color: Color3): TextLabel
		local item = Instance.new("TextLabel")
		item.Position, item.Size, item.BackgroundTransparency = UDim2.fromScale(0.06, y), UDim2.fromScale(0.88, h), 1
		item.Text, item.TextColor3, item.TextScaled, item.FontFace, item.Parent = words, color, true, HEAVY, gui
		return item
	end
	text(0.04, 0.12, "GOING TO", MINT)
	local place = text(0.74, 0.18, "?", YELLOW)
	local needle = Instance.new("Frame")
	needle.AnchorPoint, needle.Position, needle.Size, needle.BackgroundColor3, needle.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.62), UDim2.fromScale(0.04, 0.72), YELLOW, 0
	needle.Parent = gui
	local mask = Instance.new("Frame") -- hides the half below the pivot
	mask.Position, mask.Size, mask.BackgroundColor3, mask.BorderSizePixel, mask.ZIndex = UDim2.fromScale(0, 0.62), UDim2.fromScale(1, 0.38), Color3.fromHex("14202B"), 0, 2
	mask.Parent = gui
	place.ZIndex = 3
	gui.Parent = screen
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local text2 = state and state:GetAttribute("Sheet")
	local known, sheet = pcall(function()
		return game:GetService("HttpService"):JSONDecode(text2 :: string)
	end)
	local target = if known and sheet and sheet.spec then (({ Backrooms = "BACK OFFICE", Station = "SPACE STATION" })[sheet.spec.location] or string.upper(sheet.spec.location)) else "SOMEWHERE"
	local guesses = { "THE MOON", "HEAD OFFICE", "YOUR HOUSE", "NOWHERE" }
	return function(t)
		needle.Rotation = -60 + 95 * smooth(1.25, 1.75, t) + math.sin(t * 40) * 9 * (1 - smooth(1.5, 2, t))
		place.Text = if t >= 1.85 then target else guesses[math.floor(t / 0.2) % #guesses + 1]
	end
end

-- Builds the set behind the loading screen. Returns the function that plays it and comes back when it is over.
function Cinematic.prepare(): () -> ()
	local calm = me:GetAttribute("ReduceShake") or me:GetAttribute("SetCalm") == true or GuiService.ReducedMotionEnabled
	local soft = me:GetAttribute("ReduceFlash") == true
	local set = Instance.new("Folder")
	set.Name = "CinematicSet"
	local copy, origin = copyCapsule(set)
	local items = looseItems(set)
	local wake = wakeScreen(copy)
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local id = state and state:GetAttribute("Capsule") or "Stapler"

	-- What the open doors show for the first half second, and the light at the end.
	local hall = part(set, Vector3.new(150, 75, 1), CFrame.new(0, 14, 62), Color3.fromHex("3B2B5E"))
	local city = Instance.new("Decal")
	city.Texture, city.Face, city.Parent = Sets.Art.of("FilmCity.png"), Enum.NormalId.Front, hall
	local dawn = part(set, Vector3.new(60, 40, 1), CFrame.new(0, 5, 24), Color3.fromHex("8FF0CB"), { Material = Enum.Material.Neon })
	local sunbeam = Instance.new("SurfaceLight")
	sunbeam.Face, sunbeam.Range, sunbeam.Angle, sunbeam.Brightness, sunbeam.Color, sunbeam.Parent = Enum.NormalId.Front, 44, 60, 0, Color3.fromHex("C8FFE9"), dawn

	-- Open space, twice: past the window, and around the capsule.
	local outside = Instance.new("Folder")
	outside.Name, outside.Parent = "Outside", set
	local planet, ball = Sets.picture(outside, "PlanetGiant", STAGE.Position, Vector2.one)
	local cart = Sets.piece(outside, "WindowPieces", "SpaceCart", STAGE)
	local rocks = {}
	for i, kind in { "RockA", "RockB", "RockC", "RockA", "RockC" } do
		rocks[i] = Sets.piece(outside, "WindowPieces", kind, STAGE)
		rocks[i]:ScaleTo(({ 5, 2.5, 1.2, 9, 3.5 })[i])
	end
	local streaks: { Part }, lanes: { Vector3 } = {}, {}
	local random = Random.new(11)
	for i = 1, 46 do
		streaks[i] = Sets.part(outside, Vector3.new(0.14, 0.14, 12), STAGE, Color3.fromHex("D9F6FF"), { Material = Enum.Material.Neon })
		local turn, wide = random:NextNumber(0, 6.28), random:NextNumber(17, 110)
		lanes[i] = Vector3.new(math.cos(turn) * wide, math.sin(turn) * wide * 0.7 + 5, random:NextNumber(0, 400))
	end
	local function fly(base: CFrame, t: number, speed: number) -- stars come out of -Z and never cross the capsule
		for i, star in streaks do
			local z = (lanes[i].Z + t * speed * (0.8 + i % 4 * 0.15)) % 400 - 340
			star.CFrame = base * CFrame.new(lanes[i].X, lanes[i].Y, z)
			star.Transparency = 1 - 0.75 * smooth(-340, -240, z) * (1 - smooth(20, 60, z))
		end
	end

	local desk, moon = Sets.desk(DESK), Sets.moon(MOON)
	desk.Parent, moon.Parent = set, set -- both load while the crew looks at the doors
	local ship = Sets.ship(set, id)
	ship.model:PivotTo(DESK * CFrame.new(0, 2, 0))
	local tearHere, tearThere = Sets.tear(desk, (DESK * CFrame.new(0, 285, 0)).Position, 170), Sets.tear(outside, (SPACE * CFrame.new(0, 8, -190)).Position, 210)
	tearHere(0)
	tearThere(0)

	local doors: { { part: BasePart, side: number, shut: CFrame } } = {}
	for _, item in copy:GetChildren() do
		if item.Name == "Door" and item:IsA("BasePart") then
			local at = STAGE:ToObjectSpace(item.CFrame)
			local side = if at.X < 0 then -1 else 1
			local shut = CFrame.new(side * item.Size.X / 2, at.Y, at.Z) * at.Rotation
			table.insert(doors, { part = item, side = side, shut = shut })
			for _, skin in copy:GetChildren() do -- the detailed model on this half slides with it
				if skin.Name == "CapDoor" and skin:IsA("BasePart") and (STAGE:ToObjectSpace(skin.CFrame).X < 0) == (side < 0) then
					table.insert(doors, { part = skin, side = side, shut = shut * item.CFrame:ToObjectSpace(skin.CFrame) })
				end
			end
		end
	end
	local lamps: { { part: BasePart, light: Light, bright: number, color: Color3 } } = {}
	for _, item in copy:GetDescendants() do
		if item:IsA("Light") and item.Parent and item.Parent:IsA("BasePart") then
			table.insert(lamps, { part = item.Parent, light = item, bright = item.Brightness, color = item.Parent.Color })
		end
	end

	local function setDoors(open: number) -- studs each half has slid
		for _, door in doors do
			door.part.CFrame = STAGE * CFrame.new(door.side * open, 0, 0) * door.shut
		end
	end
	local function setLamps(level: number)
		for _, lamp in lamps do
			lamp.light.Brightness = lamp.bright * level
			lamp.part.Color = lamp.color:Lerp(DARK, 1 - level)
		end
	end
	local function setMood(color: Color3, sun: number?)
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness = color, color, sun or 0
	end
	local WARM, DIM = Color3.fromHex("8C7B62"), Color3.fromHex("4A4D5C")

	local gui, cover, skip = overlay()
	local camera = workspace.CurrentCamera
	local shown = ""

	local function only(name: string) -- what the shot does not need leaves the scene
		if name == shown then
			return
		end
		shown = name
		local early = name == "slam" or name == "wake"
		desk.Parent = if early or name == "launch" then set else nil
		moon.Parent = if early or name == "landing" then set else nil
		ship.model.Parent = if name == "launch" or name == "rift" or name == "landing" then set else nil
		outside.Parent = if name == "rift" or name == "drift" then set else nil
		hall.Transparency, city.Transparency = if early then 0 else 1, if early then 0 else 1
		dawn.Transparency = if name == "arrive" then 0 else 1
		Sets.fire(ship, false)
	end

	local function frame(t: number)
		local shake, roll, fov = 0, 0, 70
		local base, eye = STAGE, CFrame.identity
		cover.BackgroundTransparency = 1
		wake(t)
		-- Loose things rest, float once the capsule is out in space, and drop when it lands. None of them reaches the doors.
		local float = smooth(DRIFT - 0.2, DRIFT + 0.7, t) * (1 - smooth(TOUCHDOWN, TOUCHDOWN + 0.2, t))
		local hop = math.max(0, math.sin(math.clamp((t - 0.5) / 0.35, 0, 1) * math.pi)) * 0.8
		for i, item in items do
			local bob = Vector3.yAxis * math.sin(t * 1.6 + i) * 0.35
			local at = item.rest.Position + (item.drift + bob) * float + Vector3.yAxis * hop * (if i == 1 then 1 else 0.25)
			item.part.CFrame = STAGE * CFrame.new(at) * item.rest.Rotation * CFrame.Angles(item.spin * float * (t - DRIFT) * 0.5, 0, item.spin * float * 0.4)
		end

		if t < WAKE then
			-- 1. The doors slam.
			only("slam")
			setMood(WARM:Lerp(DIM, smooth(0.5, 1.2, t)))
			setLamps(1)
			local shut = math.clamp((t - 0.25) / 0.25, 0, 1)
			setDoors(4.9 * (1 - shut * shut))
			shake = if t > 0.5 then 0.5 * math.exp(-(t - 0.5) * 7) else 0
			eye = look(Vector3.new(2.6, 2.6, -4.2 + t * 0.6), Vector3.new(-1.6, 4.4, 7))
		elseif t < LAUNCH then
			-- 2. The screen makes up its mind.
			only("wake")
			setMood(DIM)
			setDoors(0)
			local dip = if soft then 0.4 * smooth(1.2, 1.4, t) else (if (t > 1.35 and t < 1.48) or (t > 1.74 and t < 1.84) then 0.75 else 0)
			setLamps(1 - dip)
			eye = look(Vector3.new(3.4, 5.4, 1), Vector3.new(5.6, 5.9, -7)):Lerp(look(Vector3.new(5, 5.8, -2), Vector3.new(5.95, 6, -7)), smooth(WAKE, LAUNCH, t))
		elseif t < RIFT then
			-- 3. Off the boss's desk, straight at the ceiling.
			only("launch")
			setMood(Color3.fromHex("7A6A9A"), 1.4)
			Sets.fire(ship, t > 2.45)
			local up = math.max(0, t - 2.75) / 1.1
			local high = 270 * up ^ 2.3
			local rattle = if t > 2.45 and not calm then 0.35 else 0
			ship.model:PivotTo(DESK * CFrame.new(math.noise(t * 22) * rattle, 2 + high, math.noise(t * 22, 5) * rattle) * CFrame.Angles(0, math.rad(-16 + 70 * up * up), math.rad(4) * math.sin(t * 9) * up))
			tearHere(smooth(3.2, 3.55, t) * (1 + 0.05 * math.sin(t * 46)))
			base = DESK
			shake = (if t > 2.45 then 0.35 else 0) + 0.8 * math.exp(-math.abs(t - 2.85) * 5)
			eye = look(Vector3.new(25 - 5 * (t - LAUNCH), 4 + 3 * up, 41 - 4 * (t - LAUNCH)), Vector3.new(0, 11 + high * 0.96, 0))
			fov = 66 + 10 * up
			if not soft then
				cover.BackgroundColor3 = Color3.fromHex("DFFBFF")
				cover.BackgroundTransparency = 1 - smooth(3.82, RIFT, t)
			end
		elseif t < DRIFT then
			-- 4. Out of the rift, slowly past the camera, then gone towards the planet.
			only("rift")
			setMood(Color3.fromHex("5E7488"), 2.4)
			Sets.fire(ship, true)
			local rush, glide, leave = smooth(RIFT - 0.3, RIFT + 0.55, t), t - RIFT, math.max(0, t - 5.05)
			local z = -190 + 176 * rush + 13 * glide + 760 * leave ^ 2.4
			local at = Vector3.new(0, 4 + leave * leave * 60, z)
			local way = Vector3.new(0, 0.62 - 0.3 * leave, 0.75).Unit
			ship.model:PivotTo(SPACE * CFrame.fromMatrix(at, way:Cross(Vector3.xAxis).Unit, way) * CFrame.Angles(0, math.rad(-34 + 34 * glide), 0) * CFrame.new(0, -10, 0)) -- its door turns to the camera
			tearThere(1 - smooth(RIFT + 0.9, RIFT + 1.5, t) + 0.04 * math.sin(t * 40))
			fly(SPACE * CFrame.Angles(0, math.pi, 0), -t, 260)
			for i, rock in rocks do
				rock:PivotTo(SPACE * CFrame.new(({ -70, 58, 22, -120, 90 })[i], ({ -26, 30, -18, 50, -44 })[i], ({ -120, 60, 14, 210, 130 })[i] - 12 * glide) * CFrame.Angles(t * 0.3 * i, t * 0.2, i))
			end
			cart:PivotTo(SPACE * CFrame.new(30, -6 + glide * 2, 26 - glide * 5) * CFrame.Angles(t, t * 0.6, 0.4))
			planet.CFrame, ball.Size = SPACE * CFrame.new(-130, 140, 900), UDim2.fromScale(620, 620)
			base = SPACE
			shake = 0.5 * math.exp(-math.abs(t - 4.5) * 4) + 0.7 * math.exp(-math.abs(t - 5.35) * 6)
			local from = if calm then Vector3.new(62, 2, 6) else Vector3.new(29, -3, 5)
			eye = look(from, Vector3.new(0, 4 + leave * 34, math.clamp(z - 1, -120, 900)))
			fov = if calm then 70 else 74 - 14 * smooth(RIFT + 0.3, RIFT + 1.1, t) + 16 * smooth(5.1, 5.6, t)
			if not soft then
				cover.BackgroundColor3 = Color3.fromHex("DFFBFF")
				cover.BackgroundTransparency = smooth(RIFT, RIFT + 0.3, t)
			end
		elseif t < LANDING then
			-- 5. Nothing weighs anything. The doors stay shut, the view is out of the back window.
			only("drift")
			setMood(Color3.fromHex("4B5C74"))
			setDoors(0)
			local alarm = smooth(7.2, 7.35, t)
			setLamps(1 - alarm * (if soft then 0.5 elseif math.floor(t * 9) % 2 == 0 then 0.75 else 0.2))
			fly(STAGE * CFrame.new(0, 0, -12), t, 300)
			local u = (t - DRIFT) / (LANDING - DRIFT)
			planet.CFrame, ball.Size = STAGE * CFrame.new(-50 + 26 * u, 130 - 14 * u, -500), UDim2.fromScale(170 + 130 * u, 170 + 130 * u)
			cart:PivotTo(STAGE * CFrame.new(-7 + 14 * u, 6.6 + math.sin(u * 3), -15.5) * CFrame.Angles(0.5 + t * 0.7, t * 0.9, 0.3))
			for i, rock in rocks do
				rock:PivotTo(STAGE * CFrame.new(({ -46, 34, 20, -90, 70 })[i], ({ 26, -10, 24, -40, 40 })[i], -220 + 150 * u + i * -14) * CFrame.Angles(t * 0.3 * i, t * 0.2, i))
			end
			roll = 0.16 * math.sin((t - DRIFT) * 1.5)
			shake = 0.35 * alarm
			eye = look(Vector3.new(1.4 - 1.6 * u, 5.4 + 0.8 * u, 5.4 - 3.4 * u), Vector3.new(-0.3, 5.9, -7))
			fov = 76 - 8 * u
		elseif t < ARRIVE then
			-- 6. A shop on a moon, still open.
			only("landing")
			setMood(Color3.fromHex("5B5470"), 1.1)
			local left = math.clamp((TOUCHDOWN - t) / (TOUCHDOWN - LANDING), 0, 1)
			Sets.fire(ship, left > 0.015)
			local settle = if t > TOUCHDOWN then -0.7 * math.exp(-(t - TOUCHDOWN) * 9) * math.cos((t - TOUCHDOWN) * 22) else 0
			ship.model:PivotTo(MOON * CFrame.new(4 - 10 * left, 0.3 + 96 * left ^ 1.9 + settle, -27) * CFrame.Angles(math.rad(-7 * left), math.rad(-12 + 34 * left), math.rad(9) * left * math.sin(t * 4)))
			base = MOON
			local hit = if t > TOUCHDOWN then math.exp(-(t - TOUCHDOWN) * 6) else 0
			shake = 0.12 * (1 - left) + 1.1 * hit
			local u = (t - LANDING) / (ARRIVE - LANDING)
			eye = look(Vector3.new(-25 + 5 * u, 2.4 + 1.2 * u, 7.5 - 4 * u), Vector3.new(1, 13 + 13 * left, -40))
			fov = 68 - 6 * u
		else
			-- 7. The lamps go green, the doors open, the light comes in. The camera stays well inside.
			only("arrive")
			setMood(DIM:Lerp(MINT, 0.55 * smooth(ARRIVE + 0.1, FADE, t)))
			setLamps(1)
			local open = smooth(ARRIVE + 0.25, ARRIVE + 1.05, t)
			setDoors(4.6 * open)
			sunbeam.Brightness = 5 * open
			shake = 0.25 * math.exp(-(t - ARRIVE) * 6)
			eye = look(Vector3.new(-1.2, 4.6, -4.6), Vector3.new(0.2, 4.3, 7)):Lerp(look(Vector3.new(0, 4.9, -0.5), Vector3.new(0, 4.7, 9)), smooth(ARRIVE, LENGTH, t))
			cover.BackgroundColor3 = if soft then DARK else IVORY
			cover.BackgroundTransparency = 1 - smooth(FADE, LENGTH - 0.1, t)
		end
		if calm then
			shake, roll = 0, 0
		end
		local wobble = CFrame.new(math.noise(t * 14, 1) * shake, math.noise(t * 14, 9) * shake, 0) * CFrame.Angles(0, 0, roll)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame, camera.FieldOfView = base * eye * wobble, fov
		camera.Focus = camera.CFrame * CFrame.new(0, 0, -10)
	end

	local speakers = Instance.new("AudioDeviceOutput")
	speakers.Parent = set
	local voices: { AudioPlayer } = {}
	local function say(file: string, volume: number)
		local voice, wire = Instance.new("AudioPlayer"), Instance.new("Wire")
		local share = me:GetAttribute(if file == "FilmMusic" then "SetMusic" else "SetEffects")
		voice.Name, voice.Volume = file, volume * (if type(share) == "number" then share / 100 else 1)
		Sets.Art.hear(voice, file)
		wire.SourceInstance, wire.TargetInstance, wire.Parent = voice, speakers, voice
		voice.Parent = set
		voice:Play()
		table.insert(voices, voice)
	end
	-- What fires once, in the order of time.
	local own = ({ Stapler = "staples", Clock = "numbers", Lunchbox = "food", Tape = "curls", Globe = "flakes" } :: { [string]: string })[id] or "staples"
	local cues: { { any } } = {
		{ 0.1, function() -- its hits fall on the launch, the rift, the drift and the landing
			say("FilmMusic", 0.75)
		end },
		{ 0.22, function()
			say("FilmSeal", 0.9)
		end },
		{ 0.5, function() -- steel on steel
			for _, y in { 1.2, 4.6, 7.8 } do
				burst(set, STAGE * CFrame.new(0, y, 6.7), "FxSpark", 14, {
					Size = grow(0.55, 0.08), Squash = NumberSequence.new(1.4), Lifetime = NumberRange.new(0.2, 0.7), Speed = NumberRange.new(9, 30), SpreadAngle = Vector2.new(75, 75), Acceleration = Vector3.new(0, -50, 0), Drag = 1.5,
					Orientation = Enum.ParticleOrientation.VelocityParallel, LightEmission = 1, Brightness = 3, Color = ColorSequence.new(Color3.fromHex("FFF3C4"), Color3.fromHex("FF8A2A")),
				})
			end
		end },
		{ LAUNCH + 0.05, function()
			say("FilmLaunch", 1)
		end },
		{ 2.26, function() -- it holds its breath and lets some out on both sides
			ring(desk, DESK * CFrame.new(0, 2, 2) * CFrame.Angles(0, math.pi / 2, 0), "FxPuff", 2, 5, 6, { Size = grow(3, 9), Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(10, 30), SpreadAngle = Vector2.new(5, 5), Color = ColorSequence.new(Color3.fromHex("F2E4DC")) })
		end },
		{ 2.45, function()
			burst(desk, DESK * CFrame.new(0, 3, 0), "FilmFxignite", 9, { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Size = grow(9, 24), Lifetime = NumberRange.new(0.5, 0.85), Speed = NumberRange.new(4, 16), SpreadAngle = Vector2.new(80, 80), Rotation = NumberRange.new(0, 360), Transparency = FADING, LightEmission = 0.2, Brightness = 1.4 })
			-- The engines light the cloud from below. One ring runs along the desk, a slower one fills its middle.
			ring(desk, DESK * CFrame.new(0, 4, 0), "FxBlast", 13, 2, 5, { Size = grow(9, 23), Lifetime = NumberRange.new(1.2, 1.8), Speed = NumberRange.new(26, 54), SpreadAngle = Vector2.new(8, 8) })
			ring(desk, DESK * CFrame.new(0, 4, 0), "FxBlast", 6, 2, 3, { Size = grow(9, 19), Lifetime = NumberRange.new(0.9, 1.4), Speed = NumberRange.new(12, 24), SpreadAngle = Vector2.new(12, 12) })
		end },
		{ 2.8, function() -- every capsule loses something of its own
			burst(desk, DESK * CFrame.new(0, 6, 3), `FilmFx{own}`, 26, { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Random, FlipbookStartRandom = true, FlipbookFramerate = NumberRange.new(0), Size = grow(1.6, 1.3), Lifetime = NumberRange.new(0.8, 1.5), Speed = NumberRange.new(14, 38), SpreadAngle = Vector2.new(75, 75), Acceleration = Vector3.new(0, -60, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-260, 260) })
		end },
		{ 3.25, function()
			say("FilmTear", 0.95)
		end },
		{ RIFT + 0.02, function() -- splinters of the office come along
			burst(outside, SPACE * CFrame.new(0, 8, -180), "FxFlash", 1, { Size = grow(90, 150), Lifetime = NumberRange.new(0.35), Speed = NumberRange.new(0), LightEmission = 1, Brightness = 2, Transparency = FADING, Color = ColorSequence.new(Color3.fromHex("9FF6FF")) })
			burst(outside, SPACE * CFrame.new(0, 8, -180), "FxSpark", 60, { Size = grow(3.4, 0.6), Squash = NumberSequence.new(1.6), Lifetime = NumberRange.new(0.6, 1.7), Speed = NumberRange.new(40, 170), SpreadAngle = Vector2.new(60, 60), EmissionDirection = Enum.NormalId.Back, Drag = 0.6, Orientation = Enum.ParticleOrientation.VelocityParallel, LightEmission = 1, Brightness = 3, Color = ColorSequence.new(Color3.fromHex("E9FFFF"), Color3.fromHex("38C8E0")) })
		end },
		{ DRIFT, function()
			say("FilmDrift", 0.55)
		end },
		{ LANDING, function()
			say("FilmLand", 1)
			for _, voice in voices do
				if voice.Name == "FilmDrift" then
					voice:Stop()
				end
			end
		end },
		{ TOUCHDOWN - 0.45, function() -- the flames reach the ground before the capsule does
			ring(moon, MOON * CFrame.new(3, 2, -27), "FxPuff", 9, 2, 4, { Size = grow(5, 12), Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(22, 30), SpreadAngle = Vector2.new(8, 8), Color = ColorSequence.new(Color3.fromHex("CDBBE6")) })
		end },
		{ TOUCHDOWN, function()
			ring(moon, MOON * CFrame.new(4, 2.6, -27), "FxPuff", 15, 2, 7, { Size = grow(7, 16), Lifetime = NumberRange.new(1.2, 1.9), Speed = NumberRange.new(44, 56), SpreadAngle = Vector2.new(7, 7), Color = ColorSequence.new(Color3.fromHex("DDCFEF")) })
			for turn = 20, 300, 93 do -- grains of the ground itself
				burst(moon, MOON * CFrame.new(4, 1.4, -27) * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, 0, -7), "FxDustBurst", 2, smoke({ Size = grow(4, 12), Lifetime = NumberRange.new(0.8, 1.2), Speed = NumberRange.new(20, 40), SpreadAngle = Vector2.new(16, 16), Color = ColorSequence.new(Color3.fromHex("DDD6E6")) }))
			end
		end },
		{ ARRIVE + 0.1, function()
			say("FilmArrive", 0.8)
			for _, x in { -4.6, 4.6 } do -- the pressure goes out beside the door, never across it
				for _, y in { 0.9, 7.6 } do
					burst(set, STAGE * CFrame.lookAt(Vector3.new(x, y, 6.6), Vector3.new(x * 1.5, y + 0.6, 12)), "FxPuff", 3, smoke({ Texture = Sets.Art.either("FxPuff.png", "FxSteam.png"), Size = grow(1.6, 6), Lifetime = NumberRange.new(0.7, 1.1), Speed = NumberRange.new(4, 16), SpreadAngle = Vector2.new(6, 6), Acceleration = Vector3.new(0, 3, 0), Color = ColorSequence.new(Color3.fromHex("E6EFEA")) }))
				end
			end
		end },
	}
	local cued = 1

	return function()
		-- Remember first, change second. finish() is the only way out and puts everything back.
		local old = { ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient, bright = Lighting.Brightness, fov = camera.FieldOfView, prompts = ProximityPromptService.Enabled, touch = GuiService.TouchControlsEnabled }
		local core = {}
		for _, kind in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health } do
			core[kind] = StarterGui:GetCoreGuiEnabled(kind)
			StarterGui:SetCoreGuiEnabled(kind, false)
		end
		local controls: any = nil
		task.spawn(pcall, function()
			local scripts = me:WaitForChild("PlayerScripts", 5) :: any
			controls = (require :: any)(scripts:WaitForChild("PlayerModule", 5)):GetControls()
			if me:GetAttribute("InCinematic") then
				controls:Disable()
			end
		end)

		local over, links = false, {} :: { RBXScriptConnection }
		local done = Instance.new("BindableEvent")
		local function finish(why: string)
			if over then
				return
			end
			over = true
			pcall(RunService.UnbindFromRenderStep, RunService, "Cinematic")
			for _, link in links do
				link:Disconnect()
			end
			for _, thing in { desk, moon, outside, ship.model } :: { Instance } do -- they are not always inside the set
				thing:Destroy()
			end
			set:Destroy()
			Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness = old.ambient, old.outdoor, old.bright
			ProximityPromptService.Enabled, GuiService.TouchControlsEnabled = old.prompts, old.touch
			for kind, on in core do
				StarterGui:SetCoreGuiEnabled(kind, on)
			end
			camera.FieldOfView, camera.CameraType = old.fov, Enum.CameraType.Custom
			local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				camera.CameraSubject = humanoid
			end
			if GuiService.SelectedObject == skip then
				GuiService.SelectedObject = nil
			end
			me:SetAttribute("InCinematic", nil)
			me:SetAttribute("CinematicEnd", why)
			if controls then
				pcall(controls.Enable, controls)
			end
			done:Fire()
		end

		me:SetAttribute("InCinematic", true)
		ProximityPromptService.Enabled, GuiService.TouchControlsEnabled = false, false
		set.Parent = workspace
		copyCrew(set, origin)
		gui.Parent = me:WaitForChild("PlayerGui")
		if game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = skip
		end

		local t, skipped = 0, false
		table.insert(links, me.CharacterAdded:Connect(function()
			finish("respawn")
		end))
		table.insert(links, skip.Activated:Connect(function()
			if t < FADE then
				t, skipped, cued = FADE, true, #cues + 1
				for _, voice in voices do
					voice:Stop()
				end
			end
		end))
		task.delay(LIMIT, finish, "timeout")
		RunService:BindToRenderStep("Cinematic", Enum.RenderPriority.Last.Value, function(dt)
			local ok, problem = pcall(function()
				t += math.min(dt, 0.1) * (if RunService:IsStudio() then me:GetAttribute("CinematicSpeed") or 1 else 1)
				t = if RunService:IsStudio() then me:GetAttribute("CinematicAt") or t else t -- freezes the film at one moment for checking
				skip.Visible = t < FADE
				if t >= LENGTH then
					finish(if skipped then "skipped" else "finished")
				else
					frame(t)
					while cues[cued] and t >= cues[cued][1] do
						if t - cues[cued][1] < 0.4 then
							cues[cued][2]()
						end
						cued += 1
					end
				end
			end)
			if not ok then
				warn("[Cinematic] stopped early:", problem)
				finish("error")
			end
		end)
		if not over then
			done.Event:Wait()
		end
		-- The light clears once the player's own camera is back.
		for _, bar in gui:GetChildren() do
			if bar ~= cover then
				bar:Destroy()
			end
		end
		local from = cover.BackgroundTransparency
		for i = 1, 12 do
			cover.BackgroundTransparency = from + (1 - from) * i / 12
			task.wait(0.03)
		end
		gui:Destroy()
	end
end

return Cinematic
