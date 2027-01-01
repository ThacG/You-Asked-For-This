--!strict
-- The company "attention tests" of hard places: where they lie is decided in TrapPlan, the numbers are in shared/Traps, and this file
-- decides what happens. One unseen part for each trap, checked by distance ten times a second. Clients draw them, see TrapController.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local CurseService = require(script.Parent.CurseService)
local Difficulty = require(ReplicatedStorage.Run.Difficulty)
local Floor = require(script.Parent.Parent.Floor)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local StateService = require(script.Parent.StateService)
local TrapPlan = require(script.Parent.Parent.TrapPlan)
local Traps = require(ReplicatedStorage.Run.Traps)

local TrapService = {}

-- Set by ContractService: who, how much health, the notice, and which way it throws them. It never takes the last of anybody's health.
TrapService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)?

type Trap = {
	kind: string, x: number, z: number, at: Vector3, part: BasePart, phase: number, state: string, over: number, -- over: when a shut one lets go or may shut again
	on: { [any]: boolean }, turn: number, prompt: ProximityPrompt?, victim: Player?,
}
type Parcel = { part: BasePart, at: Vector3, lands: number, gone: number, landed: boolean }
type Scene = { map: any, difficulty: number, traps: { Trap }, parcels: { Parcel }, next: { [Player]: number }, hit: { [Player]: number }, random: any }
local scene: Scene?
local NEVER = { "Swallowed", "Frozen", "Flight", "Whirled", "Hidden", "Bubble", "Turtle", "Detention", "Pawed", "Pillowed", "Vine" }

local function free(player: Player)
	player:SetAttribute("Pinned", nil)
	local humanoid = Body.humanoid(player)
	if humanoid then
		Body.free(humanoid, "Trap")
	end
end

local function pin(player: Player, seconds: number)
	local humanoid = Body.humanoid(player)
	if not humanoid then
		return
	end
	Body.hold(humanoid, "Trap")
	player:SetAttribute("Pinned", math.max(player:GetAttribute("Pinned") or 0, workspace:GetServerTimeNow() + seconds))
end

local function set(trap: Trap, state: string)
	trap.state = state
	trap.part:SetAttribute("State", state)
	if trap.prompt then
		trap.prompt.Enabled = state == "Shut"
	end
end

local function part(map: any, at: Vector3, wide: number, deep: number): Part
	local new = Instance.new("Part")
	new.Name, new.Size, new.Transparency = "Trap", Vector3.new(wide, 0.2, deep), 1
	new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
	new.CFrame = CFrame.new(at) * CapsuleService.Threshold.Rotation
	new.Parent = map.folder
	return new
end

local function ground(map: any, x: number, z: number): Vector3
	local at = map.place(Vector3.new(x, 0, z)).Position
	return Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z)
end

local function open(trap: Trap)
	local victim = trap.victim
	trap.victim = nil
	-- A parcel may have stunned them for longer than the clip had left. Then they stay until that time is over, see Step.
	if victim and (victim:GetAttribute("Pinned") or 0) <= trap.over + 0.05 then
		free(victim)
	end
	set(trap, "Rest")
	trap.over = workspace:GetServerTimeNow() + Traps.Clip.again
end

function TrapService.Unload()
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Pinned") then
			free(player)
		end
		player:SetAttribute("Glue", nil)
	end
	for _, trap in if scene then scene.traps else {} do
		trap.part:Destroy()
	end
	for _, parcel in if scene then scene.parcels else {} do
		parcel.part:Destroy()
	end
	scene = nil
end

-- After the map, the creatures and the task. around: task spots of a hard thing, which get traps of their own.
function TrapService.Load(map: any, sheet: any, spots: { { x: number, z: number } }, around: { { x: number, z: number } }?)
	TrapService.Unload()
	local place = map.id or sheet.spec.location
	local difficulty = Difficulty.List.Place[place]
	if not map.plan or not map.layout or not difficulty or Traps.meets(difficulty) == 0 then
		return
	end
	local keep = {}
	for _, spot in spots do
		table.insert(keep, { x = spot.x, z = spot.z, r = Traps.Clear + 2.5 })
	end
	for _, gadget in map.gadgets or {} do
		table.insert(keep, { x = gadget.at.x, z = gadget.at.z, r = Traps.Clear + 2.5 })
	end
	local hall = map.hall
	local laid = TrapPlan.lay(map.layout, map.plan, {
		difficulty = difficulty, seed = sheet.seed, loot = map.loot, keep = keep, around = around,
		height = if hall and hall.height then hall.height else map.plan.height,
	})
	local new: Scene = { map = map, difficulty = difficulty, traps = {}, parcels = {}, next = {}, hit = {}, random = Random.new(sheet.seed + 907) }
	local puddle = Traps.Puddle[place] or Traps.Puddle.Forest
	for _, one in laid.traps do
		local row = (Traps :: any)[one.kind]
		local at = ground(map, one.x, one.z)
		local body = part(map, at, row.wide, row.deep or row.wide)
		body:SetAttribute("Phase", one.phase)
		body:SetAttribute("State", "Armed")
		if one.kind == "Glue" then
			body:SetAttribute("Label", puddle[1])
			body:SetAttribute("Colour", Color3.fromHex(puddle[2]))
		end
		body:SetAttribute("Kind", one.kind)
		CollectionService:AddTag(body, "CompanyTrap")
		local trap: Trap = { kind = one.kind, x = one.x, z = one.z, at = at, part = body, phase = one.phase, state = "Armed", over = 0, on = {}, turn = -1 }
		if one.kind == "Clip" then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ObjectText, prompt.ActionText = "Unclip", "Binder clip", "Open"
			prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Enabled = Traps.Clip.open, 8, false, false
			prompt.Parent = body
			prompt.Triggered:Connect(function(player: Player)
				TrapService.Open(player, trap)
			end)
			trap.prompt = prompt
		end
		table.insert(new.traps, trap)
	end
	scene = new
