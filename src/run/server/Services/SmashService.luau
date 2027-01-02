--!strict
-- Wrecks a generated map: furniture, inner walls and the roof. What breaks and where it lands is decided in Smash. This file takes the
-- solid parts away, hurts whoever stands under a falling shelf and tells clients the fate of each thing, which they act out, see
-- SmashController. Holes in walls and roofs stay for the rest of the contract. Behind a hole in an outer wall lies a strip of ground, and
-- where that ends stands an edge nobody sees.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Corn = require(script.Parent.Parent.Open.Corn)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Floor = require(script.Parent.Parent.Floor)
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local RunConfig = require(game:GetService("ReplicatedStorage").Run.RunConfig)
local ShopDress = require(script.Parent.Parent.Maps.ShopDress)
local Smash = require(script.Parent.Parent.Smash)
local Tally = require(script.Parent.Parent.Tally)

local SmashService = {}

type Falling = { fate: Smash.Fate, lands: number, mild: boolean }
type Fixture = { part: BasePart, x: number, y: number, z: number, w: number, h: number, d: number, wall: boolean } -- in map space
type Roof = { part: BasePart, rect: Smash.Rect }
type Scene = {
	map: any, state: Smash.State, falling: { Falling }, before: { [Player]: Vector3 }, clock: number,
	fixtures: { Fixture }?, tops: { any }, roofs: { Roof }, open: { [string]: boolean }, edges: { [string]: Instance }, skies: { Vector3 },
	fallen: { [number]: boolean }, chipped: number, bays: { any }, whale: any?,
}
local scene: Scene?

SmashService.Hit = nil :: ((Player, number, string) -> ())? -- set by ContractService: who, how much health, and the notice
SmashService.Mild = false -- true while an item or ability breaks things, see GearService.Step: what tips over because of a colleague hurts nobody
SmashService.Noise = nil :: ((Vector3, number, any?) -> ())? -- set by CreatureService: where, how loud, and which creature made it

-- set by whoever minds what breaks, in map space: a piece of furniture, a piece of wall or something hanging
SmashService.Gone = nil :: ((Vector3, number) -> ())? -- nothing solid is left there, this far around it: what lay on it comes down
SmashService.Broke = nil :: ((number, number, boolean?) -> ())? -- the last one: it was a wall

local LOUD = { Light = 45, Firm = 80, Tall = 95 } :: { [string]: number }
local BUMP = 18 -- running into small things at this speed knocks them over
local TILE = 10 -- the roof breaks in squares of this size
local SKIES = 12 -- this many holes let light in
local WALLISH = { Wall = true, WallTrim = true, Skirting = true, Lintel = true, FrameWide = true, FrameDoor = true, Frame = true } :: { [string]: boolean }
local STRIP = 8 -- this much ground lies behind an outer wall
local CHIPS = 1.5 -- seconds between two bursts of chips from something that never breaks
local TIDY = 4 -- seconds until the server's copy of a broken thing is gone. By then every client has drawn its own.

local toMap = Floor.map

