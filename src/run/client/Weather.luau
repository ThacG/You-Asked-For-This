--!strict
-- Sun, air and clouds of the open places. Every place has a day, the dusk that falls once the target is caught, and the dark, when the
-- sun itself fails. Fog and storms go on top. Whatever changes glides from one to the other, and all of it is put back at the end.
-- MoodController calls this, only looks.
local Lighting = game:GetService("Lighting")

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Weather = {}

-- light: Lighting. air: Atmosphere. clouds: Clouds in the terrain.
type Look = { light: { [string]: any }, air: { [string]: any }, clouds: { [string]: any } }
-- sky: painted faces from vfx, which carry their own sun and clouds. lean: how far north the place lies, so the light comes from the painted sun.
type Place = { day: Look, dusk: Look, dark: Look, storm: Look?, drone: string?, loud: number?, sky: string?, lean: number?, moon: number? }
local hex = Color3.fromHex

local function look(ambient: string, outdoor: string, bright: number, clock: number, density: number, haze: number, color: string, decay: string, glare: number, cover: number, cloud: string, exposure: number?): Look
	return {
		light = { Ambient = hex(ambient), OutdoorAmbient = hex(outdoor), Brightness = bright, ClockTime = clock, EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 0.8, FogEnd = 100000, FogStart = 0, ExposureCompensation = exposure or 0 },
		air = { Density = density, Offset = 0.1, Color = hex(color), Decay = hex(decay), Glare = glare, Haze = haze },
		clouds = { Cover = cover, Density = 0.35, Color = hex(cloud) },
	}
end

