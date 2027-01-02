--!strict
-- Out of office: for some seconds somebody is only light. Nothing can touch them, they can touch nothing, and walls do not stop them. One light
-- thing may go into the drawer with them, and the next use gives it back.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local Body = require(script.Parent.Parent.Body)
local Capsule = require(script.Parent.Parent.Services.CapsuleService)
local Creatures = require(script.Parent.Parent.Services.CreatureService)
local Storage = require(script.Parent.Parent.Services.StorageService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local Away = {}
local up = Vector3.yAxis
type Cast = { hit: number, stops: number, level: number, good: Vector3, id: number?, range: number, active: boolean, next: number }
local casts: { [Player]: Cast } = {}
local drawer: { [number]: number } = {}
local stood: { [number]: Vector3 } = {} -- where the owner of a drawer was last, in case they leave the game with it

-- A body of light collides with nothing but the floor that its own screen lays under its feet, see GearFxAway.
local Ghost, Floor = "Away", "AwayFloor"
local grouped = false
local function groups()
	if grouped then return end
	grouped = true
	for _, name in { Ghost, Floor } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then PhysicsService:RegisterCollisionGroup(name) end
	end
	for _, other in PhysicsService:GetRegisteredCollisionGroups() do
		for _, name in { Ghost, Floor } do
			PhysicsService:CollisionGroupSetCollidable(name, (other :: any).name, false)
		end
	end
	PhysicsService:CollisionGroupSetCollidable(Ghost, Floor, true)
end

local function free(at: Vector3): Vector3?
	local feet = Reach.ground(at, 14)
	if feet and Reach.inside(feet) and not Capsule.Contains(feet + up * 3) and Reach.free(feet + up * 3) and Reach.home(feet) then
		return feet
	end
	return nil
end

local function nearest(at: Vector3, fallback: Vector3): Vector3
	local here = free(at)
	if here then return here end
	for radius = 2, 12, 2 do
		for n = 1, 8 do
			local angle = n * math.pi / 4
			local spot = free(at + Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius)
			if spot then return spot end
		end
	end
	return fallback
end

-- The target, a colleague or something heavy in the arms? That does not go through a wall.
local function full(p: Player): boolean
	return p:GetAttribute("HasTarget") ~= nil or (p:GetAttribute("Carrying") ~= nil and not p:GetAttribute("Light"))
end

function Away.use(ask: Reach.Ask): string?
	local p, root = ask.player, ask.root
	if full(p) then return "GearArms" end
	if p:GetAttribute("Promoted") then return "GearNot" end
	local good = free(root.Position)
	if not good then return "GearRoom" end
	groups()
	local list = {}
	for _, item in Storage.Lying() do
		if not item.heavy and not Storage.Weight(item.id) then
			table.insert(list, { id = item.id, at = item.position })
		end
	end
	local pick = Rules.pick(list, ask.from, ask.way, ask.grade.range, 6, function(one)
		return Reach.clear(ask.from, one.at)
	end)
	local id = drawer[p.UserId]
	if id then
		local to = Reach.beside(root, root.Position + root.CFrame.LookVector, 4, true)
		if not to or not Reach.home(to) then return "GearRoom" end
		Storage.Return(id, to)
		drawer[p.UserId] = nil
		Reach.tell("OutOfOffice", "Spit", p, root.Position, ask.now, ask.level, { to = to, id = id })
	end
	local hit = ask.now + ask.grade.begins
	casts[p] = { hit = hit, stops = hit + ask.grade.lasts, level = ask.level, good = good, id = pick and pick.id, range = ask.grade.range, active = false, next = hit }
	Reach.tell("OutOfOffice", "Cast", p, root.Position, hit, ask.level, { from = ask.now, stops = hit + ask.grade.lasts, filed = pick and pick.at, id = pick and pick.id })
	return nil
end

function Away.drop(p: Player, now: number)
	local c = casts[p]
	if not c then return end
	casts[p] = nil
	if c.active then p:SetAttribute("AwayTill", nil) end -- before that it belongs to something else, such as a promotion
	local root = Body.root(p)
	local to = if root and c.active and Reach.inside(root.Position) and not Capsule.Contains(root.Position) then nearest(root.Position, c.good) else c.good
	if root and c.active then Reach.put(p, to) end
	Reach.tell("OutOfOffice", "Back", p, to, now, c.level, { to = to, id = drawer[p.UserId] })
end

function Away.step(now: number)
	for who, id in drawer do
		if not Players:GetPlayerByUserId(who) then -- gone for good, and what they filed still belongs to the crew
			drawer[who] = nil
			Storage.Return(id, stood[who])
		end
	end
	for p, c in casts do
		if now < c.next and now < c.stops then continue end
		c.next = now + 0.099
		local root = Body.root(p)
		if not root or now >= c.stops or full(p) then
			Away.drop(p, now)
			continue
		end
		if not c.active then
			if p:GetAttribute("Promoted") or not Reach.able(p, now) then Away.drop(p, now) continue end
			c.active = true
			p:SetAttribute("AwayTill", c.stops)
			Creatures.LoseSight(p)
			local at = c.id and Storage.At(c.id)
			if c.id and at and (at - root.Position - Reach.Eyes).Magnitude <= c.range and Storage.File(c.id) then drawer[p.UserId], stood[p.UserId] = c.id, c.good end
			local near = {} -- they wonder where somebody went
			for _, one in Reach.beasts() do
				if (one.at - root.Position).Magnitude < 70 then table.insert(near, one.beast.model) end
			end
			Reach.tell("OutOfOffice", "Out", p, root.Position, now, c.level, { to = root.Position, stops = c.stops, near = near, id = drawer[p.UserId] })
		end
		if Capsule.Contains(root.Position) or not Reach.inside(root.Position) or root.Position.Y < c.good.Y - 30 then
			Reach.put(p, c.good)
		else
			c.good = free(root.Position) or c.good
			stood[p.UserId] = c.good
		end
	end
end

function Away.clear()
	for p in casts do Away.drop(p, workspace:GetServerTimeNow()) end
	table.clear(drawer)
	table.clear(stood)
end

return Away
