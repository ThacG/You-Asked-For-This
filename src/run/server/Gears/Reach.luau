--!strict
-- What all items and abilities need to know about the world: what is in the way, where somebody can stand, who is there, and how to tell
-- every screen about it. Map space and world space as in Floor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Services = script.Parent.Parent.Services
local CapsuleService = require(Services.CapsuleService)
local CreatureService = require(Services.CreatureService)
local CurseService = require(Services.CurseService)
local Floor = require(script.Parent.Parent.Floor)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local GiantService = require(Services.GiantService)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Rules = require(ReplicatedStorage.Run.GearRules)
local Sight = require(ReplicatedStorage.Run.GearSight)
local SmashService = require(Services.SmashService)
local StateService = require(Services.StateService)

local Reach = { cast = Sight.cast, clear = Sight.clear, ground = Sight.ground, spot = Sight.spot, holds = Sight.holds, slide = Sight.slide, doors = Sight.doors, Eyes = Sight.Eyes }

-- One press: who, from where, which way they look, and the numbers of what they use.
export type Ask = { player: Player, root: BasePart, from: Vector3, way: Vector3, now: number, grade: any, level: number }

Reach.Left = nil :: ((number) -> number)? -- seconds until the doors shut, set by GearService
Reach.Again = nil :: ((Player, string) -> ())? -- this thing did not work after all and is ready at once, set by GearService
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local BODY = Vector3.new(2, 4.4, 2)
local HIPS = 3 -- from the feet up to the middle of a body
local map: any
local floor: Grid.Floor?
local FRESH = 1.5 -- seconds: what can be reached from the door is asked often, by every piece of loot in a wind, and changes seldom
local near: { [number]: number }?, nearAt = nil, -math.huge

function Reach.Load(new: any)
	map, floor, near = new, nil, nil
end

-- Tells every screen: kind is the thing, what is the moment. See src/run/client/GearShow for what each of them gets.
function Reach.tell(kind: string, what: string, by: Player, at: Vector3, when: number, level: number, more: { [string]: any }?)
	local event: { [string]: any } = { kind = kind, what = what, by = by.UserId, at = at, when = when, level = level }
	for key, value in more or {} do
		event[key] = value
	end
	for _, player in Players:GetPlayers() do
		StateService.Gear:FireClient(player, event)
	end
end

-- Something that stays for a while, where everybody can see it, also somebody who comes later: an unseen part with its times as attributes.
-- GearShow finds it in the folder GearWorld and draws it. Whoever lays it down takes it away again.
function Reach.lay(name: string, at: CFrame, marks: { [string]: any }): Part
	local home = workspace:FindFirstChild("GearWorld")
	if not home then
		home = Instance.new("Folder")
		home.Name, home.Parent = "GearWorld", workspace
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Transparency = name, Vector3.one, at, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	for key, value in marks do
		part:SetAttribute(key, value)
	end
	part.Parent = home
	return part
end

-- Is there room for a whole body here? middle: of it.
function Reach.free(middle: Vector3): boolean
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(middle + UP * 0.2), BODY) do
		if part.CanCollide then
			local home = part:FindFirstAncestorOfClass("Model")
			if not (home and home:FindFirstChildOfClass("Humanoid")) then
				return false
			end
		end
	end
	return true
end

-- Is there room for something large that stands here? People do not count, they get out of the way.
function Reach.roomy(at: Vector3, wide: number, high: number): boolean
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(at + UP * (high / 2 + 1)), Vector3.new(wide * 2, high - 1.5, wide * 2)) do
		if part.CanCollide then
			local home = part:FindFirstAncestorOfClass("Model")
			if not (home and home:FindFirstChildOfClass("Humanoid")) then
				return false
			end
		end
	end
	return true
end

-- How high the room is here, 60 at most.
function Reach.high(at: Vector3): number
	local hit = Reach.cast(at + UP * 0.5, UP * 60)
	return if hit then hit.Position.Y - at.Y else 60
end

local function grid(): Grid.Floor?
	if not floor and map and map.plan and map.layout then
		floor = Grid.new(map.layout, map.plan, 1)
		SmashService.Watch(floor :: Grid.Floor, 1)
	end
	return floor
end

-- Phasing and the rolling ball may cross walls, but never the outside edge.
function Reach.inside(at: Vector3): boolean
	local sheet = grid()
	local x, z = Floor.map(at)
	if not sheet then
		local ground = map and map.folder and map.folder:FindFirstChild("Floor")
		if ground and ground:IsA("BasePart") then
			local localAt = ground.CFrame:PointToObjectSpace(at)
			return math.abs(localAt.X) <= ground.Size.X / 2 and math.abs(localAt.Z) <= ground.Size.Z / 2
		end
		return z >= 0 and Reach.home(at)
	end
	return math.abs(x) <= sheet.half and z >= 0 and z <= ((sheet.rows or sheet.side) - 1) * sheet.step
end

