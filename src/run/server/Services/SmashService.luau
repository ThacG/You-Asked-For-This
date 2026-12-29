--!strict
-- Wrecks the furniture of a generated map. What breaks and where it lands is decided in Smash. This file takes the solid parts away,
-- hurts whoever stands under a falling shelf and tells clients the fate of each thing, which they act out, see SmashController.
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local RunConfig = require(game:GetService("ReplicatedStorage").Run.RunConfig)
local Smash = require(script.Parent.Parent.Smash)

local SmashService = {}

type Falling = { fate: Smash.Fate, lands: number }
type Scene = { map: any, state: Smash.State, falling: { Falling }, before: { [Player]: Vector3 }, clock: number }
local scene: Scene?

SmashService.Hit = nil :: ((Player, number, string) -> ())? -- set by ContractService: who, how much health, and the notice
SmashService.Noise = nil :: ((Vector3, number, any?) -> ())? -- set by CreatureService: where, how loud, and which creature made it

local LOUD = { Light = 45, Firm = 80, Tall = 95 } :: { [string]: number }
local BUMP = 18 -- running into small things at this speed knocks them over
local TIDY = 4 -- seconds until the server's copy of a broken thing is gone. By then every client has drawn its own.

local function toMap(position: Vector3): (number, number)
	local at = CapsuleService.Threshold:PointToObjectSpace(position)
	return -at.X, at.Z
end

local function act(now: Scene, fates: { Smash.Fate }, by: any?)
	local clock = workspace:GetServerTimeNow()
	for _, fate in fates do
		local home = now.map.homes[fate.index] :: Instance
		local thing = now.state.plan.things[fate.index]
		local core = home:FindFirstChild(thing.kind) :: BasePart?
		local start = clock + fate.wait
		task.delay(fate.wait, function()
			if core then -- open at once, so nobody is held up by a shelf that is already leaning
				core.CanCollide, core.CanQuery, core.CanTouch = false, false, false
			end
		end)
		local land = now.map.place(Vector3.new(fate.landX, 0, fate.landZ)).Position
		local way = now.map.place(Vector3.zero):VectorToWorldSpace(Vector3.new(-fate.x, 0, fate.z))
		home:SetAttribute("Kind", thing.kind)
		home:SetAttribute("At", now.map.place(Vector3.new(thing.x, 0, thing.z)).Position)
		home:SetAttribute("Size", Vector3.new(math.max(thing.w, thing.d), thing.h, math.min(thing.w, thing.d)))
		home:SetAttribute("Land", land)
		home:SetAttribute("Way", way)
		home:SetAttribute("How", fate.how)
		home:SetAttribute("Broken", start) -- last, because clients wait for this one
		if fate.how == "Topple" then
			table.insert(now.falling, { fate = fate, lands = start + Smash.Fall })
		end
		if SmashService.Noise then
			SmashService.Noise(land, LOUD[Smash.class(now.state, fate.index)] or 60, by)
		end
		task.delay(fate.wait + TIDY, home.ClearAllChildren, home)
	end
end

function SmashService.Unload()
	scene = nil
end

function SmashService.Load(map: any, seed: number)
	scene = { map = map, state = Smash.new(map.plan, map.layout, seed + 77), falling = {}, before = {}, clock = 0 }
end

-- Keeps a creature's floor up to date, see Smash.watch.
function SmashService.Watch(floor: any, body: number, ignore: { [string]: boolean }?, wide: boolean?)
	if scene then
		Smash.watch(scene.state, floor, body, ignore, wide)
	end
end

-- A wall went up, or came down.
function SmashService.Wall(rect: any, closed: boolean)
	if scene then
		Smash.wall(scene.state, rect, closed)
	end
end

function SmashService.Broken(): { [number]: boolean }? -- the live list
	return scene and scene.state.broken
end

-- A hunter runs into something. False when that stops it.
function SmashService.Ram(mind: any, floor: any, x: number, z: number, body: number): boolean
	local now = scene
	if not now then
		return false
	end
	local free, fates = Smash.ram(now.state, mind, floor, x, z, body)
	act(now, fates, mind)
	return free
end

-- Somebody pushes one thing over. by: the creature that did it, which will not be startled by its own noise.
function SmashService.Knock(index: number, x: number, z: number, by: any?)
	if scene then
		act(scene, Smash.hit(scene.state, index, x, z), by)
	end
end

-- Something heavy came down here.
function SmashService.Crush(at: Vector3, radius: number)
	local now = scene
	if now then
		local x, z = toMap(at)
		act(now, Smash.crush(now.state, x, z, radius))
	end
end

-- Called a few times a second. Falling shelves land, and people who run knock small things over.
function SmashService.Step(clock: number)
	local now = scene
	if not now then
		return
	end
	local since = clock - now.clock
	now.clock = clock
	for i = #now.falling, 1, -1 do
		local one = now.falling[i]
		if clock >= one.lands then
			table.remove(now.falling, i)
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root and SmashService.Hit and root.Position.Y - CapsuleService.Threshold.Y < 7 then
					local x, z = toMap(root.Position)
					if Smash.under(one.fate, x, z) then
						SmashService.Hit(player, RunConfig.Shelf, "Shelf")
					end
				end
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		local before = now.before[player]
		now.before[player] = root and root.Position
		if root and before and since > 0 and since < 0.5 then
			local x, z = toMap(root.Position)
			local wasX, wasZ = toMap(before)
			local dx, dz = x - wasX, z - wasZ
			local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			-- What stops you is the thing itself, so the last step or the speed right now may be the fast one.
			if math.max(math.sqrt(dx * dx + dz * dz) / since, velocity.Magnitude) >= BUMP and player:GetAttribute("Gait") == "Sprint" then
				for _, index in Smash.touching(now.state, x, z, 1.8) do
					if Smash.class(now.state, index) == "Light" then
						act(now, Smash.hit(now.state, index, dx, dz))
					end
				end
			end
		end
	end
end

function SmashService.Look(): any -- for tests
	return scene and { state = scene.state, act = function(index: number, x: number, z: number, charge: boolean?)
		act(scene, Smash.hit(scene.state, index, x, z, charge))
	end }
end

return SmashService