Weather.Places = {
	-- A low sun over far mesas and the wall of a storm. SUN in vfx/DesertSky/assets.py is where a clock of 7.4 puts it. The dark is an eclipse.
	Desert = {
		day = look("5A4654", "8E6E74", 3.2, 7.4, 0.24, 1.1, "E8A070", "A8604E", 0.2, 0, "FFF3E2"),
		dusk = look("40303F", "5E434F", 1.9, 6.9, 0.32, 1.9, "D8765A", "6E3448", 0.4, 0, "F0A080"),
		dark = look("14131E", "1A1926", 0.12, 0.2, 0.42, 1.2, "2A2A3C", "0E0E18", 0, 0, "2A2838"),
		storm = look("6E5236", "8A6844", 1.1, 7.4, 0.78, 10, "C48A4E", "9A6230", 0, 0, "B88850"),
		sky = "Desert", lean = 78,
		drone = "RoomDesert", loud = 0.4,
	},
	-- A big moon over the hollow tree, blue air between the trunks. Lamps and fires are the only warm thing. Set in play, beside the concept.
	-- Late afternoon by the sea: golden sand, long shadows, white clouds.
	Beach = {
		day = look("7A6A6C", "A4949C", 2.7, 15.6, 0.24, 0.9, "D6E6F2", "E8C79A", 0.1, 0.56, "FFF6EA", -0.06),
		dusk = look("70586A", "967880", 1.7, 17.9, 0.3, 1.8, "FFC79A", "B8687A", 0.4, 0.5, "FFC6A4"),
		dark = look("141724", "1C2434", 0.14, 0.2, 0.4, 1.2, "2A3448", "10141E", 0, 0.3, "2A3040"),
		drone = "RoomBeach", loud = 0.35,
	},
	Forest = {
		day = look("56607A", "7E90B8", 4, 2.5, 0.36, 2, "4A6A92", "26344E", 0.2, 0, "4A5C7C", 0.25),
		dusk = look("404A64", "5C6C94", 2.6, 2.9, 0.42, 2.4, "3C547C", "1E2A42", 0.2, 0, "3A4A68", 0.1),
		dark = look("10141F", "161C2A", 0.12, 0.2, 0.46, 1.6, "1C2538", "0A0E18", 0, 0, "1C2436"),
		lean = 81, moon = 20,
		drone = "RoomForest", loud = 0.35,
	},
	-- A blue evening in the rain. The windows and the lamps are the only warm thing, and it only gets darker from here.
	City = {
		day = look("525A84", "7480B4", 1.9, 18.15, 0.34, 1.9, "7C8CC8", "38427C", 0.1, 0.78, "6A76A4", 0.1),
		dusk = look("424A70", "5E6A98", 1.4, 18.6, 0.4, 2.3, "56649C", "28305C", 0.1, 0.8, "4C5884", 0.12),
		dark = look("13131F", "1B1A2B", 0.12, 0.2, 0.42, 1.4, "26223A", "0D0B19", 0, 0, "231F36"),
		moon = 14,
		drone = "RoomCity", loud = 0.35,
	},
	-- A warm evening at harvest time: a low sun over the corn, long shadows, gold in the air.
	Farm = {
		-- The sun is painted into the evening sky here too, so the clock stays near 17.2.
		day = look("6E5458", "A08078", 3, 17.2, 0.25, 1.3, "F0B080", "9A5A60", 0.3, 0, "FFE9CC", 0.02),
		dusk = look("4C3E58", "705C78", 1.8, 17.35, 0.34, 2, "B87888", "553A62", 0.35, 0, "F0B490", 0.05),
		dark = look("14141E", "1C1B28", 0.12, 0.2, 0.44, 1.4, "28243A", "0E0C18", 0, 0, "262234"),
		sky = "Harvest", lean = 30, moon = 16,
		drone = "RoomForest", loud = 0.3, -- until it has a sound of its own
	},
	-- Night over the fair: warm bulbs below, dark blue above. The moon is painted in vfx/MoonSky, and the clock puts the sun where it is.
	Circus = {
		day = look("4A4C74", "6A74AC", 0.8, 15.7, 0.25, 1.2, "3E4A80", "1C2348", 0, 0, "4A4264", 0.05),
		dusk = look("3A3A5C", "535888", 0.5, 15.8, 0.32, 1.6, "303A68", "161B3A", 0, 0, "3A3454", 0.02),
		dark = look("12111C", "191726", 0.12, 0.2, 0.42, 1.4, "221C36", "0A0814", 0, 0, "1C182C"),
		sky = "Moon", lean = 60,
		drone = "RoomCircus", loud = 0.35,
	},
	-- A golden evening over sweets: warm sun low on one side, pink on the horizon.
	Candyland = {
		day = look("8A6A78", "C89AA8", 2.8, 16.9, 0.24, 1.2, "F0B8A8", "B07898", 0.3, 0, "FFE8D8", 0.03),
		dusk = look("6A4A68", "A87890", 2, 17.2, 0.3, 1.8, "D8909A", "7A5080", 0.35, 0, "F0C0B8", 0.05),
		dark = look("14121C", "1E1A28", 0.12, 0.2, 0.42, 1.4, "261E34", "0C0814", 0, 0, "201828"),
		sky = "Harvest", lean = 34,
		drone = "RoomCircus", loud = 0.25, -- until it has a sound of its own
	},
	-- Turquoise water over warm sand. The surface with its net of light is painted in vfx/SeaSky, DeepController hangs shafts of light into it.
	Underwater = {
		day = look("4C7E90", "74B0B8", 2, 13.5, 0.36, 1.2, "1F8C9C", "0E5866", 0, 0, "C8F0FF", 0.02),
		dusk = look("365E78", "4A8296", 1.35, 14, 0.42, 1.8, "1A6478", "0A3A4C", 0, 0, "B0E0F4", 0),
		dark = look("0C1C2A", "122838", 0.12, 14, 0.5, 2.4, "0E2E44", "04101C", 0, 0, "18344A"),
		sky = "Sea", lean = 40,
		drone = "RoomForest", loud = 0.3, -- until it has a sound of its own
	},
	-- Dusk inside an old crater: a violet evening over it, some ash in the air and the glow of the lake from below.
	Volcano = {
		day = look("6E4A58", "98687A", 2.6, 17, 0.26, 1.3, "D88A90", "7A4878", 0.3, 0, "FFE0D0", 0.03),
		dusk = look("54384A", "7E5464", 1.8, 17.3, 0.33, 1.9, "B06A74", "56345C", 0.35, 0, "F0B8A8", 0.05),
		dark = look("17120F", "241A18", 0.12, 0.2, 0.46, 1.6, "3A2420", "120C0A", 0, 0, "3A241C"),
		sky = "Harvest", lean = 34,
		drone = "RoomDesert", loud = 0.4,
	},
	-- A golden evening in the rainforest: the sun low between giant trees, haze over the gorge and green shade.
	Jungle = {
		day = look("7A8460", "C0B080", 2.9, 16.8, 0.3, 1.6, "F0DCA0", "9AAE6A", 0.3, 0, "FFF0D0", 0.03),
		dusk = look("5A6448", "9C8A60", 2, 17.2, 0.34, 2, "D8B478", "6A7A4C", 0.35, 0, "F0D0A0", 0.05),
		dark = look("10160F", "1A2018", 0.12, 0.2, 0.44, 1.5, "1E2A1C", "0A100A", 0, 0, "1C2818"),
		sky = "Golden", lean = 34, -- haze over green hills, painted in vfx/EveningSky
		drone = "RoomForest", loud = 0.35,
	},
	-- A clear night with a full moon over wet paths, warm lamps and the green iron of the aviary.
	Zoo = {
		day = look("48526E", "6878A4", 0.95, 15.7, 0.25, 1.2, "3A4E7C", "182446", 0, 0, "46506C", 0.03),
		dusk = look("38405A", "525F88", 0.6, 15.8, 0.32, 1.6, "2C3C66", "121B38", 0, 0, "343C54", 0),
		dark = look("11131C", "181B28", 0.12, 0.2, 0.42, 1.4, "1C2238", "0A0C16", 0, 0, "1A1E2E"),
		sky = "Moon", lean = 60,
		drone = "RoomForest", loud = 0.3, -- until it has a sound of its own
	},
	-- Night over wet paving, a full moon, a little fog between the rides and bulbs everywhere.
	ThemePark = {
		day = look("4A4A66", "6C6C98", 0.9, 15.8, 0.3, 1.5, "3C4470", "1C1E42", 0, 0, "4C4A68", 0.03),
		dusk = look("3A3854", "56547E", 0.55, 15.9, 0.36, 1.9, "302F5A", "16152F", 0, 0, "38364F", 0),
		dark = look("12111C", "1A1828", 0.12, 0.2, 0.44, 1.5, "1E1C36", "0B0A16", 0, 0, "1C1A2C"),
		sky = "Moon", lean = 60,
		drone = "RoomThemePark", loud = 0.3,
	},
	-- Black sky and a hard white sun: no air, so no haze and no clouds. The big blue planet is drawn by MoonController.
	Moon = {
		day = look("50546E", "7C809C", 2.4, 14.5, 0, 0, "101018", "08080E", 0, 0, "FFFFFF"),
		dusk = look("3A3E58", "585C7A", 1.5, 16.4, 0, 0, "101018", "08080E", 0, 0, "FFFFFF"),
		dark = look("12131E", "1A1C2A", 0.12, 0.2, 0, 0, "08080E", "040408", 0, 0, "101018"),
		sky = "Lunar", lean = 40, -- black, with the blue planet straight ahead. Painted in vfx/LunarSky
		drone = "RoomStation", loud = 0.25,
	},
	-- A clear polar night: deep blue, a big moon on the snow. Moon and northern lights are painted in vfx/PolarSky, and the clock puts the sun where that moon is.
	Arctic = {
		day = look("46567E", "6E8CC4", 1.1, 15.7, 0.26, 1.2, "3E5E92", "182A4C", 0, 0, "3C5478", 0),
		dusk = look("364468", "546E9E", 0.7, 15.8, 0.32, 1.6, "2E4C7E", "122040", 0, 0, "2E4468", -0.05),
		dark = look("10141F", "161E30", 0.12, 0.2, 0.42, 1.4, "1A2640", "080C18", 0, 0, "18203A"),
		sky = "Aurora", lean = 60, moon = 18,
		drone = "RoomForest", loud = 0.3, -- until it has a sound of its own
	},
	-- Sunset behind the keep: violet above, orange below, and fire in every basket.
	Castle = {
		day = look("5C4E62", "8A748C", 2.7, 17.2, 0.25, 1.3, "E0987C", "7A4C6A", 0.3, 0, "FFE4D0", 0.02),
		dusk = look("40385A", "64527A", 1.7, 17.35, 0.34, 2, "A86C84", "46325A", 0.35, 0, "E0AEB0", 0.05),
		dark = look("13141F", "1B1B2A", 0.12, 0.2, 0.44, 1.4, "24203A", "0D0B18", 0, 0, "241F34"),
		sky = "Harvest", lean = 30, moon = 16,
		drone = "RoomCastle", loud = 0.35,
	},
	-- Dusk that never ends: orange behind the hills, violet above, a big moon, and fog around your knees, see OutdoorController.
	Graveyard = {
		-- The sun is painted into vfx/EveningSky, so the clock has to stay near 17.2.
		day = look("5E4C62", "8A7088", 2.7, 17.2, 0.27, 1.5, "D88E78", "70486E", 0.3, 0, "FFE6D2", 0.02),
		dusk = look("40385A", "5E4E76", 1.7, 17.35, 0.36, 2.1, "9A6484", "40305A", 0.35, 0, "D8A8B8", 0.05),
		dark = look("12131F", "1A1A2A", 0.12, 0.2, 0.46, 1.6, "221F36", "0C0A18", 0, 0, "221E34"),
		sky = "Dusk", lean = 30,
		drone = "RoomGraveyard", loud = 0.35,
	},
} :: { [string]: Place }