end

-- A colleague opens a clip. Never the one who is in it.
function TrapService.Open(player: Player, trap: any): boolean
	if not scene or trap.state ~= "Shut" or player == trap.victim or player:GetAttribute("Pinned") or not Body.near(player, trap.at, 11) then
		return false
	end
	local victim = trap.victim
	open(trap)
	if victim then
		StateService.Tell(victim, "Unclipped")
	end
	return true
end

type Near = { player: Player, at: Vector3, feet: number, speed: Vector3, quiet: boolean }

local function people(): { Near }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or CapsuleService.Contains(root.Position) or CurseService.Safe(player) then
			continue
		end
		local busy = false
		for _, name in NEVER do
			busy = busy or player:GetAttribute(name) ~= nil and player:GetAttribute(name) ~= false
		end
		if not busy then
			local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
			table.insert(list, { player = player, at = root.Position, feet = feet, speed = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1), quiet = player:GetAttribute("Gait") == "Sneak" })
		end
	end
	return list
end

local function flat(a: Vector3, b: Vector3): number
	return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2)
end

-- Is somebody standing on it? Whoever jumps over it is not.
local function on(near: Near, trap: Trap, reach: number): boolean
	return flat(near.at, trap.at) < reach and near.feet - trap.at.Y < 1.2 and near.feet - trap.at.Y > -3
end

local function hurt(player: Player, damage: number, why: string, away: Vector3?): boolean
	return TrapService.Hit ~= nil and TrapService.Hit(player, damage, why, away)
end

local function clip(now: Scene, trap: Trap, clock: number, list: { Near })
	if trap.state == "Shut" then
		local victim = trap.victim
		if clock >= trap.over or victim and (not victim.Parent or not Body.root(victim)) then
			open(trap)
		end
		return
	end
	local stands = false
	for _, near in list do
		stands = stands or on(near, trap, Traps.Clip.reach + 1.5)
		if trap.state == "Armed" and not near.quiet and not near.player:GetAttribute("Pinned") and on(near, trap, Traps.Clip.reach) then
			local hold = Traps.hold(now.difficulty)
			trap.victim, trap.over = near.player, clock + hold
			set(trap, "Shut")
			pin(near.player, hold)
			StateService.Tell(near.player, "Clipped")
			CreatureService.Noise("Clatter", trap.at, 45)
			return
		end
	end
	if trap.state == "Rest" and clock >= trap.over and not stands then
		set(trap, "Armed")
	end
end

local function bell(now: Scene, trap: Trap, clock: number, list: { Near })
	for _, near in list do
		local stands = on(near, trap, Traps.Bell.reach)
		if stands and not trap.on[near.player] and not near.quiet and clock >= trap.over then
			trap.over = clock + Traps.Bell.again
			trap.part:SetAttribute("Rung", clock)
			CreatureService.Noise("Clatter", trap.at, Traps.loud(now.difficulty))
			StateService.Tell(near.player, "BellRung")
		end
		trap.on[near.player] = stands or nil
	end
end

local function dryer(_: Scene, trap: Trap, clock: number, list: { Near })
	local doing, turn = Traps.dryer(clock, trap.phase)
	if doing ~= "Blast" then
		return
	end
	if turn ~= trap.turn then
		trap.turn = turn
		table.clear(trap.on)
	end
	for _, near in list do
		if not trap.on[near.player] and flat(near.at, trap.at) < Traps.Dryer.reach and near.feet - trap.at.Y < Traps.Dryer.up and near.feet - trap.at.Y > -3 then
			trap.on[near.player] = true
			local away = (near.at - trap.at) * Vector3.new(1, 0, 1)
			local root = Body.root(near.player)
			away = if away.Magnitude > 0.5 then away.Unit elseif root then -root.CFrame.LookVector * Vector3.new(1, 0, 1) else Vector3.xAxis
			hurt(near.player, Traps.Dryer.hurts, "HandDried", away)
		end
	end
end

