--!strict
-- Snow that stays lying, for the problem Snow. Many soft drifts round the player, each one laid onto whatever is under it, so hills, steps and
-- floors all turn white. Small ones near by, one for each square the rules count, wide ones further off. A trodden square is low and blue.
-- Snow never hides a warning: it stays away from every marked spot, and what is drawn along the floor lies SnowCover.rise() higher.
local Players = game:GetService("Players")

local Client = script.Parent
local Bothers = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Bothers"))
local Obey = require(Client:WaitForChild("Obey"))
local Props = require(Client:WaitForChild("Props"))

local Meets = require(game:GetService("ReplicatedStorage").Run.Meets)
local SnowCover = {}
local ash = false

function SnowCover.lies(folder: Instance, position: Vector3): boolean
	local turn = folder:GetAttribute("Turn") :: CFrame?
	if not turn then return false end
	local at = turn:PointToObjectSpace(position)
	return Meets.snow(folder:GetAttribute("SnowMask") :: string?, -at.X, at.Z, folder:GetAttribute("LavaLevel") :: number?, folder:GetAttribute("Warn") :: number?)
end

local WHITE, PATH = Color3.fromHex("EEF5FF"), Color3.fromHex("A9C0DA")
local NEAR, FAR = Bothers.Snow.cell, Bothers.Snow.cell * 4
local RAYS = 24 -- a frame

type Drift = { part: MeshPart, at: CFrame, wide: number, x: number, z: number, trod: boolean, far: boolean, bare: boolean }
local drifts: { [string]: Drift | false } = {} -- false: nothing to lie on there
local wanted: { { key: string, x: number, z: number, far: boolean } } = {}
local master: MeshPart?
local was = { x = math.huge, z = math.huge, deep = -1, trod = "", y = 0 }
local seen: { [string]: boolean } = {}
local looked = 0

local function shape(drift: Drift, deep: number)
	local base = (master :: MeshPart).Size
	local wide = (if drift.trod then 1 else math.min(0.62 + deep * 0.14, 1.06)) * drift.wide
	local high = if drift.trod then 0.14 else 0.24 + deep * 0.075
	drift.part.Size = Vector3.new(base.X * wide, base.Y * high, base.Z * wide)
	drift.part.CFrame = drift.at * CFrame.new(0, base.Y * high * 0.35, 0)
	drift.part.Color = if ash then Color3.fromHex(if drift.trod then "535056" else "929097") elseif drift.trod then PATH else WHITE
	drift.part.Transparency = if drift.bare then 1 else 0
end

-- How much higher something has to lie on the floor to be seen on the snow.
function SnowCover.rise(): number
	return if was.deep > 0 then 0.15 + was.deep * 0.06 else 0
end

-- Every spot with a radius on the map is one to look out for: falling things, slips, pools. "To": it reaches as far as there.
local function marks(folder: Instance): { { a: Vector3, b: Vector3, wide: number } }
	local list = {}
	for _, thing in folder:GetChildren() do
		local wide = thing:GetAttribute("Radius")
		if thing:IsA("BasePart") and (type(wide) == "number" or thing.Name == "Threat") then
			local to = thing:GetAttribute("To")
			table.insert(list, {
				a = thing.Position, b = if typeof(to) == "Vector3" then to else thing.Position,
				wide = if type(wide) == "number" then wide else math.max(thing.Size.X, thing.Size.Z) / 2,
			})
		end
	end
	return list
end

local function marked(list: { any }, x: number, z: number, wide: number): boolean
	for _, one in list do
		local way = Vector2.new(one.b.X - one.a.X, one.b.Z - one.a.Z)
		local off = Vector2.new(x - one.a.X, z - one.a.Z)
		local share = if way.Magnitude > 0.1 then math.clamp(off:Dot(way) / way:Dot(way), 0, 1) else 0
		if (off - way * share).Magnitude < one.wide + wide then
			return true
		end
	end
	return false
end

-- The first thing wide enough to carry snow, looked for from above. Water, lava and everything that is not the map stay bare.
local function ground(folder: Instance, from: Vector3, deep: number, skip: { Instance }): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, skip, true
	local at, first = from, nil
	for _ = 1, 3 do
		local hit = workspace:Raycast(at, Vector3.yAxis * (from.Y - deep - at.Y), params)
		if not hit or hit.Material == Enum.Material.Water or hit.Material == Enum.Material.CrackedLava or hit.Normal.Y < 0.72 then
			return first
		end
		if hit.Instance == workspace.Terrain then
			return hit
		elseif not hit.Instance:IsDescendantOf(folder) then
			return first
		elseif math.min(hit.Instance.Size.X, hit.Instance.Size.Z) >= 12 then
			return hit
		end
		at = hit.Position - Vector3.yAxis * 0.1 -- a crate or a shelf: what is it standing on
	end
	return first
end

local function lay(folder: Instance, on: Instance, turn: CFrame, feet: number, one: any, deep: number, open: boolean, skip: { Instance })
	local cell = if one.far then FAR else NEAR
	local at = turn * CFrame.new(-(one.x + 0.5) * cell, 0, (one.z + 0.5) * cell)
	if folder:GetAttribute("SnowMask") and (one.far or not SnowCover.lies(folder, at.Position)) then
		drifts[one.key] = false
		return
	end
	local up = if not open then 6 elseif one.far then 40 else 12
	local hit = ground(folder, Vector3.new(at.X, feet + up, at.Z), up + (if one.far then 50 else 25), skip)
	if not hit then
		drifts[one.key] = false
		return
	end
	local part = (master :: MeshPart):Clone()
	part.Parent = on
	local flat = CFrame.fromMatrix(hit.Position, hit.Normal:Cross(Vector3.zAxis).Unit, hit.Normal)
	local drift: Drift = {
		part = part, at = flat * CFrame.Angles(0, (one.x * 2.4 + one.z * 1.7) % 6.28, 0), wide = cell / NEAR, x = at.X, z = at.Z,
		trod = not one.far and seen[one.key] == true and (open or feet - turn.Position.Y < 9), far = one.far, bare = false,
	}
	drifts[one.key] = drift -- upstairs the slower steps say where it is deep: the squares only know the ground plan
	shape(drift, deep)
