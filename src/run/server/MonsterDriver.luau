--!strict
-- Drive the same hunter that tools, gear and the creature renderer already know.
local Players = game:GetService("Players")
local Shift = require(game:GetService("ReplicatedStorage").Run.MonsterShift)
local GearRules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local Grid = require(script.Parent.Creatures.Grid)
local Hunter = require(script.Parent.Creatures.Hunter)
local Siege = require(script.Parent.Creatures.Siege)
local Stimuli = require(script.Parent.Creatures.Stimuli)
local Floor = require(script.Parent.Floor)
local Body = require(script.Parent.Body)
local Services = script.Parent.Services
local Capsule = require(Services.CapsuleService)
local Creatures = require(Services.CreatureService)
local Contract = require(Services.ContractService)
local Carry = require(Services.CarryService)
local Jobs = require(Services.JobService)
local State = require(Services.StateService)
local Driver = {}
local card: any
local animal: any
local heard, swing = 0, 0
local button: string?
local helper: any

function Driver.park(player: Player)
	if not card or player.UserId ~= card.owner then return end
	if player.Character then player.Character:Destroy() end
	player.Character = nil
	if animal then player.ReplicationFocus = animal.model.PrimaryPart end
end

local function gap(x: number, z: number): number
	return math.sqrt(x*x + z*z)
end

local function fallen(m: any): number
	local near = math.huge
	for _, p in Players:GetPlayers() do
		if p.UserId == card.owner or not p.Character or Body.root(p) then continue end
		local at = p.Character:GetPivot().Position
		local x, z = Floor.map(at)
		near = math.min(near, gap(m.x - x, m.z - z))
	end
	return near
end

local function protect(a: any, now: number)
	local m = a.mind
	if not Shift.expel(card, now, gap(m.x, m.z), fallen(m)) then return end
	-- A carry can move the protected area. Find an open square even if the nest is occupied.
	local floor = a.world.floor
	local best, far = nil, 0
	for i = 1, floor.side * (floor.rows or floor.side) do
		if floor.blocked[i] then continue end
		local at = Grid.at(floor, i)
		local distance = gap(at.x, at.z)
		if distance > math.max(35, far) and fallen(at) >= Shift.Guard then
			best, far = at, distance
			if far > 85 then break end
		end
	end
	if best then m.x, m.z, m.up = best.x, best.z, nil end
	card.input, card.near, card.active, button = nil, nil, 0, nil
end

local function strike(a: any, owner: Player, special: boolean)
	local m, move = a.mind, Shift.Moves[card.kind]
	local origin = a.model.PrimaryPart.Position
	for _, p in Players:GetPlayers() do
		local root = Body.root(p)
		if p == owner or not root or Capsule.Contains(root.Position) then continue end
		local visible, up = false, nil
		for _, person in a.world.people do
			if person.id == p.UserId then visible, up = true, person.up break end
		end
		local papered = not visible and GearRules.papered(p, workspace:GetServerTimeNow()) -- a player sees the flock and may strike at it
		if not visible and not papered then continue end
		local x, z = Floor.map(root.Position)
		local dx, dz = x - m.x, z - m.z
		local d = gap(dx, dz)
		local facing = (dx * math.sin(m.yaw) + dz * math.cos(m.yaw)) / math.max(d, 0.01)
		local reach = if special then (if card.kind == "Clown" then 10 else 24) else move.reach
		local ping = if special then 0 else owner:GetNetworkPing()
		local point = { x = x, z = z, up = up, id = p.UserId }
		if not Siege.touches(a.world.floor, m, point, a.scale) then continue end -- not through the floor of a house
		if not Shift.hit(d, reach, ping, gap(x,z), Grid.sees(a.world.floor, m, point), if special then 1 else facing) then continue end
		if not special and m.kind and not Hunter.contact(m, a.world.floor, point, reach + Shift.allowance(ping)) then continue end
		if papered then -- it flies apart, and that was this blow
			p:SetAttribute("PaperHit", true)
			if not special then break end
			continue
		end
		local why = if special and card.kind == "Werewolf" then "Howled" else move.attack
		Contract.ShiftStrike(p, why, if d > 0 then (root.Position - origin).Unit else Vector3.yAxis, 1, not special)
		if not Body.root(p) then Shift.caught(card) end
		if not special then break end
	end
end

