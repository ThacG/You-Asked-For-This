--!strict
local Run = game:GetService("ReplicatedStorage").Run
local Deep = require(game:GetService("ReplicatedStorage").Run.Deep)
local Nerve = require(Run.Nerve)
local Config = require(Run.RunConfig)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Brain = require(script.Parent.Parent.Creatures.Brain)
local Hunter = require(script.Parent.Parent.Creatures.Hunter)
local Storage = require(script.Parent.StorageService)
local World = require(script.Parent.DepthWorld)
local Service = {}
local Grid = require(script.Parent.Parent.Creatures.Grid)
local CapsuleService = require(script.Parent.CapsuleService)
local Tools = require(Run.Tools)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local shots: { any } = {}
local states: { [Model]: Nerve.State } = {}
local ctx: any
local causes = { City = "Taxi", Prison = "Gate", Circus = "Cannon", Castle = "Catapult", Museum = "Laser", Forest = "Fire", Farm = "Tractor" } :: { [string]: string }

function Service.Load(context: any)
	ctx = context
	table.clear(states)
	table.clear(shots)
end

local Lunch = require(game:GetService("ReplicatedStorage").Run.LunchRules)
function Service.Resume(animal: any, dt: number)
	local s = states[animal.model]
	if s then Lunch.shift(s, dt) end
	for _, record in shots do
		if record.owner == animal then
			record.shot.lands += dt
			record.last += dt
			record.stop += dt
		end
	end
end

local function state(animal: any): Nerve.State
	local s = states[animal.model]
	if not s then
		s = Nerve.new(animal.name)
		states[animal.model] = s
		animal.model:SetAttribute("MaxNerve", s.max)
	end
	return s
end

-- It is gone, and so is whatever it had thrown.
function Service.Forget(a: any)
	states[a.model] = nil
	for i = #shots, 1, -1 do
		if shots[i].owner == a then
			table.remove(shots, i)
		end
	end
end

function Service.Hit(a: any, now: number, source: string?, player: Player?): boolean
	if a.lunch then return false end
	a.struck = true -- something hit it, whatever it was, see Santa's sack
	if not ctx or not ctx.live or not ctx.open then
		return true
	end
	local s, m = state(a), a.mind
	if s.wake > 0 then
		return false
	end
	local cause = source or causes[ctx.sheet.spec.location] or "Trip"
	local cost, pay = Nerve.hit(s, now, cause, if player then player.UserId else nil)
	a.model:SetAttribute("LastCause", cause)
	if cost == 0 then
		local bubble = a.bubble
		bubble.Words.Text, bubble.Enabled = s.kind.joke, true
		task.delay(2, function()
			if bubble.Parent and bubble.Words.Text == s.kind.joke then
				bubble.Enabled = false
			end
		end)
		return false
	end
	if s.wake > 0 then
		Brain.stop(m)
		m.tripped, m.high, m.speed, m.until_ = true, 0, 0, s.wake
		Brain.become(m, now, if m.kind then "Rest" else "Stunned")
		table.clear(m.events)
		if m.strikes then
			table.clear(m.strikes)
		end
		a.model:SetAttribute("Mode", m.mode)
		a.model:SetAttribute("DownUntil", workspace:GetServerTimeNow() + Nerve.Down)
		a.model:SetAttribute("Orb", nil)
		a.model:SetAttribute("Aim", nil)
		local p = DepthMap.near(ctx.sites, m.x, m.z)
		if p and pay > 0 then
			Storage.Spawn("Trophy" .. a.name, math.max(1, math.round(pay * Config.TrophyShare * Config.depth(ctx.sheet.depth).reward)), ctx.map.place(Vector3.new(p.x, 0.8, p.z)))
			World.tell("Trophy", s.kind.trophy.name)
		end
		return false
	end
	return true
end

function Service.Down(a: any): boolean
	local s = states[a.model]
	return s ~= nil and s.wake > 0
end

function Service.Miss(a: any, now: number)
	if ctx then
		Nerve.miss(state(a), now)
	end
end

function Service.Mark(a: any, strike: any, now: number)
	if not ctx then
		return
	end
	local shot = table.clone(strike)
	shot.lands = now + strike.wait
	table.insert(shots, { owner = a, shot = shot, hit = {}, last = shot.lands, stop = shot.lands + (shot.lasts or 0) })
end

function Service.Blocked(why: string): boolean
	for _, record in shots do
		if record.shot.why == why and Service.Down(record.owner) then
			return true
		end
	end
	return false
end

function Service.Check(now: number, hunters: any)
	for i = #shots, 1, -1 do
		local record = shots[i]
		local a, shot = record.owner, record.shot
		if a.lunch or now < shot.lands then
			continue
		end
		if not record.done and not Service.Down(a) then
			for _, other in hunters do
				local m = other.mind
				if not other.lunch and other ~= a and not record.hit[m] and Giant.hits(shot, m.x, m.z, m.high or 0, record.last, now) then
					record.hit[m] = true
					Service.Hit(other, now, "Hunter")
				end
			end
			for _, p in a.world.people do
				if Giant.hits(shot, p.x, p.z, p.high or 0, record.last, now) then
					record.landed = true
				end
			end
			if now >= record.stop and not record.done and not record.landed then
				Service.Miss(a, now)
			end
		end
		record.last, record.done = now, now >= record.stop
		if now > record.stop + 0.5 then
			table.remove(shots, i)
		end
	end