local function act(now: Scene, fates: { Smash.Fate }, by: any?)
	local clock = workspace:GetServerTimeNow()
	for _, fate in fates do
		local home = now.map.homes[fate.index] :: Instance
		local thing = now.state.plan.things[fate.index]
		local piece = thing.piece and now.state.plan.pieces[thing.piece] -- in open places a model can stand at any angle and be several boxes
		local row = piece and Furniture.List[thing.kind]
		Tally.broke(thing.x, thing.z)
		if SmashService.Broke then
			SmashService.Broke(thing.x, thing.z)
		end
		local start = clock + fate.wait
		task.delay(fate.wait, function()
			for _, core in home:GetChildren() do -- open at once, so nobody is held up by a shelf that is already leaning
				if core:IsA("BasePart") and core.CanCollide then
					core.CanCollide, core.CanQuery, core.CanTouch = false, false, false
				end
			end
			if SmashService.Gone then
				SmashService.Gone(now.map.place(Vector3.new(thing.x, 0, thing.z)).Position, math.max(thing.w, thing.d) / 2 + 2)
			end
		end)
		local land = now.map.place(Vector3.new(fate.landX, 0, fate.landZ)).Position
		local way = now.map.place(Vector3.zero):VectorToWorldSpace(Vector3.new(-fate.x, 0, fate.z))
		home:SetAttribute("Kind", thing.kind)
		home:SetAttribute("At", now.map.place(if piece then Vector3.new(piece.x, 0, piece.z) else Vector3.new(thing.x, 0, thing.z)).Position)
		home:SetAttribute("Size", if row then Vector3.new(math.max(row.w, row.d), row.h, math.min(row.w, row.d)) else Vector3.new(math.max(thing.w, thing.d), thing.h, math.min(thing.w, thing.d)))
		home:SetAttribute("Land", land)
		home:SetAttribute("Way", way)
		home:SetAttribute("How", fate.how)
		home:SetAttribute("Broken", start) -- last, because clients wait for this one
		if fate.how == "Topple" then
			table.insert(now.falling, { fate = fate, lands = start + Smash.Fall, mild = SmashService.Mild })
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
	local roofs = {}
	for _, part in map.roofs or {} do
		local x, z = toMap(part.Position)
		table.insert(roofs, { part = part, rect = map.roofAt and map.roofAt[part] or { x = x, z = z, w = part.Size.X, d = part.Size.Z } })
	end
	scene = { map = map, state = Smash.new(map.plan, map.layout, seed + 77), falling = {}, before = {}, clock = 0, tops = table.clone(map.tops or {}), roofs = roofs, open = {}, edges = {}, skies = {}, fallen = {}, chipped = 0, bays = table.clone(map.bays or {}), whale = map.whale }
end

-- Everything that is part of the building and not of a piece of furniture: walls, skirting, posters, lamps, ducts. Listed the first
-- time something breaks a wall, because most contracts never need it.
local function fixtures(now: Scene): { Fixture }
	local ready = now.fixtures
	if ready then
		return ready
	end
	local list: { Fixture } = {}
	local function add(part: BasePart)
		local at = CapsuleService.Threshold:ToObjectSpace(part.CFrame)
		local size, mapX, mapZ = part.Size, Floor.map(part.Position)
		local r, u, l = at.RightVector * size.X, at.UpVector * size.Y, at.LookVector * size.Z
		table.insert(list, {
			part = part, x = mapX, y = at.Y - Floor.base(mapZ), -- over the floor of its own storey
			 z = mapZ, w = math.abs(r.X) + math.abs(u.X) + math.abs(l.X), h = math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y), d = math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z),
			wall = WALLISH[part.Name] == true,
		})
	end
	local function look(folder: Instance)
		for _, item in folder:GetChildren() do
			if item:IsA("Folder") and item.Name ~= "Thing" and item.Name ~= "Corn" and item.Name ~= "Can" and item.Name ~= "Lift" and item.Name ~= "Pool" and item.Name ~= "Ship" then
				look(item)
			elseif item:IsA("BasePart") and item.Name ~= "Floor" and item.Name ~= "Roof" and item.Name ~= "Ceiling" and item.Name ~= "Lid" and item.Name ~= "MapBoard" and item.Name ~= "Food" then
				for _, inner in item:GetChildren() do -- a skirting board stays when only the next piece of its wall goes
					if inner:IsA("BasePart") then
						inner.Parent = folder
						add(inner)
					end
				end
				add(item)
			end
		end
	end
	for _, item in now.map.folder:GetChildren() do
		if item:IsA("Folder") and item.Name ~= "Corn" and item.Name ~= "Can" and item.Name ~= "Lift" and item.Name ~= "Pool" and item.Name ~= "Ship" then
			look(item)
		end
	end
	now.fixtures = list
	return list
end

-- Tells every client that a piece of the building goes to pieces here. They make the noise and the dust.
local function burst(now: Scene, kind: string, at: Vector3, size: Vector3, way: Vector3?)
	local mark = Instance.new("Configuration")
	mark.Name = "Burst"
	mark:SetAttribute("Kind", kind)
	mark:SetAttribute("At", at)
	mark:SetAttribute("Size", size)
	mark:SetAttribute("Way", way or Vector3.zero)
	mark.Parent = now.map.folder
	Debris:AddItem(mark, 3)
end

