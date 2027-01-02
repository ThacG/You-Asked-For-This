--!strict
-- Things that come down on the crew: rubble, parcels, feet, a tail, a beam. Each one is a zone that clients draw from the moment it is
-- announced, and that hurts when its time comes. Shapes and fairness are decided in Creatures/Giant and Surprises, in map space.
local Stop = require(script.Parent.Parent.LunchClock)
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local SmashService = require(script.Parent.SmashService)

local StrikeService = {}

StrikeService.Passed = nil :: ((string, number, number, number) -> ())? -- set by CurseService: something burning flies over this spot, this wide
StrikeService.Hit = nil :: ((Player, number, string, Vector3?) -> ())? -- set by ContractService: who, how much health, the notice, and where it pulls them

type Live = { born: number, strike: any, part: BasePart, landed: boolean, before: number, burnAt: number, over: number, opened: boolean }
local live: { Live } = {}
local map: any

local toMap = Floor.map

local function world(x: number, z: number, y: number?): Vector3
	return map.place(Vector3.new(x, y or 0, z)).Position
end

function StrikeService.Unload()
	table.clear(live)
	map = nil
end

function StrikeService.Load(new: any)
	StrikeService.Unload()
	map = new
end

-- The red pen: whatever belongs to this line goes at once, also what is about to land. Rubble and parcels are nobody's.
local OWNER = { Rubble = "Nobody", Parcel = "Nobody", Meteor = "Twist" } :: { [string]: string }
function StrikeService.Clear(blank: string)
	for i = #live, 1, -1 do
		local strike = live[i].strike
		local owner = if strike.kind == "Lava" then (if strike.why == "Lava" then "Twist" elseif strike.why == "LavaLake" then "Monster" else "Target") else OWNER[strike.kind] or "Monster"
		if owner == blank then
			live[i].part:Destroy()
			table.remove(live, i)
		end
	end
end

-- Water on everything that burns here. Lava does not care.
function StrikeService.Quench(x: number, z: number, radius: number, clock: number)
	for _, one in live do
		local strike = one.strike
		if (strike.kind == "Burn" or strike.kind == "Blaze") and one.over > clock and clock >= strike.lands and (strike.x - x) ^ 2 + (strike.z - z) ^ 2 <= radius ^ 2 then
			one.over = clock
			one.part:SetAttribute("Lasts", clock - strike.lands)
			one.part:SetAttribute("Out", clock)
		end
	end
end

-- giant: which of them does it, for the clients that draw it.
function StrikeService.Add(strike: any, giant: number?): BasePart?
	if not map or (strike.kind ~= "Peek" and not Giant.safe(strike.x, strike.z, if strike.kind == "Sweep" then 0 else strike.radius)) then
		return nil
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Zone", Vector3.new(math.max(1, strike.radius * 2), 0.1, math.max(1, strike.radius * 2)), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(world(strike.x, strike.z))
	part:SetAttribute("Radius", strike.radius)
	part:SetAttribute("Lands", strike.lands)
	part:SetAttribute("Lasts", strike.lasts)
	part:SetAttribute("Giant", giant)
	part:SetAttribute("Foot", strike.foot)
	part:SetAttribute("Hush", strike.hush) -- the body itself is heard, so the landing is not
	if strike.fromX then -- where it was thrown
		part:SetAttribute("From", world(strike.fromX, strike.fromZ))
	end
	part:SetAttribute("Size", strike.size) -- burning furniture
	part:SetAttribute("Thing", strike.thing) -- the furniture itself is what flies, see SmashController
	if strike.gap then
		part:SetAttribute("Mid", CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-math.sin(strike.gap), 0, math.cos(strike.gap))))
		part:SetAttribute("Half", strike.half)
	end
	if strike.toX then
		part:SetAttribute("To", world(strike.toX, strike.toZ))
	elseif strike.kind == "Sweep" then -- angles in the world, clockwise seen from above when way is 1
		local mid = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-math.sin(strike.mid), 0, math.cos(strike.mid)))
		part:SetAttribute("Mid", mid)
		part:SetAttribute("Half", strike.half)
		part:SetAttribute("Inner", strike.inner)
		part:SetAttribute("Outer", Giant.Tail.outer)
		part:SetAttribute("Way", -strike.way) -- the map runs mirrored
	end
	part:SetAttribute("Kind", strike.kind) -- last, because clients wait for this one
	part.Parent = map.folder
	table.insert(live, { born = workspace:GetServerTimeNow(), strike = strike, part = part, landed = false, before = strike.lands, burnAt = 0, over = strike.lands + (strike.lasts or 0), opened = false })
	return part
