--!strict
-- The troll. He sits where most ways lead through and holds out his hand. Any one thing lets the whole crew pass for a minute. Whoever
-- squeezes past without paying flies back, and then owes him two. Other monsters have to pay as well, and never have anything.
-- Hunter runs this, numbers in Kinds.Toll. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Troll = {}
local CAPSULE = { x = 0, z = 0 }

-- The spot that most ways from the capsule to the rooms come through.
function Troll.post(floor: Grid.Floor, rooms: { Grid.Point }, fallback: Grid.Point): Grid.Point
	local rules, count, best, most = Kinds.Toll, {} :: { [string]: any }, fallback, 0
	local id = Grid.nearest(floor, 0, 20)
	local start = if id then Grid.at(floor, id) else { x = 0, z = 20 }
	for _, room in rooms do
		if Grid.Storey(room.z) ~= Grid.Storey(start.z) or Brain.away(room, CAPSULE) < rules.door then
			continue
		end
		local way, at, used = Grid.path(floor, start, room) or {}, start, {} :: { [string]: boolean }
		for _, corner in way do
			local far = math.max(Brain.away(at, corner), 0.1)
			for t = 0, far, 4 do
				local x, z = at.x + (corner.x - at.x) * t / far, at.z + (corner.z - at.z) * t / far
				local key = `{x // 6},{z // 6}`
				if not used[key] and Brain.away({ x = x, z = z }, CAPSULE) > rules.door + 4 and Brain.away({ x = x, z = z }, room) > 10 then
					used[key] = true
					local one = count[key] or { n = 0, x = x, z = z }
					count[key] = one
					one.n += 1
					local score = one.n - Brain.away(one, CAPSULE) / 1000 -- of two that are just as busy, the one closer to home
					if score > most then
						best, most = { x = one.x, z = one.z }, score
					end
				end
			end
			at = corner
		end
	end
	return best
end

function Troll.open(mind: any, now: number): boolean
	return now < (mind.paid or 0)
end

function Troll.owes(mind: any): number
	return mind.owed or 1
end

-- Somebody puts a thing into his hand. True once the way is free.
function Troll.pay(mind: any, now: number): boolean
	mind.owed = math.max(0, Troll.owes(mind) - 1)
	if mind.owed > 0 then
		table.insert(mind.events, { "More" })
		return false
	end
	mind.owed, mind.paid = 1, now + Kinds.Toll.passes
	table.insert(mind.events, { "Paid" })
	Brain.become(mind, now, "Pass")
	return true
end

function Troll.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Toll, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	mind.post = mind.post or { x = mind.x, z = mind.z }
	mind.came, mind.broke = mind.came or {}, mind.broke or {}
	if Manners.resting(mind, now) then
		return
	elseif Brain.away(mind, mind.post) > 1.5 then -- something moved him, so he goes back to his door
		Brain.become(mind, now, "Roam")
		if Brain.arrived(mind) then
			Manners.go(mind, world, mind.post, row.roam)
		end
		return
	end
	if Troll.open(mind, now) then
		Brain.become(mind, now, "Pass")
		return
	end
	local asked, near = nil, rules.asks
	for _, one in world.people do
		local gap = Brain.away(one, mind.post)
		if gap > rules.stops then
			if gap <= rules.asks then
				mind.came[one.id] = { x = one.x, z = one.z } -- so he knows which way to throw them
			end
			if gap > rules.asks then
				mind.broke[one.id] = nil
			end
			if gap < near then
				asked, near = one, gap
			end
			-- Nothing to give at all: wait in front of him, and he sighs and looks the other way.
			if gap <= rules.asks and (one.load or 0) == 0 and one.speed < 1.5 then
				mind.broke[one.id] = mind.broke[one.id] or now
				if now - mind.broke[one.id] >= rules.sighs then
					mind.broke, mind.paid = {}, now + rules.mercy
					table.insert(mind.events, { "Sigh" })
					Brain.become(mind, now, "Pass")
					return
				end
			else
				mind.broke[one.id] = nil
			end
		elseif now >= (mind.shoved or 0) then
			mind.shoved, mind.owed, mind.broke = now + row.attack.rest, rules.fine, {}
			mind.face = math.atan2(one.x - mind.x, one.z - mind.z)
			local back = mind.came[one.id] or one
			table.insert(mind.events, { "Shove", one.id, back.x, back.z } :: any)
			Brain.say(mind, "Attack", 50, world)
			Brain.become(mind, now, "Shove")
			return
		end
	end
	for i, other in world.others or {} do -- the rule is for everybody
		if Brain.away(other, mind.post) <= rules.stops and now >= (mind.bounced or 0) then
			mind.bounced = now + row.attack.rest
			table.insert(mind.events, { "Bounce", i, other.x, other.z } :: any)
			Brain.say(mind, "Attack", 50, world)
			Brain.become(mind, now, "Shove")
			return
		end
	end
	if mind.mode == "Shove" and now - mind.since < 0.8 then
		return
	end
	if asked then
		if mind.mode ~= "Toll" then
			table.insert(mind.events, { "Ask" })
		end
		mind.face = math.atan2(asked.x - mind.x, asked.z - mind.z)
		Brain.become(mind, now, "Toll")
	else
		Brain.become(mind, now, "Wait")
	end
end

function Troll.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

return Troll