-- Where there is no roof, treetops, towers and battlements stand on the walls. They fly off and land in front of it.
local function topple(now: Scene, x: number, z: number, reach: number)
	local gone = 0
	for i = #now.tops, 1, -1 do
		local top = now.tops[i]
		local dx, dz = top.x - x, top.z - z
		local far = math.sqrt(dx * dx + dz * dz)
		if far > reach + top.long / 2 or math.sqrt(top.x ^ 2 + top.z ^ 2) < Smash.Keep then
			continue
		end
		table.remove(now.tops, i)
		gone += 1
		local wayX, wayZ = if far > 1 then dx / far else 0, if far > 1 then dz / far else 1
		local home, throw = top.home :: Instance, now.state.random:NextNumber(7, 15)
		home:SetAttribute("Kind", top.kind)
		home:SetAttribute("At", now.map.place(Vector3.new(top.x, top.y, top.z)).Position)
		home:SetAttribute("Size", Vector3.new(top.long, 6, 5))
		home:SetAttribute("Land", now.map.place(Vector3.new(top.x + wayX * throw, 0, top.z + wayZ * throw)).Position)
		home:SetAttribute("Way", now.map.place(Vector3.zero):VectorToWorldSpace(Vector3.new(-wayX, 0, wayZ)))
		home:SetAttribute("How", "Throw")
		home:SetAttribute("Broken", workspace:GetServerTimeNow() + math.min(gone * 0.06, 0.5))
		task.delay(TIDY, home.ClearAllChildren, home)
	end
end

-- Takes one piece of a long part out and leaves what is on both sides of it.
local function cut(list: { Fixture }, one: Fixture, alongX: boolean, from: number, to: number)
	local middle, long = if alongX then one.x else one.z, if alongX then one.w else one.d
	local part = one.part
	local dir = CapsuleService.Threshold:VectorToWorldSpace(if alongX then Vector3.new(-1, 0, 0) else Vector3.zAxis)
	local axis = if math.abs(part.CFrame.RightVector:Dot(dir)) > 0.9 then Vector3.xAxis elseif math.abs(part.CFrame.LookVector:Dot(dir)) > 0.9 then Vector3.zAxis else Vector3.yAxis
	for _, piece in { { middle - long / 2, from }, { to, middle + long / 2 } } do
		local left = piece[2] - piece[1]
		if left > 0.3 then
			local new = part:Clone()
			local centre = (piece[1] + piece[2]) / 2
			new.Size = part.Size * (Vector3.one - axis) + axis * left
			new.CFrame = part.CFrame + dir * (centre - middle)
			new.Parent = part.Parent
			table.insert(list, { part = new, x = if alongX then centre else one.x, y = one.y, z = if alongX then one.z else centre, w = if alongX then left else one.w, h = one.h, d = if alongX then one.d else left, wall = one.wall })
		end
	end
	part:Destroy()
end

-- What lies behind an outer wall: enough ground to look around, and no way to fall off the map.
local function strip(now: Scene, one: Smash.Breach)
	local gone, outX, outZ = one.gone, one.outX or 0, one.outZ or 0
	local deep = Smash.outside(now.state, one, STRIP)
	local long = math.max(gone.w, gone.d) + 4
	local function put(name: string, out: number, side: number, y: number, size: Vector3): Part
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.Size = name, true, if outX ~= 0 then Vector3.new(size.Z, size.Y, size.X) else size
		part.CFrame = now.map.place(Vector3.new(gone.x + outX * out + math.abs(outZ) * side, y, gone.z + outZ * out + math.abs(outX) * side))
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = now.map.folder
		return part
	end
	if deep > 0 then
		local ground = put("Ground", deep / 2, 0, -0.6, Vector3.new(long, 1, deep + 1))
		ground.Material, ground.Color = Enum.Material.Concrete, Color3.fromHex("4A4F57")
	end
	for _, edge in if deep > 0 then { { deep + 0.5, 0, long, 1 }, { deep / 2, -long / 2, 1, deep + 1 }, { deep / 2, long / 2, 1, deep + 1 } } else { { 0.5, 0, long, 1 } } do
		local wall = put("Border", edge[1], edge[2], 28, Vector3.new(edge[3], 60, edge[4]))
		wall.Transparency, wall.CanQuery, wall.CastShadow = 1, false, false
	end
end