-- The far rear corner of the ground floor, or from there towards the door the first place where somebody can stand. Maps may be longer than wide.
function Reach.edge(at: Vector3): (number, number)
	local sheet = grid()
	local x = Floor.map(at)
	if not sheet then return 0, 80 end
	local side = math.max(0, sheet.half - 6)
	local rows = if sheet.gates then sheet.side else sheet.rows or sheet.side -- with stairs the other storeys lie behind the ground floor
	local across, back = if x < 0 then side else -side, (rows - 1) * sheet.step - 6
	for i = 0, 20 do
		local u, v = across * (1 - i / 25), back * (1 - i / 25)
		local id = Grid.nearest(sheet, u, v)
		if id then
			local spot = Grid.at(sheet, id)
			return spot.x, spot.z
		end
	end
	return across, back
end

-- May somebody be put here? Inside the map, and with a way home on foot. feet: where they will stand.
function Reach.home(feet: Vector3): boolean
	local sheet = grid()
	if not sheet then
		return true -- the first shop is one open room
	end
	local x, z = Floor.map(feet)
	local id = Grid.nearest(sheet, x, z)
	if not id then
		return false
	end
	local at = Grid.at(sheet, id)
	if (at.x - x) ^ 2 + (at.z - z) ^ 2 > 10 ^ 2 then
		return false
	end
	local now = os.clock()
	if not near or now - nearAt > FRESH then -- one search from the door answers for everybody
		near, nearAt = Grid.search(sheet, { x = 0, z = 6 }, math.huge).cost, now
	end
	return (near :: any)[id] ~= nil
end

-- A free spot on the ground in front of somebody, on the side of whatever comes. nil: no room.
function Reach.beside(root: BasePart, comes: Vector3, far: number, room: boolean): Vector3?
	local side = (comes - root.Position) * FLAT
	side = if side.Magnitude > 0.1 then side.Unit else root.CFrame.LookVector
	for _, turn in { 0, 40, -40, 80, -80 } do
		local to = root.Position + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(side) * far
		if Reach.clear(root.Position, to) then
			local feet = Reach.ground(to, 12)
			if feet and (not room or Reach.free(feet + UP * HIPS)) and not CapsuleService.Contains(feet + UP * HIPS) then
				return feet
			end
		end
	end
	return nil
end

-- May something happen here, so wide? Nothing blocks the way home.
function Reach.safe(at: Vector3, radius: number): boolean
	local x, z = Floor.map(at)
	return Giant.safe(x, z, radius)
end

-- Can something be done with this person: on their feet, outside, and not in the hands of something else.
function Reach.able(player: Player, now: number): boolean
	local root, humanoid = Body.root(player), Body.humanoid(player)
	return root ~= nil and humanoid ~= nil and humanoid.SeatPart == nil and not CapsuleService.Contains(root.Position) and not CurseService.Safe(player) and not Rules.held(player, now)
end

-- Puts somebody somewhere else, with the feet on this spot. face: where they look then, the same way as before when it is left out.
function Reach.put(player: Player, feet: Vector3, face: Vector3?)
	local root, character = Body.root(player), player.Character
	if root and character then
		local humanoid = Body.humanoid(player)
		local hip = humanoid and humanoid.HipHeight or 0
		Body.unseat(character)
		local at = feet + UP * (if hip > 0.5 then hip + root.Size.Y / 2 else HIPS)
		character:PivotTo(if face then CFrame.lookAlong(at, face) else CFrame.new(at) * root.CFrame.Rotation)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

-- Everybody else who can be aimed at.
function Reach.mates(but: Player?, now: number): { { player: Player, root: BasePart, at: Vector3 } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if player ~= but and root and Reach.able(player, now) then
			table.insert(list, { player = player, root = root, at = root.Position })
		end
	end
	return list
end

-- Everything that hunts and the target, as far as it can be hit. The giants are not in here.
function Reach.beasts(): { { beast: any, at: Vector3, prey: boolean, power: number } }
	local list, prey = {}, CreatureService.Prey()
	for _, beast in CreatureService.Subjects() do
		table.insert(list, { beast = beast, at = beast.model:GetPivot().Position, prey = beast == prey, power = if beast.mind.big then 3 else beast.mind.power or 2 })
	end
	return list
end

-- Lays one of them flat. Large ones only lose their step.
function Reach.stun(one: { beast: any, at: Vector3, prey: boolean, power: number }, by: Player, cause: string, seconds: number)
	CreatureService.Apply(one.beast, by, cause, if one.power >= 3 then math.min(seconds, math.max(0.8, seconds * 0.3)) else seconds, UP)
end

-- The same for everything around a spot, giants included. prey: the target, too. Gives how many.
function Reach.flatten(at: Vector3, radius: number, by: Player, cause: string, seconds: number, giant: number, prey: boolean): number
	local count = 0
	for _, one in Reach.beasts() do
		local away = one.at - at
		if (prey or not one.prey) and (away * FLAT).Magnitude <= radius + 1 and math.abs(away.Y) < 10 then
			Reach.stun(one, by, cause, if one.prey then math.min(seconds, 2) else seconds)
			count += 1
		end
	end
	local x, z = Floor.map(at)
	return count + (if GiantService.Flinch(x, z, radius, giant) then 1 else 0)
end

return Reach
