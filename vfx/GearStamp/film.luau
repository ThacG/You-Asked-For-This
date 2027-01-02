-- Plays the real scripts of the item and ability effects in a small pretend world and writes down what can be seen at chosen moments, for
-- look.py to draw. It shows place, size, timing and overlap, not the light and the finish of Studio.
--   lune run vfx/GearStamp/film <scene> <out.json> [calm] [dark] [shop] [models=<folder with the baked models>]
local fs, serde, luau, process, rbx = require("@lune/fs"), require("@lune/serde"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox")
local V, CF, C3 = rbx.Vector3.new, rbx.CFrame, rbx.Color3
local UP = rbx.Vector3.yAxis
local calm, dark, shop = false, false, false -- shop: dark, with the greenish lamps of the supermarket
for i, word in process.args do
	shop = shop or word == "shop"
	calm, dark = calm or word == "calm", dark or word == "dark" or shop
end
local clock, START = 1000, 1000
local seed = 7
local function dice(): number
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end
local function between(range: any): number
	return range.Min + (range.Max - range.Min) * dice()
end

-- Things ----------------------------------------------------------------------------------------------------------------------------------
local world: any
local emitters = {}
local PARTS = { Part = true, WedgePart = true, CornerWedgePart = true, MeshPart = true }
local raw = setmetatable({}, { __mode = "k" })
local make
local methods = {}
function methods:GetChildren()
	return table.clone(raw[self].children)
end
function methods:GetDescendants()
	local list = {}
	local function walk(item)
		for _, child in raw[item].children do
			table.insert(list, child)
			walk(child)
		end
	end
	walk(self)
	return list
end
function methods:FindFirstChild(name)
	for _, child in raw[self].children do
		if child.Name == name then
			return child
		end
	end
	return nil
end
methods.WaitForChild = methods.FindFirstChild
function methods:FindFirstChildOfClass(name)
	for _, child in raw[self].children do
		if child.ClassName == name then
			return child
		end
	end
	return nil
end
function methods:IsA(name)
	local class = self.ClassName
	return class == name or (name == "BasePart" and PARTS[class] == true) or name == "Instance" or (name == "Decal" and class == "Texture")
end
function methods:IsDescendantOf(other)
	local at = self.Parent
	while at do
		if at == other then
			return true
		end
		at = at.Parent
	end
	return false
end
function methods:GetAttribute(name)
	return raw[self].attributes[name]
end
function methods:SetAttribute(name, value)
	raw[self].attributes[name] = value
end
function methods:GetPivot()
	return (self:FindFirstChild("HumanoidRootPart") or self).CFrame
end
function methods:Destroy()
	for _, child in self:GetChildren() do
		child:Destroy()
	end
	self.Parent = nil
	emitters[self] = nil
end
methods.ClearAllChildren = function(self)
	for _, child in self:GetChildren() do
		child:Destroy()
	end
end
function methods:Clone()
	local copy = make(self.ClassName)
	for name, value in raw[self].values do
		if name ~= "Parent" then
			copy[name] = value
		end
	end
	for _, child in self:GetChildren() do
		child:Clone().Parent = copy
	end
	return copy
end
function methods:GetPropertyChangedSignal()
	return { Connect = function() return { Disconnect = function() end } end }
end
methods.GetAttributeChangedSignal = methods.GetPropertyChangedSignal
local function place(item: any): any
	return if item.ClassName == "Attachment" then item.Parent.CFrame * raw[item].values.CFrame else item.CFrame
end
local AIM = { Top = CF.fromMatrix(rbx.Vector3.zero, rbx.Vector3.xAxis, -rbx.Vector3.zAxis, UP), Bottom = CF.fromMatrix(rbx.Vector3.zero, rbx.Vector3.xAxis, rbx.Vector3.zAxis, -UP), Front = CF.Angles(0, math.pi, 0), Back = CF.new(), Right = CF.Angles(0, math.pi / 2, 0), Left = CF.Angles(0, -math.pi / 2, 0) }
local function emit(self)
	local values, from = raw[self].values, place(self.Parent)
	local aim = from * AIM[(values.EmissionDirection or rbx.Enum.NormalId.Top).Name]
	local wide = values.SpreadAngle or rbx.Vector2.zero
	local way = (aim * CF.Angles(math.rad((dice() * 2 - 1) * wide.Y), math.rad((dice() * 2 - 1) * wide.X), 0)):VectorToWorldSpace(rbx.Vector3.zAxis)
	local start = from.Position
	if PARTS[self.Parent.ClassName] then
		local size = self.Parent.Size
		start = (from * CF.new((dice() - 0.5) * size.X, (dice() - 0.5) * size.Y, (dice() - 0.5) * size.Z)).Position
	end
	local sheet = values.FlipbookLayout and ({ Grid2x2 = 2, Grid4x4 = 4, Grid8x8 = 8 })[values.FlipbookLayout.Name]
	table.insert(raw[self].flying, { at = start, move = way * between(values.Speed or rbx.NumberRange.new(5)), age = 0, life = between(values.Lifetime or rbx.NumberRange.new(5)),
		turn = between(values.Rotation or rbx.NumberRange.new(0)), spin = between(values.RotSpeed or rbx.NumberRange.new(0)), vary = dice() * 2 - 1, sheet = sheet, first = if sheet and values.FlipbookStartRandom then math.floor(dice() * sheet * sheet) else 0, rate = between(values.FlipbookFramerate or rbx.NumberRange.new(1)) })
end
function methods:Emit(count)
	for _ = 1, count do
		emit(self)
	end
	raw[self].thrown = (raw[self].thrown or 0) + count
end
local function sequence(list: any, t: number, vary: number?): number
	local keys = list.Keypoints
	for i = 2, #keys do
		if t <= keys[i].Time then
			local a, b = keys[i - 1], keys[i]
			local u = (t - a.Time) / math.max(1e-6, b.Time - a.Time)
			return a.Value + (b.Value - a.Value) * u + (a.Envelope + (b.Envelope - a.Envelope) * u) * (vary or 0)
		end
	end
	return keys[#keys].Value
end
local function colour(list: any, t: number): any
	local keys = list.Keypoints
	for i = 2, #keys do
		if t <= keys[i].Time then
			return keys[i - 1].Value:Lerp(keys[i].Value, (t - keys[i - 1].Time) / math.max(1e-6, keys[i].Time - keys[i - 1].Time))
		end
	end
	return keys[#keys].Value
end
local function fly(dt: number)
	for item in emitters do
		local values, flying = raw[item].values, raw[item].flying
		if item.Parent then
			local step = dt * (values.TimeScale or 1)
			if values.Enabled and (values.Rate or 0) > 0 then
				raw[item].due = (raw[item].due or 0) + values.Rate * step
				while raw[item].due >= 1 do
					raw[item].due -= 1
					emit(item)
				end
			end
			for i = #flying, 1, -1 do
				local one = flying[i]
				one.age += step
				if one.age >= one.life then
					table.remove(flying, i)
				else
					one.move = one.move * (2 ^ (-(values.Drag or 0) * step)) + (values.Acceleration or rbx.Vector3.zero) * step
					one.at += one.move * step
					one.turn += one.spin * step
				end
			end
		end
	end
end

local meta = {}
meta.__index = function(self, name)
	local me = raw[self]
	if methods[name] then
		return methods[name]
	elseif name == "Parent" then
		return me.parent
	elseif name == "ClassName" then
		return me.class
	elseif name == "WorldCFrame" then
		return place(self)
	elseif name == "WorldPosition" then
		return place(self).Position
	elseif name == "Position" and me.values.CFrame then
		return me.values.CFrame.Position
	elseif me.values[name] ~= nil then
		return me.values[name]
	end
	return self:FindFirstChild(name)
end
meta.__newindex = function(self, name, value)
	local me = raw[self]
	if name == "Parent" then
		if me.parent then
			local list = raw[me.parent].children
			local i = table.find(list, self)
			if i then
				table.remove(list, i)
			end
		end
		me.parent = value
		if value then
			table.insert(raw[value].children, self)
		end
	elseif name == "WorldCFrame" then
		me.values.CFrame = me.parent.CFrame:Inverse() * value
	elseif name == "Position" and PARTS[me.class] then
		me.values.CFrame = (me.values.CFrame - me.values.CFrame.Position) + value
	else
		me.values[name] = value
	end
end
function make(class: string, name: string?, parent: any?): any
	local item = setmetatable({}, meta)
	raw[item] = { class = class, children = {}, attributes = {}, values = { Name = name or class }, flying = {} }
	local values = raw[item].values
	if PARTS[class] then
		values.Size, values.CFrame, values.Color, values.Transparency, values.Material = V(4, 1, 2), CF.new(), C3.new(0.6, 0.6, 0.6), 0, rbx.Enum.Material.Plastic
		values.AssemblyLinearVelocity = rbx.Vector3.zero
	elseif class == "Attachment" then
		values.CFrame = CF.new()
	elseif class == "ParticleEmitter" then
		emitters[item] = true
	end
	if parent then
		item.Parent = parent
	end
	return item
end

-- Services --------------------------------------------------------------------------------------------------------------------------------
world = make("Workspace", "Workspace")
local store, lighting = make("ReplicatedStorage", "ReplicatedStorage"), make("Lighting", "Lighting")
local solids, people = {}, {}
local function signal()
	local list = {}
	return { list = list, Connect = function(_, act)
		list[act] = true
		return { Disconnect = function()
			list[act] = nil
		end }
	end }
end
local beats = { PreRender = signal(), Heartbeat = signal(), PreSimulation = signal(), Stepped = signal(), RenderStepped = signal() }
local waiting = {}
local function later(seconds, act, ...)
	local job = { at = clock + (seconds or 0), act = act, with = { ... } }
	table.insert(waiting, job)
	return job
end
local function go(thread, ...)
	local ok, why = coroutine.resume(thread, ...)
	if not ok then
		print("FAILED " .. tostring(why) .. "\n" .. debug.traceback(thread))
	end
end
local pretend = {
	delay = later,
	wait = function(seconds)
		later(math.max(seconds or 0, 1 / 60), coroutine.running())
		return coroutine.yield()
	end,
	spawn = function(act, ...)
		local thread = if type(act) == "thread" then act else coroutine.create(act)
		go(thread, ...)
		return thread
	end,
	defer = function(act, ...)
		return later(0, act, ...)
	end,
	cancel = function(job)
		local i = table.find(waiting, job)
		if i then
			table.remove(waiting, i)
		end
	end,
}
local sounds = {}
local me: any
local players = { LocalPlayer = nil :: any, PlayerRemoving = signal(), PlayerAdded = signal() }
function players:GetPlayers()
	return people
end
function players:GetPlayerByUserId(id)
	for _, one in people do
		if one.UserId == id then
			return one
		end
	end
	return nil
end
local function cast(from: any, way: any): any
	local best, far = nil, 1
	for _, box in solids do
		local space = box.CFrame:Inverse()
		local a, d, half = space * from, space:VectorToWorldSpace(way), box.Size / 2
		local low, high, normal = 0, 1, nil
		local free = false
		for _, axis in { "X", "Y", "Z" } do
			if math.abs(d[axis]) < 1e-9 then
				free = free or math.abs(a[axis]) > half[axis]
			else
				local t0, t1 = (-half[axis] - a[axis]) / d[axis], (half[axis] - a[axis]) / d[axis]
				if t0 > t1 then
					t0, t1 = t1, t0
				end
				if t0 > low then
					low, normal = t0, axis
				end
				high = math.min(high, t1)
			end
		end
		if not free and normal and low <= high and low < far then
			far = low
			local n = ({ X = V(1, 0, 0), Y = V(0, 1, 0), Z = V(0, 0, 1) })[normal]
			best = { Position = from + way * low, Instance = box, Material = box.Material, Normal = box.CFrame:VectorToWorldSpace(if d:Dot(n) > 0 then -n else n), Distance = way.Magnitude * low }
		end
	end
	return best
end
raw[world].values.GetServerTimeNow = function()
	return clock
end
raw[world].values.Raycast = function(_, from, way)
	return cast(from, way)
end
raw[world].values.Gravity = 196.2
raw[world].values.BulkMoveTo = function(_, parts, frames)
	for i, part in parts do
		part.CFrame = frames[i]
	end
end
local camera: any = { CFrame = CF.new(), FieldOfView = 70, ViewportSize = rbx.Vector2.new(960, 540) }
function camera:WorldToViewportPoint(at)
	local spot = self.CFrame:Inverse() * at
	local scale = 270 / math.tan(math.rad(self.FieldOfView / 2))
	return V(480 + spot.X / -spot.Z * scale, 270 - spot.Y / -spot.Z * scale, -spot.Z)
end
raw[world].values.CurrentCamera = camera

local services = {
	Players = players, ReplicatedStorage = store, Workspace = world, Lighting = lighting,
	RunService = setmetatable({ BindToRenderStep = function(_, name, _, act)
		beats[name] = signal()
		beats[name].list[act] = true
	end, UnbindFromRenderStep = function(_, name)
		beats[name] = nil
	end, IsStudio = function()
		return true
	end }, { __index = beats }),
	Debris = { AddItem = function(_, item, seconds)
		later(seconds or 10, function()
			item:Destroy()
		end)
	end },
	TweenService = { Create = function(_, item, info, goal)
		return { Play = function()
			for name, value in goal do
				item[name] = value
			end
		end }
	end },
	ContentProvider = { PreloadAsync = function() end },
}

local stands = {
	Ui = { calm = function()
		return calm
	end }, Obey = { look = function()
		return { particles = 1 }
	end }, Settings = { of = function()
		return false
	end }, Art = { of = function(name)
		return name
	end, known = function()
		return true
	end }, Sfx = { at = function(_, name)
		table.insert(sounds, { clock - START, name })
	end, play = function() end },
	Fx = setmetatable({ Step = function() end, Punch = function() end }, { __index = function()
		return function() end
	end }), MoodController = { Thump = function() end }, StarterFx = {}, Kit = { IVORY = C3.fromHex("FFF1D2"), MINT = C3.fromHex("7CF0C0"), YELLOW = C3.fromHex("FFD23C") },
	Props = { flames = function()
		return {}
	end, puffs = function() end, burst = function() end, plain = function(size, color, shape)
		local part = make("Part")
		part.Size, part.Color, part.Shape = size, color, shape
		return part
	end }, HandsController = { Jab = function() end },
	Poses = { apply = function(character, pose, share) -- the joints are not there, so the whole body leans as far as its root would
		local old = raw[character].bent or {}
		local new = {}
		for name, turn in pose do
			new[name] = (old[name] or CF.new()):Lerp(turn, share)
		end
		raw[character].bent = new
	end },
} :: { [string]: any }
local loaded = {}
local token
local function path(name: string): string?
	for _, folder in { "src/run/client/", "src/run/client/Controllers/", "src/run/client/HugeBodies/", "src/lobby/client/", "src/common/shared/", "src/run/shared/", "src/common/client/" } do
		if fs.isFile(folder .. name .. ".luau") then
			return folder .. name .. ".luau"
		end
	end
	return nil
end
function token(name: string): any
	return { token = name, Parent = if name ~= "Client" then token("Client") else nil, WaitForChild = function(_, child)
		return token(child)
	end, FindFirstChild = function(_, child)
		return token(child)
	end }
end
raw[store].values.WaitForChild = nil
local function need(item: any): any
	local name = item.token
	if stands[name] then
		return stands[name]
	elseif loaded[name] == nil then
		local at = assert(path(name), name)
		loaded[name] = luau.load(luau.compile(fs.readFile(at)), { debugName = name, environment = setmetatable({
			game = { GetService = function(_, which)
				if which == "ReplicatedStorage" then
					return setmetatable({ WaitForChild = function(_, child)
						return token(child)
					end }, { __index = function(_, key)
						return if key == "FindFirstChild" then function(_, child)
							return store:FindFirstChild(child)
						end elseif key == "Common" then setmetatable({}, { __index = function(_, child)
							return token(child)
						end }) else (store :: any)[key]
					end })
				end
				return assert(services[which], which)
			end }, workspace = world, script = { Parent = setmetatable({ Parent = token("Client") }, { __index = token("Client") }) }, require = need, task = pretend, warn = function(why)
				print("WARN " .. why)
			end, os = { clock = function()
				return clock
			end, time = os.time }, Instance = { new = make }, TweenInfo = { new = function() end }, RaycastParams = { new = function()
				return {}
			end }, Random = Random,
			Vector3 = rbx.Vector3, Vector2 = rbx.Vector2, CFrame = CF, Color3 = C3, UDim2 = rbx.UDim2, UDim = rbx.UDim, Enum = rbx.Enum, NumberRange = rbx.NumberRange, NumberSequence = rbx.NumberSequence, NumberSequenceKeypoint = rbx.NumberSequenceKeypoint, ColorSequence = rbx.ColorSequence, ColorSequenceKeypoint = rbx.ColorSequenceKeypoint, Font = rbx.Font, Rect = rbx.Rect,
		}, {}) :: any })()
	end
	return loaded[name]
end

-- The finished models, as the stage script puts them there, when the last argument before the words names their folder
local function shelf(folder: string)
	local set = make("Folder", "GearPieces", store)
	for _, file in fs.readDir(folder) do
		if string.sub(file, -5) == ".json" then
			local row = serde.decode("json", fs.readFile(`{folder}/{file}`))
			local body = row.parts.Body
			local part = make("MeshPart", string.sub(file, 1, -6), set)
			part.Size, part.Color, part.Model = V(unpack(body.size)), C3.new(1, 1, 1), string.sub(file, 1, -6)
			part:SetAttribute("Centre", V(unpack(body.centre)))
		end
	end
end
for _, word in process.args do
	if string.sub(word, 1, 7) == "models=" then
		shelf(string.sub(word, 8))
	end
end

-- The set ---------------------------------------------------------------------------------------------------------------------------------
local function solid(size: any, at: any, color: string, material: any?): any
	local part = make("Part", "Solid", world)
	part.Size, part.CFrame, part.Color, part.Material = size, CF.new(at), C3.fromHex(color), material or rbx.Enum.Material.Concrete
	table.insert(solids, part)
	return part
end
local LIMBS = { { "Head", V(1.2, 1.2, 1.2), V(0, 1.6, 0), "E8B58A" }, { "UpperTorso", V(2, 2, 1), V(0, 0, 0), "3F6EA8" }, { "LeftHand", V(0.9, 2, 0.9), V(-1.45, 0, 0), "E8B58A" }, { "RightHand", V(0.9, 2, 0.9), V(1.45, 0, 0), "E8B58A" }, { "LeftFoot", V(0.95, 2, 0.95), V(-0.5, -2, 0), "34404E" }, { "RightFoot", V(0.95, 2, 0.95), V(0.5, -2, 0), "34404E" } }
local function person(id: number, at: any): any
	local player = make("Player", "Player" .. id)
	local body = make("Model", "Player" .. id, world)
	raw[player].values.UserId, raw[player].values.Character = id, body
	local root = make("Part", "HumanoidRootPart", body)
	root.Size, root.Transparency, root.CFrame = V(2, 2, 1), 1, at
	for _, row in LIMBS do
		local limb = make("Part", row[1], body)
		limb.Size, limb.Color = row[2], C3.fromHex(row[4])
	end
	make("Humanoid", "Humanoid", body)
	make("PlayerGui", "PlayerGui", player)
	table.insert(people, player)
	return player
end
local function stand(player: any, at: any, runs: number?) -- runs: how far the swing of the legs is
	local body = player.Character
	body.HumanoidRootPart.CFrame = at
	local grip = body.RightHand.CFrame
	local bent = raw[body].bent or {}
	raw[body].bent = nil
	if bent.Root then
		at = at * CF.new(0, -1, 0) * bent.Root * (bent.Waist or CF.new()) * CF.new(0, 1, 0)
	end
	for _, row in LIMBS do
		local swing = 0
		if runs then
			local side = if string.find(row[1], "Left") then 1 else -1
			swing = if string.find(row[1], "Foot") then math.sin(runs) * 0.9 * side elseif string.find(row[1], "Hand") then -math.sin(runs) * 1.1 * side else 0
		end
		local top = V(0, row[2].Y / 2, 0)
		local joint = bent[({ LeftHand = "LeftShoulder", RightHand = "RightShoulder", LeftFoot = "LeftHip", RightFoot = "RightHip", Head = "Neck" })[row[1]]]
		local turned = if joint then joint * CF.new(-top) elseif row[1] == "Head" then CF.new(-top) else CF.Angles(swing, 0, 0) * CF.new(-top)
		body[row[1]].CFrame = at * CF.new(row[3] + top) * turned
		local held = if row[1] == "RightHand" then body:FindFirstChild("GearStandIn") else nil
		if held then -- limbs here are in one piece, so the hand is a stud further down
			raw[held].grip = raw[held].grip or grip:Inverse() * held.CFrame
			held.CFrame = body[row[1]].CFrame * CF.new(0, -0.8, 0) * raw[held].grip
		end
	end
end

-- The pieces of a huge monster, as big as the stage script makes them
local GROWN, DOWN = { Sandworm = 4.4, Cyclops = 4.45, HauntedHouse = 3.6, Sandworm_Mound = 2.6, CyclopsRock = 1, CyclopsThing = 1, CyclopsShed = 1, Colossus = 4, Flytrap = 4, FlytrapVine = 4, Hydra = 2, Jellyfish = 2, Centipede = 2, WalkingVolcano = 2, SkyWhale = 2 } :: { [string]: number }, { HauntedHouse = 4.51, Colossus = 5.25 } :: { [string]: number }
local function herd(kind: string)
	for _, word in process.args do
		if string.sub(word, 1, 10) == "creatures=" then
			local set, folder = store:FindFirstChild("CreaturePieces") or make("Folder", "CreaturePieces", store), string.sub(word, 11)
			for _, file in fs.readDir(folder) do
				local bare = string.match(file, "^(.+)%.json$")
				if bare and string.sub(bare, 1, #kind) == kind and bare ~= kind then
					local k, down = GROWN[string.match(bare, "^%a+") :: string] or GROWN[bare] or GROWN[kind] or 1, DOWN[kind] or 0
					for slot, row in serde.decode("json", fs.readFile(`{folder}/{file}`)).parts do
						local part = make("MeshPart", (string.gsub(bare, "_", "")), set)
						part.Size, part.Color, part.Model = V(row.size[1], row.size[2], row.size[3]) * k, C3.new(1, 1, 1), `{bare}#{slot}`
						if slot ~= "Body" then
							part.Material, part.Color = rbx.Enum.Material.Neon, C3.fromHex("FFE2A0")
						end
						part:SetAttribute("Centre", V(row.centre[1], row.centre[2] - down, row.centre[3]) * k)
					end
				end
			end
		end
	end
end

local scenes = {}
local Show: any
local function play(event: any)
	event.level = event.level or 1
	Show.Play(event)
end
local function corridor(high: number?)
	local up = (high or 16) - 16
	solid(V(30, 1, 120), V(0, -0.5, 0), "C9C2B2")
	solid(V(1, 16 + up, 120), V(-15, 8 + up / 2, 0), "D9CDB4")
	solid(V(1, 16 + up, 120), V(15, 8 + up / 2, 0), "D9CDB4")
	solid(V(30, 16 + up, 1), V(0, 8 + up / 2, 40), "CFC2A6")
	if dark then
		solid(V(30, 1, 120), V(0, 16.5 + up, 0), "B9B2A4")
	end
	for z = -14, if shop then 22 else -99, 18 do
		local lamp = make("Part", "Lamp", world)
		lamp.Size, lamp.CFrame, lamp.Color, lamp.Material = V(3, 0.3, 1), CF.new(0, 14 + up, z), C3.fromHex("E8FFD8"), rbx.Enum.Material.Neon
		local light = make("PointLight", "Light", lamp)
		light.Color, light.Range, light.Brightness, light.Enabled = C3.fromHex("DCFFB8"), 30, 3.2, true
	end
	for i = 0, if shop then 14 else -1 do -- the joints of its tiles
		solid(V(30, 0.02, 0.08), V(0, 0, -18 + i * 3), "8E887A")
		solid(V(0.08, 0.02, 60), V(-14 + i * 3, 0, 4), "8E887A")
	end
end
local function open()
	solid(V(400, 1, 400), V(0, -0.5, 0), "E2C48C", rbx.Enum.Material.Sand)
	solid(V(10, 14, 8), V(24, 6, 30), "C79A62", rbx.Enum.Material.Rock)
	solid(V(16, 9, 9), V(-34, 4, 44), "C08F58", rbx.Enum.Material.Rock)
end

-- who: 1 sees it through their own eyes, 2 watches
function scenes.stamp(eyes: string)
	if eyes == "room" then
		corridor()
	else
		open()
	end
	local caster = person(1, CF.lookAlong(V(0, 3, -14), V(0, 0, 1)))
	local other = person(2, CF.lookAlong(V(15, 3, -8), V(-1, 0, 1)))
	me = if eyes == "side" then other else caster
	play({ kind = "Stamp", what = "Cast", by = 1, at = V(0, 0, 6), when = START + 0.9, from = START, radius = 7, high = if eyes == "room" and dark then 16 else 60 })
	return { times = { 0.1, 0.4, 0.8, 0.875, 0.905, 0.935, 1.0, 1.08, 1.2, 1.35, 1.7, 1.9, 2.05, 2.3, 2.6, 3.4 }, each = function()
		stand(caster, CF.lookAlong(V(0, 3, -14), V(0, 0, 1)))
		stand(other, CF.lookAlong(V(15, 3, -8), V(-1, 0, 1)))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "side" then CF.lookAt(V(20, 9, -17), V(0, 7.5, 6)) elseif eyes == "top" then CF.lookAt(V(0, 24, -12), V(0, 0, 6)) else CF.lookAt(V(0, 4.6, -14), V(0, 6, 6))
	end }
end

function scenes.overtime(eyes: string)
	solid(V(400, 1, 400), V(0, -0.5, 0), if dark then "B9B2A4" else "E2C48C")
	for i = 0, 12 do
		solid(V(3, 9, 3), V(-16, 4.5, i * 20), "8E8676")
		solid(V(3, 9, 3), V(16, 4.5, i * 20 + 10), "8E8676")
	end
	local runner = person(1, CF.lookAlong(V(0, 3, 0), V(0, 0, 1)))
	local other = person(2, CF.new(0, 3, -60))
	me = if eyes == "own" or eyes == "mine" then runner else other -- mine: the own body with another camera
	raw[runner].values.Parent = nil
	runner:SetAttribute("OverFrom", START + 0.35)
	runner:SetAttribute("OverUntil", START + 6.35)
	runner:SetAttribute("PantUntil", START + 10.35)
	runner:SetAttribute("OverFast", 1.6)
	play({ kind = "Overtime", what = "Cast", by = 1, who = 1, at = V(0, 3, 0), when = START + 0.35, from = START, stops = START + 6.35, ends = START + 10.35 })
	local z, last = 0, 0
	return { times = { 0.16, 0.24, 0.31, 0.38, 0.42, 0.46, 0.55, 0.7, 1.5, 2.3, 2.42, 2.55, 3, 4.33, 4.42, 4.6, 5.4, 5.9, 6.2, 6.45, 6.6, 7.1, 8.4, 9.1, 9.6 }, each = function(t)
		local speed = if t < 0.35 then 0 elseif t < 6.35 then 25.6 * math.min(1, (t - 0.35) / 0.12 + 0.4) elseif t < 10.35 then 5 else 16
		z += speed * math.max(0, t - last)
		last = t
		local at = CF.lookAlong(V(0, 3 + (if speed > 6 then 0.25 * math.abs(math.sin(z * 0.55)) else 0), z), V(0, 0, 1))
		stand(runner, at, if speed > 6 then z * 0.55 else nil)
		runner.Character.HumanoidRootPart.AssemblyLinearVelocity = V(0, 0, speed)
		stand(other, CF.new(0, 3, -60))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(at.Position + V(0, 1.6, 0.3), V(0, -0.1, 1)) elseif eyes == "front" then CF.lookAt(at.Position + V(-5, 2, 8), at.Position + V(0, 0, -2)) elseif eyes == "back" then CF.lookAt(at.Position + V(3, 4, -24), at.Position + V(0, 0.5, -3)) elseif eyes == "wide" or eyes == "mine" then CF.lookAt(at.Position + V(-17, 2.5, -5), at.Position + V(0, 0.5, -5)) else CF.lookAt(at.Position + V(-9, 4, -13), at.Position + V(0, 0, -1))
	end }
end

function scenes.wrap(eyes: string)
	corridor()
	local worn = person(1, CF.lookAlong(V(0, 3, 0), V(0, 0, 1)))
	local other = person(2, CF.new(3, 3, 9))
	me = if eyes == "own" then worn else other
	worn:SetAttribute("Wrapped", 1)
	play({ kind = "BubbleWrap", what = "Cast", by = 1, who = 1, at = V(0, 3, 0), when = START, stops = START + 120 })
	later(1.5, function()
		worn:SetAttribute("Wrapped", nil)
		Show.Play({ kind = "BubbleWrap", what = "Pop", by = 1, who = 1, at = V(0, 3, 0), when = START + 1.5, level = 1, push = V(-20, 26, -20), left = 0 })
	end)
	return { times = { 0.06, 0.14, 0.25, 0.43, 0.6, 0.9, 1.49, 1.52, 1.56, 1.61, 1.68, 1.78, 1.95, 2.2, 2.55, 2.65 }, each = function(t)
		local u = math.max(0, t - 1.5)
		local away = math.min(1, u / 0.6)
		stand(worn, CF.lookAlong(V(-9 * away, 3 + 14 * away * (1 - away), -9 * away), V(0, 0, 1)))
		stand(other, CF.new(3, 3, 30))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(worn.Character.HumanoidRootPart.CFrame.Position + V(0, 1.6, 0.3), V(0, -0.1, 1)) else CF.lookAt(V(5, 5, 9), V(-0.5, 2.5, 0))
	end }
end

function scenes.stapler(eyes: string)
	corridor()
	local who = person(1, CF.lookAlong(V(3, 3, -12), V(0, 0, 1)))
	local other = person(2, CF.new(-7, 3, 0))
	me = if eyes == "own" then who else other
	local hooked = V(-6, 9, 39.5)
	local lands = 0.95
	if eyes == "loot" then
		local crate = make("Part", "Crate", world)
		crate.Size, crate.Color = V(2, 2, 2), C3.fromHex("B0803C")
		play({ kind = "GrapplingStapler", what = "Loot", by = 1, at = V(-6, 1, 22), to = V(2, 1, -9), when = START, stops = START + 0.7 })
		lands = 0
		later(0, function()
			for i = 0, 200 do
				later(i / 120, function()
					local u = math.min(1, i / 120 / 0.7)
					crate.CFrame = CF.new(V(-6, 1, 22):Lerp(V(2, 1, -9), u) + V(0, 3 * u * (1 - u), 0))
				end)
			end
		end)
	else
		play({ kind = "GrapplingStapler", what = "Pull", by = 1, who = 1, at = V(3, 3, -12), when = START, stops = START + 0.95, hook = hooked, p1 = V(3, 3, -12), p2 = V(-6, 9, 37) })
	end
	return { times = { 0.03, 0.07, 0.1, 0.125, 0.165, 0.2, 0.24, 0.35, 0.6, 0.9, 1.0, 1.15, 1.4, 1.8, 2.3, 3 }, each = function(t)
		local u = if lands > 0 then math.clamp((t - 0.2) / 0.75, 0, 1) else 0
		local at = V(3, 3, -12):Lerp(V(-6, 9, 37), u)
		if t > 0.95 and lands > 0 then
			at = V(-6, math.max(3, 9 - 90 * (t - 0.95) ^ 2), 37)
		end
		stand(who, CF.lookAlong(at, V(-0.15, 0, 1)))
		who.Character.RightHand.CFrame = CF.new(at + V(-1.4, 1, 1.6))
		stand(other, CF.new(-7, 3, 0))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAt(at + V(0, 1.6, 0), hooked + V(0, if u >= 1 then -6 else 0, 0)) elseif eyes == "loot" then CF.lookAt(V(10, 7, -19), V(-3, 2, 12)) elseif eyes == "wall" then CF.lookAt(V(5, 8, 26), V(-6, 7, 39)) else CF.lookAt(V(-12, 8, -19), V(0, 5, 8))
	end }
end

-- A plain monster of blocks, which leans when the glue pulls at it
local BEAST = { { V(4.4, 4, 6.4), V(0, 5, 0), "5E8C4A" }, { V(3, 3, 4), V(0, 8, 3.6), "6FA257" }, { V(1.3, 3.4, 1.6), V(-1.3, 1.7, 0.6), "4C753B" }, { V(1.3, 3.4, 1.6), V(1.3, 1.7, -0.4), "4C753B" }, { V(1.4, 1.4, 5), V(0, 4.6, -5), "4C753B" } }
local function beast(at: any): (any, (any?) -> ())
	local body = make("Model", "Dinosaur", world)
	local root = make("Part", "Root", body)
	root.Size, root.Transparency, root.CFrame = V(4.4, 9, 6), 1, at * CF.new(0, 4.5, 0)
	raw[body].values.PrimaryPart = root
	local list = {}
	for _, row in BEAST do
		local part = make("Part", "Limb", body)
		part.Size, part.Color = row[1], C3.fromHex(row[3])
		table.insert(list, { part, row[2] })
	end
	local cut
	return body, function(to)
		at = to or at
		root.CFrame = at * CF.new(0, 4.5, 0)
		local shown = (need(token("GearFx")).Shown or {})[body] -- as CreatureController does it
		if not cut then
			cut = make("Highlight", "Cut", body)
			cut.OutlineColor = C3.fromHex("FFF1D4")
		end
		cut.Enabled = shown ~= nil and not shown.hide
		if cut.Enabled then
			cut.FillColor, cut.FillTransparency, cut.OutlineTransparency = shown.fill, 1 - shown.share, 1 - shown.line
		end
		for _, one in list do
			one[1].LocalTransparencyModifier = if shown and shown.hide then 1 else 0
		end
		local tug = need(token("GearFx")).Tugs[body]
		local feet = if tug then CF.new(at.Position + tug.Position) * tug.Rotation * at.Rotation else at
		for _, one in list do
			one[1].CFrame = feet * CF.new(one[2])
		end
	end
end
local function lie(name: string, at: any, marks: { [string]: any }): any -- what the server puts into the world
	local home = world:FindFirstChild("GearWorld") or make("Folder", "GearWorld", world)
	local part = make("Part", name, home)
	part.Size, part.Transparency, part.CFrame = V(1, 1, 1), 1, at
	for key, value in marks do
		part:SetAttribute(key, value)
	end
	return part
end

function scenes.glue(eyes: string)
	if eyes == "slope" then
		solid(V(60, 1, 120), V(0, -0.5, 0), "C9C2B2").CFrame = CF.Angles(-0.3, 0, 0) * CF.new(0, -0.5, 0)
	elseif eyes == "giant" then
		open()
	else
		corridor()
	end
	local thrower = person(1, CF.lookAlong(V(1, 3, -12), V(0, 0, 1)))
	local other = person(2, CF.new(9, 3, -6))
	me = if eyes == "own" then other else thrower
	local lands = START + 0.45
	local big = if eyes == "giant" then 8 else 4.5
	local at, normal = V(0, 0, 4), if eyes == "slope" then CF.Angles(-0.3, 0, 0):VectorToWorldSpace(UP) else UP
	if eyes == "slope" then
		at = cast(V(0, 20, 4), V(0, -60, 0)).Position
	end
	local stops = lands + (if eyes == "dry" then 3.4 else 25)
	local part = lie("Glue", CF.new(at), { Lands = lands, Until = stops, Radius = big, By = 1, Normal = normal })
	if eyes == "dry" then
		later(stops - START, function()
			part:Destroy()
		end)
	end
	play({ kind = "GlueBottle", what = "Cast", by = 1, at = at, when = lands, from = START, radius = big, normal = normal })
	local creature, pose
	if eyes == "side" or eyes == "beast" or eyes == "picture" then
		creature, pose = beast(if eyes == "picture" then CF.lookAlong(at + V(-2, 0, 1), V(-1, 0, 0.1)) else CF.lookAlong(at + V(1.5, 0, 1), V(1, 0, 0.5)))
		creature.Parent = nil
		later(1.6, function()
			creature.Parent = world
			Show.Play({ kind = "GlueBottle", what = "Hold", by = 1, body = creature, at = at, when = START + 1.6, stops = START + 4.2, radius = big, level = 1 })
		end)
	elseif eyes == "own" or eyes == "mate" then
		later(1.6, function()
			other:SetAttribute("Stuck", START + 2.8)
			Show.Play({ kind = "GlueBottle", what = "Hold", by = 1, who = 2, at = at, when = START + 1.6, stops = START + 2.8, radius = big, level = 1 })
		end)
	end
	local giant: any
	if eyes == "giant" then
		giant = make("Part", "Giant", make("Folder", "ContractMap", world))
		giant.Transparency, giant.CFrame = 1, CF.new(0, 30, 40)
		giant:SetAttribute("FootL", V(0, 12, 5))
		giant:SetAttribute("FootR", V(40, 0, 5))
		later(1.6, function()
			part:Destroy()
			giant:SetAttribute("Flinch", START + 2.2)
			Show.Play({ kind = "GlueBottle", what = "Giant", by = 1, at = at, when = START + 1.6, radius = big, level = 1 })
		end)
	end
	local shoe = if giant then make("Part", "Shoe", world) else nil
	local times = if eyes == "lies" then { 1.2, 2.4, 3.4, 5, 6.5, 8 } elseif eyes == "dry" then { 1.5, 1.8, 1.95, 2.3, 2.9, 3.2, 3.5, 3.8 } elseif eyes == "giant" then { 1.55, 1.65, 1.8, 1.95, 2.1, 2.25, 2.35, 2.5, 2.7, 2.9, 3.2, 3.6 }
		elseif eyes == "own" or eyes == "mate" then { 1.63, 1.7, 1.8, 1.95, 2.1, 2.3, 2.5, 2.62, 2.72, 2.79, 2.82, 2.86, 2.95, 3.1, 3.6, 4.4 } elseif eyes == "beast" or eyes == "picture" then { 1.62, 1.68, 1.76, 1.92, 2.05, 2.5, 3.0, 3.6, 3.95, 4.05, 4.12, 4.18, 4.22, 4.27, 4.35, 4.6 }
		else { 0.06, 0.2, 0.32, 0.41, 0.455, 0.475, 0.5, 0.54, 0.6, 0.68, 0.8, 0.95, 1.1, 1.5, 3, 6 }
	return { times = times, each = function(t)
		stand(thrower, CF.lookAlong(V(1, 3, -12), V(0, 0, 1)))
		local walks = math.max(0, t - 2.85) * 9
		stand(other, if eyes == "own" or eyes == "mate" then CF.lookAlong(V(1 + walks, 3, 3), V(1, 0, -0.2)) else CF.new(9, 3, -6), if walks > 0 then walks * 0.55 else nil)
		if pose then
			pose()
		end
		if giant then
			local y = if t < 1.5 then 12 * (1 - t / 1.5) elseif t < 1.72 then 0 else math.min(15, (t - 1.72) * 20)
			giant:SetAttribute("FootL", V(0, y, 5 - math.max(0, t - 1.72) * 8))
			shoe.Size, shoe.CFrame, shoe.Color = V(13, 7, 18), CF.new(giant:GetAttribute("FootL") + V(0, 3.5, 0)), C3.fromHex("4A5A48")
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(other.Character.HumanoidRootPart.Position + V(0, 1.6, 0.3), V(1, -0.25, -0.2)) elseif eyes == "picture" then CF.lookAt(V(1, 4.4, -5.6), V(1.2, 1.5, 4)) elseif eyes == "lies" then CF.lookAt(V(-3.5, 3.6, -3), V(0.2, 0, 3.6)) elseif eyes == "giant" then CF.lookAt(V(18, 5, 20), V(0, 5, 2)) elseif eyes == "beast" then CF.lookAt(V(-3, 4.5, -7.5), V(1.5, 3, 5)) elseif eyes == "mate" then CF.lookAt(V(-4, 4, -4), V(0.7, 1.6, 3)) elseif eyes == "slope" then CF.lookAt(at + V(-9, 7, -9), at) elseif eyes == "thrower" then CF.lookAt(V(0, 4.6, -11.5), V(0, 2, 4)) else CF.lookAt(V(-7, 4.5, -4.5), V(0.5, 1.4, 4))
	end }
end

-- Somebody walks inside a flock for a while. torn: a player who is the monster hits it.
function scenes.paper(eyes: string)
	corridor()
	local inside = person(1, CF.lookAlong(V(0, 3, 0), V(0, 0, 1)))
	local other = person(2, CF.lookAlong(V(-6, 3, -2), V(1, 0, 0)))
	me = if eyes == "own" then inside else other
	local hit, stops = START + 0.6, START + (if eyes == "drop" or eyes == "torn" then 1.6 else 5.6)
	inside:SetAttribute("PaperFrom", hit)
	inside:SetAttribute("PaperUntil", stops)
	play({ kind = "PaperStorm", what = "Cast", by = 1, who = 1, at = V(0, 3, 0), when = hit, from = START, stops = stops })
	if eyes == "torn" then
		later(1.4, function()
			inside:SetAttribute("PaperUntil", nil)
			Show.Play({ kind = "PaperStorm", what = "Torn", by = 1, who = 1, at = V(0, 3, 0), when = clock, level = 1 })
		end)
	end
	local times = if eyes == "drop" then { 1.55, 1.7, 1.84, 1.92, 1.99, 2.03, 2.1, 2.2, 2.5, 2.9, 3.4, 4.5 } elseif eyes == "torn" then { 1.38, 1.44, 1.5, 1.56, 1.63, 1.7, 1.85, 2.1 } elseif eyes == "own" then { 0.3, 0.55, 0.65, 0.75, 1.2, 2, 2.6, 3.1 }
		else { 0.06, 0.16, 0.28, 0.36, 0.42, 0.55, 0.63, 0.66, 0.7, 0.78, 0.95, 1.2, 1.6, 2.1, 3, 4 }
	return { times = times, each = function(t)
		local z = if eyes == "walk" then math.max(0, t - 1) * 16 else 0
		stand(inside, CF.lookAlong(V(0, 3, z), V(0, 0, 1)), if z > 0 then z * 0.55 else nil)
		inside.Character.HumanoidRootPart.AssemblyLinearVelocity = V(0, 0, if z > 0 then 16 else 0)
		stand(other, CF.lookAlong(V(-6, 3, -2), V(1, 0, 0.3)))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(V(0, 4.6, 0.3), V(0, -0.05, 1)) elseif eyes == "picture" then CF.lookAt(V(-1, 3.6, -13.5), V(-0.6, 5.2, 0)) elseif eyes == "throw" then CF.lookAt(V(5, 4, 9), V(0, 6, 0)) elseif eyes == "walk" then CF.lookAt(V(13, 7, z - 9), V(0, 5.5, z)) else CF.lookAt(V(12, 6, -13), V(0, 5.8, 0))
	end }
end

-- A desk fan that blows along the hall. over: a large one kicks it. flat: a giant treads on it.
function scenes.fan(eyes: string)
	corridor()
	local caster = person(1, CF.lookAlong(V(2, 3, -14), V(0, 0, 1)))
	local sails = person(2, CF.lookAlong(V(-3, 7, 9), V(0, 0, 1)))
	local stands = person(3, CF.lookAlong(V(3.2, 3, 2), V(0, 0, -1)))
	me = if eyes == "own" then sails else caster
	local at, face = V(0, 0, -9), V(0, 0, 1)
	local begins = START + 0.6
	local stops = begins + (if eyes == "end" then 1.4 else 10)
	local part = lie("Fan", CF.lookAlong(at, face), { From = START, Begins = begins, Until = stops, Long = 24, Wide = 20, Push = 13, By = 1 })
	play({ kind = "DeskFan", what = "Cast", by = 1, at = at, when = begins, from = START, stops = stops, face = face, long = 24, wide = 20 })
	if eyes == "end" then
		later(stops - START, function()
			part:Destroy()
		end)
	elseif eyes == "over" or eyes == "flat" then
		later(1.6, function()
			part:Destroy()
			Show.Play({ kind = "DeskFan", what = if eyes == "over" then "Over" else "Flat", by = 1, at = at, when = clock, face = face, way = V(0.8, 0, 0.6), level = 1 })
		end)
	end
	local pose
	if eyes ~= "over" and eyes ~= "flat" then
		local creature
		creature, pose = beast(CF.lookAlong(if eyes == "picture" then V(5, 0, 6) elseif eyes == "own" then V(7, 0, 12) else V(-4, 0, 3), V(0, 0, -1)))
		for i = 0, 20 do
			later(0.7 + 0.4 * i, function()
				if clock < stops then
					Show.Play({ kind = "DeskFan", what = "Push", by = 1, body = creature, at = V(-4, 0, 3), when = clock, face = face, much = 0.55, level = 1 })
				end
			end)
		end
	end
	local times = if eyes == "over" or eyes == "flat" then { 1.58, 1.64, 1.7, 1.78, 1.84, 1.9, 2.0, 2.2, 2.4, 2.7, 3.1, 3.5, 3.7, 4.2 } elseif eyes == "end" then { 1.95, 2.05, 2.15, 2.3, 2.5, 2.7, 2.95, 3.1, 3.3, 3.4, 3.5, 3.6, 4, 4.8 } elseif eyes == "picture" then { 1.2, 2, 3 }
		else { 0.06, 0.16, 0.28, 0.33, 0.42, 0.52, 0.58, 0.62, 0.66, 0.72, 0.8, 0.95, 1.15, 1.6, 2.4, 4 }
	return { times = times, each = function(t)
		stand(caster, CF.lookAlong(V(2, 3, -14), V(0, 0, 1)))
		stand(sails, CF.lookAlong(V(-3, if eyes == "picture" then 8.4 else 7, if eyes == "picture" then 9 else 2 + t * 3), V(0, 0, 1)))
		stand(stands, CF.lookAlong(V(3.2, 3, 2), V(0, 0, -1)))
		if pose then
			pose()
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(sails.Character.HumanoidRootPart.Position + V(0, 1.6, 0.3), V(0, -0.2, 1)) elseif eyes == "caster" then CF.lookAlong(V(2, 4.6, -13.7), V(-0.1, -0.2, 1)) elseif eyes == "picture" then CF.lookAt(V(-12.5, 6, -3.5), V(0, 2.8, 2)) elseif eyes == "over" or eyes == "flat" or eyes == "end" then CF.lookAt(V(-6.5, 4.6, -3), V(0.5, 2, -8)) else CF.lookAt(V(-11, 7, -13), V(0.5, 2.4, -2))
	end }
end

-- Two trade places. mate: with a colleague. own: through the eyes of whoever pressed. off: it does not happen in the end.
function scenes.swap(eyes: string)
	corridor()
	local here, there = V(-8, 0, 4), if eyes == "far" then V(6, 0, 34) else V(8, 0, 6)
	local caster = person(1, CF.lookAlong(here + V(0, 3, 0), V(1, 0, 0)))
	local mate = person(2, CF.lookAlong(there + V(0, 3, 0), V(-1, 0, 0)))
	me = if eyes == "own" or eyes == "far" then caster else person(3, CF.new(0, 3, -16))
	local body, pose
	if eyes ~= "mate" then
		body, pose = beast(CF.lookAlong(there, V(-1, 0, 0)))
	end
	local hit, swapped = START + 0.45, false
	play({ kind = "SwapShift", what = "Cast", by = 1, at = here, to = there, when = hit, from = START, who = if body then nil else 2, body = body })
	later(0.52, function()
		if eyes ~= "off" then
			swapped = true
		end
		Show.Play({ kind = "SwapShift", what = if swapped then "Swap" else "Off", by = 1, at = here, to = there, when = clock, who = if body then nil else 2, body = body, level = 1 })
	end)
	return { times = if eyes == "off" then { 0.1, 0.3, 0.5, 0.6, 1, 2 } else { 0.04, 0.1, 0.18, 0.25, 0.4, 0.5, 0.535, 0.57, 0.6, 0.64, 0.69, 0.75, 0.8, 0.95, 1.1, 1.3, 1.45, 1.7, 1.85, 2.4 }, each = function(t)
		local a, b = if swapped then there else here, if swapped then here else there
		local back = if swapped then -1 else 1
		stand(caster, CF.lookAlong(a + V(0, 3, 0), ((there - here) * V(1, 0, 1)).Unit))
		stand(mate, if body then CF.new(0, 3, -90) else CF.lookAlong(b + V(0, 3, 0), V(-back, 0, 0)))
		if pose then
			pose(CF.lookAlong(b, ((here - there) * V(1, 0, 1)).Unit * back))
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" or eyes == "far" then CF.lookAlong(a + V(0, 4.6, 0), ((there - here) * V(1, 0, 1)).Unit + V(0, -0.1, 0)) elseif eyes == "near" then CF.lookAt(V(-3, 5, -5), V(-8, 3, 4)) else CF.lookAt(if eyes == "picture" then V(0, 5.4, 17.5) else V(0, 5.4, -11), V(0, 4, 5))
	end }
end

-- The rubber boss. later: seen by somebody who comes when he already stands there. flat: a giant treads on him
function scenes.boss(eyes: string)
	corridor(24)
	local at, face = V(0, 0, 6), V(0, 0, -1)
	local caster = person(1, CF.lookAlong(V(8, 3, -9), V(-0.5, 0, 1)))
	me = if eyes == "picture" or eyes == "side" then person(3, CF.new(0, 3, -50)) else caster
	local one, first = beast(CF.lookAlong(V(-11, 0, 3), V(1, 0, 0.3)))
	local two, second = beast(CF.lookAlong(V(11, 0, 5), V(-1, 0, 0)))
	local begins, stops = START + 0.95, START + 4.2
	local part = lie("Boss", CF.lookAlong(at, face), { From = START, Begins = begins, Until = stops, High = 15, By = 1, Level = 1 })
	if eyes ~= "later" then
		play({ kind = "InflatableBoss", what = "Cast", by = 1, at = at, when = begins, from = START, stops = stops, face = face, high = 15 })
	end
	for i = 0, 2 do
		later(1.5 + i * 0.9, function()
			play({ kind = "InflatableBoss", what = "Argue", by = 1, at = at, when = clock, body = one })
		end)
		later(1.9 + i * 0.9, function()
			play({ kind = "InflatableBoss", what = "Argue", by = 1, at = at, when = clock, body = two })
		end)
	end
	later(4.2, function()
		part:Destroy()
		play({ kind = "InflatableBoss", what = "Bang", by = 1, at = at, when = clock, high = 15, flat = eyes == "flat", wide = 16 })
	end)
	return { times = { 0.06, 0.14, 0.2, 0.33, 0.45, 0.55, 0.68, 0.8, 0.95, 1.65, 2.04, 3.2, 3.75, 4.05, 4.15, 4.22, 4.26, 4.33, 4.45, 4.6, 4.9, 5.3, 5.85, 6.4, 7.2 }, each = function(t)
		stand(caster, CF.lookAlong(V(8, 3, -9), V(-0.5, 0, 1)))
		if me ~= caster then
			stand(me, CF.new(0, 3, -60))
		end
		local out = math.clamp((t - 4.2) / 0.4, 0, 1)
		first(CF.lookAlong(V(-11 - 3 * out, 0, 3), V(1, 0, 0.3)))
		second(CF.lookAlong(V(11 + 3 * out, 0, 5), V(-1, 0, 0)))
		camera.FieldOfView = if eyes == "picture" then 60 else 70
		camera.CFrame = if eyes == "own" then CF.lookAt(V(8, 4.6, -9), V(0, 7, 6)) elseif eyes == "near" then CF.lookAt(V(-9, 6, -6), V(0, 7, 6)) else CF.lookAt(V(-2, 5, -17), V(0, 7.2, 6))
	end }
end

-- The letter opener. walls: two inner walls in its way. own: through the eyes of whoever swings it
-- Down from a balcony. picture: as in the key picture. own: through the eyes of whoever slides. up: onto a shelf. flat: a giant treads on it.
function scenes.slide(eyes: string)
	corridor(26)
	local high = if eyes == "level" then 0 else 12
	local from, to = V(0, high, -12), V(0, 0, 12)
	if eyes == "up" then
		from, to = V(0, 0, -12), V(0, 9, 10)
		solid(V(14, 9, 12), V(0, 4.5, 16), "8E6A4A")
	elseif high > 0 then
		solid(V(20, 1, 14), V(0, high - 0.5, -19), "9A6A4A")
		solid(V(20, 0.4, 0.4), V(0, high - 1.2, -12.2), "6E4630")
	end
	local sits = person(1, CF.lookAlong(from + V(0, 3, -2.5), V(0, 0, 1)))
	local other = person(2, CF.new(0, 3, -60))
	me = if eyes == "own" then sits else other
	local begins, stops = START + 0.8, START + 6.5
	local part = lie("Slide", CF.lookAt(from, to), { From = START, Begins = begins, Until = stops, Long = (to - from).Magnitude, Fast = 36, By = 1, Level = 1 })
	if eyes ~= "later" then
		play({ kind = "EmergencySlide", what = "Cast", by = 1, at = from, when = begins, from = START, to = to, stops = stops })
	end
	local creature, pose
	if eyes ~= "own" and eyes ~= "case" then
		creature, pose = beast(CF.lookAlong(from + V(0.5, 0.2, 2), V(0, 0, 1)))
		later(1.55, function()
			play({ kind = "EmergencySlide", what = "Slip", by = 1, at = from, when = clock, body = creature })
		end)
	end
	later(6.5, function()
		part:Destroy()
		play({ kind = "EmergencySlide", what = "Off", by = 1, at = from, when = clock, to = to, flat = eyes == "flat" })
	end)
	local z, last = 0, 0
	local times = if eyes == "picture" then { 0.5, 0.58, 0.64, 0.7, 0.76, 0.82, 0.9, 1.7 } elseif eyes == "flat" then { 6.45, 6.55, 6.65, 6.8, 7, 7.2, 7.4, 7.7 } else { 0.06, 0.12, 0.17, 0.25, 0.31, 0.36, 0.44, 0.52, 0.6, 0.7, 0.78, 0.81, 0.86, 0.94, 1.05, 1.3, 1.62, 1.75, 1.95, 2.3, 4.3, 5.4, 6.3, 6.55, 6.7, 6.85, 6.97, 7.05, 7.12, 7.3, 7.42, 7.6, 7.9 }
	return { times = times, each = function(t)
		local long = (to - from).Magnitude
		local rides = t > 1.1 and high > 0 and eyes ~= "up"
		z = if rides then math.min(long + 4, 2 + (t - 1.1) * 26) elseif eyes == "picture" and t > 0.8 then 9 else 0
		local root = sits.Character.HumanoidRootPart
		local at = if z > long then to + V(0, 3, z - long) elseif z > 0 then from + (to - from).Unit * z + V(0, 3.45, 0) else from + V(if eyes == "own" then 0 else -4, 3, if eyes == "own" then -2.2 else -4)
		stand(sits, CF.lookAlong(at, V(0, 0, 1)))
		root.AssemblyLinearVelocity = if rides and z < long then (to - from).Unit * 30 else V(0, 0, 0)
		stand(other, CF.new(0, 3, -60))
		if pose then
			pose()
		end
		last = t
		camera.FieldOfView = if eyes == "picture" then 62 else 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(at + V(0, if rides then 0.4 else 1.6, 0), V(0, if rides then -0.45 else -0.3, 1)) elseif eyes == "picture" then CF.lookAt(V(-13.6, 7.5, 16), V(0.4, 5.4, 1)) elseif eyes == "case" then CF.lookAt(from + V(10, 3, 4.5), from + V(5, 1, -0.9)) else CF.lookAt(V(-14, 8, 16), V(1, 4.5, 0))
	end }
end
-- One pair, far apart in the same picture. free: in the middle of a hall. own: through the eyes of whoever goes through. flat: a giant.
function scenes.doors(eyes: string)
	corridor(20)
	local at, face, to, turn = V(-12.2, 0, 1), V(1, 0, 0), V(6, 0, 37.2), V(0, 0, -1)
	if eyes == "free" then
		at, face, to, turn = V(-3, 0, 2), V(0, 0, -1), V(8, 0, 14), V(0, 0, -1)
	elseif eyes == "picture" then
		at, face, to, turn = V(5.6, 0, 3.6), V(-0.3, 0, -1).Unit, V(-8.4, 0, 20), V(0.3, 0, -1).Unit
		solid(V(13, 18, 1), at - face * 3.3 + V(0, 9, 0), "CDBFA6").CFrame = CF.lookAlong(at - face * 3.3 + V(0, 9, 0), face)
		solid(V(13, 18, 1), to - turn * 3.3 + V(0, 9, 0), "CDBFA6").CFrame = CF.lookAlong(to - turn * 3.3 + V(0, 9, 0), turn)
	end
	local goes = person(1, CF.lookAlong(at + face * 9 + V(0, 3, 0), -face))
	local other = person(2, CF.new(0, 3, -60))
	me = if eyes == "own" then goes else other
	local begins, stops = START + 0.72, START + 6
	local part = lie("Doors", CF.lookAlong(at, face), { From = START, Begins = begins, Until = stops, To = to, Turn = turn, By = 1, Level = 1 })
	if eyes ~= "later" then
		play({ kind = "RevolvingDoors", what = "Cast", by = 1, at = at, when = begins, from = START, face = face, to = to, turn = turn, stops = stops })
	end
	later(1.5, function()
		play({ kind = "RevolvingDoors", what = "Through", by = 1, at = at, when = clock, face = face, to = to, turn = turn, who = 1, stands = to + turn * 5.6 + V(0, 3, 0), push = turn * 18 + V(0, 12, 0) })
	end)
	local creature, pose
	if eyes ~= "own" then
		creature, pose = beast(CF.lookAlong(at + face * 14, -face))
		later(2.6, function()
			play({ kind = "RevolvingDoors", what = "Through", by = 1, at = at, when = clock, face = face, to = to, turn = turn, body = creature })
		end)
	end
	later(6, function()
		part:Destroy()
		play({ kind = "RevolvingDoors", what = "Off", by = 1, at = at, when = clock, to = to, flat = eyes == "flat" })
	end)
	return { times = { 0.05, 0.1, 0.16, 0.22, 0.28, 0.34, 0.4, 0.46, 0.52, 0.6, 0.7, 0.735, 0.77, 0.82, 0.88, 1, 1.3, 1.52, 1.56, 1.62, 1.68, 1.8, 2, 2.62, 2.68, 2.8, 3.1, 4.4, 5.8, 6.05, 6.15, 6.25, 6.35, 6.45, 6.55, 6.7, 6.85, 7.05, 7.2, 7.6, 8.1 }, each = function(t)
		local walks = math.clamp((t - 1) / 0.5, 0, 1)
		local where = if t < 1.5 then at + face * (9 - 6.5 * walks) else to + turn * (5.6 + 7 * math.clamp((t - 1.5) / 0.5, 0, 1))
		local hop = if t > 1.5 and t < 2 then 14 * (t - 1.5) * (2 - t) * 2 else 0
		stand(goes, CF.lookAlong(where + V(0, 3 + hop, 0), if t < 1.5 then -face else turn), if t > 1 and t < 1.5 then t * 14 else nil)
		stand(other, CF.new(0, 3, -60))
		if pose then
			if t < 2.6 then
				pose(if eyes == "picture" then CF.new(0, 0, -90) else CF.lookAlong(at + face * (14 - 11 * math.clamp((t - 1.9) / 0.7, 0, 1)), -face))
			else
				pose(CF.lookAlong(to + turn * 5.6, turn))
			end
		end
		camera.FieldOfView = if eyes == "picture" then 62 else 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(where + V(0, 4.6, 0), if t < 1.5 then -face else turn) elseif eyes == "picture" then CF.lookAt(V(-1, 4, -11.5), V(-0.6, 5, 9)) elseif eyes == "other" then CF.lookAt(to + V(-9, 5, -14), to + V(0, 4, 0)) elseif eyes == "free" then CF.lookAt(V(6, 6, -14), V(1, 4, 6)) else CF.lookAt(at + face * 15 + V(0, 5.5, -8), at + V(0, 4.4, 0))
	end }
end
function scenes.opener(eyes: string)
	corridor()
	local at, face = V(-4, 3, -14), V(0.12, 0, 1).Unit
	local caster = person(1, CF.lookAlong(at, face))
	me = if eyes == "own" then caster else person(3, CF.new(0, 3, -50))
	local body, pose = beast(CF.lookAlong(V(3, 0, 16), V(0, 0, -1)))
	local hit, cuts = START + 0.35, {}
	if eyes == "walls" then
		for i, z in { 6, 24 } do
			local wall = solid(V(22, 12, 1), V(-2, 6, z), "B5654A", rbx.Enum.Material.Brick)
			cuts[i] = { at = at + face * ((z - 0.5 - at.Z) / face.Z), far = (z - 0.5 - at.Z) / face.Z, wall = true }
			later(0.35 + 0.5 + (i - 1) * 0.05, function()
				table.remove(solids, table.find(solids, wall))
				wall:Destroy()
				for _, side in { -1, 1 } do -- what is left of it
					solid(V(7, 12, 1), V(-2 + side * 7.5, 6, z), "B5654A", rbx.Enum.Material.Brick)
				end
			end)
		end
	end
	play({ kind = "LetterOpener", what = "Cast", by = 1, at = at, when = hit, from = START, face = face })
	Show.Hand(caster, "LetterOpener", 0.82)
	later(0.39, function()
		play({ kind = "LetterOpener", what = "Swing", by = 1, at = at, when = hit, face = face, long = 40, wide = 12, flies = 0.5, full = 40, cuts = cuts })
	end)
	if eyes ~= "walls" then
		later(0.72, function()
			play({ kind = "LetterOpener", what = "Blow", by = 1, at = V(3, 4, 16), when = clock, body = body, face = face })
		end)
	end
	return { times = { 0.04, 0.1, 0.18, 0.3, 0.41, 0.43, 0.46, 0.5, 0.56, 0.64, 0.72, 0.8, 0.88, 0.95, 1.02, 1.1, 1.2, 1.35, 1.6, 2, 2.5, 2.8 }, each = function(t)
		stand(caster, CF.lookAlong(at, face))
		if me ~= caster then
			stand(me, CF.new(0, 3, -60))
		end
		pose(if eyes == "walls" then CF.new(0, 0, 80) else CF.lookAlong(V(3, 0, 16 + 9 * math.clamp((t - 0.72) / 0.5, 0, 1)), V(0, 0, -1)))
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "own" then CF.lookAlong(at + V(0, 1.6, 0), face + V(0, -0.1, 0)) elseif eyes == "picture" then CF.lookAt(V(-12, 6, -21), V(3, 3.8, 0)) elseif eyes == "walls" then CF.lookAt(V(-10, 9, -20), V(-1, 3.5, 6)) else CF.lookAt(V(13, 9, -12), V(-3, 2.5, 2))
	end }
end

-- A huge monster, played by the real HugeController from the marks the server would set
local function huge(kind: string, marks: { [string]: any }): any
	herd(kind)
	raw[world].values.Terrain = make("Terrain", "Terrain")
	local map = world:FindFirstChild("ContractMap") or make("Folder", "ContractMap", world)
	local part = make("Part", "Huge", map)
	part.Transparency = 1
	for key, value in marks do
		part:SetAttribute(key, value)
	end
	part:SetAttribute("Index", 1)
	part:SetAttribute("Creature", kind)
	need(token("HugeController")).Start()
	return part
end
local FLOORS = { grass = { "7C9A4E", "Grass" }, snow = { "DCE9F4", "Snow" }, tiles = { "9FD6DC", "Marble" }, sand = { "DDA56A", "Sand" } } :: { [string]: { string } }
local function field(what: string)
	local row = FLOORS[what] or FLOORS.sand
	solid(V(600, 1, 600), V(0, if what == "warn" then 0.2 else -0.5, 0), row[1], (rbx.Enum.Material :: any)[row[2]])
	for i = 1, 9 do -- something to see how big it is
		solid(V(5, 6 + i % 3 * 4, 5), V(-90 + i * 21, 3, 95 + i % 2 * 30), "B98A5E", rbx.Enum.Material.Rock)
	end
end

function scenes.worm(eyes: string)
	field(eyes)
	local who = person(1, CF.lookAlong(V(-16, 3, -24), V(0, 0, 1)))
	me = who
	local from, to, digs = V(0, 0, 14), V(36, 0, 26), eyes == "dig"
	local part = huge("Sandworm", { Scale = 1, Mode = "Hunt" })
	return { times = if digs then { 0.8, 1.4, 1.9, 2.4 } elseif eyes == "warn" then { 2.1, 2.5, 2.8, 2.95, 3.25, 3.52, 3.7, 3.85, 4.1, 4.4, 5, 5.6 } elseif eyes == "near" then { 2.9, 3.4, 3.75, 3.98, 4.04, 4.1, 4.2, 4.35, 4.6, 5, 5.5, 5.96, 6.1, 6.4, 7, 8.6 } else { 1.6, 2.6, 3.9, 4.03, 4.08, 4.18, 4.4, 4.75, 5.3, 5.8, 5.95, 6.05, 6.3, 6.8, 8.05, 9 }, each = function(t)
		stand(who, CF.lookAlong(V(-16, 3, -24), V(0.3, 0, 1)))
		local at = V(-40, 0, 20):Lerp(from, math.clamp(t / 2, 0, 1))
		if digs then
			at = V(-60 + t * 26, 0, 12)
		end
		part.CFrame = CF.lookAlong(at, if t < 2 or digs then V(1, 0, if digs then 0 else -0.15) else (to - from))
		if eyes == "warn" and t >= 2 and not world:FindFirstChild("Ring") then -- as large and as red as the real one
			for i = 1, 40 do
				local a = i / 40 * math.pi * 2
				local piece = solid(V(1.9, 0.05, 0.5), from + V(math.sin(a) * 11, 0.84, math.cos(a) * 11), "E5484D")
				piece.Name, piece.CFrame, piece.CanQuery = "Ring", CF.new(piece.CFrame.Position) * CF.Angles(0, a, 0), false
			end
		end
		if t >= 2 and not digs then
			part:SetAttribute("To", to)
			part:SetAttribute("Until", START + 4)
			part:SetAttribute("Mode", if t < 4 then "Rise" elseif t < 5.9 then "Arc" else "Deep")
		end
		camera.FieldOfView = 70
		camera.CFrame = if digs then CF.lookAt(V(-16, 11, -20), V(-12, 0, 12)) elseif eyes == "warn" then CF.lookAt(V(-12, 6, -25), V(0, 4, 14)) elseif eyes == "near" then CF.lookAt(V(-20, 6, -27), V(3, 16, 14)) else CF.lookAt(V(2, 9, -36), V(17, 15, 20))
	end }
end

-- pick, rock, tub, shed, blind: what he does, from the eyes of somebody he does it to.
function scenes.cyclops(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(24, 3, 62), V(0, 0, -1)))
	me = who
	local holds = if eyes == "tub" then "Thing" elseif eyes == "rock" then "Rock" else "House"
	local part = huge("Cyclops", { Scale = 1, Mode = "Walk", FootL = V(7, 0, 0), FootR = V(-7, 0, 0), Look = V(0, -0.3, 1) })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local to, zone = V(-4, 0, 48), nil
	local close = eyes ~= "pick" and eyes ~= "blind"
	return { times = if eyes == "pick" then { 1.6, 1.95, 2.05, 2.2, 2.4, 2.7, 3.1, 3.5, 4, 4.2, 4.4, 4.7 } elseif eyes == "blind" then { 1.03, 1.08, 1.15, 1.3, 1.45, 1.6, 2, 3, 4, 4.5, 4.7, 4.9 } else { 4.5, 5, 5.85, 5.93, 6, 6.1, 6.25, 6.5, 6.8, 7.1, 7.4, 7.6, 7.8, 8, 8.6, 9.1 }, each = function(t)
		stand(who, CF.lookAlong(V(24, 3, 62), V(0, 0, -1)))
		if eyes == "blind" then
			part:SetAttribute("Since", START + 1)
			part:SetAttribute("Until", START + 5)
			part:SetAttribute("Mode", if t < 1 then "Aim" else "Blind")
		else
			part:SetAttribute("Until", START + 2.4)
			part:SetAttribute("Mode", if t < 1 then "Walk" elseif t < 2.4 then "Pick" else "Aim")
			part:SetAttribute("Holds", if t >= 1 and t < 4 then holds else nil)
			if t >= 4 and not zone then
				zone = make("Part", "Zone", part.Parent)
				zone.Position, zone.Transparency = to, 1
				for key, value in { Kind = "Boulder", Giant = 1, Lands = START + 5.9, Radius = if holds == "House" then 9 else 7.5, Holds = holds } do
					zone:SetAttribute(key, value)
				end
			end
		end
		camera.FieldOfView = 70
		camera.CFrame = if close then CF.lookAt(V(14, 7, 76), V(-3, 7, 48)) elseif eyes == "pick" then CF.lookAt(V(-34, 8, 50), V(-4, 18, 6)) else CF.lookAt(V(6, 6, 64), V(0, 36, 0))
	end }
end

-- rise: it gets up and takes its first steps. near: the same from the side of a foot. sit: it sits down and burps. sleep.
function scenes.house(eyes: string)
	field(if eyes == "rise" or eyes == "near" then "tiles" else "grass")
	local who = person(1, CF.lookAlong(V(44, 3, 30), V(0, 0, -1)))
	me = who
	local legs = { V(-7, 0, 7), V(7, 0, -7), V(7, 0, 7), V(-7, 0, -7) } -- FR, BL, BR, FL as the server counts them
	local part = huge("HauntedHouse", { Scale = 1, Mode = "Still", Open = true })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0.3, 0, 1))
	for i, at in legs do
		part:SetAttribute("Leg" .. i, at)
	end
	local up = eyes == "rise" or eyes == "near"
	local given = 0
	local function zone(kind: string, at: any, lands: number, radius: number, foot: number?)
		local item = make("Part", "Zone", part.Parent)
		item.Position, item.Transparency = at, 1
		for key, value in { Kind = kind, Giant = 1, Lands = START + lands, Radius = radius, Foot = foot } do
			item:SetAttribute(key, value)
		end
	end
	return { times = if up then { 2.9, 3.4, 3.9, 4.3, 4.78, 4.86, 4.95, 5.1, 5.4, 5.8, 6.4, 7.0, 7.15, 7.3, 7.6, 8.4 } elseif eyes == "sleep" then { 2, 3, 4, 5 } else { 1.5, 2.95, 3.04, 3.1, 3.2, 3.4, 3.7, 4.1, 4.8, 5.1, 5.6, 6.4 }, each = function(t)
		stand(who, CF.lookAlong(V(44, 3, 30), V(0, 0, -1)))
		if up then
			part:SetAttribute("Since", START + 3)
			part:SetAttribute("Mode", if t < 3 then "Still" elseif t < 4.8 then "Stir" else "Walk")
			if given == 0 and t > 5.4 then
				given = 1
				zone("Tread", V(-6, 0, 16), 6.95, 5, 1)
				zone("Tread", V(8, 0, 2), 6.95, 5, 2)
				part:SetAttribute("Leg1", V(-6, 0, 16))
				part:SetAttribute("Leg2", V(8, 0, 2))
				part.CFrame = CF.lookAlong(V(1, 0, 8), V(0.3, 0, 1))
			end
		elseif eyes == "sleep" then
			part:SetAttribute("Mode", "Sleep")
		else
			part:SetAttribute("Mode", if t < 1.4 then "Walk" elseif t < 3 then "Sit" else "Still")
			if given == 0 and t >= 1.4 then
				given = 1
				zone("Sit", V(0, 0, 0), 3, 11)
			end
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "near" then CF.lookAt(V(-26, 6, 34), V(-2, 12, 6)) else CF.lookAt(V(30, 9, 46), V(3, 19, 0))
	end }
end

-- wake: it gets up. step: its feet and a boulder that rolls. sit, sleep: and somebody on the bench scratches it. bench: what that one sees.
function scenes.stone(eyes: string)
	field("grass")
	local bench, rolls = eyes == "bench", eyes == "step" or eyes == "roll"
	local who = person(1, CF.lookAlong(V(30, 3, 46), V(0, 0, -1)))
	me = who
	local part = huge("Colossus", { Scale = 1, Mode = "Still", Leg1 = V(8.5, 0, 0), Leg2 = V(-8.5, 0, 0) })
	herd("CyclopsRoc")
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local given = {} :: { [string]: boolean }
	local function zone(id: string, kind: string, at: any, lands: number, radius: number, more: { [string]: any }?)
		if not given[id] then
			given[id] = true
			local item = make("Part", "Zone", part.Parent)
			item.Position, item.Transparency = at, 1
			for key, value in { Kind = kind, Giant = 1, Lands = START + lands, Radius = radius } do
				item:SetAttribute(key, value)
			end
			for key, value in more or {} do
				item:SetAttribute(key, value)
			end
		end
	end
	local times = { wake = { 0.95, 1.15, 1.45, 1.8, 2.2, 2.7, 3.2, 3.8, 4.4, 5, 5.8, 6.6 }, step = { 4.95, 5.05, 5.15, 5.3, 5.6, 6, 6.5, 7, 7.5, 8, 8.4, 9 }, sit = { 3, 4, 4.9, 5.05, 5.2, 5.5, 5.8, 6.2, 6.8, 7.4, 8.2, 9 }, sleep = { 1, 2, 3, 3.2, 4, 5, 6, 8 }, bench = { 1, 2.1, 2.25, 2.6, 4.3, 6.3, 7, 8 }, roll = { 5.5, 6, 6.4, 6.8, 7.2, 7.6, 7.9, 8, 8.1, 8.3, 8.7, 9.6 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(30, 3, 46), V(0, 0, -1)))
		part.CFrame = CF.lookAlong(V(0, 0, if rolls then math.clamp((t - 3.2) * 4.2, 0, 15) else 0), V(0, 0, 1)) -- the server moves it with its feet
		local mode
		if eyes == "wake" then
			mode = if t < 1 then "Still" elseif t < 3.4 then "Wake" else "Walk"
		elseif rolls or eyes == "sit" then
			mode = if t < 2.6 or rolls then "Walk" elseif t < 5 then "Sit" else "Still"
			if rolls then
				if t > 3.2 then
					zone("foot", "Stomp", V(8.5, 0, 13), 5, 7.5, { Foot = 1 })
				end
				if t > 4.4 then
					zone("rock", "Roll", V(2, 0, 22), 6.1, 4.5, { To = V(-12, 0, 66), Lasts = 1.8 })
				end
				if t > 5.1 then
					zone("foot2", "Stomp", V(-8.5, 0, 20), 6.9, 7.5, { Foot = 2 })
				end
			elseif t > 2.6 then
				zone("sit", "Sit", V(0, 0, 0), 5, 15)
			end
		else
			mode = "Sleep"
			part:SetAttribute("Knock", START + (if t < 2 then -1 elseif t < 4 then 2 elseif t < 6 then 4 else 6))
		end
		part:SetAttribute("Mode", mode)
		camera.FieldOfView = 70
		camera.CFrame = if bench then CF.lookAlong(V(-1.6, 29.6, -2.2), V(0, -0.35, -1)) elseif eyes == "roll" then CF.lookAt(V(-38, 7, 74), V(-4, 5, 44)) elseif rolls then CF.lookAt(V(-32, 7, 44), V(0, 13, 10)) elseif eyes == "sleep" then CF.lookAt(V(-24, 42, 30), V(-1, 22, 0)) else CF.lookAt(V(-34, 9, 46), V(0, 17, 0))
	end }