-- A whole house comes down. Nobody is safe in it any more, and nothing is left in the way.
local function collapse(now: Scene, index: number, x: number, z: number)
	local house, home = now.state.plan.homes[index], (now.map.shelters or {})[index] :: Instance?
	if now.fallen[index] or not home then
		return
	end
	now.fallen[index] = true
	for _, core in home:GetChildren() do
		if core:IsA("BasePart") then
			core.CanCollide, core.CanQuery, core.CanTouch = false, false, false
		end
	end
	local row, at = Furniture.List[house.kind], now.map.place(Vector3.new(house.x, 0, house.z)).Position
	local dx, dz = house.x - x, house.z - z
	local far = math.sqrt(dx * dx + dz * dz)
	if SmashService.Gone then
		SmashService.Gone(at, math.max(row.w, row.d) * 0.75)
	end
	home:SetAttribute("Kind", house.kind)
	home:SetAttribute("At", at)
	home:SetAttribute("Size", Vector3.new(math.max(row.w, row.d), row.h, math.min(row.w, row.d)))
	home:SetAttribute("Land", at)
	home:SetAttribute("Way", now.map.place(Vector3.zero):VectorToWorldSpace(if far > 1 then Vector3.new(-dx / far, 0, dz / far) else Vector3.zAxis))
	home:SetAttribute("How", "Burst")
	home:SetAttribute("Broken", workspace:GetServerTimeNow())
	task.delay(TIDY, home.ClearAllChildren, home)
	if SmashService.Noise then
		SmashService.Noise(at, 130)
	end
end

local function breach(now: Scene, breaches: { Smash.Breach }, x: number, z: number)
	local list = if #breaches > 0 then fixtures(now) else {}
	-- The hotel's chandelier: something broke a wall of the room it hangs in.
	local hall = now.whale and now.whale.hall
	if hall and #breaches > 0 and math.abs(x - hall.x) < hall.w / 2 + 6 and math.abs(z - hall.z) < hall.d / 2 + 6 then
		task.defer(SmashService.Whale)
	end
	for _, one in breaches do
		if one.home then
			collapse(now, one.home, x, z)
			continue
		elseif one.outX then
			strip(now, one)
		end
		local gone = one.gone
		if SmashService.Broke then
			SmashService.Broke(gone.x, gone.z, true)
		end
		local alongX = one.wall.w >= one.wall.d
		local from, to = if alongX then gone.x - gone.w / 2 else gone.z - gone.d / 2, if alongX then gone.x + gone.w / 2 else gone.z + gone.d / 2
		local tall = 12
		for i = #list, 1, -1 do
			local item = list[i]
			local across, middle, long = if alongX then item.z - gone.z else item.x - gone.x, if alongX then item.x else item.z, if alongX then item.w else item.d
			if math.abs(across) > 2.2 or middle + long / 2 <= from + 0.05 or middle - long / 2 >= to - 0.05 then
				continue
			elseif long > 9 and (item.part.Name ~= "Truss") then
				table.remove(list, i)
				if item.part.Name == "Wall" then
					tall = item.h
				end
				cut(list, item, alongX, from, to)
			elseif middle > from - 0.5 and middle < to + 0.5 then
				table.remove(list, i)
				item.part:Destroy()
			end
		end
		if now.map.carve then
			now.map.carve({ x = gone.x, z = gone.z, w = gone.w, d = gone.d }, false)
		end
		for _, piece in if now.map.carve then {} else one.left do -- a torn edge where the wall goes on, but not in rock
			local side = if alongX then math.sign(piece.x - gone.x) else math.sign(piece.z - gone.z)
			local at = if side > 0 then to else from
			local spot = now.map.place(if alongX then Vector3.new(at, -0.1, gone.z) else Vector3.new(gone.x, -0.1, at)).Position
			local away = CapsuleService.Threshold:VectorToWorldSpace(if alongX then Vector3.new(side, 0, 0) else Vector3.new(0, 0, -side)) -- into the hole
			ShopDress.Put(now.map.folder, "EdgeWall", CFrame.lookAlong(spot, away) * CFrame.Angles(0, math.pi, 0), Vector3.new(1, tall / 16, 1), true)
		end
		topple(now, gone.x, gone.z, math.max(gone.w, gone.d) / 2)
		local way = now.map.place(Vector3.zero):VectorToWorldSpace(if alongX then Vector3.new(0, 0, math.sign(gone.z - z)) else Vector3.new(-math.sign(gone.x - x), 0, 0))
		burst(now, "Wall", now.map.place(Vector3.new(gone.x, 0, gone.z)).Position, Vector3.new(math.max(gone.w, gone.d), tall, 1), way)
		if SmashService.Noise then
			SmashService.Noise(now.map.place(Vector3.new(gone.x, 1, gone.z)).Position, 100)
		end
	end
