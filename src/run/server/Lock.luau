--!strict
local Run = game:GetService("ReplicatedStorage").Run
local Config = require(Run.RunConfig)
local Fit = require(Run.Fit)
local Tricks = require(Run.Tricks)
local Grid = require(script.Parent.Creatures.Grid)
local DepthMap = require(script.Parent.DepthMap)
local Lock = {}
Lock.Order = { "Keycards", "Generators", "Code", "Weight", "Bait" }
local wild = { Beach = true, Desert = true, Forest = true, Graveyard = true, Farm = true, Castle = true, Arctic = true, Circus = true, Candyland = true, Volcano = true, Underwater = true, Moon = true, Jungle = true, Zoo = true, ThemePark = true } :: { [string]: boolean }

-- What moves in a way of its own, such as the ball, the train and the toy car, cannot wait in a crate.
local LOOSE = { Ball = true, Follow = true, Race = true, Trust = true, Shell = true, Falls = true, Podium = true, Slow = true, Cross = true, Key = true } :: { [string]: boolean }
function Lock.fits(target: string): boolean
	local row = Tricks.List[target]
	return not (row and LOOSE[row.trick])
end

function Lock.choose(seed: number, place: string, target: string, outside: boolean, force: string?): string?
	if force == "Off" then
		return nil
	end
	local body = Fit.Rows.Targets[target]
	if outside or not body or body.outside or body.high > Fit.Arms or body.wide > Fit.Arms then
		return "Bait"
	end
	if force and table.find(Lock.Order, force) then
		return force
	end
	local list = if wild[place] then { "Bait", "Weight", "Bait", "Keycards" } else Lock.Order
	return list[Random.new(seed + 301):NextInteger(1, #list)]
end

-- How deep the things are that stand against a wall.
Lock.Deep = { Keycards = 1, Generators = 3, Code = 0.5 } :: { [string]: number }

function Lock.new(kind: string, crew: number, sites: any)
	local count = Config.LockPieces[kind][crew]
	local s = { kind = kind, need = count, have = 0, open = false, crate = DepthMap.take(sites), parts = {} :: { any }, used = {} :: { [number]: boolean } }
	if not s.crate then
		return nil
	end
	for _ = 1, count do
		local p = DepthMap.take(sites, false, Lock.Deep[kind])
		if not p then
			return nil
		end
		table.insert(s.parts, p)
	end
	if kind == "Weight" then
		s.need *= Config.ScaleUnit
	end
	return s
end

function Lock.add(s: any, index: number, value: number?): boolean
	if s.open or s.used[index] then
		return false
	end
	if s.kind == "Weight" then
		if not value or value <= 0 then
			return false
		end
		s.have += value
	else
		s.have += 1
	end
	s.used[index] = true
	if s.have >= s.need and s.kind ~= "Bait" then
		s.open = true
	end
	return true
end
function Lock.lay(s: any): boolean
	if s.kind ~= "Bait" or s.open or s.have < s.need then
		return false
	end
	s.open = true
	return true
end

-- A legal solo route. The scale needs one trip per load, even with no pockets free.
function Lock.measure(s: any, sites: any): number
	local at = { x = 0, z = 0 }
	local seconds = 0
	local function leg(to: any, speed: number)
		local path = if sites.floor then Grid.path(sites.floor, at, to) else { to }
		assert(path, "Disconnected lock")
		for _, p in path do
			local dx, dz = Grid.between(at, p)
			seconds += math.sqrt(dx * dx + dz * dz) / speed
			at = p
		end
		local dx, dz = Grid.between(at, to)
		seconds += math.sqrt(dx * dx + dz * dz) / speed
		at = to
	end
	for _, p in s.parts do
		leg(p, Config.Speed.Walk)
		seconds += if s.kind == "Generators" then Config.StartGenerator else 2
		if s.kind == "Weight" then
			leg(s.crate, Config.Speed.Carry)
			seconds += 2
		end
	end
	leg(s.crate, Config.Speed.Walk)
	seconds += if s.kind == "Code" then 6 else 2
	leg({ x = 0, z = 0 }, Config.Speed.Carry)
	return math.ceil(seconds)
end
return Lock