end

-- sprout, whip, snap, droop, close: the hungry plant, with a few pieces of its vines already lying there
function scenes.plant(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(14, 3, 30), V(0, 0, -1)))
	me = who
	local part = huge("Flytrap", { Scale = 1, Mode = "Awake", Look = V(0.2, 0, 1) })
	part.CFrame = CF.new(0, 0, 0)
	local lie = {}
	local function piece(id: number, from: any, to: any, grown: number, flower: boolean): any
		local item = lie[id] or make("Part", "HugeVine", part.Parent)
		lie[id] = item
		item.Transparency, item.CFrame = 1, CF.new(to)
		for key, value in { Index = 1, Vine = id, From = from, Grown = START + grown, Flower = flower, Awake = flower and START + grown < clock } do
			item:SetAttribute(key, value)
		end
		return item
	end
	piece(1, V(0, 0, 0), V(-14, 0, 14), -5, true)
	piece(2, V(-14, 0, 14), V(-30, 0, 24), -5, false)
	piece(3, V(0, 0, 0), V(18, 0, 10), -5, true)
	piece(4, V(18, 0, 10), V(36, 0, 18), -5, true)
	piece(5, V(-14, 0, 14), V(-22, 0, 34), -5, true)
	local given = {} :: { [string]: any }
	local function zone(id: string, kind: string, at: any, lands: number, radius: number, more: { [string]: any }?)
		if not given[id] then
			local item = make("Part", "Zone", part.Parent)
			given[id] = item
			item.Position, item.Transparency = at, 1
			for key, value in { Kind = kind, Giant = 1, Lands = START + lands, Radius = radius } do
				item:SetAttribute(key, value)
			end
			for key, value in more or {} do
				item:SetAttribute(key, value)
			end
		end
	end
	local times = { sprout = { 0.7, 1.2, 1.7, 1.95, 2.05, 2.12, 2.2, 2.35, 2.6, 2.9, 3.3, 3.55, 3.8, 4.4, 5.2, 6 }, whip = { 0.7, 1.1, 1.6, 1.82, 1.9, 1.95, 1.99, 2.03, 2.1, 2.3, 2.6, 3 }, snap = { 1.2, 1.5, 1.7, 1.85, 1.95, 2.02, 2.08, 2.16, 2.3, 2.55, 2.7, 2.85, 3.1, 3.5, 4, 4.6 }, droop = { 0.9, 1.3, 2, 3, 4.5, 6, 6.8, 8 }, close = { 0.9, 1.05, 1.2, 1.5, 2.05, 2.2, 2.5, 3, 3.1, 3.3, 3.6, 4 }, squeeze = { 0.6, 1.4, 2.3, 2.95, 3.05, 3.3, 3.8, 4.6 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(14, 3, 30), V(0, 0, -1)))
		if eyes == "sprout" and t > 0.5 then
			piece(6, V(-22, 0, 34), V(0, 0, 40), 3.5, true)
			zone("sprout", "Sprout", V(0, 0, 40), 2, 4.5)
		elseif eyes == "whip" and t > 0.55 then
			zone("whip", "Snatch", V(-2, 0, 30), 2, 5.5, { Foot = 1 })
		elseif eyes == "snap" and t > 0.3 then
			zone("snap", "Snap", V(4, 0, 22), 2, 7)
		elseif eyes == "squeeze" then
			if not given.house then
				given.house = solid(V(16, 14, 16), V(-4, 7, 46), "B98A5E")
				given.house.CanQuery = false
			end
			zone("squeeze", "Squeeze", V(-4, 0, 46), 3, 15)
		elseif eyes == "droop" and t > 1 then
			part:SetAttribute("Mode", "Droop")
			for _, item in lie do
				item:SetAttribute("Awake", false)
			end
		elseif eyes == "close" then
			lie[1]:SetAttribute("Awake", t < 1 or t > 2)
			if t > 3 and lie[2].Parent then
				lie[2]:Destroy()
			end
		end
		for id, kind in { snap = "snap", whip = "whip", sprout = "sprout" } do -- the server takes its mark away soon after
			if given[id] and given[id].Parent and t > 2.1 then
				given[id]:Destroy()
			end
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "sprout" then CF.lookAt(V(-8, 6, 62), V(-9, 5, 34)) elseif eyes == "whip" then CF.lookAt(V(6, 8, 52), V(-9, 6, 20)) elseif eyes == "snap" then CF.lookAt(V(-15, 7, 46), V(3, 11, 14)) elseif eyes == "close" then CF.lookAt(V(-8, 6, 32), V(-16, 2, 16)) elseif eyes == "squeeze" then CF.lookAt(V(26, 14, 84), V(-4, 5, 46)) else CF.lookAt(V(6, 9, 50), V(0, 10, 8))
	end }
