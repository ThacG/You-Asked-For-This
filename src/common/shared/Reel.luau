--!strict
-- A short film as plain data. The server sends it at the moment it is shown, see Notes.reel, and ReelController plays it. In here is only
-- what can be worked out from the time: where the camera is, where everything stands, who says what. Pure rules, and no film of its own.
--   length                                         seconds
--   shots   { t, from, to, fov, till, ease }       the camera, from one CFrame to another. till: its fov at the end
--   set     what stands there, see Row             all places count from the middle of the stage
--   lines   { t, seconds, name, text }             every word that is said, and what can only be heard
--   sounds  { t, sound, loud }
--   covers  { t, clear, color }                    fades over everything. clear: 1 is open, 0 is shut
--   lights  { t, ambient, bright, haze }           haze { from, to, color }: what is far away fades into it
--   phase   it ends as soon as the run is in another phase than this
local Reel = {}

Reel.Most = { length = 60, set = 500, shots = 40, lines = 40, sounds = 40, covers = 40, lights = 40 } :: { [string]: number }

export type Key = { t: number, at: CFrame?, clear: number?, size: Vector3?, color: Color3?, glow: number?, ease: string? }
-- on: it moves with that row. instead: only there when the model of that row is missing on this device. piece: folder in ReplicatedStorage and
-- name. flame: { wide, long } engine fire that shoots down from it while it is not clear. door: a capsule is shut until this second.
-- paper: a picture that covers it all over, in tiles of 12 studs. model: a name among the things sent along. figure: a body that moves by itself, with shade all in the colour of the row. person: a player's character.
export type Row = {
	name: string?, at: CFrame?, clear: number?, size: Vector3?, color: Color3?, glow: number?, keys: { Key }?, on: string?, instead: string?,
	shape: string?, material: string?, piece: { string }?, model: string?, scale: number?, figure: string?, shade: boolean?, mood: string?, person: number?, sits: boolean?,
	text: string?, ink: Color3?, face: string?, hand: boolean?, light: { range: number, color: Color3 }?, outline: Color3?, rain: boolean?,
	flame: { number }?, door: number?, paper: string?,
}
export type Shot = { t: number, from: CFrame, to: CFrame?, fov: number?, till: number?, ease: string? }
export type Line = { t: number, seconds: number, name: string?, text: string }
export type Film = {
	length: number, set: { Row }, shots: { Shot }, lines: { Line }, sounds: { { t: number, sound: string, loud: number? } },
	covers: { { t: number, clear: number, color: Color3? } }, lights: { { t: number, ambient: Color3, bright: number?, haze: { from: number, to: number, color: Color3 }? } }, phase: string?, crate: string?,
}
export type Look = { at: CFrame, clear: number, size: Vector3, color: Color3, glow: number }

function Reel.ease(u: number, how: string?): number
	local x = math.clamp(u, 0, 1)
	if how == "Linear" then
		return x
	elseif how == "In" then
		return x * x
	elseif how == "Out" then
		return 1 - (1 - x) * (1 - x)
	elseif how == "Hold" then
		return if x < 1 then 0 else 1
	end
	return x * x * (3 - 2 * x)
end

local function early(a: any, b: any): boolean
	return a.t < b.t
end

-- A film that can be played, or nothing. Everything is in the order of time afterwards, and nothing goes on for longer than it may.
function Reel.clean(raw: any): Film?
	if type(raw) ~= "table" or type(raw.length) ~= "number" or raw.length ~= raw.length or raw.length <= 0 or type(raw.shots) ~= "table" then
		return nil
	end
	local film: any = { length = math.min(raw.length, Reel.Most.length), phase = raw.phase, crate = raw.crate }
	for _, name in { "set", "shots", "lines", "sounds", "covers", "lights" } do
		local list = {}
		for _, item in if type(raw[name]) == "table" then raw[name] else {} do
			if type(item) == "table" and (name == "set" or type(item.t) == "number") and #list < Reel.Most[name] then
				table.insert(list, item)
			end
		end
		if name ~= "set" then
			table.sort(list, early)
		end
		film[name] = list
	end
	for i, row in film.set do
		if type(row.keys) == "table" then
			local copy = table.clone(row)
			copy.keys = table.clone(row.keys)
			table.sort(copy.keys, early)
			film.set[i] = copy
		end
	end
	for _, shot in film.shots do
		if typeof(shot.from) ~= "CFrame" then
			return nil
		end
	end
	return if #film.shots > 0 then film else nil
end

local function last(list: { any }, t: number): (any, any) -- what began last, and what comes after it
	local now, after = list[1], nil
	for _, item in list do
		if item.t <= t then
			now = item
		else
			after = item
			break
		end
	end
	return now, if now == after then list[2] else after
end

-- still: no camera moves, each shot stands where its move would be halfway.
function Reel.camera(film: Film, t: number, still: boolean?): (CFrame, number)
	local shot, after = last(film.shots, t)
	local long = (if after then after.t else film.length) - shot.t
	local u = if still then 0.5 else Reel.ease((t - shot.t) / math.max(long, 0.01), shot.ease)
	local fov = shot.fov or 60
	return if shot.to then shot.from:Lerp(shot.to, u) else shot.from, fov + ((shot.till or fov) - fov) * u
end

local ZERO: { [string]: any } = { at = CFrame.identity, clear = 0, size = Vector3.one, color = Color3.new(1, 1, 1), glow = 1 }
local function mix(a: any, b: any, u: number): any
	return if type(a) == "number" then a + (b - a) * u else a:Lerp(b, u)
end

-- How one thing looks at this moment. Each of its sides goes from key to key on its own.
function Reel.look(row: Row, t: number): Look
	local out: { [string]: any } = {}
	for name, plain in ZERO do
		local value, since = (row :: any)[name], 0
		if value == nil then
			value = plain
		end
		for _, key in row.keys or {} :: { Key } do
			local goal = (key :: any)[name]
			if goal ~= nil then
				if key.t <= t then
					value, since = goal, key.t
				else
					value = mix(value, goal, Reel.ease((t - since) / math.max(key.t - since, 0.01), key.ease))
					break
				end
			end
		end
		out[name] = value
	end
	return out :: any
end

function Reel.line(film: Film, t: number): Line?
	local now: Line? = nil
	for _, line in film.lines do
		if line.t <= t and t < line.t + line.seconds then
			now = line
		end
	end
	return now
end

function Reel.cover(film: Film, t: number): (number, Color3)
	if #film.covers == 0 then
		return 1, Color3.new()
	end
	local now, after = last(film.covers, t)
	local color = now.color or Color3.new()
	if not after or t < now.t then
		return now.clear, color
	end
	return now.clear + (after.clear - now.clear) * Reel.ease((t - now.t) / math.max(after.t - now.t, 0.01)), if after.clear < now.clear then after.color or color else color
end

function Reel.light(film: Film, t: number): (Color3?, number, { from: number, to: number, color: Color3 }?)
	if #film.lights == 0 then
		return nil, 0, nil
	end
	local now = last(film.lights, t)
	return now.ambient, now.bright or 0, now.haze
end

return Reel