Weather.Inside = 0 -- 1 inside a building of stone, where neither sun nor sand gets in, see PyramidController
local indoors = 0 -- what it was a frame ago
Weather.Dim = 0 -- 0 by day, 1 when nobody sees anything without a lamp
local before: { [any]: { [string]: any } }?
local sky: Sky?, air: Atmosphere?, clouds: Clouds?
local now: Look?

local function toward(from: any, to: any, share: number): any
	return if type(to) == "number" then from + (to - from) * share else (from :: Color3):Lerp(to, share)
end

local function mix(a: Look, b: Look, share: number): Look
	local new: any = {}
	for part, values in a :: any do
		new[part] = {}
		for key, value in values do
			local to = (b :: any)[part][key]
			if key == "ClockTime" and math.abs(to - value) > 12 then -- the short way round midnight
				new[part][key] = (value + (to + (if to < value then 24 else -24) - value) * share) % 24
			else
				new[part][key] = toward(value, to, share)
			end
		end
	end
	return new
end

local function apply(what: Look)
	for key, value in what.light do
		(Lighting :: any)[key] = value
	end
	for item, values in { [air :: any] = what.air, [clouds :: any] = what.clouds } :: { [any]: any } do
		for key, value in values do
			item[key] = value
		end
	end
end

function Weather.clear()
	if not before then
		return
	end
	for key, value in (before :: any)[Lighting] do
		(Lighting :: any)[key] = value
	end
	for _, item in { sky, air, clouds } :: { any } do
		item:Destroy()
	end
	before, now, sky, air, clouds = nil, nil, nil, nil, nil
	Weather.Dim, indoors = 0, 0