end

-- What the next two share: zones that the server sets once and takes away soon after they landed
local function zones(part: any): (string, string, any, number, number, { [string]: any }?) -> ()
	local given = {} :: { [string]: any }
	return function(id, kind, at, lands, radius, more)
		if not given[id] then
			local item = make("Part", "Zone", part.Parent)
			given[id] = item
			item.Position, item.Transparency = at, 1
			for key, value in { Kind = kind, Giant = 1, Lands = START + lands, Radius = radius } do
				item:SetAttribute(key, value)
			end
			for key, value in more or {} do
				item:SetAttribute(key, value)
			end
		elseif given[id].Parent and clock - START > lands + 0.1 then
			given[id]:Destroy()
		end
	end
end
function scenes.hydra(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(22, 3, 44), V(0, 0, -1)))
	me = who
	local part = huge("Hydra", { Scale = 1, Mode = "Roam", Open = true })
	herd("CyclopsShed")
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local zone = zones(part)
	local house: any
	local times = { peck = { 1, 1.6, 1.85, 1.95, 2.03, 2.1, 2.25, 2.5, 2.7, 3, 3.4, 4 }, bonk = { 1.5, 1.9, 2.03, 2.1, 2.2, 2.35, 2.6, 2.9, 3.3, 4, 5, 6, 6.8, 7.1, 7.4, 8 }, belly = { 1.4, 1.9, 2.05, 2.2, 2.5, 3 }, tear = { 1, 2.3, 2.45, 2.6, 2.9, 3.2, 3.5, 3.65, 3.8, 4.1, 4.6, 5.1, 5.45, 5.55, 5.75, 6.2 }, wake = { 0.95, 1.05, 1.12, 1.2, 1.4, 1.8 }, sulk = { 1.3, 1.9, 2.2, 2.6, 3, 3.6, 4.5, 6, 7.9, 8.1, 8.3, 8.8 }, wall = { 1.2, 1.9, 2.05, 2.2, 2.6, 3.2 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(22, 3, 44), V(0, 0, -1)))
		if eyes == "peck" then
			zone("a", "Peck", V(-8, 0, 36), 2, 5.5, { Foot = 1 })
		elseif eyes == "bonk" then
			zone("a", "Peck", V(-1, 0, 36), 2, 5.5, { Foot = 1 })
			zone("b", "Peck", V(1.5, 0, 36.5), 2, 5.5, { Foot = 2 })
			if t > 2.02 then
				part:SetAttribute("Mode", if t < 7 then "Quarrel" else "Roam")
				part:SetAttribute("Knot1", 2)
				part:SetAttribute("Knot2", 1)
			end
		elseif eyes == "belly" and t > 0.3 then
			zone("a", "Belly", V(0, 0, 9), 2, 11)
			if t > 1.2 then
				part.CFrame = CF.lookAlong(V(0, 0, 9 * math.min(1, (t - 1.2) / 0.8)), V(0, 0, 1))
			end
		elseif eyes == "tear" then
			if not house then
				house = solid(V(14, 12, 14), V(0, 6, 38), "B98A5E")
				house.CanQuery = false
			end
			if t < 2.5 then
				part:SetAttribute("TearA", 1)
				part:SetAttribute("TearB", 3)
			end
			zone("a", "Tear", V(0, 0, 38), 2.4, 15, { Foot = 1 })
			if t > 3.6 then
				house.Transparency = 1
				part:SetAttribute("TearA", nil)
				part:SetAttribute("TearB", nil)
				zone("b", "Scrap", V(-22, 0, 48), 5.5, 6, { Foot = 1, From = V(-3, 6, 38), Holds = "House" })
				zone("c", "Scrap", V(24, 0, 34), 5.5, 6, { Foot = 3, From = V(3, 6, 38), Holds = "House" })
			end
		elseif eyes == "wake" and t > 1 then
			part:SetAttribute("Up4", true)
		elseif eyes == "sulk" then
			part:SetAttribute("Mode", if t > 1 and t < 8 then "Sulk" else "Roam")
		elseif eyes == "wall" then
			if not house then
				house = solid(V(90, 26, 2), V(0, 13, 14), "D9CDB4")
			end
			part:SetAttribute("Open", nil)
			part:SetAttribute("Mode", if t < 2 then "Lean" else "Visit")
			zone("a", "Lean", V(0, 0, 21), 2, 8)
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "peck" then CF.lookAt(V(10, 7, 60), V(-3, 9, 30)) elseif eyes == "bonk" then CF.lookAt(V(-4, 9, 68), V(-2, 19, 20)) elseif eyes == "belly" then CF.lookAt(V(26, 8, 50), V(0, 9, 10)) elseif eyes == "tear" then CF.lookAt(V(10, 12, 86), V(0, 14, 30)) elseif eyes == "wake" then CF.lookAt(V(20, 12, 52), V(12, 20, 16)) elseif eyes == "sulk" then CF.lookAt(V(14, 12, 62), V(0, 7, 14)) else CF.lookAt(V(16, 8, 54), V(0, 9, 16))
	end }