local function drive(scene: any, a: any, helpless: boolean, dt: number, drag: any)
	animal = a
	local now, m, s = workspace:GetServerTimeNow(), a.mind, card
	local owner = Players:GetPlayerByUserId(s.owner)
	if a.model:GetAttribute("Driver") ~= s.owner then
		a.model:SetAttribute("Driver", s.owner)
		if owner then owner.ReplicationFocus = a.model.PrimaryPart end
	end
	if not s.opened then return end
	protect(a, now)
	if not owner or now < s.opened + Shift.HeadStart or now >= s.opened + Shift.Length then
		button, s.input, s.active = nil, nil, 0
		m.mode = "Chase" -- on its feet, and out of its box
		a.model:SetAttribute("Mode", m.mode)
		a.model:SetAttribute("Vanished", false)
		return
	end
	local sounds, last = Stimuli.heard(scene.noises, m.x, m.z, heard)
	heard = last
	for _, noise in sounds do
		if scene.now - noise.at < 1 then State.Hunt:FireClient(owner, scene.map.place(Vector3.new(noise.x, 2, noise.z)).Position) end
	end
	if helpless or scene.now < (m.until_ or 0) and (m.mode == "Rest" or m.mode == "Stunned") or scene.now < (m.floats or 0) then
		button, s.active = nil, 0
		a.model:SetAttribute("Vanished", false)
		a.model:SetAttribute("Mode", m.mode)
		return
	end
	local input = s.input
	local active = now < s.active
	local speed = Shift.speed(s, now)
	if button == "Special" then a.model:SetAttribute("SpecialAt", now) end
	local dx, dz = 0, 0
	if input and now - input.at < 0.3 then dx, dz = input.x, input.z end
	if active and (s.kind == "Dinosaur" or s.kind == "Zombie") then
		dx, dz = math.sin(m.yaw), math.cos(m.yaw)
	end
	if dx*dx + dz*dz > 0.01 then m.yaw = math.atan2(dx, dz) end
	local distance = dt * speed * (if drag then drag(m.x, m.z) else 1) * (scene.hunt.pace or 1)
	m.speed = speed * gap(dx, dz)
	Shift.walk(Grid, a.world.floor, m, dx, dz, distance)
	protect(a, now)
	if button == "Attack" or (button == "Special" and (s.kind == "Clown" or s.kind == "Werewolf")) then
		swing = now + 0.35
		strike(a, owner, button == "Special")
	end
	button = nil
	if now < swing then protect(a, now) end
	m.mode = if now < swing then (if m.kind then "Windup" else "Snap") elseif active and s.kind == "Dinosaur" then "Charge" else "Chase"
	a.model:SetAttribute("Mode", m.mode)
	a.model:SetAttribute("Vanished", active and s.kind == "Ghost")
end

function Driver.bind(s: any)
	card, animal, helper, button, heard, swing = s, nil, nil, nil, 0, 0
	Creatures.Driver = if s then drive else nil
end

function Driver.request(p: Player, turn: any, x: any, z: any, action: any)
	if not card or not animal or not Contract.IsOpen() or not Shift.input(card, p.UserId, turn, x, z, action, workspace:GetServerTimeNow()) then return end
	if action ~= "Move" then button = action end
end

function Driver.step(s: any, here: { number }, now: number, down: { [Player]: number })
	Shift.step(s, now, here, Contract.Target() == "Aboard")
	if #here == 2 and animal and table.find(here, s.owner) then
		local id = if here[1] == s.owner then here[2] else here[1]
		local player = Players:GetPlayerByUserId(id)
		if player then helper = Jobs.Assist(helper, player, animal, now) end
	elseif helper then
		helper.part:Destroy()
		helper = nil
	end
	for player, at in down do
		if Shift.revive(at, now, Carry.Saved(player), helper ~= nil and helper.who == player) then
			down[player], s.down[tostring(player.UserId)] = now, nil
		end
	end
end

function Driver.publish(s: any)
	if not s then return end
	local a = animal
	State.SetTable("MonsterShift", {
		owner = s.owner, turn = s.turn, count = #s.order, scores = s.scores, winner = s.winner, won = s.won,
		cards = s.cards, pick = s.pick, kind = s.kind, opened = s.opened, active = s.active, special = s.special, attack = s.attack,
		near = s.near, door = if a then math.floor(gap(a.mind.x, a.mind.z)) else nil,
	})
end

return Driver