end

function SnowCover.clear()
	for _, drift in drifts do
		if drift then
			drift.part:Destroy()
		end
	end
	table.clear(drifts)
	table.clear(wanted)
	table.clear(seen)
	was = { x = math.huge, z = math.huge, deep = -1, trod = "", y = 0 }
end

-- Every frame while it snows. feet: how high the player stands.
function SnowCover.step(folder: Instance, on: Instance, feet: number, position: Vector3)
	local turn, deep = folder:GetAttribute("Turn") :: CFrame?, folder:GetAttribute("SnowDeep") :: number?
	if not turn or not deep or deep < 1 or not Props.has("SnowDrift") then
		return
	end
	ash = folder:GetAttribute("Ash") == true
	if not master then
		local part = Props.make("SnowDrift", 1, WHITE).pieces[1].part :: MeshPart
		part.Name, part.TextureID, part.Color, part.Material, part.Parent = "SnowDrift", "", WHITE, Enum.Material.Snow, nil
		master = part
	end
	local trod = tostring(folder:GetAttribute("Trod") or "")
	if trod ~= was.trod then
		was.trod = trod
		table.clear(seen)
		for key in string.gmatch(trod, "[^;]+") do
			seen[key] = true
		end
		for key, drift in drifts do
			if drift and not drift.far and drift.trod ~= (seen[key] == true) and drift.at.Position.Y - turn.Position.Y < 30 then
				drift.trod = seen[key] == true
				shape(drift, deep)
			end
		end
	end
	if deep ~= was.deep then
		was.deep = deep
		for _, drift in drifts do
			if drift then
				shape(drift, deep)
			end
		end
	end
	if os.clock() > looked then
		looked = os.clock() + 0.3
		local list = marks(folder)
		for _, drift in drifts do
			if drift then
				local bare = (ash and not SnowCover.lies(folder, drift.at.Position)) or (not drift.far and marked(list, drift.x, drift.z, 2.6))
				if bare ~= drift.bare then
					drift.bare = bare
					shape(drift, deep)
				end
			end
		end
	end
	local here = turn:PointToObjectSpace(position)
	local mapX, mapZ = -here.X, here.Z
	local fine = Obey.look().particles
	local near, far = if fine >= 0.9 then 42 else 28, if fine >= 0.9 then 150 elseif fine >= 0.4 then 90 else 0
	if folder:GetAttribute("SnowMask") then far = 0 end
	if math.abs(feet - was.y) > 9 then -- another floor
		SnowCover.clear()
		was.deep, was.trod, was.y = deep, "", feet
	end
	if (Vector2.new(mapX, mapZ) - Vector2.new(was.x, was.z)).Magnitude > NEAR then
		was.x, was.z, was.y = mapX, mapZ, feet
		for key, drift in drifts do
			local away = if drift then (Vector2.new(drift.x, drift.z) - Vector2.new(position.X, position.Z)).Magnitude else 0
			if not drift then
				drifts[key] = nil
			elseif away > (if drift.far then far + 30 else near + 12) or drift.far and away < near - 14 then
				drift.part:Destroy()
				drifts[key] = nil
			end
		end
		table.clear(wanted)
		for _, ring in { { cell = NEAR, from = 0, to = near, far = false }, { cell = FAR, from = near - 6, to = far, far = true } } do
			local most = math.ceil(ring.to / ring.cell)
			local cx, cz = math.floor(mapX / ring.cell), math.floor(mapZ / ring.cell)
			for x = cx - most, cx + most do
				for z = cz - most, cz + most do
					local away = (Vector2.new((x + 0.5) * ring.cell, (z + 0.5) * ring.cell) - Vector2.new(mapX, mapZ)).Magnitude
					local key = (if ring.far then "F" else "") .. `{x},{z}`
					if away >= ring.from and away <= ring.to and drifts[key] == nil then
						table.insert(wanted, { key = key, x = x, z = z, far = ring.far, away = away } :: any)
					end
				end
			end
		end
		table.sort(wanted, function(a: any, b: any) return a.away > b.away end) -- the nearest are taken from the end
	end
	if #wanted > 0 then
		local skip: { Instance } = { on }
		for _, name in { "CreatureArt", "CurseArt" } do
			table.insert(skip, workspace:FindFirstChild(name))
		end
		for _, player in Players:GetPlayers() do
			table.insert(skip, player.Character :: any)
		end
		for _, thing in folder:GetChildren() do
			if thing:GetAttribute("Creature") or thing:GetAttribute("Hunter") then
				table.insert(skip, thing)
			end
		end
		local roof = RaycastParams.new()
		roof.FilterDescendantsInstances = skip
		local open = workspace:Raycast(position + Vector3.yAxis * 3, Vector3.yAxis * 80, roof) == nil
		for _ = 1, math.min(RAYS, #wanted) do
			lay(folder, on, turn, feet, table.remove(wanted), deep, open, skip)
		end
	end
end

return SnowCover