end

-- Breaks the walls in this square of the map. power: 4 when nothing is said, which also opens outer walls and brings houses down.
function SmashService.Breach(x: number, z: number, size: number, power: number?): number -- how many
	local now = scene
	local breaches = if now then Smash.breach(now.state, { x = x, z = z, w = size, d = size }, power) else {}
	if now then
		breach(now, breaches, x, z)
	end
	return #breaches
end

-- Sweeps away what hangs and stands around that is nobody's furniture: door frames, pillars, litter.
function SmashService.Clear(x: number, z: number, radius: number)
	local now = scene
	local list = if now then fixtures(now) else {}
	for i = #list, 1, -1 do
		local item = list[i]
		if (item.x - x) ^ 2 + (item.z - z) ^ 2 < radius ^ 2 and math.max(item.w, item.d) < 13 and item.part.Name ~= "Wall" and item.part.Name ~= "WallTrim" and Smash.Keep < math.sqrt(item.x ^ 2 + item.z ^ 2) then
			table.remove(list, i)
			item.part:Destroy()
		end
	end
end

-- Breaks something that hangs up there. Clients act it out like a piece of furniture.
local function shatter(now: Scene, one: any)
	local at = now.map.place(Vector3.new(one.x, 0, one.z)).Position
	if SmashService.Broke then
		SmashService.Broke(one.x, one.z)
	end
	for _, part in one.home:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery = false, false
		end
	end
	one.home:SetAttribute("Kind", one.kind)
	one.home:SetAttribute("At", at)
	one.home:SetAttribute("Size", Vector3.new(math.max(one.w, one.d), 4, math.min(one.w, one.d)))
	one.home:SetAttribute("Land", at)
	one.home:SetAttribute("Way", Vector3.zero)
	one.home:SetAttribute("How", "Burst")
	one.home:SetAttribute("Broken", workspace:GetServerTimeNow())
	task.delay(TIDY, one.home.ClearAllChildren, one.home)
end

-- The whale comes down. Clients let it drop, see SightsController, and it goes to pieces on the ground. landed: when it does.
SmashService.WhaleFalls = 1.7 -- the ropes groan first, then it falls
function SmashService.Whale(landed: ((x: number, z: number, reach: number) -> ())?): boolean
	local now = scene
	local whale = now and now.whale
	if not now or not whale then
		return false
	end
	now.whale = nil
	whale.home:SetAttribute("Falls", workspace:GetServerTimeNow())
	whale.home:SetAttribute("Drop", whale.high)
	task.delay(SmashService.WhaleFalls, function()
		if scene ~= now then
			return
		end
		if whale.bounce then -- once it has stopped hopping, everybody who comes later sees it down there too
			task.delay(2, function()
				for _, part in whale.home:GetChildren() do
					if part:IsA("BasePart") then
						part.CanCollide, part.CanQuery = false, false
						part.CFrame += Vector3.yAxis * -whale.high
					end
				end
			end)
		else -- the giant heart alone stays in one piece
			shatter(now, { home = whale.home, kind = whale.kind or "HangingWhale", x = whale.x, z = whale.z, w = whale.w or 22, d = whale.d or 38 })
		end
		if whale.crush ~= 0 then
			SmashService.Crush(whale.x, whale.z, whale.crush or 13, 3)
		end
		if SmashService.Noise then
			SmashService.Noise(now.map.place(Vector3.new(whale.x, 1, whale.z)).Position, 150)
		end
		local after = landed or SmashService.Landed
		if after then
			after(whale.x, whale.z, whale.reach)
		end
	end)
	return true
end
SmashService.Landed = nil :: ((number, number, number) -> ())? -- set by whoever knows what is under it