end

function scenes.jelly(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(26, 3, 30), V(0, 0, -1)))
	me = who
	local part = huge("Jellyfish", { Scale = 1, Mode = "Drift", Ring = 14 })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local zone = zones(part)
	local cord = eyes == "cord" or eyes == "dim"
	local threads = {}
	for i = 1, 6 do -- HugeService mirrors the map
		local turn = -(i - 1) * math.pi * 2 / 6
		threads[i] = V(math.sin(turn) * 14, 0, math.cos(turn) * 14)
	end
	local times = { charge = { 0.5, 0.9, 1.2, 1.6, 2, 2.3, 2.6, 2.85, 3, 3.15, 3.25, 3.35, 3.5, 3.8, 4.5, 5.5 }, cord = { 2, 2.6, 2.9, 3.1, 3.2, 3.28, 3.36, 3.5, 3.8, 4.2, 5, 6 }, dim = { 3.2, 3.35, 3.6, 4, 4.5, 5.2, 6, 8 }, hoist = { 0.6, 1.5, 2.05, 2.2, 2.6, 3.2 }, cargo = { 1.7, 1.95, 2.05, 2.2, 2.6, 3.4 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(26, 3, 30), V(0, 0, -1)))
		if cord and t > 0.1 and t < 3.3 then
			part:SetAttribute("Cord", V(6, 0, 26))
		end
		if (eyes == "charge" or cord) and t > 0.4 then
			part:SetAttribute("Mode", if t < 3.2 then "Charge" elseif cord then "Dim" else "Drift")
			if cord then
				zone("m", "Shock", V(6, 0, 26), 3.2, 10, { Foot = 0 })
				if t > 3.21 then
					part:SetAttribute("Cord", nil)
				end
			else
				zone("m", "Shock", V(0, 0, 0), 3.2, 7, { Foot = 0 })
				for i, at in threads do
					zone("t" .. i, "Shock", at, 3.2, 5.5, { Foot = i })
				end
			end
		elseif eyes == "hoist" then
			zone("a", "Hoist", threads[1], 2, 6, { Foot = 1 })
			if t > 2 then
				part:SetAttribute("Cargo1", "Thing")
			end
		elseif eyes == "cargo" then
			part:SetAttribute("Cargo1", if t < 0.2 then "House" else nil)
			zone("a", "Cargo", threads[1], 2, 9.5, { Foot = 1, Holds = "House" })
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "charge" then CF.lookAt(V(12, 7, 52), V(0, 25, 0)) elseif eyes == "cord" then CF.lookAt(V(20, 7, 60), V(3, 26, 8)) elseif eyes == "dim" then CF.lookAt(V(10, 9, 62), V(0, 34, 0)) else CF.lookAt(V(14, 7, 46), V(0, 10, 12))
	end }
