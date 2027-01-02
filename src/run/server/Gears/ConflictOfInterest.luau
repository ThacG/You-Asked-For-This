--!strict
local Blow = require(script.Parent.Blow)
local Body = require(script.Parent.Parent.Body)
local Floor = require(script.Parent.Parent.Floor)
local Reach = require(script.Parent.Reach)
local Services = script.Parent.Parent.Services
local Capsule = require(Services.CapsuleService)
local Creatures = require(Services.CreatureService)
local Giants = require(Services.GiantService)
local Smash = require(Services.SmashService)
local Storage = require(Services.StorageService)

local Conflict = {}
local id = "ConflictOfInterest"
local flat = Vector3.new(1, 0, 1)
type Cast = { held: Humanoid?, hit: number, grade: any, way: Vector3, at: Vector3, level: number, far: number?, went: number, seen: { [any]: boolean }, next: number }
local casts: { [Player]: Cast } = {}

local function clear(at: Vector3, radius: number): boolean
	return Reach.inside(at) and Reach.safe(at, radius) and not Capsule.Contains(at)
		and ((at - Capsule.Threshold.Position) * flat).Magnitude >= 16 + radius
end

function Conflict.use(ask: Reach.Ask): string?
	local g, way = ask.grade, ask.way * flat
	if way.Magnitude < 0.01 then return "GearSteep" end
	way = way.Unit
	local at = ask.root.Position + way * 3
	if not clear(at, g.width / 2) then return "GearHome" end
	local hit = ask.now + g.begins
	casts[ask.player] = { hit = hit, grade = g, way = way, at = at, level = ask.level, went = 0, seen = {}, next = ask.now + g.still }
	Reach.tell(id, "Cast", ask.player, at, hit, ask.level, { from = ask.now, way = way, width = g.width })
	return nil
end

local function sweep(p: Player, c: Cast, now: number, to: number)
	local g, way, start = c.grade, c.way, c.at
	local radius = g.width / 2
	local function touches(pos: Vector3): boolean
		local along = math.clamp((pos - start):Dot(way), c.went, to)
		return (pos - start - way * along).Magnitude <= radius
	end
	local function side(pos: Vector3): Vector3
		local right = Vector3.new(way.Z, 0, -way.X)
		return if (pos - start):Dot(right) < 0 then -right else right
	end
	-- Fill in missed ticks so even a thin wall is hit.
	local n = math.max(1, math.ceil((to - c.went) / radius))
	for i = 1, n do
		local at = start + way * (c.went + (to - c.went) * i / n)
		local x, z = Floor.map(at)
		Smash.Crush(x, z, radius, 4)
		Smash.Clear(x, z, radius)
		Smash.Breach(x, z, g.width, 3) -- four also tears down the outside walls
		Smash.Roof(x, z, g.width)
		Giants.Flinch(x, z, radius, g.giant)
	end
	for _, item in Storage.Lying() do
		if touches(item.position) then
			local pay = Storage.Erase(item.id)
			if pay then
				Reach.tell(id, "Gone", p, item.position, now, c.level, { subject = "Loot", pay = pay, body = item.id })
			end
		end
	end
	for _, one in Reach.beasts() do
		local a = one.beast
		if not c.seen[a] and touches(one.at) then
			c.seen[a] = true
			if one.prey or (Creatures.Driver and Creatures.First() == a) then
				Blow.beast(one, side(one.at), 12, p, id, 0, c.level, now)
			else
				local x, z = Reach.edge(one.at)
				Creatures.Dunk(a, x, z, g.lasts)
				Creatures.Stick(a, g.lasts)
				Reach.tell(id, "Gone", p, one.at, now, c.level, { subject = "Monster", body = a.model, pay = 0 })
			end
		end
	end
	for _, mate in Reach.mates(p, now) do
		if not c.seen[mate.player] and touches(mate.at) then
			c.seen[mate.player] = true
			Blow.mate(id, p, mate, side(mate.at), c.level, now)
		end
	end
	c.went = to
end

local function release(p: Player, c: Cast)
	if c.held then
		Body.free(c.held, id)
		p:SetAttribute("FormsStill", nil)
		c.held = nil
	end
end

function Conflict.drop(p: Player, now: number)
	local c = casts[p]
	if c then
		casts[p] = nil
		release(p, c)
		Reach.tell(id, "Off", p, c.at + c.way * c.went, now, c.level)
	end
end

function Conflict.step(now: number)
	for p, c in casts do
		if now < c.next then continue end
		c.next = now + 0.099
		local g = c.grade
		if not c.far then
			local root = Body.root(p)
			if not root or not Reach.able(p, now) then Conflict.drop(p, now) continue end
			if now < c.hit then
				if not c.held then
					local human = Body.humanoid(p)
					if human then
						c.held = human
						Body.hold(human, id)
						p:SetAttribute("FormsStill", true)
					end
				end
				continue
			end
			p:SetAttribute("ClauseSafe", math.max(p:GetAttribute("ClauseSafe") or 0, c.hit + g.free + 0.4)) -- nothing hurts somebody who cannot see it
			c.at = root.Position + c.way * 3
			local far = 0
			for i = 0, g.range do
				if not clear(c.at + c.way * i, g.width / 2) then break end
				far = i
			end
			if far == 0 then Conflict.drop(p, now) continue end
			c.far = far
			Reach.tell(id, "Roll", p, c.at, c.hit, c.level, { way = c.way, stops = c.hit + far / g.speed, far = far, width = g.width })
		end
		if now >= c.hit + g.free then release(p, c) end
		local distance = c.far :: number
		sweep(p, c, now, math.min(distance, (now - c.hit) * g.speed))
		if c.went >= distance then Conflict.drop(p, now) end
	end
end

function Conflict.clear()
	for p in casts do Conflict.drop(p, workspace:GetServerTimeNow()) end
end

return Conflict
