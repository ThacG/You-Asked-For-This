--!strict
-- A whole run in the mode Story on the pretend server: the real RunDirector, the real contract and the real maps, with pretend players who
-- are put somewhere, press things, go down and leave. Used by tests/story.luau with harmless chapters, and by whoever brings real ones.
--   local play = here.load("tests/story-stage.luau")(here, shared)
--   play.open(chapters, { crew = 2, chapter = 1 })
return function(here: any, shared: any): any
	local V, CF = here.Vector3, here.CFrame
	setmetatable(here.services, { __index = function(_, _name: string): any -- what the rest of Roblox does is not asked for in here
		return setmetatable({}, { __index = function(_, what: string): any
			return if string.find(what, "Added$") or string.find(what, "Removed$") then here.signal() elseif string.match(what, "^Is") then function()
				return true
			end else function() end
		end })
	end })
	here.workspace.Terrain = setmetatable({}, { __index = function(): any
		return function() end
	end })
	here.services.TextService = { FilterStringAsync = function(_, text: string): any
		return { GetNonChatStringForBroadcastAsync = function()
			return text
		end }
	end }
	here.replicated.Contracts = shared
	local ground = here.make("Part", "Ground", here.workspace)
	ground.Anchored = true
	here.ray = function(from: any, way: any): any -- the floor, and nothing else
		return if way.Y < -1 and from.Y > here.floor and from.Y + way.Y < here.floor then { Position = V.new(from.X, here.floor, from.Z), Distance = from.Y - here.floor, Normal = V.new(0, 1, 0), Instance = ground } else nil
	end
	local function of(name: string): any
		return here.load(`src/run/server/Services/{name}.luau`)
	end
	local Extras, Chapters = here.load("src/common/server/Extras.luau"), here.load("src/common/server/Chapters.luau")
	local State, Capsule = of("StateService"), of("CapsuleService")
	here.floor = Capsule.Threshold.Y
	State.Init()
	here.load("src/run/server/Maps/Rooms.luau")
	here.load("src/run/server/Maps/BigShop.luau")
	local Director, Contract, Story, Creatures, Floor = of("RunDirector"), of("ContractService"), of("StoryService"), of("CreatureService"), here.load("src/run/server/Floor.luau")
	local Guard, Perks = here.load("src/run/server/Guard.luau"), here.load("src/common/server/Perks.luau")
	local play = { here = here, Story = Story, Contract = Contract, Creatures = Creatures, Director = Director, Chapters = Chapters, Perks = Perks, State = State, told = {}, films = {} } :: any

	local function body(player: any)
		local old = player.Character
		if old then
			old.Parent = nil
		end
		local character = here.make("Model", player.DisplayName, here.workspace)
		local root, humanoid = here.make("Part", "HumanoidRootPart", character), here.make("Humanoid", "Humanoid", character)
		character.PrimaryPart = root
		root.Size, root.AssemblyLinearVelocity, root.AssemblyMass = V.new(2, 2, 1), V.new(0, 0, 0), 10
		root.ApplyImpulse = function() end
		humanoid.MaxHealth, humanoid.Health, humanoid.HipHeight, humanoid.WalkSpeed, humanoid.JumpHeight, humanoid.Sit = 100, 100, 2, 16, 7.2, false
		humanoid.TakeDamage = function(_, much: number)
			if humanoid.Health > 0 then
				humanoid.Health = math.max(0, humanoid.Health - much)
				if humanoid.Health == 0 then
					humanoid.Died:Fire()
				end
			end
		end
		character:PivotTo(CF.new(500, 3, 500))
		player.Character = character
	end
	function play.join(id: number, name: string): any
		local player = here.make("Player", name)
		player.UserId, player.DisplayName, player.Presence = id, name, here.Enum.PlayerPresence.Connected
		player.LoadCharacterAsync = function()
			body(player)
		end
		player.Parent = here.players
		here.players.PlayerAdded:Fire(player)
		return player
	end
	function play.quit(player: any)
		here.quit(player)
	end
	function play.kill(player: any)
		player.Character.Humanoid:TakeDamage(1000)
	end
	function play.down(player: any): boolean
		return player.Character == nil or player.Character.Humanoid.Health <= 0
	end
	-- Ends a film as if everybody had pressed skip.
	local remote
	local function skip()
		remote = remote or here.replicated:FindFirstChild("Notes")
		for _, letter in here.mail do
			local note = letter[1]
			if letter.from == "Notes" and type(note) == "table" and not letter.read then
				letter.read = true
				table.insert(play.told, { to = letter.to, note = note })
				if note.kind == "Reel" then
					table.insert(play.films, note.film)
					remote.OnServerEvent:Fire(letter.to, note.id)
				end
			end
		end
	end
	function play.pass(seconds: number, each: (() -> ())?)
		for _ = 1, math.ceil(seconds / 0.1) do
			if each then
				each()
			end
			here.run(0.1)
			here.heartbeat:Fire(0.1)
			skip()
		end
	end
	function play.till(what: string, most: number, done: () -> boolean, each: (() -> ())?)
		for _ = 1, math.ceil(most / 0.1) do
			if done() then
				return
			end
			play.pass(0.1, each)
		end
		local seen, list = {}, {}
		for _, text in here.errors do
			if not seen[text] then
				seen[text] = true
				table.insert(list, text)
			end
		end
		error(`{what} never happened. {string.sub(table.concat(list, " | "), 1, 1500)} {string.sub(table.concat(here.warned, " | "), 1, 400)}`, 0)
	end
	function play.run(): any
		return Director.Current()
	end
	function play.map(): any
		return here.workspace:FindFirstChild("ContractMap")
	end
	function play.at(player: any): (number, number)
		return Floor.map(player.Character.HumanoidRootPart.Position)
	end
	-- Puts somebody somewhere on the map. look: a point they look at. away: with their back to it.
	function play.put(player: any, x: number, z: number, look: { x: number, z: number }?, away: boolean?)
		local root = player.Character.HumanoidRootPart
		local at = Capsule.Threshold * CF.new(-x, 3, z)
		if look then
			local side = if away then -1 else 1
			local way = Capsule.Threshold:VectorToWorldSpace(V.new(-(look.x - x) * side, 0, (look.z - z) * side))
			at = CF.lookAlong(at.Position, way)
		end
		root.CFrame, root.AssemblyLinearVelocity = at, V.new(0, 0, 0)
	end
	function play.home(player: any)
		player.Character.HumanoidRootPart.CFrame = CF.new(Capsule.Origin:PointToWorldSpace(V.new(0, 3, 0)))
	end
	function play.part(name: string, number: number?): any -- something the chapter has put there
		local folder, count = play.map() and play.map():FindFirstChild("Extra"), 0
		for _, item in if folder then folder:GetDescendants() else {} do
			if item.Name == name then
				count += 1
				if count == (number or 1) then
					return item
				end
			end
		end
		return nil
	end
	function play.prompt(part: any): any
		return part and part:FindFirstChildWhichIsA("ProximityPrompt", true)
	end
	-- Walks somebody up to a thing and presses it.
	function play.press(player: any, part: any, stay: boolean?)
		local x, z = Floor.map(part.Position)
		if not stay then
			play.put(player, x, z)
		end
		play.pass(0.4)
		play.prompt(part).Triggered:Fire(player)
	end
	function play.ask(player: any, ...: any)
		State.Request.OnServerEvent:Fire(player, ...)
	end
	function play.goal(): string
		return play.run().sheet.extra.goal
	end
	function play.ended(): any
		local folder = here.replicated:FindFirstChild("RunState")
		local text = folder:GetAttribute("Ending")
		return if text then here.services.HttpService:JSONDecode(text) else nil
	end
	function play.texts(): string -- everything anybody was told so far
		local list = {}
		for _, letter in play.told do
			for _, key in { "title", "text", "back", "name" } do
				table.insert(list, tostring(letter.note[key] or ""))
			end
		end
		return table.concat(list, "\n")
	end
	function play.clean(): { string } -- what went wrong since the last look
		local list = {}
		for _, text in here.errors do
			table.insert(list, string.sub(text, 1, 400))
		end
		for _, text in here.warned do
			if string.find(text, "Story") or string.find(text, "Chapters") then
				table.insert(list, text)
			end
		end
		table.clear(here.errors)
		table.clear(here.warned)
		table.clear(Guard.Seen)
		return list
	end

	-- Starts the server with this crew, up to the open doors. by: crew (1 to 4), chapter, check, wait (false: only until everybody is aboard).
	function play.open(list: { any }, by: any): { any }
		Extras.use("Story", { List = function()
			return list
		end })
		Chapters.forget()
		for name, value in { DevMode = "Story", DevChapter = by.chapter or 1, DevCheckpoint = by.check or 0, DevCrew = by.crew or 1, DevSeed = 5 } :: { [string]: any } do
			here.workspace:SetAttribute(name, value)
		end
		local players = {}
		Contract.Start()
		Creatures.Start() -- whoever hunts really moves
		for i = 1, by.crew or 1 do
			players[i] = play.join(i, ({ "Ann", "Bob", "Cat", "Dan" })[i])
		end
		Director.Init()
		here.begin(Director.Start)
		if by.wait ~= false then
			play.till("the run", 60, function()
				return play.run() ~= nil
			end)
			for _, player in players do
				play.ask(player, "Loaded")
			end
			play.opened()
		end
		return players
	end
	function play.opened()
		play.till("the open doors", 200, function()
			return play.run().phase == "Contract" and Contract.IsOpen()
		end)
	end
	return play
end
