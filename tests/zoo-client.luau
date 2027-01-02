--!strict
-- The zoo on a screen: the real map from the server, the real script of a client and no models, as somebody sees it who joins in the middle.
-- What is drawn has to be where the server says it is, signs have to be there for everybody, and nothing may be left when the map goes.
return function(_: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local land = Field.of("Zoo")
	for _, calm in { false, true } do
		local function say(rule: string): string
			return `{if calm then "reduced effects" else "all effects"}: {rule}`
		end
		local here = theatre(true)
		local base, client = "src/run/server/", "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local Zoo = here.load("src/run/shared/Zoo.luau")
		here.stand(base .. "Maps/ShopDress.luau", { Has = function()
			return false
		end, Put = function() end })
		local ZooBuild = here.load(base .. "Maps/ZooBuild.luau")
		local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")

		-- Stand-ins that keep count.
		local art = here.make("Folder", "Art", here.workspace)
		local sounds, bursts, poses = {} :: { [string]: number }, 0, {} :: { any }
		local none = function() end
		local Props: any = { has = function()
			return false
		end, burst = function()
			bursts += 1
		end, puffs = none }
		function Props.plain(size, color): any
			local part = here.make("Part", "Plain", art)
			part.Size, part.Color = size, color
			return part
		end
		function Props.make(_, scale, color): any
			return { pieces = { { part = Props.plain(V.one, color), at = CF.new() } }, scale = scale }
		end
		function Props.put(item, at)
			for _, piece in item.pieces do
				piece.part.CFrame = if at then at * piece.at else CF.new(0, -500, 0)
			end
		end
		function Props.drop(item)
			for _, piece in item.pieces do
				piece.part:Destroy()
			end
		end
		for name, value in {
			Fx = { Step = none, Feathers = none, Roar = none }, Props = Props,
			Sfx = { at = function(_, file)
				sounds[file] = (sounds[file] or 0) + 1
			end, play = none },
			Poses = { apply = function(character)
				table.insert(poses, character)
			end },
			Ui = { calm = function()
				return calm
			end, make = function(class, props, parent)
				local item = here.make(class, class, parent)
				for key, one in props do
					item[key] = one
				end
				return item
			end },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		local shown = here.make("Folder", "Marks", here.workspace)
		here.stand(client .. "Sticker.luau", { bubble = function() end })
		here.stand(client .. "Controllers/FindController.luau", { Mark = function(kind, at)
			local part = here.make("Part", "Mark", shown)
			part.Position = at
			return { part = part, kind = kind, goal = at }
		end })
		local state = here.make("Configuration", "RunState", here.replicated)
		local remote = here.make("RemoteEvent", "Zoo", state)
		local me = here.join(1, "me", V.new(0, 3, 60))
		here.players.LocalPlayer = me
		local camera = { CFrame = CF.new(0, 10, 100) }
		here.workspace.CurrentCamera = camera
		here.workspace.ChildRemoved = here.signal()
		local controller = here.load(client .. "Controllers/ZooController.luau")
		controller.Start()

		for round = 1, 2 do
			local function now_(rule: string): string
				return say(`round {round}: {rule}`)
			end
			local plan = land.plan(round + 3)
			local park = plan.zoo
			local folder = here.make("Folder", "ContractMap")
			folder:SetAttribute("Place", "Zoo")
			local group = here.make("Folder", "Zoo", folder)
			local made = ZooBuild.build(group, CF.new(5, 2, -3) * CF.Angles(0, 0.7, 0), -0.1, plan, function(at)
				return CF.new(5, 2, -3) * CF.Angles(0, 0.7, 0) * CF.new(-at.X, at.Y, at.Z)
			end, function(parent, name, size, cf, color, more)
				local part = here.make("Part", name, parent)
				part.Size, part.CFrame, part.Color = size, cf, color
				for key, value in more or {} do
					part[key] = value
				end
				return part
			end)
			local levers = {}
			for i, one in Gadgets.place("Zoo", plan, land, plan.seed) do
				levers[i] = { at = one, part = made.gadget(one, i) }
			end
			here.tag(group)
			for _, item in folder:GetDescendants() do
				for _, tag in { "ZooYard", "ZooLeaf", "ZooArm", "ZooTrain", "ZooSeat" } do
					if item:HasTag(tag) then
						here.tag(item)
					end
				end
			end
			local starts = 1000 + here.now - 200
			group:SetAttribute("Starts", starts) -- it has been open for a while
			folder.Parent = here.workspace
			here.workspace.ChildAdded:Fire(folder)
			local function pass(seconds: number, each: (() -> ())?)
				for _ = 1, math.round(seconds * 30) do
					here.run(1 / 30)
					if each then
						each()
					end
					here.services.RunService.Stepped:Fire(here.now, 1 / 30)
					here.services.RunService.PreRender:Fire(1 / 30)
				end
			end
			pass(1.2)
			local bound = here.services.RunService.Bound.ZooRides
			check("the train moves before the camera does", bound ~= nil and bound.at < here.Enum.RenderPriority.Camera.Value)
					check(now_("something is drawn"), #art:GetChildren() > 60)
			local function kind(name: string): any
				for _, note in made.yards do
					if note:GetAttribute("Kind") == name then
						return note
					end
				end
				return nil
			end
			local function look(name: string) -- the camera goes there
				for _, yard in park.yards do
					if yard.kind == name then
						camera.CFrame = made.at(yard.x, 10, yard.z)
						return yard
					end
				end
				error(name)
			end

			-- The train.
			local worst, seat = 0, 0
			pass(20, nil)
			for _ = 1, 30 do
				pass(0.5)
				local drawn = {}
				for i, part in made.train do
					drawn[i] = part.Position
				end
				local sits = made.seats[3].Position
				made.ride((Zoo.nose(park, 1000 + here.now - starts))) -- what the server says at the same moment
				for i, part in made.train do
					worst = math.max(worst, (part.Position - drawn[i]).Magnitude)
				end
				seat = math.max(seat, (made.seats[3].Position - sits).Magnitude)
			end
			check(now_(`the train is where the server has it, {math.round(worst * 100) / 100}`), worst < 0.05 and seat < 0.05)
			sounds = {}
			pass(Zoo.Round)
			check(now_("everybody hears the whistle"), (sounds.TideHorn or 0) >= #park.crossings - 1 and (sounds.TideHorn or 0) <= #park.crossings + 1)

			-- A gate.
			local yard = look("Meerkats")
			local note = kind("Meerkats")
			local leaves = {}
			for _, item in folder:GetDescendants() do
				if item:HasTag("ZooLeaf") and item:GetAttribute("Yard") == note:GetAttribute("Number") then
					table.insert(leaves, item)
				end
			end
			local gate = Zoo.gate(yard)
			local function across(item: any): number -- how far the leaf is from the line of the gate
				local at = made.at(gate.x, 0, gate.z):PointToObjectSpace(item:GetChildren()[1].Position)
				return if yard.outX ~= 0 then math.abs(at.X) else math.abs(at.Z)
			end
			check(now_("two leaves that stand open"), #leaves == 2 and across(leaves[1]) > 3 and across(leaves[2]) > 3)
			sounds = {}
			note:SetAttribute("Moves", 1000 + here.now)
			pass(1)
			local half = across(leaves[1])
			pass(1)
			note:SetAttribute("Closed", true)
			note:SetAttribute("Moves", nil)
			pass(0.3)
			check(now_("they swing shut in two seconds"), half > 0.6 and across(leaves[1]) < 0.1 and across(leaves[2]) < 0.1 and sounds.GateSlam == 1)
			note:SetAttribute("Shakes", true)
			sounds = {}
			local still = 0
			pass(2, function()
				still = math.max(still, across(leaves[1]))
			end)
			check(now_("whoever shakes the bars is heard, and seen unless effects are reduced"), (sounds.GateBonk or 0) >= 2 and (still > 0.05) == not calm)
			note:SetAttribute("Shakes", nil)
			note:SetAttribute("Closed", false)
			pass(2.2)
			check(now_("open again"), across(leaves[1]) > 3)

			-- Meerkats and their arrow.
			local function lowest(color: string): any -- the piece of this colour that is highest
				local best
				for _, part in art:GetChildren() do
					if part.Color and string.lower(part.Color:ToHex()) == string.lower(color) and (not best or part.Position.Y > best.Position.Y) then
						best = part
					end
				end
				return best
			end
			check(now_("no arrow without a hunter"), lowest("D9941E").Position.Y < -400)
			note:SetAttribute("Points", V.new(1, 0, 0))
			pass(0.1)
			local arrow = lowest("D9941E")
			check(now_("the arrow points where the meerkats point"), arrow.Position.Y > 8 and math.abs(arrow.CFrame.LookVector.X) > 0.65) -- one of the bars of its tip
			note:SetAttribute("Points", nil)

			-- Penguins march where the server keeps hunters away.
			local pen = look("Penguins")
			local from = Zoo.nearest(park.march, pen.x, pen.z)
			group:SetAttribute("MarchFrom", from)
			group:SetAttribute("MarchAt", 1000 + here.now)
			pass(1)
			local x, z = Zoo.marches(park.march, from, 1, 3)
			local close = math.huge
			for _, part in art:GetChildren() do
				close = math.min(close, ((part.Position - made.at(x, 1.5, z).Position) * V.new(1, 0, 1)).Magnitude)
			end
			check(now_(`the third penguin is where it should be, {math.round(close * 10) / 10}`), close < 1)
			group:SetAttribute("MarchAt", nil)

			-- The giraffe's head comes down to the spot one stands on.
			look("Giraffes")
			local tall = kind("Giraffes")
			tall:SetAttribute("Fed", 1000 + here.now + 60)
			tall:SetAttribute("Rise", 1000 + here.now)
			pass(Zoo.Lift.up + Zoo.Lift.stay + Zoo.Lift.down + 1)
			tall:SetAttribute("Rise", nil)
			look("Hippo")
			kind("Hippo"):SetAttribute("Open", true)
			pass(1)
			look("Lion")
			kind("Lion"):SetAttribute("Roar", 1000 + here.now)
			pass(1)
			check(now_("yawn and roar are heard"), (sounds.ProblemYawn or 0) >= 1 and (sounds.GorillaRoar or 0) == 1)

			-- A gate that is gone, and who lives behind it.
			look("Flamingos")
			local pond = kind("Flamingos")
			pond:SetAttribute("Torn", true)
			pond:SetAttribute("StrollFrom", 40)
			pond:SetAttribute("StrollAt", 1000 + here.now)
			pass(1.5)
			for _, item in folder:GetDescendants() do
				if item:HasTag("ZooLeaf") and item:GetAttribute("Yard") == pond:GetAttribute("Number") then
					check(now_("a broken gate lies on the ground"), made.at(0, 0, 0):PointToObjectSpace(item:GetChildren()[1].Position).Y < 2)
				end
			end

			-- Sprinklers show how far they reach, with and without drops.
			local spray = park.sprinklers[1]
			camera.CFrame = made.at(spray.x, 10, spray.z)
			local seen, unseen = false, false
			bursts = 0
			pass(Zoo.Sprinkler.every, function()
				for _, part in art:GetChildren() do
					if part.Size.Y == Zoo.Sprinkler.wide * 2 and part.Transparency ~= nil then
						seen, unseen = seen or part.Transparency < 1, unseen or part.Transparency == 1
					end
				end
			end)
			check(now_("sprinklers can be seen coming"), seen and unseen and (bursts > 0) == not calm)

			-- The lookout.
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3), V.new(4, 5, 6) }, V.new(7, 8, 9))
			check(now_("a mark for everybody who hunts and one for the target"), #shown:GetChildren() == 3)
			pass(0.5)
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			check(now_("marks go with what they mark"), #shown:GetChildren() == 1)
			remote.OnClientEvent:Fire("Nonsense", 5)
			pass(1.2)
			check(now_("and are gone soon after the last word"), #shown:GetChildren() == 0)

			-- Flamingos among the crew.
			poses = {}
			pass(0.1)
			local before = #poses
			me:SetAttribute("Unseen", "Flamingo")
			pass(0.1)
			check(now_("whoever hides in the pond stands on one leg"), before == 0 and #poses > 0 and poses[1] == me.Character)
			me:SetAttribute("Unseen", nil)

			-- The end.
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			folder.Parent = nil
			here.workspace.ChildRemoved:Fire(folder)
			check(now_("nothing is left"), #art:GetChildren() == 0 and #shown:GetChildren() == 0)
			sounds = {}
			pass(1)
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			check(now_("and nothing goes on"), next(sounds) == nil and #shown:GetChildren() == 0)
			check(table.concat(here.errors, "; "), #here.errors == 0)
		end
		local other = here.make("Folder", "ContractMap")
		other:SetAttribute("Place", "Forest")
		other.Parent = here.workspace
		here.workspace.ChildAdded:Fire(other)
		here.run(2)
		check(say("other places stay as they are"), #art:GetChildren() == 0 and #here.errors == 0)
	end
	return if #failed == 0 then `PASS zoo-client ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