end

-- A map that brings its own air: the same numbers as above, as text. sky "Plain" is one plain colour. bounce: how much of the sky falls back on things. Returns whether they could be used.
function Weather.learn(id: string, text: any): boolean
	local ok, place = pcall(function(): any
		local raw = game:GetService("HttpService"):JSONDecode(text)
		local new: any = { day = look(table.unpack(raw.day)), dusk = look(table.unpack(raw.dusk)), dark = look(table.unpack(raw.dark)), drone = raw.drone, loud = raw.loud, sky = raw.sky }
		for _, one in { new.day, new.dusk, new.dark } do
			one.light.EnvironmentDiffuseScale = raw.bounce or one.light.EnvironmentDiffuseScale
			one.light.EnvironmentSpecularScale = raw.bounce or one.light.EnvironmentSpecularScale
		end
		return new
	end)
	if ok then
		Weather.Places[id] = place
	end
	return ok
end

-- Called every frame while an open place is outside. evening: 0 to 1. storm and fog: how thick they are, 0 to 1.
function Weather.draw(id: string, evening: number, dark: boolean, fog: number, storm: number, dt: number)
	local place = Weather.Places[id] or Weather.Places.Beach
	local want = mix(place.day, place.dusk, evening)
	if dark then
		want = place.dark
	end
	if storm > 0 and place.storm then
		local thick = table.clone(place.storm)
		thick.light = table.clone(thick.light)
		thick.light.ClockTime = want.light.ClockTime
		if dark then
			thick.light.Brightness, thick.light.Ambient, thick.light.OutdoorAmbient = want.light.Brightness, want.light.Ambient, want.light.OutdoorAmbient
		end
		want = mix(want, thick, storm)
	end
	if fog > 0 then
		want = table.clone(want)
		want.air = table.clone(want.air)
		want.air.Density, want.air.Haze, want.air.Offset = toward(want.air.Density, 0.82, fog), toward(want.air.Haze, 6, fog), 0
	end
	if Weather.Inside > 0 then
		want = table.clone(want)
		want.light, want.air = table.clone(want.light), table.clone(want.air)
		want.light.Ambient, want.light.OutdoorAmbient = toward(want.light.Ambient, hex("241C1A"), Weather.Inside), toward(want.light.OutdoorAmbient, hex("241C1A"), Weather.Inside)
		want.light.Brightness = toward(want.light.Brightness, 0, Weather.Inside)
		want.light.EnvironmentDiffuseScale, want.light.EnvironmentSpecularScale = toward(want.light.EnvironmentDiffuseScale, 0.12, Weather.Inside), toward(want.light.EnvironmentSpecularScale, 0.25, Weather.Inside)
		want.air.Density, want.air.Haze = toward(want.air.Density, 0.1, Weather.Inside), toward(want.air.Haze, 0.2, Weather.Inside)
	end
	if not before then
		local old = {}
		for key in want.light do
			old[key] = (Lighting :: any)[key]
		end
		old.GeographicLatitude = Lighting.GeographicLatitude
		before = { [Lighting] = old }
		Lighting.GeographicLatitude = place.lean or old.GeographicLatitude
		local newSky, newAir, newClouds = Instance.new("Sky"), Instance.new("Atmosphere"), Instance.new("Clouds")
		newSky.Name, newSky.SunAngularSize, newSky.MoonAngularSize, newSky.StarCount, newSky.Parent = "OpenSky", 14, place.moon or 11, 3000, Lighting
		if place.sky then
			for _, face in { "Ft", "Bk", "Lf", "Rt", "Up", "Dn" } do
				(newSky :: any)[`Skybox{face}`] = if place.sky == "Plain" then "rbxasset://textures/SelfView/whiteRect.png" else Art.of(`Sky{place.sky}{face}.png`)
			end
			newSky.CelestialBodiesShown = false
		end
		newAir.Parent = Lighting
		newClouds.Parent = workspace.Terrain
		sky, air, clouds, now = newSky, newAir, newClouds, want
	else
		-- Through a door it is a different light at once, everything else glides.
		now = if math.abs(Weather.Inside - indoors) > 0.5 then want else mix(now :: Look, want, 1 - math.exp(-1.4 * dt))
	end
	indoors = Weather.Inside
	apply(now :: Look)
	Weather.Dim = math.max(math.clamp((1.2 - (now :: Look).light.Brightness) / 0.8, 0, 1), Weather.Inside * 0.6)
end

return Weather