end

-- The same for somebody who only knows a place in the world.
function StrikeService.Drop(kind: string, at: Vector3, radius: number, wait: number, hurts: number, why: string)
	local x, z = toMap(at)
	StrikeService.Add({ kind = kind, x = x, z = z, radius = radius, lands = workspace:GetServerTimeNow() + wait, hurts = hurts, why = why })
end

local CLOSE = { Pounce = true, Burst = true, Ambush = true } :: { [string]: boolean }
local GROUND = { Zap = true, Wrap = true, Gulp = true, Breath = true } :: { [string]: boolean } -- along the ground, never up to the next floor of a house
local function hurt(one: Live, clock: number)
	local hunter = one.strike.hunter
	if hunter and (hunter.departing or hunter.gone) then return end
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if root and not (hunter and player:GetAttribute("Promoted")) and not player:GetAttribute("LunchBy") and not CapsuleService.Contains(root.Position) and StrikeService.Hit then
			local x, z = toMap(root.Position)
			local humanoid = Body.humanoid(player)
			local high = root.Position.Y - Floor.at(root.Position) - (if humanoid then humanoid.HipHeight + root.Size.Y / 2 else 3)
			if CLOSE[one.strike.kind] and CreatureService.Warm(x, z) then -- it does not jump into a fire
				continue
			end
			if GROUND[one.strike.kind] and Floor.up(root.Position) then
				continue
			end
			if Giant.hits(one.strike, x, z, high, one.before, clock) then
				StrikeService.Hit(player, one.strike.hurts, one.strike.why, if one.strike.kind == "Wrap" then world(one.strike.x, one.strike.z, 1) - root.Position else nil)
			end
		end
	end
end

-- What it does to the building.
local land: { [string]: (any, Live) -> () } = {}
function land.Rubble(strike)
	SmashService.Crush(strike.x, strike.z, strike.radius)
end
land.Parcel = land.Rubble
function land.Step(strike)
	SmashService.Roof(strike.x, strike.z, 20)
	SmashService.Breach(strike.x, strike.z, strike.radius * 2)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
	if strike.bodyX then -- its body is up there, too
		SmashService.Roof(strike.bodyX, strike.bodyZ, 20)
	end
end
function land.Bite(strike)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.6)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.8)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end

function land.Pounce(strike)
	if (strike.power or 0) >= 1 then
		SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, strike.power >= 3)
	end
end
function land.Burst(strike) -- whatever stands there flies, as far as whoever does it is strong enough
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, strike.power or 3)
end
function land.Zap() end
function land.Wrap() end
function land.Gulp() end
function land.Abduct() end
function land.Ambush() end
function land.Hurl(strike)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, strike.power or 3)
end
function land.Brew(strike) -- light things get knocked over
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.5)
end
function land.Ball(strike)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.6)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, strike.power or 3)
end
function land.Meteor(strike) -- through the roof and into the floor
	SmashService.Roof(strike.x, strike.z, 13)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.5)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.8)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end