end

-- The film --------------------------------------------------------------------------------------------------------------------------------
-- The centipede on a way that bends. Its length is 121, so its nose starts far along it.
function scenes.centipede(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(14, 3, 34), V(0, 0, -1)))
	me = who
	local roof = if eyes == "roof" then 15 else 0
	local way, spots, s, last = {}, {} :: { any }, 0, nil :: any
	for i = 0, 50 do
		local d = i * 6 - 150
		local at = if eyes == "wall" then V(6 * math.sin(d / 30), 0, d + 22) else V(-d * 0.2 + 12 * math.sin(d / 34) - 4, 0, 0) + V(d, 0, 0) * 0.96 + V(0, 0, 10 * math.sin(d / 40))
		if roof > 0 and math.abs(at.X) < 9 then
			at += V(0, roof, 0)
		end
		s += if last then (at - last).Magnitude else 0
		last = at
		table.insert(spots, { s = s, at = at })
		table.insert(way, string.format("%.1f,%.1f,%.1f,%.1f", s, at.X, at.Y, at.Z))
	end
	local stops = eyes ~= "run" and eyes ~= "stop" and eyes ~= "start" and eyes ~= "roof" and eyes ~= "wall"
	local along = if stops or eyes == "start" then 152 elseif eyes == "stop" then 131 else 110
	local function shell(i: number): any -- the ground under this one while it stands
		for k = 2, #spots do
			if spots[k].s >= along - 2 - i * 7 then
				return spots[k].at
			end
		end
		return last
	end
	local part = huge("Centipede", { Scale = 1, Mode = if stops or eyes == "start" then "Rest" else "Run", Open = eyes ~= "wall", Trail = table.concat(way, ";"), Pace = if stops then 0 else 21, GoAt = START + (if eyes == "start" then 1.9 else 0), Along = along })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local zone = zones(part)
	local house: any = if eyes == "roof" then solid(V(18, 15, 18), V(0, 7.5, 2), "B98A5E") else nil
	local walls: any = if eyes == "wall" then solid(V(90, 26, 2), V(0, 13, 14), "D9CDB4") else nil
	local times = { run = { 1, 2, 2.1, 2.2, 2.6, 3, 3.4, 5 }, start = { 0.5, 1.6, 1.95, 2.1, 2.3, 2.6, 3, 3.5 }, stop = { 0.8, 1.05, 1.15, 1.3, 1.45, 1.7, 2, 2.4 }, rest = { 0.2, 0.5, 1, 1.5, 2, 2.6, 3.2, 4 }, lace = { 0.9, 1.05, 1.12, 1.2, 1.35, 1.6, 2, 2.4 }, tap = { 1, 1.4, 1.9, 2.02, 2.1, 2.25, 2.5, 3 }, trip = { 1.2, 2, 2.6, 3, 3.15, 3.25, 3.35, 3.5, 3.7, 4, 4.4, 5, 6, 8 }, roof = { 2, 3, 3.1, 3.25, 3.5, 3.9, 4.4, 5 }, wall = { 0.5, 1.6, 2, 2.1, 2.3, 2.6, 3, 3.6 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(14, 3, 34), V(0, 0, -1)))
		if eyes == "rest" or eyes == "stop" or eyes == "lace" or eyes == "tap" or eyes == "trip" then
			part:SetAttribute("Lace1", 3)
			part:SetAttribute("Lace2", 5)
			part:SetAttribute("Lace3", 9)
			if (eyes == "lace" or eyes == "trip") and t > 1 then
				part:SetAttribute("Tied1", true)
				part:SetAttribute("Knock", START + 1)
			end
		end
		if eyes == "stop" and t > 1 then
			part:SetAttribute("Mode", "Rest")
			part:SetAttribute("Pace", 0)
			part:SetAttribute("Along", 152)
		elseif eyes == "start" then
			part:SetAttribute("Mode", if t < 0.1 then "Rest" else "Run")
		elseif eyes == "tap" then
			zone("a", "Tap", shell(4) + V(0, 0, 7), 2, 5, { Foot = 4 })
		elseif eyes == "trip" and t > 1 then
			for i = 1, 3 do
				part:SetAttribute("Lace" .. i, nil)
				part:SetAttribute("Tied" .. i, nil)
			end
			part:SetAttribute("Mode", if t < 3.2 then "Trip" else "Knot")
			for i = 1, 16, 2 do
				zone("f" .. i, "Flop", shell(i), 3.2, 8.5, { Foot = i })
			end
		elseif eyes == "roof" then
			zone("a", "Crash", V(0, 0, 2), 3, 14)
			if t > 3 then
				house.Transparency = 1
			end
		elseif eyes == "wall" then
			zone("a", "Lean", V(0, 0, 21), 2, 8)
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "lace" then CF.lookAt(V(20, 8, 32), V(20, 5, 8)) elseif eyes == "tap" then CF.lookAt(V(20, 8, 38), V(16, 5, 8)) elseif eyes == "trip" then CF.lookAt(V(14, 17, 66), V(6, 9, 4)) elseif eyes == "wall" then CF.lookAt(V(30, 9, 56), V(0, 9, 18)) elseif eyes == "roof" then CF.lookAt(V(20, 16, 56), V(0, 9, 4)) elseif eyes == "rest" or eyes == "stop" then CF.lookAt(V(40, 9, 42), V(28, 8, 6)) elseif eyes == "run" then CF.lookAt(V(-4, 24, 52), V(-2, 2, 2)) else CF.lookAt(V(6, 9, 46), V(4, 8, 4))
	end }
