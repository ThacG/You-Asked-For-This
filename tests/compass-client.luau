--!strict
-- The strip on a screen: the real CompassController with what the server would say. Every mark stands where it lies, none covers another,
-- everything goes when its reason goes, and the setting switches the strip off.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local client, lobby = "src/run/client/", "src/lobby/client/"
	local phase, sent = "Contract", {} :: any
	local calm = false
	here.stand(client .. "State.luau", { get = function(name)
		return if name == "Phase" then phase else nil
	end, list = function(name)
		return if name == "Compass" then sent else nil
	end, me = function()
		return { aboard = false }
	end })
	here.stand("src/common/client/Keys.luau", {})
	local Ui = here.load(lobby .. "Ui.luau")
	Ui.calm = function()
		return calm
	end
	local me = here.join(1, "Me", V.new(0, 3, 100))
	here.make("Folder", "PlayerGui", me)
	here.players.LocalPlayer = me
	here.join(2, "Ben", V.new(0, 3, 0)):SetAttribute("Seat", 2)
	here.join(3, "Zoe", V.new(0, 3, 0)):SetAttribute("Seat", 3)
	local root = me.Character:FindFirstChild("HumanoidRootPart")
	me.Character.PrimaryPart = root
	me.Character:PivotTo(CF.new(0, 3, 100))
	local capsule = here.make("Model", "Capsule", here.workspace)
	local floor = here.make("Part", "Floor", here.make("Folder", "Room", capsule))
	floor.CFrame = CF.new(0, 0, 0)
	local camera = { CFrame = CF.lookAt(V.new(0, 3, 100), V.new(0, 3, 0)), CameraType = "Custom" }
	here.workspace.CurrentCamera = camera
	local render: any = here.services.RunService.PreRender
	local gui = here.make("ScreenGui", "RunHud", me:FindFirstChild("PlayerGui"))
	local Compass = here.load(client .. "Controllers/CompassController.luau")
	Compass.Attach(gui)
	local function draw()
		render:Fire(1 / 60)
		check(`no errors: {here.errors[1]}`, #here.errors == 0)
	end
	local board = gui:FindFirstChild("Compass")
	board.AbsoluteSize = V.new(480, 34)
	local function find(name: string): any
		for _, item in board:GetDescendants() do
			if item.Name == name and item.Parent then
				return item
			end
		end
		return nil
	end
	local function side(name: string): string
		local one = find(name)
		return if one:FindFirstChild("Before").Visible then "left" elseif one:FindFirstChild("After").Visible then "right" else ""
	end
	local function apart()
		local all: { { number } } = {}
		for _, item in find("Home").Parent:GetChildren() do
			if item.ZIndex == 5 then
				table.insert(all, { item.Position.X.Offset - item.Size.X.Offset / 2, item.Position.X.Offset + item.Size.X.Offset / 2 })
			end
		end
		table.sort(all, function(a, b)
			return a[1] < b[1]
		end)
		for i, one in all do
			check("all on the strip", one[1] >= -1 and one[2] <= 463)
			check("none covers another", i == 1 or one[1] >= all[i - 1][2] - 1.01)
		end
	end
	draw()
	check("nobody has one for free", not board.Visible)
	me:SetAttribute("PerkCompass", 1)
	draw()
	check("it shows", board.Visible and find("Home") and math.abs(find("Home").Position.X.Offset - 231) < 1)
	check("its distance", find("Home"):FindFirstChildWhichIsA("TextLabel").Text == "100 m")
	check("only the capsule", not find("Task") and not find("Zone").Visible)
	camera.CFrame = CF.lookAt(V.new(0, 3, 100), V.new(0, 3, 200))
	draw()
	check("behind waits at an end", side("Home") ~= "")
	camera.CFrame = CF.lookAt(V.new(0, 3, 100), V.new(-100, 3, 100)) -- east, so home in the south is on the right
	draw()
	check("on the right hand", side("Home") == "right")
	camera.CFrame = CF.lookAt(V.new(0, 3, 100), V.new(100, 3, 100))
	draw()
	check("on the left hand", side("Home") == "left")
	me:SetAttribute("PerkCompass", 3)
	me:SetAttribute("CompassZone", "270,40,1")
	draw()
	check("a wide zone", find("Zone").Visible and find("Zone").Size.X.Offset > 200)
	me:SetAttribute("CompassZone", "90,40,0")
	draw()
	check("out of view it waits", side("ZoneEnd") ~= "" and not find("Zone").Visible)
	sent = { task = { x = 100, y = 30, z = 100, sure = true }, crew = { { id = 1, x = 0, y = 3, z = 100 }, { id = 2, x = 10, y = 3, z = 90 }, { id = 3, x = 20, y = 3, z = 0, d = true } }, pings = { { x = 5, y = 3, z = 5, e = 1e12 }, { x = 5, y = 3, z = 5, e = -1 } } }
	draw()
	check("the task", find("Task") and find("Task"):FindFirstChildWhichIsA("TextLabel").Text == "100 m" and find("Task"):FindFirstChild("Down").Visible)
	check("no side job yet", not find("Job"))
	for rank, want in { "Home Mate3", "Home Mate2 Mate3 Ping1", "Home Mate2 Mate3 Ping1 Task" } do
		me:SetAttribute("PerkCompass", rank)
		draw()
		for _, name in { "Home", "Mate2", "Mate3", "Ping1", "Task" } do
			check(`compass {rank}: {name}`, (find(name) ~= nil) == (string.find(want, name) ~= nil))
		end
	end
	me:SetAttribute("PerkCompass", 4)
	me:SetAttribute("CompassJob", "40,3,100")
	draw()
	check("the nearest side job", find("Job") and find("Job"):FindFirstChildWhichIsA("TextLabel").Text == "40 m")
	apart()
	me:SetAttribute("CompassJob", nil)
	draw()
	check("and gone when it is done", not find("Job"))
	check("the zone is over", not find("Zone").Visible)
	check("not myself", not find("Mate1") and find("Mate2") and find("Mate3"))
	check("only what is still pointed at", find("Ping1") and not find("Ping2"))
	for angle = 0, 360, 7 do
		camera.CFrame = CF.new(0, 3, 100) * CF.Angles(0, math.rad(angle), 0)
		draw()
		apart()
	end
	sent = { task = { x = 100, y = 3, z = 100, sure = false } }
	draw()
	check("last seen there", string.find(find("Task"):FindFirstChildWhichIsA("TextLabel").Text, "?", 1, true))
	check("who left is gone", not find("Mate2") and not find("Ping1"))
	check("it takes room", Compass.Takes() > 34 and Compass.Takes() < 48)
	for name, value in { Watching = 2, Sheltered = true, SetCompass = false } :: { [string]: any } do
		me:SetAttribute(name, value)
		draw()
		check(`hidden: {name}`, not board.Visible and Compass.Takes() == 0)
		me:SetAttribute(name, nil)
		draw()
		check(`and back: {name}`, board.Visible)
	end
	for _ = 1, 3 do
		phase = "Vote"
		sent = {}
		draw()
		check("only on the job", not board.Visible)
		phase = "Contract"
		me:SetAttribute("CompassZone", nil)
		draw()
		check("the next one starts blank", board.Visible and not find("Task") and not find("Zone").Visible)
	end
	me.Character = nil
	draw()
	check("no body, no strip", not board.Visible)
	return `{checks} checks, {#failed} failed {table.concat(failed, ", ")}`
end
