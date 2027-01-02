--!strict
-- The screens of items and abilities on the pretend client: keys, aim, slots, the own body in the air, every named moment, and the pages of
-- the inventory. It shows that they run and ask for the right things, not how they look.
return function(theatre: any, Shop: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local client = "src/run/client/"
	local V, CF = here.Vector3, here.CFrame
	local none = function() end
	local function class(name: string): (...any) -> any
		return function()
			local item = here.make(name, name)
			item.Size = { X = { Offset = 50 }, Y = { Offset = 50 } }
			return item
		end
	end
	local calm, sounds, asked, hands = false, {} :: { string }, {} :: { any }, 0
	local speeds: { [number]: number } = {}
	local thrown, calmFlash = 0, false
	local arms: any = nil
	local meta: any = getmetatable(here.workspace) -- particles know how to be thrown in here
	local index = meta.__index
	meta.__index = function(item: any, name: string): any
		if name == "Emit" then
			return function(_, count: number)
				thrown += count
			end
		end
		return index(item, name)
	end
	here.stand("src/lobby/client/Obey.luau", { look = function()
		return { particles = 1 }
	end })
	here.stand("src/common/shared/Settings.luau", { of = function(_, name)
		return name == "NoFlash" and calmFlash
	end })
	here.stand(client .. "Sfx.luau", { at = function(_, file, _, _, speed)
		table.insert(sounds, file)
		speeds[#sounds] = speed or 1
	end, play = none })
	here.stand(client .. "Props.luau", { plain = function(size, color)
		local part = here.make("Part", "Plain", here.workspace)
		part.Size, part.Color, part.CFrame = size, color, CF.new()
		return part
	end, puffs = none, burst = none })
	here.stand("src/lobby/client/Ui.luau", { calm = function()
		return calm
	end })
	local white = { Lerp = function(a)
		return a
	end }
	here.stand("src/lobby/client/Kit.luau", { MINT = "mint", YELLOW = "yellow", IVORY = white, gui = class("ScreenGui"), text = function(parent)
		local words = class("TextLabel")()
		words.Parent = parent
		return words
	end })
	here.stand(client .. "Hardware.luau", { INK = white })
	local function plate(parent: any): any
		local all = class("Frame")()
		all.Parent = parent
		local face = class("Frame")()
		face.Parent = all
		return face
	end
	here.stand(client .. "Sticker.luau", { plate = plate, key = function(parent)
		local words = class("TextLabel")()
		words.Parent = plate(parent)
		return words
	end })
	local Hands: any = { Jab = function()
		hands += 1
	end, Home = function(place)
		arms = place
	end }
	here.stand(client .. "Controllers/HandsController.luau", Hands)
	local slots: { [string]: any } = {}
	for _, name in { "Item1", "Item2", "Skill1", "Skill2" } do
		slots[name] = class("Frame")()
	end
	here.stand(client .. "Controllers/HudController.luau", { Gear = function(name)
		return slots[name]
	end })
	local phase = "Contract"
	here.stand(client .. "State.luau", { get = function(name)
		return if name == "Phase" then phase elseif name == "Door" then V.new(0, 0, 0) else nil
	end, ask = function(...)
		table.insert(asked, { ... })
	end })
	local actions: { [string]: any } = {}
	here.stand("src/common/client/Keys.luau", { attach = function(action, key)
		actions[tostring(key)] = action
	end, name = function(id)
		return id
	end })
	local state = here.make("Configuration", "RunState", here.replicated)
	local remote = here.make("RemoteEvent", "Gear", state)
	local frames = {} :: { () -> () }
	local lift: any
	here.services.RunService.BindToRenderStep = function(_, name, at, act)
		table.insert(frames, act)
		lift = if name == "GearLift" then { at = at, act = act } else lift
	end
	here.services.Debris = { AddItem = none }
	local ground = here.make("Part", "Ground")
	ground.Transparency = 0
	here.ray = function(from: any, way: any): any
		if way.Y >= 0 or from.Y + way.Y > 0 then
			return nil
		end
		return { Position = from + way * (from.Y / -way.Y), Normal = V.new(0, 1, 0), Instance = ground }
	end
	local me, ben = here.join(1, "me", V.new(0, 3, 60)), here.join(2, "Ben", V.new(0, 3, 70))
	here.make("PlayerGui", "PlayerGui", me)
	here.players.LocalPlayer = me
	for _, player in { me, ben } do
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = V.new(0, 0, 0), V.new(0, 0, 0)
		local hand = here.make("Part", "RightHand", player.Character)
		hand.CFrame = CF.new(0, 3, 60)
	end
	local camera: any = { CFrame = CF.lookAt(V.new(0, 5, 60), V.new(0, 0, 85)), FieldOfView = 70, FindFirstChild = none }
	here.workspace.CurrentCamera, here.workspace.Gravity = camera, 196.2
	for slot, id in { Item1 = "BubbleWrap", Item2 = "GrapplingStapler", Skill1 = "Overtime", Skill2 = "Stamp" } do
		me:SetAttribute(slot, id)
	end
	me:SetAttribute("ItemLeft1", 2)
	me:SetAttribute("ItemLeft2", 5)
	local Controller = here.load(client .. "Controllers/GearController.luau")
	local Show = here.load(client .. "GearShow.luau")
	local started = pcall(here.begin, Controller.Start)
	check("it starts", started)
	here.run(0.3)
	local function frame()
		for _, act in frames do
			act()
		end
	end
	local function key(name: string): any
		return actions["Key" .. name]
	end

	key("Skill1").Pressed:Fire()
	check("overtime goes off with the press", #asked == 1 and asked[1][1] == "Gear" and asked[1][2] == "Skill1" and hands == 1)
	key("Skill1").Released:Fire()
	key("Skill1").Pressed:Fire()
	check("a second press asks nothing while the first has no answer", #asked == 1)
	key("Skill2").Pressed:Fire()
	frame()
	check("the stamp aims first", #asked == 1)
	key("Skill2").Released:Fire()
	check("and is used when the key is let go", #asked == 2 and asked[2][2] == "Skill2" and math.abs(asked[2][3]) <= math.pi and asked[2][4] < 0)
	for _, slot in { "Item1", "Item2" } do
		key(slot).Pressed:Fire()
		frame()
		key(slot).Released:Fire()
	end
	check("both items ask", #asked == 4)
	me:SetAttribute("ReadySkill1", here.workspace:GetServerTimeNow() + 30)
	here.run(1)
	key("Skill1").Pressed:Fire()
	check("nothing is asked while it waits", #asked == 4)
	phase = "Vote"
	me:SetAttribute("ReadySkill1", nil)
	key("Skill1").Pressed:Fire()
	check("nor outside a contract", #asked == 4)
	phase = "Contract"
	key("Skill2").Pressed:Fire()
	me.Character:FindFirstChild("Humanoid").Health = 0
	frame()
	key("Skill2").Released:Fire()
	check("going down ends the aim", #asked == 4)
	me.Character:FindFirstChild("Humanoid").Health = 100

	-- Every moment, with all effects and with fewer
	local now = function(): number
		return here.workspace:GetServerTimeNow()
	end
	local function film(seconds: number) -- the same with everything that is drawn
		for _ = 1, math.ceil(seconds * 30) do
			here.run(1 / 30)
			here.services.RunService.PreRender:Fire(1 / 30)
		end
	end
	local function folders(): { any }
		local list = {}
		for _, item in here.workspace:GetChildren() do
			if item.Name == "GearFx" then
				table.insert(list, item)
			end
		end
		return list
	end
	local home = me:FindFirstChild("PlayerGui")
	for _, less in { false, true } do
		calm = less
		for kind, moments in Show.List do
			for what in moments do
				remote.OnClientEvent:Fire({ kind = kind, what = what, by = 2, who = 2, at = V.new(0, 0, 70), when = now() + 0.5, level = 1, from = now(), stops = now() + 0.6, hook = V.new(0, 8, 90), to = V.new(0, 0, 62), radius = 7, high = 30, face = V.new(0, 0, -1), long = 60, wide = 14, full = 60, way = V.new(0, 0, -1), far = 20, flies = 0.6, lies = 2 })
				film(1.2)
			end
		end
		film(8)
		check("nothing is left over", #folders() == 0 and #home:GetChildren() == 0)
	end
	check(`every moment is heard, {#sounds}`, #sounds > 40)
	check("and throws something", thrown > 100)
	check("no effect broke: " .. tostring(here.warned[1]), #here.warned == 0)

	-- Overtime: both jumps surge, the second one higher, and it ends with a flame that is blown out
	calm = false
	local first = #sounds
	ben:SetAttribute("PantUntil", now() + 8.5)
	ben:SetAttribute("OverUntil", now() + 6.5)
	ben:SetAttribute("OverFrom", now() + 0.5)
	film(10)
	local surges: { number }, snuffs, torn = {}, 0, false
	for i = first + 1, #sounds do
		if sounds[i] == "OtSurge" then
			table.insert(surges, speeds[i])
		end
		snuffs += if sounds[i] == "OtSnuff" then 1 else 0
		torn = torn or sounds[i] == "OtRip"
	end
	check(`overtime surges twice, the second time higher, {#surges}`, #surges == 2 and surges[2] > surges[1])
	check(`and is blown out, {snuffs}`, snuffs >= 1 and not torn)
	for _, name in { "OverFrom", "OverUntil", "PantUntil" } do
		ben:SetAttribute(name, nil)
	end
	check("nothing of it stays", #folders() == 0)

	-- The stamp: its clock, its end, and what it gives back
	local function stamp(when: number, more: { [string]: any }?)
		local event: any = { kind = "Stamp", what = "Cast", by = 1, at = V.new(0, 0, 80), when = when, from = when - 0.9, level = 1, radius = 7, high = 30 }
		for name, value in more or {} do
			event[name] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	stamp(now() + 0.9)
	film(0.5)
	check("one use, one folder", #folders() == 1)
	local function count(class: string): number
		local all = 0
		for _, item in if folders()[1] then folders()[1]:GetDescendants() else {} do
			all += if item:IsA(class) then 1 else 0
		end
		return all
	end
	check("as many parts as planned, and the model", count("Part") + count("WedgePart") <= 14 + 5 and count("Beam") == 4 and count("PointLight") == 1)
	local before = #sounds
	local heard = false
	for _ = 1, 24 do
		film(1 / 30)
		heard = heard or home:FindFirstChild("GearInk") ~= nil
	end
	check("the hit is heard and has its inked frame", #sounds > before and heard)
	film(0.3)
	check("which is gone at once", home:FindFirstChild("GearInk") == nil)
	check("and the view is as wide as before", camera.FieldOfView == 70)
	remote.OnClientEvent:Fire({ kind = "Stamp", what = "Off", by = 1, at = V.new(0, 0, 80), when = now(), level = 1 })
	check("leaving takes all of it away", #folders() == 0)
	calmFlash = true
	film(1)
	stamp(now() + 0.1)
	film(0.14)
	local ink = home:FindFirstChild("GearInk")
	check("with fewer flashes there is only a soft edge", ink ~= nil and ink:GetChildren()[1].ImageTransparency > 0.3)
	calmFlash = false
	film(1)
	before = #sounds
	stamp(now() - 2)
	film(0.1)
	check("who hears of it late starts in the middle", #folders() == 1 and #sounds == before)
	state:SetAttribute("Phase", "Vote")
	film(0.1)
	check("the end of the contract takes it away", #folders() == 0)
	state:SetAttribute("Phase", nil)

	-- What hangs on attributes, for somebody who has just come
	before = #sounds
	ben:SetAttribute("OverFrom", now() - 3)
	ben:SetAttribute("OverUntil", now() + 3)
	ben:SetAttribute("PantUntil", now() + 7)
	film(0.5)
	local locks = count("Beam")
	check("a run that goes on already is seen, with a whole mane", #folders() == 1 and locks > 60)
	film(2)
	check("and makes nothing new while it lasts", #folders() == 1 and count("Beam") == locks)
	for _, name in { "OverFrom", "OverUntil", "PantUntil" } do
		ben:SetAttribute(name, nil)
	end
	film(0.3)
	check("and ends with the attributes", #folders() == 0)
	local set = here.make("Folder", "GearPieces", here.replicated)
	here.make("MeshPart", "GearWrapWorn", set).Size = V.new(5.4, 4.6, 4.2)
	ben:SetAttribute("Wrapped", 2)
	film(0.5)
	check("so is a wrap, with the finished model when it is there", #folders() == 1 and folders()[1]:FindFirstChild("GearWrapWorn") ~= nil)
	remote.OnClientEvent:Fire({ kind = "BubbleWrap", what = "Pop", by = 2, who = 2, at = V.new(0, 3, 70), when = now(), level = 2, push = V.new(0, 26, 30), left = 1 })
	film(2)
	check("with a hit left it stays on", #folders() == 1)
	ben:SetAttribute("Wrapped", nil)
	film(1.5)
	check("and goes with the last one", #folders() == 0)
	local map = here.make("Folder", "ContractMap", here.workspace)
	local giant = here.make("Part", "Giant", map)
	giant.CFrame = CF.new(0, 0, 90)
	giant:SetAttribute("FootL", V.new(-5, 0, 90))
	giant:SetAttribute("FootR", V.new(5, 0, 90))
	giant:SetAttribute("Flinch", now() + 1)
	local GearFx = here.load(client .. "GearFx.luau")
	before = thrown
	film(0.3)
	local _, lean = GearFx.stagger(giant)
	check("a giant stumbles and raises dust", lean >= 0 and thrown > before)
	film(2.5)
	_, lean = GearFx.stagger(giant)
	check("and finds its feet", lean == 0 and #folders() == 0)
	map:Destroy()
	-- The glue: its puddle hangs on a part in the world, so it is there for whoever comes later, and goes with it
	local world = here.make("Folder", "GearWorld", here.workspace)
	local function pour(seconds: number): any
		local part = here.make("Part", "Glue", world)
		part.Position = V.new(0, 0, 75)
		part.CFrame = CF.new(0, 0, 75)
		for name, value in { Lands = now() - 3, Until = now() + seconds, Radius = 4.5, By = 2, Normal = V.new(0, 1, 0) } :: { [string]: any } do
			part:SetAttribute(name, value)
		end
		return part
	end
	local glue = pour(20)
	film(0.5)
	check("a puddle that lies there already is seen, without a splash", #folders() == 1 and count("Beam") == 0)
	local puddled = count("Part") + count("WedgePart")
	check(`and has no more parts than planned, {puddled}`, puddled <= 20) -- a plain puddle counts twice, with the models there are 17
	local mob = here.make("Model", "Mob", here.workspace)
	local trunk = here.make("Part", "Root", mob)
	trunk.Size, trunk.CFrame, mob.PrimaryPart = V.new(4, 9, 5), CF.new(0, 4.5, 75), trunk
	remote.OnClientEvent:Fire({ kind = "GlueBottle", what = "Hold", by = 2, body = mob, at = V.new(0, 0, 75), when = now(), stops = now() + 2, level = 1, radius = 4.5 })
	local tugged, snaps, last, heard = false, 0, -9, #sounds
	for i = 1, 60 do
		film(1 / 30)
		tugged = tugged or GearFx.Tugs[mob] ~= nil
		for k = heard + 1, #sounds do
			if sounds[k] == "GlSnap" and i - last > 2 then
				snaps, last = snaps + 1, i
			end
		end
		heard = #sounds
	end
	check("a monster in it pulls", tugged and #folders() == 2)
	check(`and its strings tear one after the other, {snaps}`, snaps >= 3)
	mob:Destroy()
	film(0.2)
	check("and its strings go when it is gone", #folders() == 1 and GearFx.Tugs[mob] == nil)
	ben:SetAttribute("Stuck", now() + 4)
	before = #sounds
	remote.OnClientEvent:Fire({ kind = "GlueBottle", what = "Hold", by = 2, who = 2, at = V.new(0, 0, 75), when = now(), stops = now() + 4, level = 1, radius = 4.5 })
	film(1)
	ben:SetAttribute("Stuck", nil)
	film(0.3)
	check("somebody who is pulled out is free at once", sounds[#sounds] == "GlSnap")
	film(7)
	glue:Destroy()
	film(0.3)
	check("a puddle that is taken away is gone", #folders() == 0)
	pour(1.5)
	film(2.4)
	check("one that dries ends by itself", #folders() == 0)
	-- The fan: the same, and what it does to a body is taken back
	local function fan(ago: number, seconds: number): any
		local part = here.make("Part", "Fan", world)
		part.CFrame = CF.lookAlong(V.new(0, 0, 70), V.new(0, 0, 1))
		for name, value in { From = now() - ago - 0.6, Begins = now() - ago, Until = now() + seconds, Long = 24, Wide = 20, Push = 13, By = 2 } :: { [string]: any } do
			part:SetAttribute(name, value)
		end
		return part
	end
	local blows = fan(3, 20)
	before = #sounds
	film(0.5)
	check("a fan that blows already is seen, without its gust", #folders() == 1 and count("Beam") > 3 and table.find(sounds, "DfGust", before + 1) == nil)
	check(`it has no more parts than planned, {count("Part") + count("MeshPart")}`, count("Part") + count("MeshPart") <= 18 and count("PointLight") == 0)
	local light_ = here.make("Model", "Mob", here.workspace)
	local middle = here.make("Part", "Root", light_)
	middle.Size, middle.CFrame, light_.PrimaryPart = V.new(3, 4, 3), CF.new(0, 2, 80), middle
	remote.OnClientEvent:Fire({ kind = "DeskFan", what = "Push", by = 2, body = light_, at = V.new(0, 0, 80), when = now(), face = V.new(0, 0, 1), much = 0.8, level = 1 })
	film(0.3)
	check("a monster leans in the wind", GearFx.Tugs[light_] ~= nil)
	film(2)
	check("and stands up when it is out of it", GearFx.Tugs[light_] == nil and #folders() == 1)
	light_:Destroy()
	blows:Destroy()
	remote.OnClientEvent:Fire({ kind = "DeskFan", what = "Over", by = 2, at = V.new(0, 0, 70), when = now(), face = V.new(0, 0, 1), way = V.new(1, 0, 0), level = 1 })
	film(0.6)
	check("one that is kicked over lies there for a moment", #folders() == 1 and table.find(sounds, "DfCrash", before + 1) ~= nil)
	film(3)
	check("and is gone", #folders() == 0)
	blows = fan(3, 20)
	film(0.3)
	blows:Destroy()
	film(0.5)
	check("one that is taken away goes at once", #folders() == 0)
	blows = fan(3, 0.5)
	film(0.5)
	blows:Destroy()
	film(1)
	check("one whose time is over dies slowly", #folders() == 1)
	film(3)
	check("and goes", #folders() == 0)
	-- The swap: nobody is torn before the server says so, and every body comes back
	local torn = ben.Character:FindFirstChild("RightHand")
	local mob = here.make("Model", "Mob", here.workspace)
	local trunk = here.make("Part", "Root", mob)
	trunk.Size, trunk.CFrame, mob.PrimaryPart = V.new(3, 4, 3), CF.new(0, 2, 84), trunk
	local function swap(what: string, body: any?)
		remote.OnClientEvent:Fire({ kind = "SwapShift", what = what, by = 2, at = V.new(0, 0, 70), to = V.new(0, 0, 84), when = now() + (if what == "Cast" then 0.45 else 0), from = now(), who = if body then nil else 1, body = body, level = 1 })
	end
	before = #sounds
	swap("Cast", mob)
	film(0.4)
	check("both are marked and turn to ink", GearFx.Shown[mob] ~= nil and GearFx.Shown[mob].hide == false and count("Highlight") == 1 and table.find(sounds, "SwInk", before + 1) ~= nil)
	swap("Off", mob)
	film(0.3)
	check("when it does not happen, both are themselves at once", GearFx.Shown[mob] == nil and #folders() == 0 and table.find(sounds, "SwTear", before + 1) == nil)
	swap("Cast", mob)
	film(3)
	check("a word that never comes leaves nothing behind", GearFx.Shown[mob] == nil and #folders() == 0)
	swap("Cast", mob)
	film(0.5)
	swap("Swap", mob)
	film(0.06)
	check("while they travel nobody is to be seen", GearFx.Shown[mob] ~= nil and GearFx.Shown[mob].hide and torn.LocalTransparencyModifier == 1)
	check(`two ropes and two outlines, {count("Part") + count("MeshPart")} parts`, count("Part") + count("MeshPart") <= 14 and count("Beam") <= 8 and count("PointLight") <= 2)
	film(0.7)
	check("then both are back", torn.LocalTransparencyModifier == 0 and (GearFx.Shown[mob] == nil or not GearFx.Shown[mob].hide))
	film(2)
	check("and nothing stays", GearFx.Shown[mob] == nil and GearFx.Tugs[mob] == nil and #folders() == 0)
	swap("Cast", mob)
	film(0.5)
	swap("Swap", mob)
	film(0.05)
	mob:Destroy()
	film(3)
	check("a monster that is taken away halfway does no harm", #folders() == 0 and torn.LocalTransparencyModifier == 0)
	swap("Cast")
	film(0.5)
	swap("Swap")
	film(0.05)
	check("the own view is covered while it jumps", me.PlayerGui:FindFirstChild("GearSwap") ~= nil)
	film(3)
	check("and free again", me.PlayerGui:FindFirstChild("GearSwap") == nil and #folders() == 0)
	calm = true
	before = #sounds
	local flew = thrown
	swap("Cast")
	film(0.5)
	swap("Swap")
	film(0.06)
	check("with reduced effects there is no rope and no confetti", count("Beam") == 0 and count("PointLight") == 0 and thrown == flew)
	film(3)
	check("and it ends as well", #folders() == 0 and table.find(sounds, "SwPop", before + 1) ~= nil)
	calm = false
	-- The rubber boss: he stands there for whoever comes later, and he only bursts when the server says so
	before = #sounds
	local world = here.workspace:FindFirstChild("GearWorld") or here.make("Folder", "GearWorld", here.workspace)
	local spot, shouter = V.new(0, 0, 40), nil :: any
	local function rubber(seconds: number): any
		local part = here.make("Part", "Boss", world)
		part.CFrame = CF.new(spot)
		for key, value in { From = now() - 1, Begins = now() - 0.05, Until = now() + seconds, High = 15, By = 2, Level = 1 } do
			part:SetAttribute(key, value)
		end
		return part
	end
	local function boss(what: string, more: { [string]: any }?)
		local event: any = { kind = "InflatableBoss", what = what, by = 2, at = spot, when = now(), from = now(), stops = now() + 8, high = 15, wide = 16, level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	boss("Cast", { when = now() + 0.95 })
	film(0.5)
	check("the boss fills up", #folders() == 1 and table.find(sounds, "BoFill", before + 1) ~= nil)
	boss("Off")
	film(0.2)
	check("one that is stopped while he is still flat is gone at once", #folders() == 0)
	local stands = rubber(1)
	film(0.5)
	check("who comes later sees him stand there", #folders() == 1)
	shouter = here.make("Model", "Shouter", here.workspace)
	local chest = here.make("Part", "Root", shouter)
	chest.Size, chest.CFrame, shouter.PrimaryPart = V.new(3, 4, 3), CF.new(9, 2, 40), chest
	boss("Argue", { body = shouter })
	film(0.15)
	check("a monster that argues with him leans over", GearFx.Tugs[shouter] ~= nil)
	film(1.6)
	check("and stands still again", GearFx.Tugs[shouter] == nil)
	check("he holds his breath until the server says that he has burst", table.find(sounds, "BoBang", before + 1) == nil and #folders() == 1)
	stands:Destroy()
	boss("Bang")
	film(0.2)
	local parts, grains = count("Part") + count("MeshPart"), count("Beam")
	check(`he bursts once, {parts} parts`, table.find(sounds, "BoBang", before + 1) ~= nil and parts <= 16 and grains <= 4 and count("PointLight") <= 1)
	film(4)
	check("and nothing of him stays", #folders() == 0)
	boss("Bang")
	film(0.2)
	check("a bang without its beginning is shown, too", #folders() == 1)
	film(4)
	stands = rubber(5)
	film(0.4)
	stands:Destroy()
	film(0.8)
	check("a new contract takes him away without a bang", #folders() == 0)
	calm = true
	flew = thrown
	stands = rubber(0.6)
	film(0.9)
	stands:Destroy()
	boss("Bang", { flat = true })
	film(0.5)
	check("with reduced effects he only sinks down", #folders() == 1 and thrown - flew <= 12)
	film(4)
	check("and is gone as well", #folders() == 0)
	calm = false
	before = #sounds
	-- The letter opener: nobody sees a swing before the server says how far it gets
	local function open(what: string, more: { [string]: any }?)
		local event: any = { kind = "LetterOpener", what = what, by = 2, at = V.new(0, 3, 30), when = now(), from = now(), face = V.new(0, 0, 1), long = 40, wide = 12, flies = 0.5, full = 40, level = 1, cuts = { { at = V.new(0, 3, 44), far = 14, wall = true }, { at = V.new(0, 3, 55), far = 25, wall = false } } }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	open("Cast", { when = now() + 0.35 })
	film(0.3)
	check("the blade is drawn", table.find(sounds, "LoDraw", before + 1) ~= nil and table.find(sounds, "LoSwing", before + 1) == nil)
	open("Off")
	film(0.1)
	check("whoever goes down before it does not swing", #folders() == 0)
	open("Cast", { when = now() + 0.35 })
	film(3)
	check("a word that never comes leaves nothing behind here either", #folders() == 0 and table.find(sounds, "LoSwing", before + 1) == nil)
	open("Cast", { when = now() + 0.35 })
	film(0.4)
	open("Swing")
	film(0.3)
	parts = count("Part") + count("MeshPart")
	check(`it flies, {parts} parts and {count("Beam")} beams`, table.find(sounds, "LoSwing", before + 1) ~= nil and table.find(sounds, "LoSlide", before + 1) == nil and parts <= 30 and count("Beam") <= 4 and count("PointLight") <= 1)
	open("Blow", { body = shouter })
	film(0.3)
	check("its wind lifts a monster", GearFx.Tugs[shouter] ~= nil)
	film(0.5)
	check("only after the click of the sheath the wall slides", (table.find(sounds, "LoClick", before + 1) or 1e9) < (table.find(sounds, "LoSlide", before + 1) or 0))
	film(3)
	check("the monster stands on its feet again and nothing stays", GearFx.Tugs[shouter] == nil and #folders() == 0)
	open("Blow", { body = shouter })
	film(0.1)
	shouter:Destroy()
	film(2)
	check("a monster that is taken away in the air does no harm", #folders() == 0)
	calm = true
	flew = thrown
	open("Swing")
	film(0.3)
	check("with reduced effects it flies without paper and dust", #folders() == 1 and thrown == flew)
	film(4)
	check("and is over", #folders() == 0)
	calm = false
	-- The emergency slide: for whoever comes later, for riders and for those who slip on it
	before = #sounds
	local top, foot = V.new(0, 12, 30), V.new(0, 0, 54)
	local function rubber2(seconds: number): any
		local part = here.make("Part", "Slide", world)
		part.CFrame = CF.lookAt(top, foot)
		for key, value in { From = now() - 1, Begins = now() - 0.05, Until = now() + seconds, Long = (foot - top).Magnitude, Fast = 36, By = 2, Level = 1 } do
			part:SetAttribute(key, value)
		end
		return part
	end
	local function slide(what: string, more: { [string]: any }?)
		local event: any = { kind = "EmergencySlide", what = what, by = 2, at = top, to = foot, when = now(), from = now(), stops = now() + 8, level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	slide("Cast", { when = now() + 0.8 })
	film(0.5)
	check("the slide unrolls", #folders() == 1 and table.find(sounds, "SdUnroll", before + 1) ~= nil and table.find(sounds, "SdHit", before + 1) == nil)
	slide("Off", { flat = true })
	film(0.1)
	check("one that never held anybody is gone at once", #folders() == 0)
	local lane = rubber2(3)
	film(0.5)
	parts = count("Part") + count("MeshPart")
	check(`who comes later sees it lie there, {parts} parts`, #folders() == 1 and parts <= 26 and count("Beam") <= 3 and count("PointLight") <= 1)
	local own = me.Character:FindFirstChild("HumanoidRootPart")
	local stood = own.CFrame
	me.Character:FindFirstChild("Humanoid").MoveDirection = V.new(0, 0, 0)
	own.CFrame, own.AssemblyLinearVelocity = CF.new(top:Lerp(foot, 0.3) + V.new(0, 3.45, 0)), V.new(0, 0, 0)
	here.services.RunService.Heartbeat:Fire(0.1)
	local speed = own.AssemblyLinearVelocity
	check(`whoever stands on it slides down, {speed.Y}`, speed.Y < -3 and speed.Z > 6 and me:GetAttribute("Riding") == true)
	own.CFrame, own.AssemblyLinearVelocity = CF.new(40, 3, 40), V.new(0, 0, 0)
	here.services.RunService.Heartbeat:Fire(0.1)
	check("beside it nobody slides", own.AssemblyLinearVelocity.Magnitude < 1 and me:GetAttribute("Riding") == nil)
	own.CFrame = stood
	shouter = here.make("Model", "Slipper", here.workspace)
	chest = here.make("Part", "Root", shouter)
	chest.Size, chest.CFrame, shouter.PrimaryPart = V.new(3, 4, 3), CF.new(0, 8, 40), chest
	slide("Slip", { body = shouter })
	film(0.4)
	check("a monster slips on it", GearFx.Tugs[shouter] ~= nil and table.find(sounds, "SdSlip", before + 1) ~= nil)
	film(2)
	check("and gets up again", GearFx.Tugs[shouter] == nil)
	lane:Destroy()
	slide("Off")
	film(0.3)
	check("it rolls itself up", #folders() == 1 and table.find(sounds, "SdWind", before + 1) ~= nil)
	film(2)
	check("says thank you and is gone", #folders() == 0 and table.find(sounds, "SdBurp", before + 1) ~= nil)
	lane = rubber2(5)
	film(0.4)
	lane:Destroy()
	film(0.8)
	check("a new contract takes it away", #folders() == 0)
	calm = true
	flew = thrown
	slide("Cast", { when = now() + 0.8 })
	film(1.2)
	check("with reduced effects it only grows", #folders() == 1 and thrown == flew)
	slide("Off", { flat = true })
	film(3)
	check("and goes", #folders() == 0)
	calm = false
	-- The lunch break: the watch, the stop, who is caught, and the way back
	before = #sounds
	for _, part in here.workspace:GetDescendants() do -- what the ball looks at, and the pretend parts do not have by themselves
		if part:IsA("BasePart") then
			part.Size, part.Color = part.Size or V.new(2, 2, 2), part.Color or Color3.new(0.8, 0.5, 0.2)
			part.CFrame = part.CFrame or CF.new(0, 0, 0)
		end
	end
	local bench = here.make("Part", "Bench", here.workspace)
	bench.Size, bench.Color, bench.CFrame = V.new(3, 2, 2), Color3.new(0.9, 0.4, 0.1), CF.new(own.Position + V.new(6, 0, 0))
	local post = here.make("Part", "Post", here.workspace)
	post.Size, post.Color, post.CFrame = V.new(3, 2, 2), Color3.new(0.9, 0.4, 0.1), CF.new(own.Position + V.new(60, 0, 0))
	local function lunch(what: string, more: { [string]: any }?)
		local event: any = { kind = "LunchBreak", what = what, by = 1, at = own.Position, when = now(), from = now(), ends = now() + 4, level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	lunch("Cast", { when = now() + 1.5, ends = now() + 5.5 })
	film(0.5)
	check("light runs round whoever stops the time", #folders() == 1 and table.find(sounds, "LbWind", before + 1) ~= nil and table.find(sounds, "LbGong", before + 1) == nil)
	lunch("Off")
	film(0.1)
	check("a break that never began is gone at once", #folders() == 0)
	lunch("Cast", { when = now() + 1.5, ends = now() + 5.5 })
	film(1)
	local map = here.workspace:FindFirstChild("ContractMap") or here.make("Folder", "ContractMap", here.workspace)
	shouter.Parent = map
	shouter:SetAttribute("LunchBy", 1)
	ben:SetAttribute("LunchBy", 1)
	film(0.8)
	parts = count("Part") + count("MeshPart")
	check(`time stands still, {parts} parts`, table.find(sounds, "LbGong", before + 1) ~= nil and GearFx.Shown[shouter] ~= nil and parts <= 75 and count("PointLight") <= 2)
	local orange = Color3.new(0.9, 0.4, 0.1)
	check("what is near turns blue, what is outside the ball does not", bench.Color.B > bench.Color.R and post.Color == orange)
	film(4)
	check("and gets its own colour back", bench.Color == orange and post.Color == orange)
	check("colours and monsters come back", GearFx.Shown[shouter] == nil and table.find(sounds, "LbBurst", before + 1) ~= nil and table.find(sounds, "LbMunch", before + 1) ~= nil)
	film(1.5)
	check("nothing of it stays", #folders() == 0 and arms == nil)
	lunch("Cast", { when = now() + 0.1, ends = now() + 6 })
	film(1)
	lunch("Off")
	film(0.1)
	check("one that is cut short lets go at once", GearFx.Shown[shouter] == nil)
	film(1.5)
	check("and is put away", #folders() == 0)
	shouter:SetAttribute("LunchBy", nil)
	shouter.Parent = here.workspace
	ben:SetAttribute("LunchBy", nil)
	-- Personal space and firm handshake: as many parts as planned, who flies, your own hands, and nothing stays
	local function blow(kind: string, what: string, more: { [string]: any }?)
		local event: any = { kind = kind, what = what, by = 1, at = own.Position, when = now(), from = now(), level = 1, radius = 26, face = V.new(0, 0, -1), long = 60, wide = 14, full = 60 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	for kind, most in { PersonalSpace = 48, FirmHandshake = 100 } do
		blow(kind, "Cast", { when = now() + 0.95 })
		film(0.6)
		check(kind .. " shows your own hands", Hands.Sign ~= nil and Hands.Sign() ~= nil)
		film(0.5)
		if kind == "FirmHandshake" then
			blow(kind, "Punch", { long = 40 })
		end
		film(0.4)
		parts = count("Part") + count("MeshPart") + count("WedgePart")
		check(`{kind} has {parts} parts`, #folders() == 1 and parts <= most and count("PointLight") == 1)
		film(6.6)
		check(kind .. " leaves nothing", #folders() == 0 and Hands.Sign == nil)
		blow(kind, "Cast", { when = now() + 0.95 })
		film(0.5)
		blow(kind, "Off")
		film(0.1)
		check(kind .. " can be cut short", #folders() == 0 and Hands.Sign == nil)
	end
	blow("PersonalSpace", "Fly", { body = shouter, way = V.new(0, 0, -1), far = 20, heavy = false, flies = 0.6, lies = 2 })
	film(0.3)
	check("whoever is thrown turns over in the air", GearFx.Tugs[shouter] ~= nil and GearFx.Tugs[shouter].Position.Y > 1)
	film(1.4)
	check("and is let go", GearFx.Tugs[shouter] == nil and #folders() == 0)
	-- Going up: the lift grows out of the floor, takes along whoever stands on it, and nothing stays
	do
		before = #sounds
		local at = own.Position - V.new(0, own.Position.Y, 0)
		local function called(comes: number, stays: number): any
			local part = here.make("Part", "Lift", world)
			part.CFrame = CF.new(at)
			for key, value in { From = now() + comes - 0.7, Begins = now() + comes, Until = now() + comes + stays, High = 16, Size = 1, By = 1, Level = 1 } do
				part:SetAttribute(key, value)
			end
			return part
		end
		local function word(what: string, more: { [string]: any }?)
			local event: any = { kind = "GoingUp", what = what, by = 1, at = at, when = now(), level = 1 }
			for key, value in more or {} do
				event[key] = value
			end
			remote.OnClientEvent:Fire(event)
		end
		local human = me.Character:FindFirstChild("Humanoid")
		own.Size = V.new(2, 2, 1)
		human.HipHeight = own.Position.Y - 1
		local function ride(seconds: number)
			for _ = 1, math.ceil(seconds * 20) do
				film(0.05)
				lift.act(0.05)
			end
		end
		check("it lifts you before the camera looks at you", lift.at < here.Enum.RenderPriority.Camera.Value)
		local foot_ = own.Position.Y
		local mark = called(0.7, 3)
		word("Cast", { when = now() + 0.7 })
		ride(0.45)
		check("the floor is knocked at from below", #folders() == 1 and table.find(sounds, "GuBump", before + 1) ~= nil and table.find(sounds, "GuBurst", before + 1) == nil and math.abs(own.Position.Y - foot_) < 0.01)
		ride(0.6)
		parts = count("Part") + count("MeshPart")
		check(`it comes out with {parts} parts`, table.find(sounds, "GuBurst", before + 1) ~= nil and parts <= 62 and count("PointLight") == 1)
		check(`and takes your body along, {own.Position.Y}`, own.Position.Y - foot_ > 6)
		ride(1.2)
		check(`up to the top, {own.Position.Y}`, math.abs(own.Position.Y - foot_ - 16) < 0.5 and table.find(sounds, "GuStop", before + 1) ~= nil)
		word("Shake")
		ride(0.2)
		ride(3)
		check(`and down again with it, {own.Position.Y}`, math.abs(own.Position.Y - foot_) < 0.3)
		word("Down", { quick = false })
		mark:Destroy()
		ride(3.2)
		check("nothing of it stays", #folders() == 0 and here.workspace:FindFirstChild("LiftDeck") == nil)
		own.CFrame = CF.new(own.Position.X, foot_, own.Position.Z)
		mark = called(-3, 20)
		ride(0.3)
		check("who comes later finds it standing, and is not pulled up", #folders() == 1 and math.abs(own.Position.Y - foot_) < 0.01)
		word("Down", { quick = true })
		mark:SetAttribute("Until", now())
		ride(0.6)
		mark:Destroy()
		ride(3)
		check("knocked over, it is gone as well", #folders() == 0)
		mark = called(0.7, 4)
		ride(0.3)
		mark:Destroy()
		word("Off")
		ride(0.6)
		check("one that never came is gone at once", #folders() == 0)
		own.CFrame = stood
	end
	-- The sticky note: it hangs where its mark is and goes with it, the jump leaves nothing behind but the note
	do
		before = #sounds
		local wall = V.new(20, 3, 60)
		local part = here.make("Part", "Note", world)
		part.CFrame = CF.new(wall)
		for key, value in { Id = 7, By = 1, From = now(), Level = 1, Size = 0.8 } do
			part:SetAttribute(key, value)
		end
		film(0.1)
		check("a note flies from the hand", #folders() == 1 and table.find(sounds, "NoSlap", before + 1) == nil)
		film(0.3)
		check("and sticks with a slap", table.find(sounds, "NoSlap", before + 1) ~= nil and #folders() == 1)
		local function word(what: string, more: { [string]: any }?)
			local event: any = { kind = "StickyNote", what = what, by = 1, at = own.Position, when = now(), level = 1 }
			for key, value in more or {} do
				event[key] = value
			end
			remote.OnClientEvent:Fire(event)
		end
		word("Cast", { when = now() + 0.4, from = now() })
		film(0.3)
		check("the leaves fold up", #folders() == 2 and table.find(sounds, "NoFold", before + 1) ~= nil)
		word("Off")
		film(0.1)
		check("and are gone when nothing comes of it", #folders() == 1)
		word("Cast", { when = now() + 0.4, from = now() })
		film(0.4)
		word("Jump", { who = 1, to = wall + V.new(-3, 0, 0), note = wall, id = 7, face = V.new(-1, 0, 0) })
		film(0.1)
		parts = count("Part") + count("MeshPart")
		check(`it jumps with {parts} parts`, parts <= 40 and count("PointLight") <= 2 and table.find(sounds, "NoRip", before + 1) ~= nil)
		film(1.1)
		check("somebody is there, and the figure falls", table.find(sounds, "NoLand", before + 1) ~= nil and table.find(sounds, "NoFall", before + 1) ~= nil)
		film(1.2)
		check("only the note is left", #folders() == 1)
		part:Destroy()
		film(0.3)
		check("taken off, it peels", #folders() == 1 and table.find(sounds, "NoPeel", before + 1) ~= nil)
		film(1.3)
		check("and is gone", #folders() == 0)
	end
	-- The triple espresso: three gulps, a run that hangs on attributes, a yawn
	do
		before = #sounds
		local runner = ben.Character:FindFirstChild("HumanoidRootPart")
		local was = runner.CFrame
		local head = ben.Character:FindFirstChild("Head") or here.make("Part", "Head", ben.Character)
		head.Size, head.CFrame = V.new(1.2, 1.2, 1.2), runner.CFrame * CF.new(0, 1.8, 0)
		remote.OnClientEvent:Fire({ kind = "TripleEspresso", what = "Cast", by = 2, who = 2, at = own.Position, from = now(), when = now() + 0.9, level = 1 })
		film(0.85)
		local gulps = 0
		for i = before + 1, #sounds do
			gulps += if sounds[i] == "EsGulp" then 1 else 0
		end
		check("three gulps", gulps == 3 and #folders() == 1)
		for key, value in { EspFrom = now(), EspUntil = now() + 4, YawnUntil = now() + 7, EspFast = 1.3, EspSlow = 0.7 } do
			ben:SetAttribute(key, value)
		end
		film(0.5)
		check("and off it goes", table.find(sounds, "EsGo", before + 1) ~= nil)
		for _ = 1, 20 do
			runner.CFrame += V.new(0, 0, 2)
			film(0.1)
		end
		parts = count("Part") + count("MeshPart")
		check(`it runs with {parts} parts`, parts <= 34 and count("PointLight") <= 1 and table.find(sounds, "EsStep", before + 1) ~= nil)
		film(3)
		check("then comes the yawn", table.find(sounds, "EsDry", before + 1) ~= nil and table.find(sounds, "EsYawn", before + 1) ~= nil)
		for _, key in { "EspFrom", "EspUntil", "YawnUntil", "EspFast", "EspSlow" } do
			ben:SetAttribute(key, nil)
		end
		film(0.4)
		check("put back to sleep, nothing is left", #folders() == 0)
		runner.CFrame = was
	end
	-- The company magnet: it hums, pulls, is switched off, and a teaspoon comes late
	do
		before = #sounds
		remote.OnClientEvent:Fire({ kind = "CompanyMagnet", what = "Cast", by = 2, at = own.Position, from = now(), when = now() + 1, level = 1, radius = 45 })
		film(0.9)
		parts = count("Part") + count("MeshPart")
		check(`it hums with {parts} parts`, parts <= 80 and count("PointLight") <= 1 and table.find(sounds, "MgHum", before + 1) ~= nil)
		remote.OnClientEvent:Fire({ kind = "CompanyMagnet", what = "Pull", by = 2, at = own.Position, when = now(), level = 1, loot = { { from = own.Position + V.new(20, 0, 0), to = own.Position, side = V.new(0, 0, 4), high = 3, at = now(), ends = now() + 0.8 } } })
		film(0.8)
		check("it pulls, and things stick to it", table.find(sounds, "MgPull", before + 1) ~= nil and table.find(sounds, "MgClank", before + 1) ~= nil)
		film(1.4)
		check("it is switched off", table.find(sounds, "MgOff", before + 1) ~= nil)
		film(0.9)
		check("one teaspoon comes late", table.find(sounds, "MgTing", before + 1) ~= nil)
		film(0.8)
		check("and then there is nothing left", #folders() == 0)
	end
	-- The stapler scroll: it unrolls, staples come, and somebody hangs by their shadow
	do
		before = #sounds
		local at = own.Position - V.new(0, 3, 0)
		remote.OnClientEvent:Fire({ kind = "StaplerScroll", what = "Cast", by = 2, at = at, from = now(), when = now() + 1.4, level = 1, radius = 24, spots = { { at = at + V.new(9, 0, 0), turn = 1, late = 0, size = 1 }, { at = at + V.new(0, 0, 14), turn = 2, late = 0.6, size = 0.8 } } })
		film(1.1)
		parts = count("Part") + count("MeshPart")
		check(`it unrolls with {parts} parts`, parts <= 90 and count("PointLight") <= 1 and table.find(sounds, "NsSlap", before + 1) ~= nil)
		local monster = here.make("Model", "Zombie", here.workspace)
		local trunk = here.make("Part", "Root", monster)
		trunk.Size, trunk.CFrame = V.new(4, 6, 3), CF.new(at + V.new(6, 3, 6))
		monster.PrimaryPart = trunk
		remote.OnClientEvent:Fire({ kind = "StaplerScroll", what = "Nail", by = 2, at = at + V.new(6, 0, 6), from = now(), when = now() + 0.3, level = 1, body = monster, way = V.new(0, 0, 1), far = 6, stops = now() + 2.3 })
		film(0.8)
		check("staples come down", table.find(sounds, "NsStaple", before + 1) ~= nil)
		local leans = (GearFx :: any).Tugs[monster]
		check("whoever hangs there pulls", leans ~= nil)
		film(2.2)
		check("the shadow lets go", table.find(sounds, "NsRip", before + 1) ~= nil and (GearFx :: any).Tugs[monster] == nil)
		film(3)
		check("and then there is nothing left", #folders() == 0)
		monster:Destroy()
	end
	-- Ctrl+Z: the keys, the way, and back along it
	do
		local runner = ben.Character:FindFirstChild("HumanoidRootPart")
		local was = runner.CFrame
		before = #sounds
		local at, to = runner.Position - V.new(0, 3, 0), runner.Position + V.new(0, -3, -24)
		local path = {}
		for i = 1, 7 do
			path[i] = CF.new(runner.Position + V.new(0, 0, -3 * i))
		end
		local function word(what: string, more: { [string]: any }?)
			local event: any = { kind = "CtrlZ", what = what, by = 2, at = at, when = now(), level = 1 }
			for key, value in more or {} do
				event[key] = value
			end
			remote.OnClientEvent:Fire(event)
		end
		word("Cast", { from = now(), when = now() + 0.6, to = to, path = path })
		film(0.5)
		check("two keys are pressed and the way lights up", #folders() == 1 and table.find(sounds, "CzKeys", before + 1) ~= nil and count("Beam") >= 6)
		word("Off")
		film(0.1)
		check("nothing stays when nothing comes of it", #folders() == 0)
		word("Cast", { from = now(), when = now() + 0.6, to = to, path = path })
		film(0.6)
		word("Undo", { to = to, path = path, heals = 30, found = 0 })
		runner.CFrame = CF.new(to + V.new(0, 3, 0))
		film(0.15)
		parts = count("Part") + count("MeshPart")
		check(`the copies fold up, {parts} parts`, parts <= 32 and count("PointLight") <= 2 and #folders() == 1)
		film(1)
		check("it is back, and the mistake is crumpled", table.find(sounds, "CzIn", before + 1) ~= nil and table.find(sounds, "CzMint", before + 1) ~= nil and table.find(sounds, "CzCrumple", before + 1) ~= nil)
		film(1.2)
		check("and then nothing is left", #folders() == 0)
		runner.CFrame = was
	end
	-- The fire drill: a hand bell, pipes, one drop, and then everything at once. Afterwards the bell falls down and the floor dries
	before = #sounds
	local function drill(what: string, more: { [string]: any }?)
		local event: any = { kind = "FireDrill", what = what, by = 2, at = V.new(0, 0, 50), when = now(), from = now(), stops = now() + 5, level = 1, radius = 40, high = 20 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	local function rains(): number
		local list = 0
		for _, folder in folders() do
			for _, thing in folder:GetDescendants() do
				list += if thing:IsA("Beam") and (thing :: any).Enabled then 1 else 0
			end
		end
		return list
	end
	drill("Cast", { when = now() + 0.8 })
	film(0.5)
	check("somebody rings, and pipes come", #folders() == 1 and table.find(sounds, "FdHand", before + 1) ~= nil and table.find(sounds, "FdPipe", before + 1) ~= nil and rains() == 0)
	drill("Off")
	film(0.1)
	check("nothing stays when nothing comes of it", #folders() == 0)
	drill("Cast", { when = now() + 0.8, stops = now() + 5.8 })
	film(1.6)
	parts = count("Part") + count("MeshPart")
	check(`the bell hangs there and it rains, {parts} parts, {rains()} jets`, table.find(sounds, "FdBell", before + 1) ~= nil and table.find(sounds, "FdRain", before + 1) ~= nil and rains() >= 20 and rains() <= 130 and parts <= 150 and count("PointLight") <= 1)
	drill("Ring")
	film(0.1)
	check("the word that it rings starts no second one", #folders() == 1)
	drill("Leave", { body = shouter, stops = now() + 3 })
	film(0.4)
	check("who leaves gets an umbrella", #folders() == 2 and table.find(sounds, "FdUmbrella", before + 1) ~= nil)
	film(4.3)
	check("the water is off and the umbrella is shut", #folders() == 1 and rains() == 0)
	drill("Slip", { body = shouter, stops = now() + 1.3 })
	film(0.3)
	check("who runs on the wet floor slips", GearFx.Tugs[shouter] ~= nil and table.find(sounds, "FdSlip", before + 1) ~= nil)
	film(1.5)
	check("and gets up, and the bell has fallen", GearFx.Tugs[shouter] == nil and table.find(sounds, "FdLast", before + 1) ~= nil)
	film(6.5)
	check("and then nothing is left of it", #folders() == 0)
	drill("Ring", { high = 60, stops = now() + 2 })
	film(0.5)
	check("who comes later sees it too, also under the open sky", #folders() == 1 and rains() >= 20)
	film(10.5)
	check("and it is gone as well", #folders() == 0)
	-- The hundred-hit shift: lines, one click, and then the strokes
	before = #sounds
	local function shift(what: string, more: { [string]: any }?)
		local event: any = { kind = "HundredHits", what = what, by = 2, at = V.new(0, 3, 30), when = now(), level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	local function lines(): { any }
		local list = {}
		for i = 1, 4 do
			list[i] = { body = if i == 1 then shouter else nil, at = V.new(i * 6, 0, 45), to = V.new(i * 6, 0, 50), when = now() + 0.75 + 0.18 * (i - 1), large = i == 2 }
		end
		return list
	end
	shift("Cast", { from = now(), when = now() + 2.45, rests = now() + 1.83, hits = lines() })
	film(1.6)
	check("somebody was at each of them", #folders() == 1 and table.find(sounds, "HhCap", before + 1) ~= nil and table.find(sounds, "HhDash", before + 1) ~= nil and table.find(sounds, "HhBurst", before + 1) == nil)
	film(0.3)
	shift("Arrive", { at = V.new(24, 0, 62), face = V.new(0, 0, 1), middle = V.new(15, 0, 50), stays = false, hit = now() + 0.55 })
	film(0.7)
	parts = count("Part") + count("MeshPart")
	check(`one click and all of it lands, {parts} parts`, table.find(sounds, "HhClick", before + 1) ~= nil and table.find(sounds, "HhBurst", before + 1) ~= nil and GearFx.Tugs[shouter] ~= nil and parts <= 190 and count("PointLight") <= 2)
	film(1)
	check("they are back on the ground", GearFx.Tugs[shouter] == nil)
	film(3.2)
	check("and it has dried up", #folders() == 0)
	shift("Cast", { from = now(), when = now() + 2.45, rests = now() + 1.83, hits = lines() })
	film(1)
	shift("Off")
	film(0.1)
	check("nothing stays when the contract ends in between", #folders() == 0 and GearFx.Tugs[shouter] == nil)
	-- The final deadline: a ball of paper that grows, goes dark, and then the beam
	before = #sounds
	local function deadline(what: string, more: { [string]: any }?)
		local event: any = { kind = "FinalDeadline", what = what, by = 2, at = V.new(0, 3, 30), when = now(), level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	local function charge()
		deadline("Cast", { from = now(), when = now() + 3.25, steps = { 0.6, 1.5, 2.5 }, widths = { 4, 7, 10 } })
	end
	charge()
	film(1.7)
	check("paper is pulled in and it grows in steps", #folders() == 1 and count("Beam") >= 4 and table.find(sounds, "FdlCrumple", before + 1) ~= nil and table.find(sounds, "FdlStep", before + 1) ~= nil and table.find(sounds, "FdlBeam", before + 1) == nil)
	deadline("Loose", { from = now(), began = now() - 1.7, when = now() + 0.45, way = V.new(0, 0, 1), stage = 2, width = 7, range = 60, stops = now() + 1.65 })
	film(0.3)
	check("it shrinks before it goes", table.find(sounds, "FdlSuck", before + 1) ~= nil and table.find(sounds, "FdlBeam", before + 1) == nil)
	film(0.2)
	deadline("Beam", { way = V.new(0, 0, 1), long = 60, width = 7, stage = 2, stops = now() + 1.1, walls = {} })
	film(0.4)
	parts = count("Part") + count("MeshPart")
	check(`the beam stands, {parts} parts`, table.find(sounds, "FdlBeam", before + 1) ~= nil and parts <= 190 and count("PointLight") <= 3)
	film(1.4)
	check("one word is left", table.find(sounds, "FdlLate", before + 1) ~= nil)
	film(4.5)
	check("and then nothing is left of it", #folders() == 0)
	charge()
	film(1)
	deadline("Off", { fizz = true })
	film(1.5)
	check("who drops it drops paper", #folders() == 0 and table.find(sounds, "FdlAsh", before + 1) ~= nil)
	-- The promotion: a letter, two jolts, and then a giant whose steps leave prints. At the end only the tie is left
	before = #sounds
	local function promoted(what: string, more: { [string]: any }?)
		local event: any = { kind = "Promotion", what = what, by = 2, at = V.new(0, 0, 30), when = now(), level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	local function raise()
		promoted("Cast", { from = now(), when = now() + 1, stops = now() + 9, size = 6, high = 30, scale = 1, over = 1.1, stride = 16.8 })
	end
	raise()
	film(0.8)
	check("a letter and two jolts", #folders() == 1 and table.find(sounds, "PrLetter", before + 1) ~= nil and table.find(sounds, "PrGrow", before + 1) ~= nil and table.find(sounds, "PrBoom", before + 1) == nil)
	film(0.3)
	promoted("Step", { foot = 1, size = 6 })
	film(1)
	promoted("Step", { foot = 2, size = 6, at = V.new(0, 0, 46) })
	film(0.3)
	parts = count("Part") + count("MeshPart")
	check(`the floor breaks and every step is heard, {parts} parts`, table.find(sounds, "PrBoom", before + 1) ~= nil and table.find(sounds, "PrStep", before + 1) ~= nil and parts <= 190 and count("PointLight") <= 1)
	film(6.5)
	promoted("Shrink", { ends = now() + 1.5 })
	film(1.6)
	promoted("Off")
	film(0.3)
	check("the tie comes down last", #folders() == 1 and table.find(sounds, "PrShrink", before + 1) ~= nil and table.find(sounds, "PrTie", before + 1) ~= nil)
	film(2.2)
	check("and is gone", #folders() == 0)
	raise()
	film(0.7)
	promoted("Off")
	film(0.8)
	check("nothing stays when it is called off", #folders() == 0)
	-- The immortality clause: everything stops, the contract writes itself round somebody and is signed, and then wings that go pair by pair
	before = #sounds
	local function clause(what: string, more: { [string]: any }?)
		local event: any = { kind = "ImmortalityClause", what = what, by = 2, who = 2, at = V.new(0, 3, 30), when = now(), level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	clause("Cast", { from = now(), when = now() + 1, stops = now() + 6, ends = now() + 6 })
	film(0.8)
	check("it winds itself up and is signed", #folders() == 1 and table.find(sounds, "ClStop", before + 1) ~= nil and table.find(sounds, "ClSign", before + 1) ~= nil and table.find(sounds, "ClSeal", before + 1) == nil)
	film(0.5)
	parts = count("Part") + count("MeshPart")
	check(`then the wings open, {parts} parts`, table.find(sounds, "ClWings", before + 1) ~= nil and parts <= 90 and count("PointLight") <= 2)
	film(4.5)
	check("a beat of the wings is heard", table.find(sounds, "ClFlap", before + 1) ~= nil)
	film(0.9)
	check("at the end the seal falls off and breaks", #folders() == 1 and table.find(sounds, "ClEnd", before + 1) ~= nil and table.find(sounds, "ClBreak", before + 1) ~= nil)
	film(1.5)
	check("and nothing stays", #folders() == 0)
	clause("Cast", { from = now(), when = now() + 1, stops = now() + 21 })
	film(2)
	clause("Off")
	film(0.8)
	check("nor when it is called off", #folders() == 0)
	ben:SetAttribute("ClauseFrom", now() - 3)
	ben:SetAttribute("ClauseTill", now() + 9)
	film(0.5)
	check("who comes later sees the wings too", #folders() == (if ben.Character:FindFirstChild("UpperTorso") or ben.Character:FindFirstChild("Torso") then 1 else 0))
	ben:SetAttribute("ClauseFrom", nil)
	ben:SetAttribute("ClauseTill", nil)
	clause("Off")
	film(0.8)
	-- The notice of termination: a clock over somebody, and at the end a box, a door and a mug
	before = #sounds
	local function notice(what: string, more: { [string]: any }?)
		local event: any = { kind = "Termination", what = what, by = 2, body = shouter, at = V.new(9, 2, 40), when = now(), level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	notice("Stamp", { name = "IceMan", stops = now() + 5 })
	film(1)
	check("no clock before the name is written", #folders() == 1 and table.find(sounds, "NtStamp", before + 1) == nil)
	film(1.5)
	check("then it comes down, and ticks", table.find(sounds, "NtStamp", before + 1) ~= nil and table.find(sounds, "NtTick", before + 1) ~= nil and count("PointLight") <= 1)
	film(2.6)
	notice("Leave", { stops = now() + 3, way = V.new(1, 0, 0), far = 6 })
	film(2)
	check("a box and a door", table.find(sounds, "NtBox", before + 1) ~= nil and table.find(sounds, "NtOpen", before + 1) ~= nil and table.find(sounds, "NtShut", before + 1) == nil)
	check(`not too many parts, {count("Part") + count("MeshPart")}`, count("Part") + count("MeshPart") <= 60)
	film(3.4)
	check("only the mug stays", table.find(sounds, "NtShut", before + 1) ~= nil and table.find(sounds, "NtMug", before + 1) ~= nil and #folders() == 1)
	film(29)
	check("and that goes too", #folders() == 0)
	notice("Stamp", { name = "IceMan", stops = now() + 40 })
	film(3)
	notice("Off")
	film(0.8)
	check("nothing stays when it is called off", #folders() == 0)
	-- The staff entrance: the handle first, then the door, then it opens. At the end it locks itself and loses its handle
	before = #sounds
	local there2 = V.new(10, 0, 9)
	local function staff(what: string, more: { [string]: any }?)
		local event: any = { kind = "StaffEntrance", what = what, by = 2, at = V.new(0, 0, 50), to = there2, face = V.new(0, 0, -1), turn = V.new(-1, 0, 0), when = now(), from = now(), stops = now() + 10, level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	staff("Cast", { when = now() + 2, stops = now() + 5 })
	film(0.7)
	check("a handle hangs in the air", #folders() == 1 and table.find(sounds, "SfStop", before + 1) ~= nil and table.find(sounds, "SfSlam", before + 1) == nil)
	film(0.6)
	check("and then the door is there", table.find(sounds, "SfSlam", before + 1) ~= nil and count("SurfaceGui") == 4 and table.find(sounds, "SfOpen", before + 1) == nil)
	film(0.9)
	local views, open_ = 0, 0
	for _, thing in folders()[1]:GetDescendants() do
		if thing:IsA("SurfaceGui") and thing.Name ~= "Light" then
			views += if thing.Enabled then 1 else 0
			open_ += if thing:FindFirstChildWhichIsA("ImageLabel").Size ~= nil then 1 else 0
		end
	end
	parts = count("Part") + count("MeshPart")
	check(`it bursts open and one sees the other side, {parts} parts`, views == 2 and open_ >= 1 and table.find(sounds, "SfOpen", before + 1) ~= nil and parts <= 110 and count("PointLight") <= 2)
	staff("Through", { thing = 7 })
	staff("Through", { who = 2 })
	film(0.4)
	check("who goes through is heard on both sides", table.find(sounds, "SfGo", before + 1) ~= nil and table.find(sounds, "SfOut", before + 1) ~= nil)
	film(2)
	check("red before it shuts", table.find(sounds, "SfBlink", before + 1) ~= nil)
	staff("Off")
	film(1.2)
	check("it locks itself, and the handle comes off", table.find(sounds, "SfLock", before + 1) ~= nil and table.find(sounds, "SfTing", before + 1) ~= nil and #folders() == 1)
	film(1.8)
	check("and then nothing is left of it", #folders() == 0)
	-- The revolving doors: both at once, whoever goes through, and the way out
	before = #sounds
	local here1, there1 = V.new(0, 0, 50), V.new(20, 0, 62)
	local function doors(what: string, more: { [string]: any }?)
		local event: any = { kind = "RevolvingDoors", what = what, by = 2, at = here1, to = there1, face = V.new(0, 0, -1), turn = V.new(-1, 0, 0), when = now(), from = now(), stops = now() + 8, level = 1 }
		for key, value in more or {} do
			event[key] = value
		end
		remote.OnClientEvent:Fire(event)
	end
	doors("Cast", { when = now() + 0.72 })
	film(0.4)
	check("both doors rise", #folders() == 1 and table.find(sounds, "DoBuild", before + 1) ~= nil and table.find(sounds, "DoOpen", before + 1) == nil)
	doors("Off")
	film(0.1)
	check("doors that never opened are gone at once", #folders() == 0)
	local both = here.make("Part", "Doors", world)
	both.CFrame = CF.lookAlong(here1, V.new(0, 0, -1))
	for key, value in { From = now() - 1, Begins = now() - 0.05, Until = now() + 12, To = there1, Turn = V.new(-1, 0, 0), By = 2, Level = 1 } do
		both:SetAttribute(key, value)
	end
	film(0.6)
	parts = count("Part") + count("MeshPart")
	check(`who comes later sees both, {parts} parts`, #folders() == 1 and parts <= 110 and count("PointLight") <= 2)
	doors("Through", { body = shouter })
	film(0.3)
	check("a monster comes out dizzy", GearFx.Tugs[shouter] ~= nil and table.find(sounds, "DoOut", before + 1) ~= nil)
	film(1.5)
	check("and finds its feet", GearFx.Tugs[shouter] == nil and #folders() == 1)
	doors("Through", { body = shouter })
	film(0.1)
	shouter:Destroy()
	film(2)
	check("one that is taken away in between does no harm", #folders() == 1)
	local eyes = here.workspace.CurrentCamera
	local looked = eyes.CFrame
	eyes.CFrame = CF.lookAlong(V.new(20, 4.6, 62), V.new(0, 0, 1))
	own.CFrame = CF.new(14.4, 3, 62)
	doors("Through", { who = 1, stands = V.new(14.4, 3, 62), push = V.new(-18, 12, 0) })
	here.run(0.1)
	check("whoever goes straight in looks straight out of the other door", eyes.CFrame.LookVector.X < -0.95)
	check("and is pushed away from it", own.AssemblyLinearVelocity.X < -10)
	here.run(1.5)
	own.CFrame, own.AssemblyLinearVelocity, eyes.CFrame = stood, V.new(0, 0, 0), looked
	film(1)
	both:Destroy()
	doors("Off")
	film(0.3)
	check("they fold themselves up", #folders() == 1 and table.find(sounds, "DoFold", before + 1) ~= nil)
	film(3)
	check("the shoe lands, and nothing stays", #folders() == 0 and table.find(sounds, "DoShoe", before + 1) ~= nil)
	doors("Through", { who = 2, stands = V.new(14.4, 3, 62) })
	film(0.2)
	check("a passage without its doors does no harm", #folders() == 1)
	film(2)
	calm = true
	flew = thrown
	doors("Cast", { when = now() + 0.72 })
	film(1.5)
	doors("Through", { who = 2, stands = V.new(14.4, 3, 62) })
	film(0.3)
	check("with reduced effects they stand there without paper and dust", #folders() >= 1 and thrown == flew)
	doors("Off", { flat = true })
	film(4)
	check("and go", #folders() == 0)
	calm = false
	world:Destroy()
	check("still no effect broke: " .. tostring(here.warned[1]), #here.warned == 0)
	check("an event nobody knows does no harm", pcall(function()
		Show.Play({ kind = "Nonsense", what = "Cast", by = 9, at = V.new(0, 0, 0), when = 0, level = 1 })
	end))
	local root, human = me.Character:FindFirstChild("HumanoidRootPart"), me.Character:FindFirstChild("Humanoid")
	remote.OnClientEvent:Fire({ kind = "Stamp", what = "Bounce", by = 2, who = 1, at = V.new(0, 3, 60), when = now(), level = 1, push = V.new(0, 50, 0) })
	here.run(0.1)
	check("a bounce moves the own body", root.AssemblyLinearVelocity.Y > 40 and human.PlatformStand == true)
	here.run(1)
	check("and they stand up again", human.PlatformStand == false)
	remote.OnClientEvent:Fire({ kind = "GrapplingStapler", what = "Pull", by = 1, who = 1, at = V.new(0, 3, 60), when = now(), stops = now() + 1, level = 1, hook = V.new(0, 8, 90), p1 = V.new(0, 3, 60), p2 = V.new(0, 11, 88) })
	here.run(0.1)
	check("a pull moves it along the way", root.AssemblyLinearVelocity.Z > 0)
	phase = "Vote"
	here.run(0.3)
	check("the end of the contract lets go", human.PlatformStand == false)
	check("nothing failed: " .. tostring(here.errors[1]), #here.errors == 0)

	-- The paper storm: whoever is inside is not drawn, and comes back whatever happens
	film(6)
	local torso = ben.Character:FindFirstChild("RightHand")
	local function storm(seconds: number, late: boolean?)
		ben:SetAttribute("PaperFrom", now() + (if late then -2 else 0.6))
		ben:SetAttribute("PaperUntil", now() + seconds)
		if not late then
			remote.OnClientEvent:Fire({ kind = "PaperStorm", what = "Cast", by = 2, who = 2, at = V.new(0, 0, 70), when = now() + 0.6, from = now(), stops = now() + seconds, level = 1 })
		end
	end
	local function ends(what: string?)
		ben:SetAttribute("PaperFrom", nil)
		ben:SetAttribute("PaperUntil", nil)
		if what then
			remote.OnClientEvent:Fire({ kind = "PaperStorm", what = what, by = 2, who = 2, at = V.new(0, 0, 70), when = now(), level = 1 })
		end
	end
	storm(3)
	film(0.5)
	check("they are seen until the flock has closed", #folders() == 1 and (torso.LocalTransparencyModifier or 0) == 0)
	film(0.5)
	check("then they are not", torso.LocalTransparencyModifier == 1 and #folders() == 1)
	check("paper and birds bring light of their own", count("Highlight") == 2 and count("PointLight") == 1)
	film(2.3)
	ends()
	check("they stand there again when it has dropped", torso.LocalTransparencyModifier == 0)
	film(4)
	check("the paper is swept up", #folders() == 0)
	storm(6)
	film(2)
	ends("Torn")
	film(0.2)
	check("struck, they are seen at once", torso.LocalTransparencyModifier == 0)
	film(4)
	storm(6)
	film(0.3)
	ends("Off")
	film(0.2)
	check("nothing closes around somebody who is gone before the hit", #folders() == 0 and torso.LocalTransparencyModifier == 0)
	storm(4, true)
	film(0.5)
	check("whoever comes later sees the flock too", #folders() == 1 and torso.LocalTransparencyModifier == 1)
	phase = "Vote"
	state:SetAttribute("Phase", "Vote")
	film(0.2)
	check("the end of the contract takes it away", #folders() == 0 and torso.LocalTransparencyModifier == 0)
	ends()
	state:SetAttribute("Phase", nil)
	phase = "Contract"

	-- The pages of the inventory and the shop, with things that take everything
	local keys: { [string]: any } = {}
	local function thing(): any
		local own: { [any]: any } = {}
		own.Activated = { Connect = function(_, act)
			own.press = act
		end }
		for _, name in { "SelectionGained", "Focused", "FocusLost" } do
			own[name] = { Connect = none }
		end
		return setmetatable({}, { __index = function(_, name)
			if own[name] == nil then
				if name == "GetDescendants" or name == "GetChildren" then
					return function()
						return {}
					end
				elseif name == "IsDescendantOf" or name == "IsFocused" or name == "FindFirstChild" then
					return function()
						return false
					end
				elseif name == "Destroy" or name == "ClearAllChildren" or name == "SetAttribute" then
					return none
				end
				own[name] = thing()
			end
			return own[name]
		end, __newindex = function(_, name, value)
			own[name] = value
		end, __call = function()
			return thing()
		end })
	end
	local stage = theatre(true)
	local who = stage.join(1, "me")
	stage.players.LocalPlayer = who
	who:SetAttribute("Level", 5)
	local said: { [string]: any } = {}
	stage.stand("src/lobby/client/Ui.luau", { make = function(_, props)
		local item = thing()
		for name, value in props do
			item[name] = value
		end
		keys[props.Name or ""] = item
		if props.Name == "Goods" then
			item.CanvasPosition, item.AbsoluteCanvasSize, item.AbsoluteWindowSize = { X = 0, Y = 0 }, { X = 0, Y = 0 }, { X = 0, Y = 0 }
		end
		return item
	end, focus = none })
	stage.stand("src/lobby/client/Icons.luau", { rarity = function() end, goods = function()
		return thing()
	end, sign = thing, paper = thing, pass = thing })
	stage.stand("src/lobby/client/GiftPage.luau", { new = function()
		return { pass = none, typing = thing, credits = none, price = none, close = none }
	end, count = function()
		return 0
	end })
	local shelf: { any } = {}
	local cell: any
	stage.stand("src/lobby/client/Shelf.luau", { new = function(_, _, _, _, _, _, _, _, make)
		return { set = function(list)
			shelf = list
			cell = cell or make(thing())
			for _, item in list do
				cell.bind(item)
			end
		end, cell = none }
	end })
	local main: any
	local listen: any = nil -- hears every word that is written on a page
	stage.stand("src/lobby/client/Kit.luau", setmetatable({ text = function(_, words)
		if listen then
			listen(tostring(words))
		end
		return thing()
	end, CUT = thing(), Own = {}, size = function()
		return 14
	end, money = tostring, tabs = function()
		return { set = none, step = none, keys = {} }
	end, marker = function()
		return thing(), thing()
	end, desk = function()
		return { panel = thing(), show = none }
	end, note = function()
		return none
	end, press = function(_, _, _, _, _, _, _, _, _, act)
		local key_: any = { key = thing(), base = thing(), face = thing() }
		key_.act = act
		key_.set = function(on, words)
			key_.on, key_.words = on, words or key_.words
		end
		main = main or key_
		return key_
	end }, { __index = function()
		return thing
	end }))
	local Bag, Store = stage.load("src/lobby/client/BagView.luau"), stage.load("src/lobby/client/ShopView.luau")
	local function act(): any
		return setmetatable({}, { __index = function(_, name)
			return function(...)
				said[name] = { ... }
			end
		end })
	end
	local seen = { cash = 5000, owned = { BubbleWrap = 2, Overtime = 1, Stamp = 1 }, supplies = { Biscuit = 1 }, kit = { ["1"] = "BubbleWrap" }, skills = {}, equipped = {}, passes = {}, stats = {}, level = 5 }
	main = nil
	local skills = Bag.new(thing(), "Skills", act())
	local take = main
	skills.draw(seen)
	check("the page of the abilities lists them and nothing else", #shelf == 2 and shelf[1].section == "Abilities")
	take.act()
	check("and the key puts the first one into its slot", said.skill and said.skill[1] == 1 and said.skill[2] == shelf[1].id)
	main = nil
	local items = Bag.new(thing(), "Items", act())
	items.draw(seen)
	check("the page of the items has no abilities", #shelf == 2 and shelf[1].section ~= "Abilities" and shelf[2].section ~= "Abilities")
	main = nil
	local shop = Store.new(thing(), act())
	shop.draw(seen)
	local buy = main
	shop.pick("Gear", "GrapplingStapler")
	check("the shop says from which level", buy.on == false and string.find(buy.words, "LEVEL 10") ~= nil)
	shop.pick("Gear", "Overtime")
	check("an improvement too", buy.on == false and string.find(buy.words, "LEVEL 11") ~= nil)
	local heard: { string } = {}
	local function read(id: string, quests: any?): string
		table.clear(heard)
		shop.pick("Gear", id)
		local now = table.clone(seen)
		now.quests = quests
		shop.draw(now)
		return table.concat(heard, " | ")
	end
	listen = function(words)
		table.insert(heard, words)
	end
	local card = read("LunchBreak", { LunchBreak = 1 })
	check("a card with a quest shows how far somebody is", buy.on == false and buy.words == "QUEST FIRST" and string.find(card, "1 OF 3") ~= nil)
	card = read("InflatableBoss", { InflatableBoss = 4 })
	check("one with a level shows both ways", buy.on == false and string.find(buy.words, "LEVEL 18") ~= nil and string.find(card, "4 OF 10") ~= nil)
	read("InflatableBoss", { InflatableBoss = 10 })
	check("and with the quest done the level is gone", buy.on == true and string.find(buy.words, "BUY") ~= nil)
	listen = nil
	shop.pick("Style")
	check("a long page is sorted by kind, with a tab for each", keys.ToTRAILS ~= nil and keys.ToFOOTPRINTS ~= nil and keys.ToTITLES ~= nil and keys.ToFLOORS == nil)
	shop.pick("Office")
	check("all pages can be turned", Shop ~= nil)

	-- Out of office: a body of light, and only the own one goes through walls
	do
		local function tell(what: string, by: number, more: { [string]: any }?)
			local event: any = { kind = "OutOfOffice", what = what, by = by, at = V.new(0, 3, 70), when = now(), level = 1 }
			for name, value in more or {} do
				event[name] = value
			end
			remote.OnClientEvent:Fire(event)
		end
		local function inside(material: any): number
			local all = 0
			for _, folder in folders() do
				for _, item in folder:GetChildren() do
					all += if item.Material == material and item.Transparency < 1 then 1 else 0
				end
			end
			return all
		end
		local light = here.Enum.Material.ForceField
		film(1)
		local own, other = me.Character:FindFirstChild("RightHand"), ben.Character:FindFirstChild("RightHand")
		own.CollisionGroup, other.CollisionGroup = "Crew", "Crew"
		tell("Cast", 2, { from = now(), when = now() + 0.6, stops = now() + 4.6 })
		film(0.3)
		check("it begins to shine before it goes", inside(light) > 0)
		film(0.4)
		tell("Out", 2, { stops = now() + 3.9, near = {} })
		film(0.6)
		check("a colleague is light and still meets walls on this screen", inside(light) > 0 and other.CollisionGroup == "Crew" and here.workspace:FindFirstChild("AwayFloor") == nil)
		film(3.4)
		tell("Back", 2, { to = V.new(0, 0, 62) })
		film(0.1)
		check("and has its body back", inside(light) == 0 and (other.LocalTransparencyModifier or 0) == 0)
		film(1.5)
		check("nothing of it is left", #folders() == 0)
		tell("Cast", 1, { from = now(), when = now() + 0.6, stops = now() + 4.6 })
		film(0.3)
		check("the own body meets walls until the server lets it go", own.CollisionGroup == "Crew")
		film(0.35)
		tell("Out", 1, { stops = now() + 4, near = {} })
		film(0.3)
		check("then it goes through them, on a floor of its own", own.CollisionGroup == "Away" and here.workspace:FindFirstChild("AwayFloor") ~= nil and home:FindFirstChild("GearAway") ~= nil)
		tell("Back", 1, { to = V.new(0, 0, 62) })
		film(0.3)
		check("and at the end everything is as before", own.CollisionGroup == "Crew" and here.workspace:FindFirstChild("AwayFloor") == nil)
		film(1.2)
		check("also the view", home:FindFirstChild("GearAway") == nil and #folders() == 0)
		tell("Cast", 1, { from = now(), when = now() + 0.6, stops = now() + 1.6 })
		film(0.7)
		tell("Out", 1, { stops = now() + 1, near = {} })
		film(3)
		check("no word of the end: it ends by itself", own.CollisionGroup == "Crew" and here.workspace:FindFirstChild("AwayFloor") == nil and #folders() == 0)
		tell("Cast", 1, { from = now(), when = now() + 0.6, stops = now() + 4.6 })
		film(0.3)
		tell("Back", 1, { to = V.new(0, 0, 62) })
		film(0.1)
		check("stopped before it began", #folders() == 0 and own.CollisionGroup == "Crew")
		check("nothing broke on the way: " .. tostring(here.warned[1]), #here.warned == 0)
	end

	-- Conflict of interest: two lights, one ball, and nothing left behind it
	do
		local function tell(what: string, by: number, more: { [string]: any }?)
			local event: any = { kind = "ConflictOfInterest", what = what, by = by, at = V.new(0, 3, 70), when = now(), level = 1, way = V.new(0, 0, 1), width = 9 }
			for name, value in more or {} do
				event[name] = value
			end
			remote.OnClientEvent:Fire(event)
		end
		film(2)
		tell("Cast", 2, { from = now(), when = now() + 1.4 })
		film(0.5)
		check("two lights before the ball", #folders() > 0)
		film(0.95)
		tell("Roll", 2, { stops = now() + 1, far = 40 })
		film(0.3)
		check("the ball is on its way", #folders() > 0 and here.workspace.CurrentCamera.CameraType ~= here.Enum.CameraType.Scriptable)
		tell("Gone", 2, { subject = "Loot", pay = 30, body = 77 })
		tell("Gone", 2, { subject = "Monster", pay = 0 })
		film(0.7)
		tell("Off", 2, { at = V.new(0, 3, 110) })
		film(5)
		check("nothing of it stays", #folders() == 0)
		tell("Cast", 2, { from = now(), when = now() + 1.4 })
		film(0.6)
		tell("Off", 2)
		film(2)
		check("stopped before it began, it goes out", #folders() == 0)
		tell("Cast", 1, { from = now(), when = now() + 1.4 })
		film(1.45)
		tell("Roll", 1, { stops = now() + 1, far = 40 })
		film(0.4)
		check("the own one has a short film", me:GetAttribute("GearFilm") ~= nil)
		tell("Off", 1, { at = V.new(0, 3, 110) })
		film(5)
		check("and the view comes back", me:GetAttribute("GearFilm") == nil and #folders() == 0)
		check("nothing broke in it: " .. tostring(here.warned[1]), #here.warned == 0)
	end

	assert(#failed == 0, `{checks} checks, {#failed} failed\n{table.concat(failed, "\n")}`)
	return `{checks} checks, 0 failed`
end
