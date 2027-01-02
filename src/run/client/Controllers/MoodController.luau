--!strict
-- What the shop feels like: a closed store at night, headlamps, lights that fail near the dinosaur and the power cut once the
-- chicken is caught. Only looks and sound. Players who asked for reduced motion get steady lights and no shaking.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local GearFxPromotion = require(Client:WaitForChild("GearFxPromotion"))
local GaitController = require(script.Parent:WaitForChild("GaitController"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit"))
local Layer = require(Client:WaitForChild("Layer"))
local Pool = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Pool"))
local RunConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunConfig"))
local Rides = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Rides"))
local Sfx = require(Client:WaitForChild("Sfx"))
local SceneryController = require(script.Parent:WaitForChild("SceneryController"))
local State = require(Client:WaitForChild("State"))
local Weather = require(Client:WaitForChild("Weather"))
local Vehicles = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Vehicles"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Shop = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Shop"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local MoodController = {}

-- The clock stays at midday: at midnight Studio would black out the stars outside the window.
local NIGHT = { Ambient = Color3.fromRGB(40, 43, 56), OutdoorAmbient = Color3.fromRGB(40, 43, 56), Brightness = 0, ClockTime = 14, FogColor = Color3.fromRGB(8, 9, 14), FogStart = 45, FogEnd = 230 } :: { [string]: any }
-- A blackout for the whole contract. Your torch is all you have, and it can be seen from far away.
local PITCH = table.clone(NIGHT)
PITCH.Ambient, PITCH.OutdoorAmbient, PITCH.FogEnd = Color3.fromRGB(17, 18, 26), Color3.fromRGB(17, 18, 26), 150
-- The back office: a sick yellow haze between the few lamps that still work. Then its power goes, too.
local OFFICE = { Ambient = Color3.fromRGB(104, 101, 68), OutdoorAmbient = Color3.fromRGB(104, 101, 68), Brightness = 0, ClockTime = 14, FogColor = Color3.fromRGB(52, 50, 27), FogStart = 45, FogEnd = 260 } :: { [string]: any }
local DUSK = { Ambient = Color3.fromRGB(24, 23, 14), OutdoorAmbient = Color3.fromRGB(24, 23, 14), Brightness = 0, ClockTime = 14, FogColor = Color3.fromRGB(6, 6, 3), FogStart = 30, FogEnd = 170 } :: { [string]: any }
-- Every other place has a light of its own. air: how bright it is where no lamp shines, haze: what the distance fades into, seen: how far you
-- see. drone: what you hear all the time. dying: the same light once the power is gone.
type Mood = { day: { [string]: any }, dusk: { [string]: any }, drone: string?, loud: number?, sky: string? }
local function light(air: string, haze: string, start: number, seen: number): { [string]: any }
	local color = Color3.fromHex(air)
	return { Ambient = color, OutdoorAmbient = color, Brightness = 0, ClockTime = 14, FogColor = Color3.fromHex(haze), FogStart = start, FogEnd = seen }
end
local MOODS = {
	Office = { day = OFFICE, dusk = DUSK, drone = "OfficeHum", loud = 0.22 },
	School = { day = light("3A332C", "0E0B08", 45, 240), dusk = light("211C1A", "080605", 30, 180), drone = "RoomSchool", loud = 0.3 }, -- warm, like an evening class nobody left
	Hospital = { day = light("384B4A", "071110", 40, 230), dusk = light("182524", "040A0A", 30, 170), drone = "RoomHospital", loud = 0.3 }, -- cold and green
	Prison = { day = light("40464E", "0A0C10", 35, 210), dusk = light("22252A", "060708", 28, 160), drone = "RoomPrison", loud = 0.35 }, -- grey, with hard pools of light
	Mansion = { day = light("483840", "140C10", 45, 230), dusk = light("2A2228", "0A0608", 32, 180), drone = "RoomMansion", loud = 0.35 }, -- candles and moonlight
	Station = { day = light("2C3448", "060812", 45, 250), dusk = light("191D2A", "04050B", 32, 180), drone = "RoomStation", loud = 0.3 }, -- blue and clean
	Beach = { day = light("3A5262", "123044", 70, 330), dusk = light("22333F", "0A1C28", 46, 230), drone = "RoomBeach", loud = 0.35 }, -- a warm night by the sea
	Hotel = { day = light("5A4A44", "171210", 70, 320), dusk = light("20222A", "06070A", 30, 170), drone = "RoomMansion", loud = 0.3 }, -- warm lamps, long corridors
	Airport = { day = light("4E4C4A", "10131A", 70, 320), dusk = light("16171D", "050609", 30, 170), drone = "RoomStation", loud = 0.25 }, -- warm lamps, a blue night behind the glass
	Pool = { day = light("857E6C", "3B5A54", 90, 420), dusk = light("2C3634", "0B1E1F", 36, 200), drone = "RoomHospital", loud = 0.2 }, -- warm lamps over green tiles, and a little steam
	Cruise = { day = light("5C4C40", "1C1418", 75, 360), dusk = light("2A2430", "0A080E", 34, 190), drone = "RoomCruise", loud = 0.25, sky = "Ship" }, -- amber lamps on dark wood, and engines far below
	Museum = { day = light("5E564F", "15110F", 70, 320), dusk = light("20222A", "06070A", 30, 170), drone = "RoomMuseum", loud = 0.3 }, -- closed for the night, only the show cases are lit
	Circus = { day = light("4A3850", "1A0E20", 55, 280), dusk = light("2A2032", "0D0712", 38, 200), drone = "RoomCircus", loud = 0.3 }, -- coloured bulbs and an organ far away
	Candyland = { day = light("9A7A78", "E0A890", 90, 520), dusk = light("6A4A62", "A86C78", 60, 320), drone = "RoomCircus", loud = 0.25 }, -- a golden evening
	Underwater = { day = light("2A6A88", "0E3A58", 40, 260), dusk = light("1C4A68", "08243C", 30, 200), drone = "RoomForest", loud = 0.3 }, -- blue water
	Volcano = { day = light("5A3A36", "2A120C", 60, 320), dusk = light("3A2424", "1A0A08", 40, 230), drone = "RoomDesert", loud = 0.35 }, -- ash and a red glow
	ThemePark = { day = light("4C4660", "1A1430", 65, 320), dusk = light("2E2840", "0F0B1C", 44, 230), drone = "RoomThemePark", loud = 0.3 }, -- bulbs, and a moon
	Zoo = { day = light("46506C", "141C34", 65, 330), dusk = light("2A3248", "0C1222", 44, 230), drone = "RoomForest", loud = 0.3 }, -- a full moon and warm lamps
	Jungle = { day = light("8A7A58", "D8A868", 80, 480), dusk = light("5A5040", "A87848", 55, 300), drone = "RoomForest", loud = 0.35 }, -- golden light between giant trees
	Moon = { day = light("3C4056", "05060C", 90, 480), dusk = light("262A3E", "030408", 55, 300), drone = "RoomStation", loud = 0.2 }, -- grey under a black sky
	Arctic = { day = light("3A4C74", "0C1630", 60, 300), dusk = light("22304E", "080E20", 42, 220), drone = "RoomForest", loud = 0.3 }, -- blue night, warm windows
	Castle = { day = light("364056", "0E1424", 55, 280), dusk = light("20273A", "080C16", 38, 200), drone = "RoomCastle", loud = 0.35 }, -- blue stone and orange fire
	Forest = { day = light("33454C", "0C171B", 50, 260), dusk = light("1C272D", "060C0F", 34, 190), drone = "RoomForest", loud = 0.35 }, -- moonlight and paper lanterns
	Cavern = { day = light("403638", "1A1210", 60, 330), dusk = light("342A2E", "0C0908", 40, 230), drone = "RoomCavern", loud = 0.35 }, -- lamps on brown stone, and mint where the mushrooms grow
} :: { [string]: Mood }
-- On the way only the lamps and the window light the capsule.
local FLIGHT = { Ambient = Color3.fromRGB(66, 64, 74), OutdoorAmbient = Color3.fromRGB(66, 64, 74), Brightness = 0 } :: { [string]: any }
-- On the open deck of a ship: stars, the black sea and a pale horizon, see CruiseController.
local DECK = { Ambient = Color3.fromRGB(70, 78, 104), OutdoorAmbient = Color3.fromRGB(70, 78, 104), Brightness = 0, ClockTime = 14, FogColor = Color3.fromRGB(16, 26, 44), FogStart = 160, FogEnd = 900 } :: { [string]: any }
local OFF = Color3.fromRGB(46, 48, 54)
local HUNTS = { Chase = 1, Notice = 1, Windup = 1, Charge = 1, Snap = 1, Proud = 1, Stunned = 0.8, Air = 1, Pop = 1, Rest = 0.8, Won = 0.8, Scan = 0.7, Box = 0.25, Search = 0.55, Investigate = 0.5, Stalk = 0.3 } :: { [string]: number }

type Lamp = { part: BasePart, light: Light, bright: number, color: Color3, off: Color3, state: string, seed: number, at: Vector3, diesAt: number, popped: boolean? }
local lamps: { Lamp } = {}
local alarms: { { part: BasePart, light: Light } } = {}
local shop: Instance?
local dark = false -- a blackout, for the whole contract or until somebody restarts the generator
local before: { [string]: any }?
local worn: { [string]: any }? -- NIGHT, FLIGHT or nothing
local misty, steamy = false, false
local closedAt: number? -- when the power went
local glowing = 0 -- the red lamps
local thump = 0
local beat: AudioPlayer?
local hum: AudioPlayer? -- what a place sounds like all the time
local lights: { [Player]: { head: BasePart, light: SpotLight } } = {}
local mine: Part?
local drawTorch: () -> () = function() end
local lit = false -- would the torches burn by themselves here?

local OPEN = {} :: { [string]: any } -- stands for the sky of an open place, which Weather looks after

-- You only notice how loud the lamps were when they stop.
local function drone()
	local name = shop and shop:GetAttribute("Mood") or ""
	local mood, open = MOODS[name], Weather.Places[name]
	local file = if mood and (worn == mood.day or worn == DECK) then mood.drone elseif open and worn == OPEN then open.drone else nil
	if file and not hum then
		local sound = Sfx.make(file, (mood or open).loud or 0.25)
		sound.Looping = true
		sound:Play()
		hum = sound
	elseif not file and hum then
		hum:Destroy()
		hum = nil
	end
end

local function dress()
	local docked, mood = SceneryController.Docked(), shop and MOODS[shop:GetAttribute("Mood") or ""]
	local want: { [string]: any }? = if Players.LocalPlayer:GetAttribute("InCinematic") then nil elseif not docked or not workspace:FindFirstChild("ContractMap") then FLIGHT elseif shop then (if shop:GetAttribute("Open") then OPEN elseif dark then PITCH elseif not mood then NIGHT elseif closedAt and os.clock() - closedAt > 2 then mood.dusk else mood.day) else nil
	local fog = shop ~= nil and want ~= nil and want ~= FLIGHT and want ~= OPEN and shop:GetAttribute("Fog") == true
	local steam = want ~= nil and Players.LocalPlayer:GetAttribute("InSteam") == true -- see PoolController
	if mood and want == mood.day and Players.LocalPlayer:GetAttribute("OnDeck") == true then
		want = DECK
	end
	if want == worn and fog == misty and steam == steamy then
		return
	end
	worn, misty, steamy = want, fog, steam
	SceneryController.Open(want == OPEN)
	SceneryController.Night(if mood and want ~= nil and want ~= FLIGHT and want ~= OPEN then mood.sky else nil)
	if want ~= OPEN then
		Weather.clear()
	end
	if want and fog then -- a grey wall that comes along with you
		want = table.clone(want)
		want.FogStart, want.FogEnd, want.FogColor = 4, 52, want.FogColor:Lerp(Color3.fromRGB(150, 158, 160), 0.42)
	end
	if want and steam then
		want = table.clone(want)
		want.FogStart, want.FogEnd, want.FogColor = 3, Pool.Sauna.sight + 2, Color3.fromRGB(196, 210, 206)
	end
	for key, value in before or {} :: { [string]: any } do
		(Lighting :: any)[key] = value
	end
	before = nil
	if want then
		local old = {}
		for key, value in want do
			old[key] = (Lighting :: any)[key];
			(Lighting :: any)[key] = value
		end
		before = old
	end
	drone()
end

-- The sky moves all the time, so it is drawn and not switched.
local function drawSky(dt: number)
	local map = shop
	if worn ~= OPEN or not map then
		return
	end
	local now = workspace:GetServerTimeNow()
	local at, lasts = map:GetAttribute("StormAt") :: number?, map:GetAttribute("StormLasts") :: number?
	local storm = if at then math.clamp((now - at + 2.5) / 3.5, 0, 1) * math.clamp((at + (lasts or 0) - now) / 2.5, 0, 1) else 0
	Weather.draw(map:GetAttribute("Mood") :: string, if closedAt then math.clamp((os.clock() - closedAt) / 25, 0, 1) else 0, dark, if map:GetAttribute("Fog") then 1 else 0, storm, dt)
end

-- Any map can be dark all night, or only while the power is out.
local function refresh(map: Instance)
	if map.Parent and (map:GetAttribute("Dark") or map:GetAttribute("Mood") or map:GetAttribute("PowerCut")) then
		if map:GetAttribute("Air") then
			Weather.learn(map:GetAttribute("Mood") :: string, map:GetAttribute("Air"))
		end
		shop, dark = map, map:GetAttribute("Blackout") == true or map:GetAttribute("PowerCut") == true
	elseif shop == map then
		shop, dark = nil, false
	end
	dress()
	drawTorch()
end

local function enter(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	closedAt = nil
	refresh(map)
	map:GetAttributeChangedSignal("Air"):Connect(function() -- a map may change its own light on the way
		refresh(map)
	end)
	for _, name in { "Blackout", "Dark" } do -- the red pen may end the blackout, or start one
		map:GetAttributeChangedSignal(name):Connect(function()
			refresh(map)
		end)
	end
	map:GetAttributeChangedSignal("PowerCut"):Connect(function()
		if map:GetAttribute("PowerCut") then
			Sfx.play("ShopPowerCut", 0.8)
			for _, lamp in lamps do -- some of them do not survive it
				if lamp.state == "On" and math.random() < 0.25 then
					Fx.Lamp(lamp.part)
				end
			end
		else
			Sfx.play("ShopPowerCut", 0.5, 1.6)
		end
		refresh(map)
	end)
end

local function leave(map: Instance)
	if map == shop then
		shop, closedAt, dark = nil, nil, false
		table.clear(lamps)
		table.clear(alarms)
		dress()
	end
end

-- A part can arrive a moment before the light inside it.
local function lightOf(part: Instance): Light?
	return part:FindFirstChildWhichIsA("Light") or part:WaitForChild(if part.Name == "Lamp" then "SurfaceLight" else "PointLight", 10) :: Light?
end

local function addLamp(part: Instance)
	local light = lightOf(part)
	if part:IsA("BasePart") and light and part:IsDescendantOf(workspace) then
		table.insert(lamps, { part = part, light = light, bright = light.Brightness, color = part.Color, off = part:GetAttribute("Off") or OFF, state = part:GetAttribute("State") or "On", seed = math.random() * 100, at = part.Position, diesAt = math.huge })
	end
end

local function addAlarm(part: Instance)
	local light = lightOf(part)
	if part:IsA("BasePart") and light and part:IsDescendantOf(workspace) then
		glowing = 0
		table.insert(alarms, { part = part, light = light })
	end
end

-- What says that time is running out, in every place something of its own: a sound, how often, and how many seconds lie between.
local CUES = {
	School = { "ClosingSchool", 1, 0 }, Hospital = { "ClosingHospital", 1, 0 }, Prison = { "ClosingPrison", 1, 0 }, Mansion = { "ClosingMansion", 1, 0 },
	Station = { "ClosingStation", 1, 0 }, Hotel = { "ClosingHotel", 1, 0 }, Museum = { "ClosingMuseum", 1, 0 }, Backrooms = { "ClosingBackrooms", 1, 0 },
	Beach = { "ClosingBeach", 1, 0 }, Circus = { "ClosingCircus", 1, 0 }, Castle = { "ClosingCastle", 1, 0 }, Cavern = { "ClosingCavern", 1, 0 },
	Forest = { "ClosingForest", 1, 0 }, Desert = { "ClosingDesert", 1, 0 }, Graveyard = { "ClosingGraveyard", 1, 0 }, Farm = { "ClosingFarm", 1, 0 },
	City = { "ClosingCity", 1, 0 }, Arctic = { "ClosingArctic", 1, 0 }, Candyland = { "ClosingCandyland", 1, 0 }, Underwater = { "ClosingUnderwater", 1, 0 },
	Volcano = { "ClosingVolcano", 1, 0 }, Moon = { "ClosingMoon", 1, 0 }, Airport = { "OfferChime", 3, 1.1 },
	ThemePark = { "ClosingThemePark", 1, 0 },
	Zoo = { "ProblemWhistle", 3, 1.2 }, -- the keeper blows, until it has a signal of its own
	Jungle = { "TideHorn", 2, 1.6 }, -- like a horn from the temple, until it has a signal of its own
	Cruise = { "ClosingCruise", 1, 0 }, -- three blasts: all ashore
	Pool = { "ProblemWhistle", 4, 0.55 }, -- closing time, everybody out
} :: { [string]: { any } }

-- The rows die one after another, from the far end towards the way out. The entrance keeps its light.
local function close()
	closedAt = os.clock()
	local far = 1
	for _, lamp in lamps do
		far = math.max(far, lamp.at.Z)
	end
	for _, lamp in lamps do
		lamp.diesAt = if lamp.state == "Exit" then math.huge else os.clock() + 0.5 + 2.8 * (1 - lamp.at.Z / far)
	end
	local place = shop and shop:GetAttribute("Place") :: string?
	local cue = if place then CUES[place] or (if shop and shop:GetAttribute("Cue") then { shop:GetAttribute("Cue"), 1, 0 } else nil) else nil
	if not dark and not (shop and shop:GetAttribute("Open")) then -- off all along, or there is no power out here
		Sfx.play("ShopPowerCut", 0.8)
	end
	local mine = closedAt
	task.delay(if shop and shop:GetAttribute("Open") then 0.3 else 3.6, function()
		for _ = 1, if cue then cue[2] else 1 do
			if closedAt ~= mine then -- the next contract has begun
				return
			end
			Sfx.play(if cue then cue[1] else "ShopClosing", 0.6) -- only the supermarket has a loudspeaker that talks about a shop
			task.wait(if cue then cue[3] else 0)
		end
	end)
end

-- Whatever hunts out there, one or more of them.
type Beast = { at: Vector3, mode: string }
local function hunters(): { Beast }
	local list = {}
	local map = workspace:FindFirstChild("ContractMap")
	for _, model in if map then map:GetChildren() else {} do
		local body = model:GetAttribute("Hunter") and model:FindFirstChild("Body") :: BasePart?
		if body then
			table.insert(list, { at = body.Position, mode = model:GetAttribute("Mode") or "" })
		end
	end
	return list
end

local function drawLamps(now: number, beasts: { Beast })
	local calm = Ui.calm()
	for _, lamp in lamps do
		local dead = lamp.state == "Dead" or lamp.part:GetAttribute("Out") or (dark and lamp.state ~= "Exit") -- the way home keeps its light
		local level = if dead or now > lamp.diesAt then 0 else 1
		if now > lamp.diesAt and not lamp.popped then
			lamp.popped = true
			if not dead then
				Fx.Lamp(lamp.part)
			end
		end
		if level > 0 and not calm and not Settings.of(Players.LocalPlayer, "NoFlash") then
			if lamp.state == "Flicker" and math.noise(now * 5, lamp.seed) > 0.12 then
				level = 0.25
			end
			for _, beast in beasts do
				if (lamp.at - beast.at).Magnitude < 42 then -- whatever comes with it, lamps do not like it
					level *= if math.noise(now * 11, lamp.seed) > 0 then 0.15 else 0.9
					break
				end
			end
			if lamp.diesAt - now < 0.5 then
				level *= if math.noise(now * 25, lamp.seed) > 0 then 0 else 1
			end
		end
		local bright = lamp.bright * level
		if math.abs(lamp.light.Brightness - bright) > 0.01 then
			lamp.light.Brightness, lamp.light.Enabled = bright, bright > 0.01
			lamp.part.Color = lamp.off:Lerp(lamp.color, level)
			lamp.part.Material = if level > 0.05 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	-- The red lamps smoulder all night. Once the power goes they are all there is.
	local pulse = if not closedAt or now - closedAt < 3 then (if dark then 0.18 else 0.35) elseif calm or Settings.of(Players.LocalPlayer, "NoFlash") then 0.8 else 0.65 + 0.35 * math.sin(now * 2.6)
	if math.abs(pulse - glowing) > 0.02 then
		glowing = pulse
		for _, alarm in alarms do
			alarm.light.Range, alarm.light.Brightness = if pulse > 0.36 then 44 else 26, pulse * 1.6
			alarm.part.Color = OFF:Lerp(Color3.fromHex("D8281C"), 0.3 + 0.7 * pulse)
		end
	end
end

-- Nobody needs a headlamp in the capsule.
local function aboard(at: Vector3): boolean
	local capsule = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	if not floor then
		return false
	end
	local spot = floor.CFrame:PointToObjectSpace(at)
	return math.abs(spot.X) < floor.Size.X / 2 and math.abs(spot.Z) < floor.Size.Z / 2 and spot.Y < 12
end

-- Everyone has a lamp on their head. Your own follows your eyes, the others follow their heads.
local function drawHeadlamps()
	local auto = worn ~= nil and worn ~= FLIGHT and (worn ~= OPEN or Weather.Dim > 0.35)
	if lit ~= auto then
		lit = auto
		drawTorch()
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local head = character and character:FindFirstChild("Head") :: BasePart?
		local known = lights[player]
		if known and known.head ~= head then
			known.light:Destroy()
			lights[player], known = nil, nil :: any
		end
		if head and not known then
			local light = Instance.new("SpotLight")
			light.Name, light.Face, light.Angle, light.Range, light.Color = "Headlamp", Enum.NormalId.Front, 62, 58, Color3.fromHex("FFF0D2")
			light.Shadows = false
			if player == Players.LocalPlayer then
				local holder = mine or Instance.new("Part")
				holder.Name, holder.Size, holder.Transparency, holder.Anchored = "MyHeadlamp", Vector3.new(0.2, 0.2, 0.2), 1, true
				holder.CanCollide, holder.CanTouch, holder.CanQuery, holder.Parent = false, false, false, workspace
				mine, light.Parent = holder, holder
			else
				light.Parent = head
			end
			known = { head = head, light = light }
			lights[player] = known
		end
		if known then
			local torch = Shop.get(player:GetAttribute("EquipTorch"))
			known.light.Range, known.light.Color = 58 * (player:GetAttribute("PerkTorch") or 1), if torch and torch.color == "Rainbow" then Color3.fromHSV(os.clock() / 15 % 1, 0.35, 1) else Color3.fromHex(torch and torch.color or "FFF0D2")
			known.light.Shadows = player == Players.LocalPlayer and Obey.look().lamps ~= "None" -- one shadow is enough, and it is the one you notice
			local off = player:GetAttribute("TorchOff") -- nothing: by itself, where it is dark. Otherwise as they switched it
			known.light.Enabled, known.light.Brightness = if off == nil then auto and not aboard(known.head.Position) else not off, if closedAt or dark then 2.6 else 1.9
			if player == Players.LocalPlayer and mine then
				local look = workspace.CurrentCamera.CFrame.LookVector
				mine.CFrame = CFrame.lookAlong(known.head.Position + look * 1.2 + Vector3.yAxis * 0.4, look)
			end
		end
	end
	for player, known in lights do
		if not player.Parent then
			known.light:Destroy()
			lights[player] = nil
		end
	end
end

-- Until somebody touches the switch, the torch burns by itself wherever it is dark.
local function burning(): boolean
	local off = Players.LocalPlayer:GetAttribute("TorchOff")
	return if off == nil then lit else not off
end

-- On and off at any time. In a blackout they see you much later without it, and so do you.
function MoodController.Torch()
	if State.get("Phase") == "Contract" then
		local me = Players.LocalPlayer
		local off = burning()
		me:SetAttribute("TorchOff", off) -- at once, the server follows
		State.ask("Torch", off)
		Sfx.play("rbxasset://sounds/volume_slider.ogg", 1, if off then 0.8 else 1.1)
	end
end

-- A round button above SPRINT on a phone, the same one with its key for everyone else.
local function buildTorch()
	local gui = Kit.gui("RunTorch", 4)
	local touch, key = Hardware.round(gui, "Torch", "Torch", 56, MoodController.Torch), Hardware.round(gui, "Torch", "Torch", 46, MoodController.Torch)
	GaitController.Place(gui, touch.base, "Torch")
	key.base.Name, key.base.AnchorPoint = "TorchKey", Vector2.new(1, 1)
	Layer.add(gui, key.base, "TorchKey")
	local function draw()
		local input = UserInputService.PreferredInput
		local on = State.get("Phase") == "Contract" and (State.list("MonsterShift") or {}).owner ~= Players.LocalPlayer.UserId and (lit or burning()) -- monsters see well enough, and by day nobody needs it
		touch.base.Visible, key.base.Visible = on and input == Enum.PreferredInput.Touch, on and input ~= Enum.PreferredInput.Touch and not Layer.hidden("TorchKey")
		key.label.Text = if input == Enum.PreferredInput.Gamepad then `TORCH {Keys.sign("PadTorch")}` else `TORCH {Keys.name("KeyTorch")}`
		key.label.TextSize = 12
		for _, button in { touch, key } do
			button.set(burning())
		end
	end
	drawTorch = draw
	State.on({ "Phase", "EndsAt", "MonsterShift" }, draw)
	Players.LocalPlayer:GetAttributeChangedSignal("TorchOff"):Connect(draw)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	Keys.follow(draw)
	Layer.follow(draw)
end

-- A heavy step nearby. strength is 0 to 1.
function MoodController.Thump(strength: number)
	if not Ui.calm() then
		thump = math.max(thump, strength * Settings.of(Players.LocalPlayer, "Shake") / 100)
	end
end

local function drawFear(dt: number, beasts: { Beast })
	local player = Players.LocalPlayer
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	thump *= math.exp(-9 * dt)
	if humanoid then
		local own = player.CameraMode == Enum.CameraMode.LockFirstPerson
		local low = if own then GaitController.Low() * RunConfig.View.Crouch else 0
		local seated = own and humanoid.SeatPart ~= nil
		local id, drives = Vehicles.of(if seated then player:GetAttribute("Ride") else nil)
		local tall = GearFxPromotion.Eyes(dt)
		local sit = if id and drives then Vehicles.List[id].sit else nil -- over the steering wheel instead of into it
		local eyes = Rides.Eyes[if seated and humanoid.SeatPart then humanoid.SeatPart:GetAttribute("Ride") or "" else ""] or Vector3.new(0, sit or 0, if seated and not sit then -RunConfig.View.Lean else 0)
		humanoid.CameraOffset = eyes + Vector3.new(0, (if thump > 0.01 then -0.45 * thump * math.cos(thump * 9) else 0) - low + tall, 0)
	end
	local fear = 0
	if root and humanoid and humanoid.Health > 0 and State.get("Phase") == "Contract" then
		for _, beast in beasts do
			fear = math.max(fear, (HUNTS[beast.mode] or 0) * math.clamp(1.25 - (root.Position - beast.at).Magnitude / 100, 0, 1))
		end
	end
	MoodController.Fear = fear
	local sound = beat
	if fear > 0.02 and not sound then
		sound = Sfx.make("ShopHeartbeat", 0)
		sound.Looping = true
		sound:Play()
		beat = sound
	end
	if sound then
		sound.Volume += (fear * 0.9 - sound.Volume) * (1 - math.exp(-3 * dt))
		sound.PlaybackSpeed = 0.95 + fear * 0.4
		if fear < 0.02 and sound.Volume < 0.02 then
			sound:Destroy()
			beat = nil
		end
	end
end

function MoodController.Start()
	local player = Players.LocalPlayer
	player.CameraMaxZoomDistance = 14
	buildTorch()
	GearFxPromotion.Thump = MoodController.Thump
	player:GetAttributeChangedSignal("InCinematic"):Connect(dress)
	workspace.ChildAdded:Connect(function(map)
		if map.Name == "ContractMap" then
			task.defer(enter, map)
		end
	end)
	workspace.ChildRemoved:Connect(leave)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	for tag, add in { ShopLamp = addLamp, ShopAlarm = addAlarm, ShopMist = Fx.Mist } :: { [string]: (Instance) -> () } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(add)
		for _, part in CollectionService:GetTagged(tag) do
			task.spawn(add, part)
		end
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(part)
			for _, list in { lamps, alarms } :: { { any } } do
				for i = #list, 1, -1 do
					if list[i].part == part then
						table.remove(list, i)
					end
				end
			end
		end)
	end
	State.on({ "Target" }, function()
		local target = State.get("Target")
		local sheet = State.list("Sheet")
		if shop and not closedAt and target and target ~= "Loose" and not (sheet and sheet.extra and (sheet.extra.free or sheet.extra.lasting)) then -- where nothing has to be done, nothing closes
			close()
		end
	end)
	local wait = 0
	RunService.PreRender:Connect(function(dt)
		local beasts = hunters()
		dress()
		drawSky(dt)
		drawHeadlamps()
		drawFear(dt, beasts)
		wait += dt
		if (shop or #lamps > 0) and wait > 1 / 20 then
			wait = 0
			drawLamps(os.clock(), beasts)
		end
	end)
end

return MoodController