function land.Erupt(strike) -- up through the floor, with whatever stood on it. house: a whole one
	SmashService.Roof(strike.x, strike.z, 20)
	SmashService.Breach(strike.x, strike.z, strike.radius * (if strike.house then 2 else 1.4), if strike.house then 4 else 3)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Dive(strike)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.2, 3)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.8)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Boulder(strike)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.2, 3)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.6)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Tread(strike) -- one of four feet
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Sit(strike)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Stomp(strike) -- a foot of stone, and everything above it comes along
	SmashService.Roof(strike.x, strike.z, 20)
	SmashService.Breach(strike.x, strike.z, strike.radius * 2)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Sprout(strike) -- along the whole piece, through furniture and inner walls
	local long = math.sqrt((strike.x - strike.fromX) ^ 2 + (strike.z - strike.fromZ) ^ 2)
	for off = 0, long, 4 do
		local x, z = strike.fromX + (strike.x - strike.fromX) * off / long, strike.fromZ + (strike.z - strike.fromZ) * off / long
		if Giant.safe(x, z, 4) then
			SmashService.Breach(x, z, 5, 3)
			SmashService.Crush(x, z, 2.5, true)
		end
	end
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Snatch() end
function land.Snap(strike)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.3, 3)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.7)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.9, true)
end
function land.Squeeze(strike) -- a whole house
	SmashService.Breach(strike.x, strike.z, 22, 4)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Peck(strike) -- a nose, and it goes through a cupboard
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.3, 3)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Belly(strike) -- a whole path of it, flat
	SmashService.Roof(strike.x, strike.z, 20)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.3)
	SmashService.Clear(strike.x, strike.z, strike.radius * 0.8)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Tear(strike) -- what it gets hold of comes off by HugeService
	SmashService.Breach(strike.x, strike.z, strike.radius, 4)
end
land.Scrap = land.Boulder
function land.Shock(strike) -- only what is light jumps
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.6)
end
function land.Hoist() end -- HugeService takes it away
land.Cargo = land.Boulder
function land.March(strike) -- over the small things, and through the walls of a room
	SmashService.Breach(strike.x, strike.z, strike.radius * 2, strike.power)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Tap(strike) -- a shoe
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.7)
end
function land.Flop(strike)
	SmashService.Breach(strike.x, strike.z, strike.radius * 1.6, 3)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end
function land.Crash(strike) -- HugeService takes the house down
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Inhale(strike) -- HugeService takes what it is after, and the light things go along
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.5)
end
land.Crumb = land.Rubble
land.Spout = land.Boulder
land.Squash = land.Stomp
function land.Spew(strike) -- hot enough for a cupboard
	SmashService.Roof(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius * 0.8, true)
end
function land.Lean(strike) -- a hole in the outer wall, and its door is in there
	SmashService.Breach(strike.x, strike.z, 12, 4)
	SmashService.Clear(strike.x, strike.z, strike.radius)
	SmashService.Crush(strike.x, strike.z, strike.radius, true)
end

local LOUD = { Squash = 45, Spew = 35, Inhale = 40, Crumb = 25, Spout = 55, March = 20, Tap = 18, Flop = 45, Crash = 65, Shock = 30, Hoist = 30, Cargo = 55, Peck = 30, Belly = 35, Tear = 60, Scrap = 50, Sprout = 18, Snatch = 20, Snap = 45, Squeeze = 65, Stomp = 45, Erupt = 70, Dive = 60, Boulder = 60, Tread = 35, Sit = 50, Lean = 50, Step = 45, Bite = 60, Rubble = 45, Parcel = 45, Burst = 70, Pounce = 40, Zap = 40, Meteor = 55, Ball = 60, Brew = 35, Wrap = 20, Gulp = 20, Hurl = 60, Abduct = 25, Ambush = 20 } :: { [string]: number }

local MOVES = { Roll = true, Bone = true, Bats = true, Star = true, Ring = true, Cage = true, Snowball = true, Breath = true } :: { [string]: boolean }