end

-- The volcano with a bad stomach. Its front is +Z, its feet stand 7.5 to each side.
function scenes.volcano(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(20, 3, 46), V(0, 0, -1)))
	me = who
	local part = huge("WalkingVolcano", { Scale = 1, Mode = "Walk", Open = true, Leg1 = V(7.5, 0, 0), Leg2 = V(-7.5, 0, 0), Since = START - 20, Turned = 0 })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local zone = zones(part)
	local walls: any
	local times = { step = { 1, 1.7, 1.95, 2.05, 2.15, 2.3, 2.6, 3.2 }, burp = { 1.1, 1.3, 1.6, 1.9, 2.2, 2.45, 2.55, 2.65, 2.8, 3, 3.6, 5 }, heave = { 0.3, 1, 1.6, 2.1, 2.5, 2.75, 2.85, 2.95, 3.1, 3.35, 3.7, 4.2, 4.65, 4.9, 5.4, 6.4 }, daze = { 0.5, 1.2, 1.8, 2.6, 3.4, 3.8, 4.25, 4.35, 4.5, 4.8, 5.4, 6.5, 8.6, 9.4 }, wall = { 1.2, 1.9, 2.05, 2.2, 2.6, 3.2 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(20, 3, 46), V(0, 0, -1)))
		if eyes == "step" then
			zone("a", "Squash", V(8, 0, 14), 2, 7, { Foot = 1 })
			part.CFrame = CF.lookAlong(V(0, 0, if t > 0.5 then 14 else 0), V(0, 0, 1)) -- the server says where it will be, it follows
		elseif eyes == "burp" then
			for i, at in { V(18, 0, 30), V(-16, 0, 34) } do
				zone("a" .. i, "Spew", at, 2.2 + i * 0.3, 6)
				if t > 0.5 then
					zone("b" .. i, "Lava", at, 2.3 + i * 0.3, 6, { Lasts = 12 })
				end
			end
		elseif eyes == "heave" then
			part:SetAttribute("Mode", if t < 0.2 then "Walk" elseif t < 2.8 then "Heave" else "Sit")
			if t > 2.8 then
				zone("s", "Sit", V(0, 0, 0), 4.8, 15)
				for i, at in { V(18, 0, 34), V(-26, 0, 30), V(38, 0, 8), V(-40, 0, 12), V(4, 0, 50), V(30, 0, 52) } do
					zone("a" .. i, "Spew", at, 4.4 + i * 0.3, 6)
					zone("b" .. i, "Lava", at, 4.5 + i * 0.3, 6, { Lasts = 12 })
				end
			end
		elseif eyes == "daze" then
			part:SetAttribute("Turned", if t < 2 then t / 2 else 0)
			part:SetAttribute("Mode", if t < 2 then "Walk" elseif t < 4.2 then "Daze" else "Nap")
			if t > 2 then
				zone("s", "Sit", V(0, 0, 0), 4.2, 15)
			end
		elseif eyes == "wall" then
			walls = walls or solid(V(90, 26, 2), V(0, 13, 18), "D9CDB4")
			part:SetAttribute("Open", nil)
			part:SetAttribute("Mode", if t < 2 then "Lean" else "Look")
			zone("a", "Lean", V(0, 0, 25), 2, 8)
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "step" then CF.lookAt(V(24, 7, 44), V(6, 9, 12)) elseif eyes == "burp" then CF.lookAt(V(6, 10, 78), V(0, 18, 10)) elseif eyes == "heave" then CF.lookAt(V(14, 12, 96), V(0, 45, 0)) elseif eyes == "daze" then CF.lookAt(V(20, 14, 82), V(0, 24, 0)) else CF.lookAt(V(16, 8, 58), V(0, 9, 20))
	end }