end

function Service.Step(a: any, now: number): boolean
	if not ctx then
		return false
	end
	if ctx.signal and now >= (a.nextSignal or 0) then
		a.nextSignal = now + Config.Trouble.Beacon
		local m = a.mind
		if m.mode == "Roam" or m.mode == "Wander" or m.mode == "Search" then
			local floor = a.world.floor
			local id = Grid.nearest(floor, ctx.signal.x, ctx.signal.z)
			local path = id and Grid.path(floor, m, Grid.at(floor, id))
			if path and #path > 0 then
				Brain.follow(m, path, if m.kind then m.kind.roam * 1.4 else 9)
			end
		end
	end
	local s = state(a)
	if Nerve.step(s, now) then
		Hunter.anger(a.mind, Nerve.Warn, Nerve.Pace)
		a.model:SetAttribute("DownUntil", nil)
		a.model:SetAttribute("MaxNerve", s.max)
		a.model:SetAttribute("Rage", true)
	end
	local n = math.ceil(s.left)
	if a.model:GetAttribute("Nerve") ~= n then
		a.model:SetAttribute("Nerve", n)
	end
	if a.model:GetAttribute("Exposed") ~= (now < s.missed) then
		a.model:SetAttribute("Exposed", now < s.missed)
	end
	return s.wake > 0
end
function Service.Place(): string?
	return ctx and ctx.sheet.spec.location
end

function Service.Furniture(scene: any, by: any, x: number, z: number)
	if not ctx or not scene then
		return
	end
	for _, a in scene.hunters do
		if by ~= a.mind and Brain.away(a.mind, { x = x, z = z }) < 6 then
			Service.Hit(a, scene.now, "Furniture")
		end
	end
end

function Service.Move(hunter: any, now: any, dt: number, before: string, level: number, drag: any, warm: boolean)
	local mind = hunter.mind
	if mind.angry and not mind.kind and (mind.mode == "Windup" or mind.mode == "Snap") then
		mind.since -= dt * (1 / Nerve.Warn - 1)
	end
	hunter.brain.move(
		mind,
		hunter.world,
		dt
			* (if level >= 1 then Config.Trouble.Pace else 1)
			* (if mind.angry and not mind.kind then Nerve.Pace else 1)
			* (now.twists.pace or 1)
			* now.hunt.pace
			* (if now.map.id == "Underwater" and not (mind.kind and Deep.Water[mind.kind.own]) then Deep.Monster else 1)
			* (if drag then drag(mind.x, mind.z) else 1)
	)
	if not ctx or not ctx.live then
		return
	end
	if
		before ~= mind.mode
		and (mind.mode == "Miss" or (mind.mode == "Rest" and not mind.marked and not mind.hit and (before == "Windup" or before == "Air" or before == "Smoke")))
	then
		Service.Miss(hunter, now.now)
	end
	if before ~= mind.mode and mind.mode == "Stunned" then
		Service.Hit(hunter, now.now, if mind.slick then "Slip" else "Furniture")
	end
	if
		mind.slick
		and mind.speed > 9
		and mind.mode ~= "Air"
		and not mind.up
		and not Grid.open(hunter.world.floor, mind.x + math.sin(mind.yaw) * 3, mind.z + math.cos(mind.yaw) * 3)
		and now.now > (mind.slipped or 0)
	then
		mind.slipped = now.now + 5
		Service.Hit(hunter, now.now, "Slip")
	end
	if warm and not mind.warm then
		Service.Hit(hunter, now.now, "Fire")
	end
	mind.warm = warm
	if mind.mode ~= "Windup" and mind.mode ~= "Air" and mind.mode ~= "Smoke" then
		mind.marked = nil
	end
end

function Service.Subjects(scene: any): { any }
	local list = {}
	if scene and scene.open then
		if not scene.caught and not scene.prey.mind.lockedAway then
			table.insert(list, scene.prey)
		end
		for _, a in scene.hunters do
			if not a.lunch and not a.departing and not Service.Down(a) and a.mind.mode ~= "Gone" then
				table.insert(list, a)
			end
		end
	end
	return list
end

function Service.Apply(current: any, show: any, a: any, p: Player, cause: string, seconds: number, aim: Vector3)
	if not current or not current.open then
		return
	end
	local m = a.mind
	if a ~= current.prey and not Service.Hit(a, current.now, cause, p) then
		return
	end
	if cause == "Glove" or cause == "Horn" then
		local dir = CapsuleService.Threshold:VectorToObjectSpace(aim)
		for _ = 1, if cause == "Horn" then Tools.Blow else Tools.Push do
			local x, z = m.x - dir.X, m.z + dir.Z
			if x * x + z * z < 20 ^ 2 or not Grid.tread(a.world.floor, m, x, z) then
				break
			end
		end
	end
	Brain.stop(m)
	m.tripped, m.high, m.speed = true, 0, 0
	m.pinned = current.now + seconds
	m.until_ = m.pinned
	Brain.become(m, current.now, if a == current.prey then "Tired" elseif m.kind then "Rest" else "Stunned")
	a.model:SetAttribute("Mode", m.mode)
	show(current, a)
end

return Service
