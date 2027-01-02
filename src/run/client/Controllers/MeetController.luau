--!strict
-- Places and problems that clash, on your screen: reads what the server says about them and keeps one thing of MeetFx for each of them.
-- It also gives them their sounds. MeetFx draws, shared/Meets has the rules.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Meets = require(Run:WaitForChild("Meets"))
local MeetFx = require(Client:WaitForChild("MeetFx"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Volcano = require(Run:WaitForChild("Volcano"))

local Controller = {}
local NEAR = 9 -- studs between a crossing and the message about it
local things: { [string]: MeetFx.Thing } = {}
local used: { [string]: boolean } = {}
local sounds: { [string]: boolean } = {}
local steps: { [Player]: Vector3 } = {}
local hidden: { [BasePart]: boolean } = {}
local map: Instance?
local art: Folder?
local turn = CFrame.identity

local cache: { [string]: any } = {}
local function clean()
	table.clear(cache)
	if art then
		art:Destroy()
	end
	map, art = nil, nil
	table.clear(things)
	table.clear(steps)
	table.clear(sounds)
	table.clear(hidden)
end

-- The thing with this name, made when it is wanted for the first time.
local function thing(key: string, make: (Instance) -> MeetFx.Thing): any
	local one = things[key]
	if not one or one.left then -- what is already going does not come back
		if one then
			one.stage.folder:Destroy()
		end
		one = make(art :: Folder)
		one.stage.folder.Name = key
		things[key] = one
	end
	used[key] = true
	return one
end

local function pos(x: number, y: number, z: number): CFrame
	return turn * CFrame.new(-x, y, z)
end

local function once(key: string, at: CFrame, sound: string)
	if not sounds[key] then
		Sfx.at(at.Position, sound, 0.7, 95)
	end
	sounds[key], used[key] = true, true
end

local function records(folder: Instance, name: string): { { number } }
	local raw = folder:GetAttribute(name) or ""
	if not cache[name] or cache[name].raw ~= raw then
		local list = {}
		for word in string.gmatch(raw :: string, "[^;]+") do
			local row = {}
			for n in string.gmatch(word, "[^,]+") do
				table.insert(row, tonumber(n) :: number)
			end
			if name == "MeetSpots" and #row >= 22 then
				local spot = {
					x = row[1],
					z = row[2],
					y = row[3],
					r = row[4],
					heights = table.move(row, 5, 20, 1, {}),
					delay = row[21],
					paused = if row[22] >= 0 then row[22] else nil,
				}
				(row :: any).orbit = spot
			end
			table.insert(list, row)
		end
		cache[name] = { raw = raw, list = list }
	end
	return cache[name].list
end

local DOWNHILL = CFrame.Angles(0, math.pi, 0) -- the slope falls along +Z
local LIP = 4.4 -- the water shoots this far over the edge, or the columns of rock hide it
local function terraces(folder: Instance)
	local bounds = folder:GetAttribute("Terraces") :: Vector3?
	local level = folder:GetAttribute("LavaLevel") :: number?
	local banks = folder:GetAttribute("StreamBanks") :: Vector3?
	if not bounds or not level or not banks then
		return
	end
	local half = Volcano.Stream / 2
	local strips = { { bounds.X, banks.X - half }, { banks.X + half, banks.Y - half }, { banks.Y + half, bounds.Y } }
	for k = 1, 4 do
		if not Meets.dry(level, k) then
			break
		end
		local y = Volcano.floor(k) + Meets.Rows.Flood.Volcano.depth
		local z = Volcano.Rims[k] or Volcano.Back
		-- The streams stay open, they glow.
		if z <= banks.Z then
			thing(`Water{k}`, MeetFx.sheet).place(pos((bounds.X + bounds.Y) / 2, y, z - 40 + LIP / 2), Vector3.new(bounds.Y - bounds.X, 0.12, 80 + LIP))
		end
		local drop = math.min(Volcano.Drop, y - level)
		for i, span in strips do
			local x, w = (span[1] + span[2]) / 2, span[2] - span[1]
			if z > banks.Z then
				thing(`Water{k}/{i}`, MeetFx.sheet).place(pos(x, y, z - 40 + LIP / 2), Vector3.new(w, 0.12, 80 + LIP))
				for side = 1, 2 do
					if not (side == 1 and i == 1) and not (side == 2 and i == 3) then -- along a stream, not along the walls of the crater
						thing(`Bank{k}/{i}/{side}`, MeetFx.bank).place(pos(if side == 1 then span[1] + 1.3 else span[2] - 1.3, y + 0.09, z - 40) * (if side == 1 then CFrame.Angles(0, math.pi, 0) else CFrame.identity), 80)
					end
				end
			end
			if drop > 0 then
				thing(`Rim{k}/{i}`, MeetFx.fall).place(pos(x, y, z + LIP) * DOWNHILL, w, drop)
			end
		end
	end
end

local function crossings(folder: Instance)
	local cracks = {}
	for _, p in records(folder, "Steam") do
		local x, z, y, r, stage = table.unpack(p)
		local key = `Steam{x}/{z}`
		local at = pos(x, y + 0.6, z)
		if stage == 0 then
			once(key .. "Hiss", at, "FuseHiss")
		elseif stage == 2 then
			once(key .. "Crack", at, "NutCrack")
			table.insert(cracks, at.Position)
		end
		if stage < 2 then
			thing(key, function(into)
				return MeetFx.steam(into, at, r)
			end).say(stage)
		end
	end
	for _, part in folder:GetChildren() do
		if part.Name == "Crust" and part:IsA("BasePart") then
			local at, near = part.Position, false
			for _, crack in cracks do
				near = near or ((crack - at) * Vector3.new(1, 0, 1)).Magnitude < NEAR
			end
			if not hidden[part] then -- the stones stand on it
				hidden[part], part.LocalTransparencyModifier = true, 1
			end
			thing(`Stones{math.round(at.X)}/{math.round(at.Z)}`, function(into)
				return MeetFx.stones(into, part.Size)
			end).place(part.CFrame, near)
		end
	end
end

local function cooled(place: string, p: { number })
	local x, z, y, r = table.unpack(p)
	local key = `Cooled{x}/{z}`
	local at = pos(x, y + 0.05, z)
	thing(key, function(into)
		if place == "Arctic" then
			return MeetFx.hole(into, at, r, x + z)
		end
		return MeetFx.crust(into, at, r, x + z, Meets.Rows.Lava[place].bubbles == true)
	end)
	if place ~= "Arctic" then
		once(key .. "Hiss", at, "FuseHiss")
	end
end

local function current(seed: number, t: number)
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local dx, dz, warn = Meets.current(seed, t)
	if warn then
		dx, dz = Meets.current(seed, t + Meets.Rows.Flood.Underwater.warn)
		once("Turn", root.CFrame, "ProblemGust")
	end
	thing("Current", MeetFx.current).place(root.Position, turn:VectorToWorldSpace(Vector3.new(-dx, 0, dz)), warn)
end

local function boots()
	for _, player in Players:GetPlayers() do
		local kind = player:GetAttribute("MeetStep")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not kind or not root then
			steps[player] = nil
			continue
		end
		local at = root.Position
		if kind == "Moon" then
			thing(`Wet{player.UserId}`, MeetFx.wet).place(at - Vector3.yAxis * 2)
		end
		local gone = (at - (steps[player] or at)) * Vector3.new(1, 0, 1)
		if not steps[player] or gone.Magnitude > 4 then
			steps[player] = at
			if gone.Magnitude > 0 and gone.Magnitude < 12 then
				Sfx.at(at, if kind == "Desert" then "SlimeSquish" else "ProblemSplash", 0.45, 60)
				if kind == "Volcano" then
					Fx.Splash(at - Vector3.yAxis * 1.5)
				end
			end
		end
	end
end

local function draw(dt: number)
	local now = workspace:GetServerTimeNow()
	local folder = workspace:FindFirstChild("ContractMap")
	local flood = folder and folder:GetAttribute("MeetFlood")
	local lava = folder and folder:GetAttribute("MeetLava")
	local open = folder and folder:GetAttribute("OpenAt") :: number?
	if map and (map ~= folder or not (flood or lava) or not open) then
		clean()
	end
	if not folder or not open or not (flood or lava) or not folder:GetAttribute("Turn") then
		return
	end
	if not art then
		local group = Instance.new("Folder")
		group.Name, group.Parent = "MeetArt", workspace
		map, art = folder, group
	end
	table.clear(used)
	turn = folder:GetAttribute("Turn") :: CFrame
	local t = now - open
	if flood == "Volcano" then
		terraces(folder)
		crossings(folder)
	elseif flood == "Underwater" then
		current(folder:GetAttribute("Seed") :: number, t)
	elseif flood then
		for i, p in records(folder, "MeetSpots") do
			local x, z, y, r = table.unpack(p)
			if flood == "Moon" then
				x, z, y = Meets.ball((p :: any).orbit, t)
				local row = Meets.Rows.Flood.Moon
				thing(`Ball{i}`, function(into)
					return MeetFx.ball(into, r, i * 1.7)
				end).place(pos(x, y, z).Position, turn.Y + y - r - row.lift)
			else
				thing(`Mud{i}`, function(into)
					return MeetFx.mud(into, pos(x, y + 0.02, z), r, i * 1.3)
				end)
			end
		end
	end
	if lava then
		for _, p in records(folder, "AfterLava") do
			cooled(lava :: string, p)
		end
	end
	boots()
	for key, one in things do
		if not MeetFx.step(one, dt, used[key] == true) then
			things[key] = nil
		end
	end
	for key in sounds do
		if not used[key] then
			sounds[key] = nil
		end
	end
end

function Controller.Start()
	RunService.Heartbeat:Connect(draw)
end

return Controller