function SmashService.Open(x: number, z: number): boolean -- is there a hole in the roof up here?
	return scene ~= nil and (scene.map.open or (scene.map.sky ~= nil and scene.map.sky(z)) or scene.open[`{(x + 0) // TILE},{(z + 0) // TILE}`] == true)
end

-- Opens the roof around this spot, in whole tiles. The sky shines in from now on.
function SmashService.Roof(x: number, z: number, size: number)
	local now = scene
	if now then
		topple(now, x, z, size / 2)
		for i = #now.bays, 1, -1 do -- the glass over the great hall, one bay at a time
			local bay = now.bays[i]
			if math.abs(bay.x - x) < (bay.w + size) / 2 - 1 and math.abs(bay.z - z) < (bay.d + size) / 2 - 1 then
				table.remove(now.bays, i)
				shatter(now, bay)
				for cx = bay.x - bay.w / 2 + TILE / 2, bay.x + bay.w / 2, TILE do
					for cz = bay.z - bay.d / 2 + TILE / 2, bay.z + bay.d / 2, TILE do
						now.open[`{cx // TILE},{cz // TILE}`] = true
					end
				end
				if now.whale and math.abs(bay.x - now.whale.x) < 40 and math.abs(bay.z - now.whale.z) < 40 then
					SmashService.Whale() -- that was what it hung from
				end
			end
		end
	end
	if now and #now.roofs == 0 and now.map.tops then -- only wires and lamps hang up there
		local list = fixtures(now)
		for i = #list, 1, -1 do
			local item = list[i]
			if not item.wall and item.y - item.h / 2 > 8 and math.abs(item.x - x) < (size + item.w) / 2 and math.abs(item.z - z) < (size + item.d) / 2 then
				table.remove(list, i)
				item.part:Destroy()
			end
		end
	end
	if not now or #now.roofs == 0 then
		return
	end
	local over = now.map.over -- in a building with several storeys
	local highest = if over then over(x, z) else nil
	if highest and math.abs(highest - z) > 1 then -- somebody's floor is on top of this ceiling, so it is the roof up there that breaks
		SmashService.Roof(x, highest, size)
	end
	local new, middle = {}, Vector3.zero
	for column = math.floor((x - size / 2) / TILE + 0.5), math.floor((x + size / 2) / TILE - 0.5) do
		for row = math.floor((z - size / 2) / TILE + 0.5), math.floor((z + size / 2) / TILE - 0.5) do
			local key, cx, cz = `{column},{row}`, (column + 0.5) * TILE, (row + 0.5) * TILE
			if not now.open[key] and cz > 0 and (not over or over(cx, cz) == cz) and math.sqrt(cx * cx + cz * cz) > Smash.Keep + 5 then
				local hole, hit = { x = cx, z = cz, w = TILE, d = TILE }, false
				for i = #now.roofs, 1, -1 do
					local roof = now.roofs[i]
					local left = Smash.carve(roof.rect, hole)
					if #left ~= 1 or left[1] ~= roof.rect then
						hit = true
						table.remove(now.roofs, i)
						for _, rect in left do
							local part = roof.part:Clone()
							part.Size = Vector3.new(rect.w, roof.part.Size.Y, rect.d)
							part.CFrame = roof.part.CFrame + CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(roof.rect.x - rect.x, 0, rect.z - roof.rect.z)) -- the map runs mirrored along X
							for _, art in part:GetChildren() do
								if art:IsA("Texture") then -- the pattern stays where it was
									art.OffsetStudsU += (rect.x - rect.w / 2) - (roof.rect.x - roof.rect.w / 2)
									art.OffsetStudsV += (rect.z - rect.d / 2) - (roof.rect.z - roof.rect.d / 2)
								end
							end
							part.Parent = roof.part.Parent
							table.insert(now.roofs, { part = part, rect = rect })
						end
						roof.part:Destroy()
					end
				end
				if hit then
					now.open[key] = true
					middle += Vector3.new(cx, 0, cz)
					table.insert(new, { column = column, row = row, x = cx, z = cz })
				end
			end
		end
	end
	if #new == 0 then
		return
	end
	local list = fixtures(now)
	local top = if now.map.high then now.map.high(new[1].z) else now.map.top
	for _, tile in new do
		if now.map.carve then
			now.map.carve({ x = tile.x, z = tile.z, w = TILE, d = TILE }, true)
		end
		for i = #list, 1, -1 do
			local item = list[i]
			if not item.wall and item.y - item.h / 2 > 8 and math.abs(item.x - tile.x) < TILE / 2 + math.min(item.w / 2, 6) and math.abs(item.z - tile.z) < TILE / 2 + math.min(item.d / 2, 6) then
				table.remove(list, i)
				item.part:Destroy()
			end
		end
		for side, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local other = `{tile.column + way[1]},{tile.row + way[2]}`
			local mine, theirs = `{tile.column},{tile.row},{side}`, `{other},{if side % 2 == 1 then side + 1 else side - 1}`
			if now.edges[theirs] then
				now.edges[theirs]:Destroy()
				now.edges[theirs] = nil
			end
			if not now.open[other] and not now.map.carve then
				local home = Instance.new("Folder")
				home.Name, home.Parent = "Edge", now.map.folder
				local spot = now.map.place(Vector3.new(tile.x + way[1] * TILE / 2, top, tile.z + way[2] * TILE / 2)).Position
				local away = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(way[1], 0, -way[2])) -- into the hole
				ShopDress.Put(home, "EdgeRoof", CFrame.lookAlong(spot, away) * CFrame.Angles(0, math.pi, 0), nil, true)
				now.edges[mine] = home
			end
		end
	end
	middle /= #new
	local world = now.map.place(Vector3.new(middle.X, top, middle.Z)).Position
	burst(now, "Roof", world, Vector3.new(math.sqrt(#new) * TILE, top, math.sqrt(#new) * TILE))
	for _, sky in now.skies do
		if (sky - middle).Magnitude < 26 then
			return
		end
	end
	if #now.skies < SKIES then
		table.insert(now.skies, middle)
		local sky = Instance.new("Part")
		sky.Name, sky.Size, sky.CFrame, sky.Transparency = "Sky", Vector3.new(16, 0.2, 16), now.map.place(Vector3.new(middle.X, top + 1, middle.Z)), 1
		sky.Anchored, sky.CanCollide, sky.CanTouch, sky.CanQuery, sky.CastShadow = true, false, false, false, false
		local light = Instance.new("SurfaceLight")
		light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Shadows, light.Parent = Enum.NormalId.Bottom, top + 12, 60, 0.95, Color3.fromHex("A9C2FF"), false, sky
		sky.Parent = now.map.folder
	end
end

-- Keeps a creature's floor up to date, see Smash.watch.
function SmashService.Watch(floor: any, body: number, ignore: { [string]: boolean }?, wide: boolean?)
	if scene then
		Smash.watch(scene.state, floor, body, ignore, wide)
	end
end

-- A hole in the ice opened, or froze over.
function SmashService.Pit(rect: any, open: boolean)
	if scene then
		Smash.pit(scene.state, rect, open)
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
	local free, fates, breaches = Smash.ram(now.state, mind, floor, x, z, body)
	act(now, fates, mind)
	breach(now, breaches, mind.x, mind.z)
	return free
end

-- Somebody pushes one thing over. by: the creature that did it, which will not be startled by its own noise.
function SmashService.Knock(index: number, x: number, z: number, by: any?)
	if scene then
		act(scene, Smash.hit(scene.state, index, x, z), by)
	end
end

-- A gorilla takes the nearest thing. Where it stood, or nil when there is nothing.
function SmashService.Grab(mind: any, toX: number, toZ: number, wait: number): { x: number, z: number }?
	local now = scene
	local fate = now and Smash.grab(now.state, mind, toX, toZ, 11, wait)
	if not now or not fate then
		return nil
	end
	local home = now.map.homes[fate.index] :: Instance
	home:SetAttribute("Held", wait)
	act(now, { fate }, mind)
	local thing = now.state.plan.things[fate.index]
	return { x = thing.x, z = thing.z }
end

-- Is there an inner wall this way that something strong could go through? Where, or nil.
function SmashService.Ahead(x: number, z: number, dx: number, dz: number, far: number): { x: number, z: number }?
	local state = scene and scene.state
	for t = 1, if state then far else 0 do
		local atX, atZ = x + dx * t, z + dz * t
		for i = 1, (state :: Smash.State).fixed do
			local wall = (state :: Smash.State).walls[i]
			if math.abs(atX - wall.x) <= wall.w / 2 + 0.5 and math.abs(atZ - wall.z) <= wall.d / 2 + 0.5 then
				return if (wall :: any).firm then nil else { x = atX, z = atZ }
			end
		end
	end
	return nil
end

-- Something passes through here in a hurry, or lands here: small things fly aside.
function SmashService.Bump(x: number, z: number, radius: number, dx: number, dz: number, by: any?)
	local now = scene
	if now then
		for _, index in Smash.touching(now.state, x, z, radius) do
			if Smash.class(now.state, index) == "Light" and not now.state.broken[index] then
				act(now, Smash.hit(now.state, index, dx, dz), by)
			end
		end
	end
end

-- Is this house still standing?
function SmashService.Stands(home: number): boolean
	return scene == nil or not scene.fallen[home]
end

-- Does standing corn hide what is here?
function SmashService.Covered(x: number, z: number): boolean
	local corn = scene and scene.map.plan.corn
	return corn ~= nil and corn.at(x, z) ~= nil
end

-- Presses the corn down that this circle touches. It stays down until the next contract. How many blocks fell.
function SmashService.Mow(x: number, z: number, radius: number): number
	local now = scene
	local corn = now and now.map.plan.corn
	if not now or not corn or now.map.plan.land and now.map.plan.land.kelp then -- kelp stands up again behind anybody
		return 0
	end
	local fell = Corn.mow(corn, x, z, radius)
	for _, index in fell do
		if now.map.flatten then
			now.map.flatten(index)
		end
	end
	return #fell
end

-- Whole things within this distance of a spot, and what they are. Nothing right at the capsule.
function SmashService.Near(x: number, z: number, reach: number): { { index: number, x: number, z: number, w: number, d: number, h: number, need: number, kind: string, class: string } }
	local list = {}
	for _, index in if scene then Smash.touching(scene.state, x, z, reach) else {} do
		local thing = (scene :: Scene).state.plan.things[index]
		if Smash.class((scene :: Scene).state, index) ~= "Fixed" and math.sqrt(thing.x ^ 2 + thing.z ^ 2) > Smash.Keep then
			table.insert(list, { index = index, x = thing.x, z = thing.z, w = thing.w, d = thing.d, h = thing.h, need = Smash.need(thing.kind), kind = thing.kind, class = Smash.class((scene :: Scene).state, index) })
		end
	end
	return list
end

-- Could the wind move this?
function SmashService.Light(kind: string): boolean
	return Smash.Class[kind] == "Light"
end

-- Something heavy came down here. mighty: heavy enough for anything.
function SmashService.Crush(x: number, z: number, radius: number, mighty: (boolean | number)?)
	local now = scene
	if not now then
		return
	end
	local fates, chips = Smash.crush(now.state, x, z, radius, mighty)
	act(now, fates)
	if mighty == true or (type(mighty) == "number" and mighty >= 3) then
		SmashService.Mow(x, z, radius)
	end
	if #chips > 0 and os.clock() > now.chipped then -- the pyramid stands, but it loses blocks
		now.chipped = os.clock() + CHIPS
		local thing = now.state.plan.things[chips[1]]
		local dx, dz = x - thing.x, z - thing.z
		local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
		burst(now, "Wall", now.map.place(Vector3.new(x, 0, z)).Position, Vector3.new(math.clamp(radius, 5, 12), 12, 1), now.map.place(Vector3.zero):VectorToWorldSpace(Vector3.new(-dx / far, 0, dz / far)))
	end
end

-- How high the furniture is right here. For whatever walks over it.
function SmashService.Top(x: number, z: number): number
	local best = 0
	if scene then
		for i, thing in scene.state.plan.things do
			if not scene.state.broken[i] and math.abs(x - thing.x) < thing.w / 2 + 1 and math.abs(z - thing.z) < thing.d / 2 + 1 then
				best = math.max(best, thing.h)
			end
		end
	end
	return best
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
			for _, player in if one.mild then {} else Players:GetPlayers() do
				local root = Body.root(player)
				if root and SmashService.Hit and not player:GetAttribute("Ride") and root.Position.Y - Floor.at(root.Position) < 7 then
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
			local dx, dz = Grid.between({ x = wasX, z = wasZ }, { x = x, z = z })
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