-- Monsters with a body step on clips too, once each. That is a trick for a clever crew. A strong one that charges simply breaks them.
local function beasts(now: Scene)
	local hunters = CreatureService.Hunters()
	for _, trap in now.traps do
		if trap.state == "Broken" then
			continue
		end
		local x, z = trap.x, trap.z
		for _, beast in hunters do
			if beast.walls or beast.under or (beast.x - x) ^ 2 + (beast.z - z) ^ 2 > 9 then
				continue
			end
			if beast.charging and beast.power >= 3 then
				if trap.victim then
					open(trap)
				end
				set(trap, "Broken")
				break
			elseif trap.kind == "Clip" and trap.state == "Armed" and not trap.on[beast.hunter] and CreatureService.Trip(x, z, 3, Traps.Clip.monster, "Trip") then
				trap.on[beast.hunter] = true
				set(trap, "Shut")
				trap.over = workspace:GetServerTimeNow() + Traps.Clip.monster
				if trap.prompt then
					trap.prompt.Enabled = false
				end
				break
			end
		end
	end
end

-- May a parcel come down here? Never near the capsule, and not where the ceiling is in the way of it.
local function sky(now: Scene, x: number, z: number, at: Vector3): boolean
	if not Giant.safe(x, z, Traps.Safe) then
		return false
	elseif now.map.open then
		return true
	end
	local rules = RaycastParams.new()
	rules.FilterType, rules.FilterDescendantsInstances, rules.RespectCanCollide = Enum.RaycastFilterType.Include, { now.map.folder }, true
	return workspace:Raycast(at + Vector3.yAxis * 1, Vector3.yAxis * Traps.Crate.headroom, rules) == nil
end

local function parcels(now: Scene, clock: number, list: { Near })
	local every = Traps.every(now.difficulty)
	for _, near in if every then list else {} do
		local due = now.next[near.player]
		if not due then
			now.next[near.player] = clock + (every :: number) * now.random:NextNumber(0.6, 1.4)
		elseif clock >= due and near.speed.Magnitude > 4 then
			local ahead = near.at + near.speed * Traps.Crate.warn * 0.6
			local mapX, mapZ = Floor.map(ahead)
			local at = Vector3.new(ahead.X, Floor.at(ahead), ahead.Z)
			if sky(now, mapX, mapZ, at) then
				now.next[near.player] = clock + (every :: number)
				local shadow = part(now.map, at, Traps.Crate.wide, Traps.Crate.deep)
				shadow:SetAttribute("Lands", clock + Traps.Crate.warn)
				shadow:SetAttribute("Kind", "Crate")
				CollectionService:AddTag(shadow, "CompanyTrap")
				table.insert(now.parcels, { part = shadow, at = at, lands = clock + Traps.Crate.warn, gone = clock + Traps.Crate.warn + Traps.Crate.stays, landed = false })
			else
				now.next[near.player] = clock + 2
			end
		end
	end
	for i = #now.parcels, 1, -1 do
		local parcel = now.parcels[i]
		if not parcel.landed and clock >= parcel.lands then
			parcel.landed = true
			CreatureService.Noise("Clatter", parcel.at, 70)
			for _, near in list do
				if flat(near.at, parcel.at) < Traps.Crate.reach and near.feet - parcel.at.Y < 5 and near.feet - parcel.at.Y > -3 then
					local before = now.hit[near.player] or 0
					if clock - before > 3 then
						now.hit[near.player] = clock
						if hurt(near.player, Traps.Crate.hurts, "Delivery") then -- an open umbrella refuses it
							pin(near.player, Traps.Crate.stun)
						end
					end
				end
			end
		end
		if clock >= parcel.gone then
			parcel.part:Destroy()
			table.remove(now.parcels, i)
		end
	end
end

function TrapService.Step(clock: number)
	local now = scene
	if not now then
		return
	end
	for _, player in Players:GetPlayers() do
		local pinned = player:GetAttribute("Pinned")
		if pinned and clock >= pinned then
			free(player)
		end
	end
	local list = people()
	local glued: { [Player]: boolean } = {}
	local lava = now.map.folder:GetAttribute("LavaLevel") -- the volcano swallows what it reaches
	for _, trap in now.traps do
		if trap.state == "Broken" then
			continue
		elseif lava and CapsuleService.Threshold:PointToObjectSpace(trap.at).Y < lava then
			set(trap, "Broken")
		elseif trap.kind == "Glue" then
			for _, near in list do
				if on(near, trap, Traps.Glue.wide / 2) then
					glued[near.player] = true
				end
			end
		elseif trap.kind == "Clip" then
			clip(now, trap, clock, list)
		elseif trap.kind == "Bell" then
			bell(now, trap, clock, list)
		else
			dryer(now, trap, clock, list)
		end
	end
	for _, player in Players:GetPlayers() do
		local want = if glued[player] then Traps.Glue.pace else nil
		if player:GetAttribute("Glue") ~= want then
			player:SetAttribute("Glue", want)
		end
	end
	beasts(now)
	parcels(now, clock, list)
end

function TrapService.Start()
	Players.PlayerRemoving:Connect(function(player)
		if scene then
			scene.next[player], scene.hit[player] = nil, nil
			for _, trap in scene.traps do
				trap.on[player] = nil
				if trap.victim == player then
					open(trap)
				end
			end
		end
	end)
end

function TrapService.Look(): any -- for tests
	return scene
end

return TrapService
