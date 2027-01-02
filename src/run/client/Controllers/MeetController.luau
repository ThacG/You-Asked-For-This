--!strict
-- Temporary native art. Everything lives under one local folder. Replace the builders independently.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Meets = require(Run:WaitForChild("Meets"))
local Volcano = require(Run:WaitForChild("Volcano"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))

local Controller = {}
local water = Color3.fromHex("4AC5D5")
local stone = Color3.fromHex("25232C")
local white = Color3.fromHex("E3E9EB")
local yellow = Color3.fromHex("FFCA42")
local drawn: { [string]: Part } = {}
local used: { [string]: boolean } = {}
local sounds: { [string]: boolean } = {}
local steps: { [Player]: Vector3 } = {}
local map: Instance?
local art: Folder?
local turn = CFrame.identity
local last = 0

local cache: { [string]: any } = {}
local function clean()
	table.clear(cache)
	if art then
		art:Destroy()
	end
	map, art = nil, nil
	table.clear(drawn)
	table.clear(steps)
	table.clear(sounds)
end

local function show(key: string, at: CFrame, size: Vector3, color: Color3, alpha: number, shape: Enum.PartType?): Part
	local part = drawn[key]
	if not part then
		part = Instance.new("Part")
		part.Name, part.Shape = key, shape or Enum.PartType.Block
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		drawn[key] = part
	end
	used[key] = true
	part.Size, part.CFrame, part.Color, part.Transparency = size, at, color, alpha
	part.Parent = art
	return part
end

local function pos(x: number, y: number, z: number): CFrame
	return turn * CFrame.new(-x, y, z)
end

local function disc(key: string, at: CFrame, r: number, color: Color3)
	show(key, at * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.2, 2 * r, 2 * r), color, 0.08, Enum.PartType.Cylinder)
end

local function once(key: string, at: CFrame, sound: string)
	if not sounds[key] then
		Sfx.at(at.Position, sound, 0.7, 95)
	end
	sounds[key], used[key] = true, true
end

local function terraces(folder: Instance, t: number)
	local bounds = folder:GetAttribute("Terraces") :: Vector3?
	local level = folder:GetAttribute("LavaLevel") :: number?
	if not bounds or not level then
		return
	end
	local banks = folder:GetAttribute("StreamBanks") :: Vector3?
	if not banks then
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
		-- Leave the two glowing channels and their black crossings uncovered.
		if z <= banks.Z then
			show(`Water{k}`, pos((bounds.X + bounds.Y) / 2, y, z - 40), Vector3.new(bounds.Y - bounds.X, 0.12, 80), water, 0.48)
		end
		local drop = math.min(Volcano.Drop, y - level)
		for i, span in strips do
			local x, w = (span[1] + span[2]) / 2, span[2] - span[1]
			if z > banks.Z then
				show(`Water{k}/{i}`, pos(x, y, z - 40), Vector3.new(w, 0.12, 80), water, 0.48)
			end
			if drop > 0 then
				show(`Rim{k}/{i}`, pos(x, y - drop / 2, z), Vector3.new(w, drop, 0.3), water, 0.4)
				show(`Foam{k}/{i}`, pos(x, y - (t * 5) % drop, z + 0.18), Vector3.new(w, 0.18, 0.12), white, 0.5)
			end
		end
	end
end

local function steam(p: { number })
	local x, z, y, r, stage, d = table.unpack(p)
	local key = `Steam{x}/{z}`
	local at = pos(x, y + 0.6, z)
	if stage == 0 then
		once(key .. "Hiss", at, "FuseHiss")
		show(key .. "Warning", at, Vector3.new(10, 0.16, math.max(1, d)), yellow, 0.25)
	elseif stage == 1 then
		show(key, at + Vector3.yAxis * 3, Vector3.new(2 * r, 8, 2 * r), white, 0, Enum.PartType.Ball)
	elseif stage == 2 then
		once(key .. "Crack", at, "NutCrack")
		for i = -1, 1 do
			show(key .. i, at * CFrame.new(0, 0, i * 1.8) * CFrame.Angles(0, 0.22 * (-1) ^ i, 0), Vector3.new(11, 0.18, 0.35), yellow, 0).Material =
				Enum.Material.Neon
		end
	end
end

