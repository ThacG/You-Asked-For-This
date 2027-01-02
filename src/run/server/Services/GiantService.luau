--!strict
-- The monster that is too big for the place walks through it, and in the open also over the whole map between two attacks. What it does is decided in Creatures/Giant, StrikeService makes it hurt,
-- and clients draw the whole animal from its body part and its steps, see KaijuController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local GearRules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local Smash = require(script.Parent.Parent.Smash)
local Fit = require(ReplicatedStorage.Run.Fit)
local HugeService = require(script.Parent.HugeService)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StrikeService = require(script.Parent.StrikeService)

local GiantService = {}

local THINK = 0.1
local LOUD = { Sprint = 150, Walk = 85 } -- how far its ears reach
local CRYING = 120 -- whoever carries the target is easy to find
local FIRST, APART = 14, 11 -- seconds until the first visit, and until the second one of two

local function light(kind: string): boolean
	return Smash.Class[kind] == "Light"
end

type Beast = { mind: Giant.Mind, part: BasePart?, mode: string }
type Scene = { map: any, sheet: any, beasts: { Beast }, at: number, before: { [Player]: { x: number, z: number, vx: number, vz: number, at: number } } }
local scene: Scene?

function GiantService.Unload()
	HugeService.Unload()
	scene = nil
end

-- The red pen: this one goes, with everything that shows it.
function GiantService.Leave()
	HugeService.Leave()
	for _, beast in if scene then scene.beasts else {} do
		if beast.part then
			beast.part:Destroy()
		end
	end
	scene = nil
end

function GiantService.Load(map: any, sheet: any)
	GiantService.Unload()
	if HugeService.Load(map, sheet) then -- whoever is huge by nature has rules of its own
		return
	end
	if not (sheet.monster and sheet.monster.form == "Outside") or not map.plan then
		return
	end
	local monster = sheet.monster
	local row = Fit.Rows.Monsters[monster.id]
	local shape = Giant.shape((if row then row.high else Giant.High) * (monster.scale or 1), monster.id, map.open == true)
	local beasts: { Beast } = {}
	for i = 1, if table.find(sheet.twists, "Double") then 2 else 1 do
		local mind = Giant.new(map.plan, sheet.seed + i * 53, FIRST + (i - 1) * APART, shape)
		if i > 1 then -- in the open both stand there from the start, and not in each other
			local aside = shape.side * 4 + 20
			mind.x += aside
			for _, foot in mind.feet do
				foot.x += aside
			end
		end
		table.insert(beasts, { mind = mind, part = nil, mode = "Away" })
	end
	scene = { map = map, sheet = sheet, beasts = beasts, at = math.huge, before = {} }
end

function GiantService.Open(clock: number)
	HugeService.Open(clock)
	local now = scene
	if now then
		now.at = clock
		for _, beast in now.beasts do
			beast.mind.until_ += clock
		end
	end
end

local function people(now: Scene, clock: number): { Giant.Person }
	local list = {}
	local echo = if table.find(now.sheet.twists, "Echoes") then RunConfig.Echo else 1
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if not root or CapsuleService.Contains(root.Position) or player:GetAttribute("Sheltered") then
			now.before[player] = nil
			continue
		end
		local x, z = Floor.map(root.Position)
		local old = now.before[player]
		local vx, vz = 0, 0
		if old and clock > old.at then
			local gone = clock - old.at
			vx, vz = old.vx * 0.4 + math.clamp((x - old.x) / gone, -30, 30) * 0.6, old.vz * 0.4 + math.clamp((z - old.z) / gone, -30, 30) * 0.6
		end
		now.before[player] = { x = x, z = z, vx = vx, vz = vz, at = clock }
		local pace = math.sqrt(vx * vx + vz * vz)
		local loud = if pace > 18 then LOUD.Sprint elseif pace > 10 then LOUD.Walk else 0
		if player:GetAttribute("Carrying") == now.sheet.spec.target then
			loud = math.max(loud, CRYING)
		end
		local papered = GearRules.papered(player, workspace:GetServerTimeNow()) -- not seen, but a foot still comes down where it comes down
		table.insert(list, { id = player.UserId, x = x, z = z, vx = vx, vz = vz, loud = loud * echo, open = not papered and SmashService.Open(x, z) and not SmashService.Covered(x, z) })
	end
	return list
end

