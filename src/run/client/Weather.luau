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
type Place = { day: Look, dusk: Look, dark: Look, storm: Look?, drone: string?, loud: number?, sky: string?, lean: number? }
local hex = Color3.fromHex

local function look(ambient: string, outdoor: string, bright: number, clock: number, density: number, haze: number, color: string, decay: string, glare: number, cover: number, cloud: string): Look
	return {
		light = { Ambient = hex(ambient), OutdoorAmbient = hex(outdoor), Brightness = bright, ClockTime = clock, EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 0.8, FogEnd = 100000, FogStart = 0 },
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
} :: { [string]: Place }

Weather.Inside = 0 -- 1 deep inside a building of stone, where only its own lamps give light, see PyramidController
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
	Weather.Dim = 0
end

-- Called every frame while an open place is outside. evening: 0 to 1. storm and fog: how thick they are, 0 to 1.
function Weather.draw(id: string, evening: number, dark: boolean, fog: number, storm: number, dt: number)
	local place = Weather.Places[id]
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
		newSky.Name, newSky.SunAngularSize, newSky.StarCount, newSky.Parent = "OpenSky", 14, 3000, Lighting
		if place.sky then
			for _, face in { "Ft", "Bk", "Lf", "Rt", "Up", "Dn" } do
				(newSky :: any)[`Skybox{face}`] = Art.of(`Sky{place.sky}{face}.png`)
			end
			newSky.CelestialBodiesShown = false
		end
		newAir.Parent = Lighting
		newClouds.Parent = workspace.Terrain
		sky, air, clouds, now = newSky, newAir, newClouds, want
	else
		now = mix(now :: Look, want, 1 - math.exp(-1.4 * dt))
	end
	apply(now :: Look)
	Weather.Dim = math.max(math.clamp((1.2 - (now :: Look).light.Brightness) / 0.8, 0, 1), Weather.Inside * 0.6)
end

return Weather