end

-- The whale in the evening sky. The floor of its room lies 44 high, its nose looks at +Z.
function scenes.whale(eyes: string)
	field("grass")
	local who = person(1, CF.lookAlong(V(18, 3, 40), V(0, 0, -1)))
	me = who
	local part = huge("SkyWhale", { Scale = 1, Mode = "Swim", Open = true, Belly = "House,Thing" })
	part.CFrame = CF.lookAlong(V(0, 0, 0), V(0, 0, 1))
	local zone = zones(part)
	local times = { swim = { 1, 2.5, 3.2, 4, 6, 8 }, suck = { 0.6, 1.1, 1.6, 2, 2.5, 2.9, 3.05, 3.15, 3.3, 3.6, 4, 4.6 }, crumb = { 0.9, 1.2, 1.6, 1.9, 2.02, 2.1, 2.3, 2.8 }, sneeze = { 0.5, 1, 1.5, 2, 2.4, 2.55, 2.62, 2.7, 2.8, 3, 3.4, 4, 4.85, 5, 5.2, 6 }, hic = { 1, 3.3, 3.5, 4, 5, 6.3, 6.6, 7.4 }, mill = { 1, 1.1, 1.3, 1.6 }, peek = { 0.5, 1, 1.5, 2.2, 2.6, 3.2 } } :: { [string]: { number } }
	return { times = times[eyes], each = function(t)
		stand(who, CF.lookAlong(V(18, 3, 40), V(0, 0, -1)))
		if eyes == "suck" and t > 0.5 then
			part:SetAttribute("Mode", if t < 3 then "Suck" else "Swim")
			part:SetAttribute("Mouth", if t < 3 then V(4, 0, 22) else nil)
			zone("a", "Inhale", V(4, 0, 22), 3, 10.5)
		elseif eyes == "crumb" then
			zone("a", "Crumb", V(6, 0, 14), 2, 5)
		elseif eyes == "sneeze" then
			part:SetAttribute("Mode", if t < 0.5 then "Swim" elseif t < 2.5 then "Sneeze" else "Dizzy")
			if t > 2.5 then
				part:SetAttribute("Belly", "")
				zone("a", "Spout", V(-20, 0, 36), 4.9, 9.5, { Holds = "House" })
				zone("b", "Spout", V(26, 0, 20), 5.15, 6.5, { Holds = "Thing" })
			end
		elseif eyes == "hic" then
			part:SetAttribute("Mode", "Dizzy")
		elseif eyes == "mill" and t > 1 then
			part:SetAttribute("Knock", START + 1)
		elseif eyes == "peek" then
			part:SetAttribute("Open", nil)
			part:SetAttribute("Mode", "Peek")
			zone("a", "Peek", V(0, 0, 0), 2.4, 14)
		end
		camera.FieldOfView = 70
		camera.CFrame = if eyes == "suck" then CF.lookAt(V(30, 9, 74), V(2, 27, 14)) elseif eyes == "crumb" then CF.lookAt(V(22, 7, 42), V(4, 14, 12)) elseif eyes == "sneeze" then CF.lookAt(V(74, 10, 62), V(0, 38, 26)) elseif eyes == "mill" then CF.lookAt(V(5, 50, 6), V(0, 47, -1)) elseif eyes == "peek" then CF.lookAt(V(18, 7, 40), V(0, 22, 0)) else CF.lookAt(V(40, 10, 70), V(0, 46, 4))
	end }