local function step(one: Live, clock: number)
	local strike = one.strike
	if strike.kind == "Peek" then
		if clock >= strike.lands - 0.5 and not one.opened then
			one.opened = true
			SmashService.Roof(strike.x, strike.z, 30)
		end
		return
	elseif clock < strike.lands then
		return
	elseif strike.kind == "Sweep" then
		local half, last = strike.half, one.landed
		one.landed = true
		if clock > one.over + 0.1 and last then
			return
		end
		hurt(one, clock)
		for t = one.before, math.min(clock, one.over), 0.05 do
			local turn = strike.mid + strike.way * half * (2 * math.clamp((t - strike.lands) / strike.lasts, 0, 1) - 1)
			for _, off in { 18, 28, 38 } do
				local x, z = strike.x + math.sin(turn) * off, strike.z + math.cos(turn) * off
				if Giant.safe(x, z, 8) then
					SmashService.Breach(x, z, 9)
					SmashService.Clear(x, z, 5)
					SmashService.Crush(x, z, 6, true)
				end
			end
		end
	elseif strike.kind == "Beam" then
		if clock > one.over + 0.1 and one.landed then
			return
		end
		one.landed = true
		hurt(one, clock)
		local t = math.clamp((clock - strike.lands) / strike.lasts, 0, 1)
		local x, z = strike.x + (strike.toX - strike.x) * t, strike.z + (strike.toZ - strike.z) * t
		SmashService.Roof(x, z, 10)
		SmashService.Breach(x, z, 7)
		SmashService.Clear(x, z, 4)
		SmashService.Crush(x, z, 5, true)
		if clock >= one.burnAt then -- it leaves hot crystals
			one.burnAt = clock + 0.3
			StrikeService.Add({ kind = "Burn", x = x, z = z, radius = 3, lands = clock + 0.5, lasts = Giant.Beam.burn, hurts = Giant.Hurts.Burn, why = "Burn" })
		end
	elseif MOVES[strike.kind] then -- on its way
		if clock <= one.over + 0.1 then
			one.landed = true
			hurt(one, clock)
			local t = math.clamp((clock - strike.lands) / strike.lasts, 0, 1)
			if strike.kind == "Ring" then -- everything light jumps
				SmashService.Crush(strike.x, strike.z, strike.radius * t * 0.9)
			elseif strike.kind == "Snowball" then
				local size = Giant.snow(strike.radius, t)
				SmashService.Crush(strike.x + (strike.toX - strike.x) * t, strike.z + (strike.toZ - strike.z) * t, size, size > 3)
			elseif strike.kind == "Roll" then -- a street of splinters, and through the walls of a room
				local x, z = strike.x + (strike.toX - strike.x) * t, strike.z + (strike.toZ - strike.z) * t
				SmashService.Breach(x, z, strike.radius * 1.5, 3)
				SmashService.Crush(x, z, strike.radius, true)
			elseif strike.kind == "Breath" and StrikeService.Passed then
				StrikeService.Passed("Fire", strike.x + (strike.toX - strike.x) * t, strike.z + (strike.toZ - strike.z) * t, strike.radius)
			end
		end
	elseif strike.kind == "Burn" or strike.kind == "Lava" or strike.kind == "Blaze" then
		if clock <= one.over and (not strike.cool or clock < one.over) and clock >= one.burnAt then
			one.burnAt = clock + 0.25
			hurt(one, clock)
		end
	elseif strike.kind == "March" and one.landed then -- it goes on for as long as some of it passes. gone: it stopped
		if not strike.gone and clock <= one.over and clock >= one.burnAt then
			one.burnAt = clock + 0.25
			hurt(one, clock)
		end
	elseif not one.landed then
		one.landed = true
		if strike.hurts > 0 then
			hurt(one, clock)
		end
		CreatureService.Noise("Clatter", world(strike.x, strike.z, 1), LOUD[strike.kind] or 45)
		land[strike.kind](strike, one)
	end
	one.before = clock
end

local paused: { [Live]: boolean } = {}
Stop.watch(function(inside, clock)
	local caught = {}
	for _, one in live do
		local strike = one.strike
		local at = one.part.Position
		if strike.toX and strike.lasts and strike.lasts > 0 then
			at = at:Lerp(world(strike.toX, strike.toZ), math.clamp((clock - strike.lands) / strike.lasts, 0, 1))
		elseif strike.fromX and strike.lands > clock then
			at = world(strike.fromX, strike.fromZ):Lerp(at, math.clamp(1 - (strike.lands - clock) / math.max(0.01, strike.lands - one.born), 0, 1))
		end
		if inside(at) and clock <= one.over then
			paused[one] = true
			table.insert(caught, one)
		end
	end
	return function(dt)
		for _, one in caught do
			paused[one] = nil
			one.strike.lands += dt
			one.before += dt
			one.over += dt
			one.burnAt += dt
			one.born += dt
			one.part:SetAttribute("Lands", one.strike.lands)
		end
	end
end)

function StrikeService.Step(clock: number)
	for i = #live, 1, -1 do
		local one = live[i]
		if paused[one] then continue end
		step(one, clock)
		if one.strike.cool and clock >= one.over then
			one.strike.cool(one.strike)
			one.strike.cool = nil
		end
		if clock >= one.over + 3 then
			one.part:Destroy()
			table.remove(live, i)
		end
	end
end

return StrikeService
