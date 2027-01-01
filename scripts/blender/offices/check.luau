-- Builds the hall without Studio, with stand-ins for what only Studio has, and checks the places the code relies on.
--   lune run scripts/blender/offices/check assets/.local/CapsuleRun/Offices/OfficeHall.luau
local fs, luau, process, roblox, serde = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox"), require("@lune/serde")
local task = require("@lune/task")
local world = roblox.Instance.new("Workspace")
local services = {
	AssetService = { CreateMeshPartAsync = function()
		return roblox.Instance.new("MeshPart")
	end },
	HttpService = { JSONDecode = function(_, text)
		return serde.decode("json", text)
	end },
}
local env = {
	game = { GetService = function(_, name)
		return services[name]
	end },
	workspace = world, Instance = roblox.Instance, CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Color3 = roblox.Color3, Enum = roblox.Enum, task = task,
	Content = { fromUri = function(uri)
		return uri
	end },
}
local build = luau.load(fs.readFile(process.args[1]), { environment = env, injectGlobals = true })()
print(build())
local hall, bad = world:FindFirstChild("OfficeHall"), 0
local function need(ok, what)
	if not ok then
		bad += 1
		print("MISSING", what)
	end
end
local boxes = {}
for _, p in hall.Collision:GetChildren() do
	if p.CanCollide then
		table.insert(boxes, p)
	end
end
local function free(cf, name) -- room for a person here, 5 high and 2.4 wide, and something to stand on
	local floor = false
	for _, b in boxes do
		local at = b.CFrame:PointToObjectSpace(cf.Position + roblox.Vector3.new(0, 2.9, 0))
		local half = b.Size / 2
		if math.abs(at.X) < half.X + 1.2 and math.abs(at.Y) < half.Y + 2.5 and math.abs(at.Z) < half.Z + 1.2 then
			need(false, name .. " stands inside " .. b.Name)
		end
		local low = b.CFrame:PointToObjectSpace(cf.Position - roblox.Vector3.new(0, 0.4, 0))
		floor = floor or (math.abs(low.X) <= half.X and math.abs(low.Y) <= half.Y and math.abs(low.Z) <= half.Z)
	end
	need(floor, name .. " has no floor")
end
for i = 1, 16 do
	local office = hall:FindFirstChild("Office" .. i)
	for _, name in { "Door", "Plate", "Spawn", "Inside", "Desk", "Chair", "Wall", "Floor", "LikeSpot", "Vacant", "RoomLight", "Front" } do
		need(office:FindFirstChild(name), `Office{i}.{name}`)
	end
	for k = 1, 24 do
		local stand = office:FindFirstChild("Stand" .. k)
		need(stand and stand:FindFirstChild("Item") and stand:FindFirstChild("Sign"), `Office{i}.Stand{k}`)
	end
	free(office.Spawn.CFrame, `Office{i}.Spawn`)
	free(office.Inside.CFrame, `Office{i}.Inside`)
	need((office.Floor.CFrame.Position - office.Spawn.CFrame.Position).Unit:Dot(office.Spawn.CFrame.LookVector) > 0.8, `Office{i}.Spawn that looks into the office`)
end
free(hall.Hall.Arrive.CFrame, "Arrive")
free(hall.Hall.EndSpot.CFrame, "EndSpot")
for _, name in { "EndDoor", "EndDoorLeaf", "EndSign", "EndGlow" } do
	need(hall.Hall:FindFirstChild(name), name)
end
for _, name in { "Wall", "Floor", "Trim" } do
	need(hall.EndRoom:FindFirstChild(name), "EndRoom." .. name)
end
need(hall.Hall.Arrive.CFrame.LookVector.Z < -0.99, "Arrive that looks down the hall")
for _, name in { "LiftL", "LiftR" } do
	for _, k in { "Low", "High", "BellLow", "BellHigh", "Car" } do
		need(hall:FindFirstChild(name):FindFirstChild(k), name .. "." .. k)
	end
end
print(if bad == 0 then "all places are there and free" else bad .. " problems")
process.exit(if bad == 0 then 0 else 1)