end

local function list3(v: any): { number }
	return { v.X, v.Y, v.Z }
end
local function rgb(c: any): { number }
	return { c.R, c.G, c.B }
end
local function frame(at: any): { number }
	return { at:GetComponents() }
end
local function seen(): any
	local marked = {} -- what stands under a Highlight takes some of its colour, whatever the lamps do, and gets a line round it
	for _, item in world:GetDescendants() do
		if item.ClassName == "Highlight" and item.Enabled ~= false then
			for _, part in (item.Adornee or item.Parent):GetDescendants() do
				marked[part] = { fill = rgb(item.FillColor or C3.new(1, 0, 0)), clear = item.FillTransparency or 0.5, line = rgb(item.OutlineColor or C3.new(1, 1, 1)), lineClear = item.OutlineTransparency or 0, id = tostring(item):sub(-6) }
			end
		end
	end
	local out = { parts = {}, beams = {}, particles = {}, lights = {}, gui = {}, boards = {}, ink = false, t = clock - START, camera = frame(camera.CFrame), view = camera.FieldOfView }
	for _, item in world:GetDescendants() do
		local class = item.ClassName
		if PARTS[class] then
			local pictures = {}
			for _, child in item:GetChildren() do
				if (child.ClassName == "Decal" or child.ClassName == "Texture") and (child.Transparency or 0) < 0.995 and child.Texture then
					table.insert(pictures, { art = child.Texture, face = child.Face.Name, color = rgb(child.Color3 or C3.new(1, 1, 1)), clear = child.Transparency or 0, order = child.ZIndex or 1,
						tile = if child.ClassName == "Texture" then { child.StudsPerTileU, child.StudsPerTileV, child.OffsetStudsU or 0, child.OffsetStudsV or 0 } else nil })
				end
			end
			table.sort(pictures, function(a, b)
				return a.order < b.order
			end)
			local own = me and me.Character and item:IsDescendantOf(me.Character) and (me.Character.Head.Position - camera.CFrame.Position).Magnitude < 1.6
			if not own and (item.LocalTransparencyModifier or 0) < 0.5 and (item.Transparency < 0.99 or #pictures > 0) then
				table.insert(out.parts, { shape = if class == "WedgePart" or class == "CornerWedgePart" then "Wedge" elseif item.Shape then item.Shape.Name else "Block", mesh = item.Model, size = list3(item.Size), at = frame(item.CFrame), color = rgb(item.Color), clear = item.Transparency, glows = item.Material.Name == "Neon", pictures = pictures, marked = marked[item] })
			end
		elseif class == "Beam" and item.Enabled ~= false then
			local a, b = place(item.Attachment0), place(item.Attachment1)
			table.insert(out.beams, { art = item.Texture, a = frame(a), b = frame(b), c0 = item.CurveSize0 or 0, c1 = item.CurveSize1 or 0, w0 = item.Width0 or 1, w1 = item.Width1 or 1, clear = { sequence(item.Transparency, 0), sequence(item.Transparency, 0.5), sequence(item.Transparency, 1) }, lit = item.LightInfluence or 1, adds = item.LightEmission or 0, bright = item.Brightness or 1, push = item.ZOffset or 0, colors = if item.Color then { rgb(colour(item.Color, 0)), rgb(colour(item.Color, 0.25)), rgb(colour(item.Color, 0.5)), rgb(colour(item.Color, 0.75)), rgb(colour(item.Color, 1)) } else nil, color = rgb(if item.Color then item.Color.Keypoints[1].Value else C3.new(1, 1, 1)), face = item.FaceCamera, tile = if item.TextureMode.Name == "Stretch" then 0 else item.TextureLength, move = (item.TextureSpeed or 0) * clock, segments = item.Segments })
		elseif class == "ParticleEmitter" then
			local values = raw[item].values
			for _, one in raw[item].flying do
				local t = one.age / one.life
				local cell = 0
				if one.sheet then
					local total = one.sheet * one.sheet
					cell = if values.FlipbookMode.Name == "OneShot" then math.min(total - 1, math.floor(t * total)) else (one.first + math.floor(one.age * one.rate)) % total
				end
				local clear = if values.Transparency then sequence(values.Transparency, t) else 0
				table.insert(out.particles, { art = item.Texture, at = list3(one.at), move = list3(one.move), size = math.max(0, sequence(values.Size or rbx.NumberSequence.new(1), t, one.vary)), clear = clear, turn = one.turn, color = rgb(if values.Color then colour(values.Color, t) else C3.new(1, 1, 1)), sheet = one.sheet or 1, cell = cell, along = values.Orientation and values.Orientation.Name or "FacingCamera", lit = values.LightInfluence or 1, front = values.ZOffset or 0 })
			end
		elseif class == "PointLight" and item.Enabled ~= false and (item.Brightness or 0) > 0.02 then
			table.insert(out.lights, { at = list3(place(item.Parent).Position), color = rgb(item.Color), bright = item.Brightness, range = item.Range })
		elseif class == "BillboardGui" and item.Enabled ~= false then
			local image = item:GetChildren()[1]
			if not image.ImageRectSize then -- it has a place in the room like a cloud has
				table.insert(out.particles, { art = image.Image, at = list3(item.Adornee.WorldPosition), move = { 0, 0, 0 }, size = item.Size.X.Scale, clear = image.ImageTransparency or 0, turn = image.Rotation or 0, color = { 1, 1, 1 }, sheet = 1, cell = 0, along = "FacingCamera", lit = 0.1, front = 0 })
				continue
			end
			table.insert(out.boards, { at = list3(item.Adornee.WorldPosition), size = item.Size.X.Scale, art = image.Image, cut = { image.ImageRectOffset.X, image.ImageRectOffset.Y, image.ImageRectSize.X, image.ImageRectSize.Y }, turn = image.Rotation or 0 })
		end
	end
	local home = me and me:FindFirstChild("PlayerGui")
	for _, gui in if home then home:GetChildren() else {} do
		for _, image in gui:GetChildren() do
			if image.ClassName == "ImageLabel" and image.Visible ~= false then
				table.insert(out.gui, { art = image.Image, at = { image.Position.X.Scale, image.Position.Y.Scale }, size = { image.Size.X.Scale * (if image.SizeConstraint and image.SizeConstraint.Name == "RelativeYY" then 9 / 16 else 1), image.Size.Y.Scale }, pin = { (image.AnchorPoint or rbx.Vector2.zero).X, (image.AnchorPoint or rbx.Vector2.zero).Y }, clear = image.ImageTransparency or 0, turn = image.Rotation or 0, color = rgb(image.ImageColor3 or C3.new(1, 1, 1)),
					cut = if image.ImageRectSize then { image.ImageRectOffset.X, image.ImageRectOffset.Y, image.ImageRectSize.X, image.ImageRectSize.Y } else nil })
			end
		end
	end
	out.ink = lighting:FindFirstChild("GearInk") ~= nil
	return out
end

local name, to = process.args[1], process.args[2]
local which, eyes = string.match(name, "^(%w+)%-?(%w*)$")
local mock = make("Configuration", "RunState", store)
mock:SetAttribute("Phase", "Contract")
Show = need(token("GearShow"))
if Show.Start then
	pretend.spawn(Show.Start)
end
-- who the own eyes belong to has to be known before the first event
players.LocalPlayer = setmetatable({}, { __index = function(_, key)
	return me and me[key]
end })
local scene
do
	local early = Show.Play
	local first = {}
	Show.Play = function(event)
		table.insert(first, event)
	end
	scene = scenes[which](eyes)
	Show.Play = early
	players.LocalPlayer = me
	scene.each(0)
	for _, event in first do
		early(event)
	end
end
local shots, most = {}, { parts = 0, particles = 0, beams = 0, lights = 0 }
local STEP = 1 / 120
local i = 1
while scene.times[i] do
	if clock - START >= scene.times[i] - 1e-6 then
		local now = seen()
		table.insert(shots, now)
		i += 1
	end
	clock += STEP
	scene.each(clock - START)
	for _, name_ in { "Stepped", "PreSimulation", "Heartbeat", "RenderStepped", "PreRender" } do
		for act in table.clone(beats[name_].list) do
			act(STEP, STEP)
		end
	end
	for k, beat in beats do
		if not table.find({ "Stepped", "PreSimulation", "Heartbeat", "RenderStepped", "PreRender" }, k) then
			for act in table.clone(beat.list) do
				act(STEP)
			end
		end
	end
	table.sort(waiting, function(a, b)
		return a.at < b.at
	end)
	while waiting[1] and waiting[1].at <= clock do
		local job = table.remove(waiting, 1)
		if type(job.act) == "thread" then
			go(job.act, unpack(job.with))
		else
			go(coroutine.create(job.act), unpack(job.with))
		end
	end
	fly(STEP)
	local count = { parts = 0, particles = 0, beams = 0, lights = 0 }
	for _, folder in world:GetChildren() do
		if folder.Name == "GearFx" then
			for _, item in folder:GetDescendants() do
				if PARTS[item.ClassName] then
					count.parts += 1
				elseif item.ClassName == "Beam" then
					count.beams += 1
				elseif item.ClassName == "PointLight" then
					count.lights += 1
				elseif item.ClassName == "ParticleEmitter" then
					count.particles += #raw[item].flying
				end
			end
		end
	end
	for k, n in count do
		most[k] = math.max(most[k], n)
	end
end
fs.writeFile(to, serde.encode("json", { name = name, shots = shots, sounds = sounds, most = most, dark = dark }))
local said = {}
for _, one in sounds do
	table.insert(said, string.format("%s %.2f", one[2], one[1]))
end
print(`{name}: {#shots} shots, most at once: {most.parts} parts, {most.particles} particles, {most.beams} beams, {most.lights} lights`)
print(table.concat(said, ", "))