local function mud(key: string, at: CFrame, r: number)
	disc(key, at, r, Color3.fromHex("77472C"))
	for i = 1, 4 do
		local flower = at * CFrame.Angles(0, i * 2.4, 0) * CFrame.new(r, 0.4, 0)
		show(key .. "Stem" .. i, flower, Vector3.new(0.18, 0.9, 0.18), Color3.fromHex("64964A"), 0)
		show(key .. "Petals" .. i, flower + Vector3.yAxis * 0.5, Vector3.new(0.95, 0.45, 0.95), yellow, 0, Enum.PartType.Ball)
	end
end

local function cooled(place: string, p: { number }, t: number)
	local x, z, y, r = table.unpack(p)
	local key = `Cooled{x}/{z}`
	local at = pos(x, y + 0.13, z)
	if place == "Arctic" then
		disc(key, at, r, Color3.fromHex("166796"))
		disc(key .. "Ice", at - Vector3.yAxis * 0.08, r + 0.4, white)
	else
		disc(key, at, r, stone)
		if Meets.Rows.Lava[place].bubbles then
			for i = 1, 3 do
				show(
					key .. i,
					at * CFrame.new(math.cos(i * 2) * 2, (t * 3 + i) % 4, math.sin(i * 2) * 2),
					Vector3.one * 0.65,
					white,
					0.35,
					Enum.PartType.Ball
				)
			end
		else
			once(key .. "Hiss", at, "FuseHiss")
		end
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
	local way = turn:VectorToWorldSpace(Vector3.new(-dx, 0, dz))
	local at = CFrame.lookAt(root.Position - Vector3.yAxis * 2, root.Position - Vector3.yAxis * 2 + way)
	for i = 1, 3 do
		for _, sign in { -1, 1 } do
			show(
				`Flow{i}/{sign}`,
				at * CFrame.new(sign * 0.5, 0, -((t * 4 + i * 3) % 9) - 2) * CFrame.Angles(0, sign * 0.7, 0),
				Vector3.new(0.22, 0.18, 1.6),
				if warn then yellow else white,
				0.18
			)
		end
	end
end

local function boots(t: number)
	for _, player in Players:GetPlayers() do
		local kind = player:GetAttribute("MeetStep")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not kind or not root then
			steps[player] = nil
			continue
		end
		local at = root.Position
		if kind == "Moon" then
			for i = 1, 3 do
				show(
					`Drip{player.UserId}/{i}`,
					CFrame.new(at + Vector3.new(i - 2, -((t * 5 + i) % 3), 0.45)),
					Vector3.new(0.18, 0.45, 0.18),
					water,
					0.12,
					Enum.PartType.Ball
				)
			end
		end
		local gone = (at - (steps[player] or at)) * Vector3.new(1, 0, 1)
		if not steps[player] or gone.Magnitude > 4 then
			steps[player] = at
			if gone.Magnitude > 0 and gone.Magnitude < 12 then
				Sfx.at(at, if kind == "Desert" then "SlimeSquish" else "ProblemSplash", 0.45, 60)
			end
		end
	end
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

local function draw()
	local now = workspace:GetServerTimeNow()
	if now < last then
		return
	end
	last = now + 1 / 15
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
		terraces(folder, t)
		for _, p in records(folder, "Steam") do
			steam(p)
		end
	elseif flood == "Underwater" then
		current(folder:GetAttribute("Seed") :: number, t)
	elseif flood then
		for i, p in records(folder, "MeetSpots") do
			local x, z, y, r = table.unpack(p)
			if flood == "Moon" then
				x, z, y = Meets.ball((p :: any).orbit, t)
				show(`Ball{i}`, pos(x, y, z), Vector3.one * 2 * r, water, 0.38, Enum.PartType.Ball)
			else
				local key = `Mud{i}`
				if not drawn[key] then
					mud(key, pos(x, y + 0.12, z), r)
				end
				used[key] = true
				for j = 1, 4 do
					used[key .. "Stem" .. j], used[key .. "Petals" .. j] = true, true
				end
			end
		end
	end
	if lava then
		for _, p in records(folder, "AfterLava") do
			cooled(lava :: string, p, t)
		end
	end
	boots(t)
	for key, part in drawn do
		if not used[key] then
			part:Destroy()
			drawn[key] = nil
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