local function show(now: Scene, beast: Beast, index: number)
	local mind = beast.mind
	local part = beast.part
	if mind.mode == "Away" and not mind.shape.open then
		if part then
			part:Destroy()
			beast.part = nil
		end
		beast.mode = "Away"
		return
	end
	local function foot(which: number): Vector3?
		local at = mind.feet[which]
		return if at then now.map.place(Vector3.new(at.x, 0, at.z)).Position else nil
	end
	local new = part == nil
	if not part then
		part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "Giant", Vector3.one, 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part:SetAttribute("Index", index)
		part:SetAttribute("Creature", now.sheet.monster.id)
		part:SetAttribute("Scale", now.sheet.monster.scale or 1)
		part:SetAttribute("High", mind.shape.high)
		part:SetAttribute("Build", now.sheet.monster.build)
		part:SetAttribute("FootR", foot(1))
		part:SetAttribute("FootL", foot(-1))
		part:AddTag("Glide")
		beast.part = part
	end
	local body = part :: BasePart
	local way = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-math.sin(mind.yaw), 0, math.cos(mind.yaw)))
	body.CFrame = CFrame.lookAlong(now.map.place(Vector3.new(mind.x, 0, mind.z)).Position, way)
	local mode = if mind.mode == "Trick" then mind.trick else mind.mode
	if mode ~= beast.mode or new then
		beast.mode = mode
		body:SetAttribute("Since", mind.since)
		body:SetAttribute("Mode", mode)
	end
	if new then
		body.Parent = now.map.folder
	end
end

local Lunch = require(game:GetService("ReplicatedStorage").Run.LunchRules)
function GiantService.Lunch(at: Vector3, reach: number, list: { any })
	HugeService.Lunch(at, reach, list)
	if not scene then return end
	for _, beast in scene.beasts do
		local mind = beast.mind
		if (scene.map.place(Vector3.new(mind.x, 0, mind.z)).Position - at).Magnitude <= reach then
			(beast :: any).lunch = 0
			table.insert(list, beast)
		end
	end
end

function GiantService.Step(clock: number)
	HugeService.Step(clock)
	local now = scene
	if not now or clock < now.at then
		return
	end
	now.at = clock + THINK
	local crowd = people(now, clock)
	local rage = table.find(now.sheet.twists, "Rage") ~= nil
	local function blocked(x: number, z: number, radius: number): (boolean, boolean)
		return Giant.crowded(now.map.plan, SmashService.Broken() or {}, light, x, z, radius)
	end
	for i, beast in now.beasts do
		local mind = beast.mind
		if Lunch.skip(beast, THINK) then continue end
		local others = {}
		for j, other in now.beasts do
			if j ~= i then
				table.insert(others, other.mind)
			end
		end
		Giant.step(mind, { now = clock, people = crowd, depth = now.sheet.depth, rage = rage, others = others, blocked = blocked })
		show(now, beast, i)
		for _, strike in mind.strikes :: { any } do
			if strike.kind == "Step" then
				strike.bodyX, strike.bodyZ = mind.x, mind.z
			elseif strike.kind == "Peek" then
				for _, player in Players:GetPlayers() do
					local old = now.before[player]
					if old and (old.x - strike.x) ^ 2 + (old.z - strike.z) ^ 2 < (Giant.Peek.near + 12) ^ 2 then
						StateService.Tell(player, "Peek")
					end
				end
			end
			local zone = StrikeService.Add(strike, i)
			if strike.kind == "Step" then
				if zone then
					zone:SetAttribute("Swing", strike.swing)
				end
				if beast.part then -- for whoever comes later, or was too far away to see the step
					beast.part:SetAttribute(if strike.foot == 1 then "FootR" else "FootL", now.map.place(Vector3.new(strike.x, 0, strike.z)).Position)
				end
			end
		end
		table.clear(mind.strikes)
	end
end

-- Something landed here. Gives whether one of them felt it.
function GiantService.Flinch(x: number, z: number, radius: number, seconds: number, below: number?): boolean
	local felt, clock = HugeService.Flinch(x, z, radius, seconds, below), workspace:GetServerTimeNow()
	for _, beast in if scene then scene.beasts else {} do
		if (not below or beast.mind.shape.high < below) and Giant.flinch(beast.mind, clock, x, z, radius, seconds) then
			felt = true
			if beast.part then
				beast.part:SetAttribute("Flinch", clock + seconds) -- until then it stumbles on the screens
			end
		end
	end
	return felt
end

function GiantService.Look(): any -- for tests
	return if scene then scene.beasts[1].mind else HugeService.Look()
end

return GiantService
