--!strict
-- Found copies: how often what lies in a contract, and then with the real contract, the real maps and real profiles: where it lies, who may
-- take it, full slots, one use, leaving and coming back, the next contract, a lost server, a new run. And how it is drawn.
return function(theatre: any, shared: any, play: any): string
	return play(theatre, shared, "finds", function(t: any)
		local here, begin, world, put, home, ann, bob = t.here, t.begin, t.world, t.put, t.home, t.ann, t.bob
		local checks = 0
		local function ok(rule: string, pass: any)
			checks += 1
			if not pass then
				error(`{rule}\n{table.concat(here.errors, "\n")}`, 2)
			end
		end
		local function of(name: string): any
			return here.load(`src/run/server/Services/{name}.luau`)
		end
		local Finds, Gear, Shop = here.load("src/run/shared/GearFinds.luau"), here.load("src/common/shared/Gear.luau"), here.load("src/common/shared/Shop.luau")
		local Perks = here.load("src/common/server/Perks.luau")
		local Service, Gears, Depth, Tally = of("GearFindService"), of("GearService"), of("DepthService"), here.load("src/run/server/Tally.luau")
		local Ladder = here.load("src/common/shared/Ladder.luau")
		local Guard = here.load("src/run/server/Guard.luau")
		ok("it hangs on the map", Service ~= nil and Depth.Find ~= nil)

		-- How often ---------------------------------------------------------------------------------------------------------------------
		local function count(hard: number): { [string]: number }
			local list, many = { all = 0 } :: { [string]: number }, 30000
			for seed = 1, many do
				local id, where = Finds.roll(seed * 7, hard)
				if id then
					local row = Gear.get(id)
					assert(row and row.ready and row.rarity ~= "Mythic", `{id} may not lie around`)
					assert(where >= 0 and where <= Finds.Far[row.rarity], "where")
					list.all += 1 / many
					list[row.rarity] = (list[row.rarity] or 0) + 1 / many
				end
			end
			return list
		end
		local easy, middle, brutal = count(2), count(Finds.Middle), count(9)
		ok("in most contracts, not in all", math.abs(middle.all - 0.75) < 0.02 and math.abs(easy.all - brutal.all) < 0.02)
		ok(`legendary in one of fifteen: {middle.Legendary}`, math.abs(middle.Legendary - 1 / 15) < 0.008)
		ok("rarer ones in harder contracts", easy.Legendary < middle.Legendary and middle.Legendary < brutal.Legendary and easy.Epic < middle.Epic and middle.Epic < brutal.Epic and easy.Common > brutal.Common)
		ok("a mythic one never", easy.Mythic == nil and brutal.Mythic == nil and #Finds.of("Mythic") == 0)
		ok("the same for the same contract", Finds.roll(99, 5) == Finds.roll(99, 5))
		local _, odd = Finds.clean({ run = { BubbleWrap = 2, Nothing = 3, Stamp = "x" }, lent = { Item1 = "Termination", Item2 = "Overtime", Skill1 = "Overtime", Skill3 = "Stamp", [4] = "Stamp" } })
		ok("nothing odd out of a save", odd.Item1 == nil and odd.Item2 == nil and odd.Skill1.id == "Overtime" and odd.Skill3 == nil and odd[4] == nil)

		-- The crew ------------------------------------------------------------------------------------------------------------------------
		local Profile = here.load("src/common/server/Profile.luau")
		local function own(list: { [string]: any })
			for key, value in list do
				Profile.Store.change(key, function()
					return value
				end)
			end
		end
		own({
			User_1 = { xp = Ladder.at(5), owned = { BubbleWrap = 2, Biscuit = 0 } },
			User_2 = { xp = Ladder.at(30), owned = { GlueBottle = 1, DeskFan = 3, Overtime = 1, Stamp = 1 }, kit = { ["1"] = "GlueBottle", ["2"] = "DeskFan" }, skills = { ["1"] = "Overtime", ["2"] = "Stamp" } },
		})
		Perks.start("Run")
		Tally.start(nil)
		here.run(2)
		for _, player in { ann, bob } do
			here.begin(function()
				Perks.pack(player, "run-1")
			end)
		end
		here.run(2)
		local PLAIN = { Target = "Cat", Place = "Forest", Monster = "Zombie", Twist = "Fog" }
		local function lying(): any
			local found = nil
			for _, part in here.workspace:FindFirstChild("ContractMap"):GetDescendants() do
				if part:IsA("BasePart") and part:GetAttribute("Copy") then
					assert(not found, "two finds in one contract")
					found = part
				end
			end
			return found
		end
		local function contract(id: string?, depth: number?, seed: number?, change: ((any) -> ())?): any
			here.workspace:SetAttribute("DevGearFind", id)
			begin(PLAIN, seed or 77, function(sheet: any)
				sheet.depth = depth or 1
				if change then
					change(sheet)
				end
			end)
			return lying()
		end
		-- Presses the button that lies there, as Roblox does: it begins, and later it is done.
		local function take(player: any, part: any, seconds: number?)
			local prompt = part:FindFirstChild("ProximityPrompt")
			prompt.PromptButtonHoldBegan:Fire(player)
			here.run(seconds or 0.6)
			prompt.PromptButtonHoldEnded:Fire(player)
			prompt.Triggered:Fire(player)
			here.run(0.1)
		end
		local function beside(player: any, part: any)
			put(player, part.Position + here.Vector3.new(2, 1, 0))
		end
		local function press(player: any, slot: string)
			here.run(0.3)
			Gears.Use(player, slot, 0, 0)
			here.run(0.1)
		end
		local function told(player: any, what: string): boolean
			for _, letter in here.post(player, "Notice") do
				if letter[1] == what then
					return true
				end
			end
			return false
		end
		local function has(player: any, slot: string): string?
			return player:GetAttribute(slot)
		end
		local function crowded(player: any): number
			local all = 0
			for _ in Perks.loadout(player) do
				all += 1
			end
			return all
		end

		-- Where it lies, and who gets it ------------------------------------------------------------------------------------------------------
		ok("the bags are packed", Perks.free(ann, "Item") == "Item1" and Perks.free(ann, "Ability") == "Skill1" and Perks.free(bob, "Item") == nil and Perks.free(bob, "Ability") == nil)
		local part = contract("StaplerScroll", 1)
		ok("it lies there", part ~= nil and part:GetAttribute("Copy") == "StaplerScroll")
		ok("far from the capsule", (part.Position - world(0, 0)).Magnitude > 60)
		ok("nobody bumps into it", part.CanCollide == false and part.Anchored and part.Transparency == 1)
		put(ann, part.Position + here.Vector3.new(30, 0, 0))
		take(ann, part)
		ok("not from far away", has(ann, "Item1") == nil and lying() == part)
		beside(ann, part)
		take(ann, part, 0.1)
		ok("not without holding the button", has(ann, "Item1") == nil and lying() == part)
		beside(bob, part)
		told(bob, "x")
		take(bob, part)
		ok("not with both slots taken", has(bob, "Item1") == "GlueBottle" and crowded(bob) == 4 and lying() == part)
		ok("and it says why", told(bob, "GearFull"))
		ann:SetAttribute("Swallowed", true)
		take(ann, part)
		ok("not out of a monster", lying() == part)
		ann:SetAttribute("Swallowed", nil)
		told(ann, "x")
		local prompt = part:FindFirstChild("ProximityPrompt")
		take(ann, part)
		ok("taken", has(ann, "Item1") == "StaplerScroll" and has(ann, "ItemGrade1") == 1 and has(ann, "ItemLeft1") == 1 and lying() == nil)
		ok("and it says so", told(ann, "Note"))
		ok("only for one person", has(bob, "Item1") == "GlueBottle")
		ok("the index has it", string.find(here.services.HttpService:JSONEncode(Tally.save()), "GStaplerScroll", 1, true) ~= nil)
		prompt.Triggered:Fire(ann)
		ok("once", crowded(ann) == 1)

		-- It works once --------------------------------------------------------------------------------------------------------------------
		local away = ann.Character.HumanoidRootPart.Position
		home(ann)
		press(ann, "Item1")
		ok("not in the capsule, and that costs nothing", has(ann, "ItemLeft1") == 1)
		put(ann, away)
		press(ann, "Item1")
		ok("used", has(ann, "ItemLeft1") == 0 and has(ann, "Item1") == "StaplerScroll")
		told(ann, "x")
		here.run(7)
		press(ann, "Item1")
		ok("never twice", told(ann, "GearGone"))
		t.pass(3)
		ok("then the slot is free again", has(ann, "Item1") == nil and Perks.free(ann, "Item") == "Item1")
		contract("StaplerScroll", 1)
		ok("a contract that starts again has no second one", lying() == nil)

		-- The next contracts, the own grade, twins, leaving ------------------------------------------------------------------------------------
		part = contract("BubbleWrap", 2)
		beside(ann, part)
		take(ann, part)
		ok("somebody who owns it uses it as well as at home", has(ann, "Item1") == "BubbleWrap" and has(ann, "ItemGrade1") == 2 and has(ann, "ItemLeft1") == 1)
		part = contract("BubbleWrap", 3)
		ok("what was not used is still there in the next contract", has(ann, "Item1") == "BubbleWrap" and has(ann, "ItemLeft1") == 1)
		beside(ann, part)
		told(ann, "x")
		take(ann, part)
		ok("nobody collects a second one", has(ann, "Item2") == nil and lying() == part and told(ann, "GearTwin"))
		part = contract("Overtime", 4)
		beside(ann, part)
		take(ann, part)
		ok("an ability goes to its own slot", has(ann, "Skill1") == "Overtime" and has(ann, "SkillLeft1") == 1)
		part = contract("Stamp", 5)
		beside(ann, part)
		told(ann, "x")
		take(ann, part)
		ok("the second slot for abilities stays shut below its level", has(ann, "Skill2") == nil and lying() == part and told(ann, "GearHead"))
		press(ann, "Skill1")
		ok("the ability works once", has(ann, "SkillLeft1") == 0)
		local saved = Gears.Save()
		local function back(): any -- leaves and comes back
			here.quit(ann)
			here.run(1)
			local again = here.join(1, "Ann")
			again.Character.HumanoidRootPart.Size = here.Vector3.new(2, 2, 1)
			local root, humanoid = again.Character.HumanoidRootPart, again.Character.Humanoid
			root.AssemblyLinearVelocity, root.AssemblyMass, root.ApplyImpulse = here.Vector3.new(0, 0, 0), 10, function() end
			humanoid.HipHeight, humanoid.WalkSpeed, humanoid.JumpHeight, humanoid.Sit = 2, 16, 7.2, false
			ann = again
			ok("nothing is picked up before the bag is there", select(2, Perks.free(ann, "Item")) == true)
			here.run(2)
			here.begin(function()
				Perks.pack(ann, "run-1")
			end)
			here.run(2)
			t.pass(0.2)
			return again
		end
		back()
		ok("coming back: what was not used is there", has(ann, "Item1") == "BubbleWrap" and has(ann, "ItemLeft1") == 1)
		ok("and nothing is full again", has(ann, "Skill1") == nil or has(ann, "SkillLeft1") == 0)

		-- A lost server, limits for a run, a new run -----------------------------------------------------------------------------------------
		ok("a save holds what still works", saved.hands["1"].lent.Item1 == "BubbleWrap" and saved.hands["1"].lent.Skill1 == nil and saved.taken["4"] and not saved.taken["5"])
		ok("it is small", #here.services.HttpService:JSONEncode(saved) < 1000)
		local wire = here.services.HttpService:JSONDecode(here.services.HttpService:JSONEncode(saved))
		Gears.Fresh(wire)
		ok("a new server goes on with it", has(ann, "Item1") == "BubbleWrap" and Gears.Taken(4) and not Gears.Taken(5))
		ok("with every use that counted", Gears.Save().hands["1"].run.StaplerScroll == 1)
		for _, broken in { 7, "x", {}, { hands = { a = {}, ["1"] = 3 } } } :: { any } do
			Gears.Fresh(broken)
		end
		ok("a new run has nothing of the last one", has(ann, "Item1") == nil and crowded(ann) == 0 and not Gears.Taken(4))
		Gear.get("SwapShift").grades[1].run = 1 -- as if it had a limit for the whole run
		Gears.Fresh({ hands = { ["1"] = { run = { SwapShift = 1 } } } })
		part = contract("SwapShift", 1)
		beside(ann, part)
		told(ann, "x")
		take(ann, part)
		ok("a find counts for the limit of a run", has(ann, "Skill1") == nil and lying() == part and told(ann, "GearOver"))
		Gear.get("SwapShift").grades[1].run = nil
		Gears.Fresh(nil)

		-- In a locker -----------------------------------------------------------------------------------------------------------------------
		local PlaceS, Smash = of("PlaceService"), of("SmashService")
		local SCHOOL = { Target = "Cat", Place = "School", Monster = "Zombie", Twist = "Fog" }
		local function school(id: string, depth: number, seed: number?): (any, any, number) -- the find, the locker it is in, and its number
			here.workspace:SetAttribute("DevGearFind", id)
			begin(SCHOOL, seed or 77, function(sheet: any)
				sheet.depth = depth
			end)
			local one = lying()
			local inside, at = nil, 0
			for i, spot in PlaceS.Look().job.spots do
				spot.part.CanCollide = true -- as Roblox makes every part
				if one and ((spot.part.Position - one.Position) * here.Vector3.new(1, 0, 1)).Magnitude < 1.5 then
					inside, at = spot, i
				end
			end
			return one, inside, at
		end
		local function knock(player: any, spot: any) -- presses the button of a locker
			spot.prompt.Triggered:Fire(player)
			here.run(0.1)
		end
		local box: any, number: number
		part, box, number = school("DeskFan:Locker", 1)
		ok("it lies in a locker", part ~= nil and box ~= nil and box.at.kind == "Locker" and part:GetAttribute("Stowed") == true)
		ok("one that is far away", (part.Position - world(0, 0)).Magnitude > 60)
		ok("the button of the locker says what is in it", box.prompt.ObjectText == "Desk fan · Uncommon" and box.prompt.ActionText == "Hide")
		ok("and there is no second button", part:FindFirstChild("ProximityPrompt") == nil)
		put(ann, box.stand.Position + here.Vector3.new(40, 2, 0))
		knock(ann, box)
		ok("nobody gets into it from far away", has(ann, "Item1") == nil and lying() == part and ann:GetAttribute("Hidden") == nil)
		home(ann)
		box.part:SetAttribute("Taken", 1)
		ok("nor by being written on it", has(ann, "Item1") == nil and lying() == part)
		box.part:SetAttribute("Taken", nil)
		put(bob, box.stand.Position + here.Vector3.new(0, 2, 0))
		told(bob, "x")
		knock(bob, box)
		ok("somebody without room for it only hides", bob:GetAttribute("Hidden") == number and lying() == part and (told(bob, "GearTwin") or told(bob, "GearFull")))
		put(ann, box.stand.Position + here.Vector3.new(0, 2, 0))
		knock(ann, box)
		ok("a locker with somebody in it gives nothing", has(ann, "Item1") == nil and lying() == part)
		knock(bob, box)
		home(bob)
		t.pass(9)
		put(ann, box.stand.Position + here.Vector3.new(0, 2, 0))
		told(ann, "x")
		knock(ann, box)
		ok("whoever gets in has it", ann:GetAttribute("Hidden") == number and has(ann, "Item1") == "DeskFan" and has(ann, "ItemLeft1") == 1 and lying() == nil)
		ok("and is told", told(ann, "Note") and box.prompt.ObjectText == "")
		ok("its screens hear it", part:GetAttribute("By") == 1)
		knock(ann, box)
		ok("and gets out again", ann:GetAttribute("Hidden") == nil and box.prompt.ActionText == "Hide")
		ok("there is no second one in this contract", school("DeskFan:Locker", 1) == nil)
		Gears.Fresh(nil)
		part, box, number = school("LunchBreak:Locker", 2)
		ok("another one", box ~= nil)
		Smash.Knock(box.at.thing, box.at.outX, box.at.outZ)
		here.run(1)
		box.part:GetPropertyChangedSignal("CanCollide"):Fire()
		local fell = lying()
		ok("a smashed locker drops it", not box.part.CanCollide and fell ~= nil and fell ~= part and part.Parent == nil and fell:GetAttribute("Stowed") == nil and fell:GetAttribute("Copy") == "LunchBreak")
		ok("right in front of it", (fell.Position - box.stand.Position).Magnitude < 3 and box.prompt.ObjectText == "")
		beside(ann, fell)
		take(ann, fell)
		ok("where anybody can take it", has(ann, "Skill1") == "LunchBreak" and lying() == nil)
		Gears.Fresh(nil)
		part = contract("DeskFan:Locker", 3)
		ok("a place without lockers has it on the floor", part ~= nil and part:GetAttribute("Stowed") == nil and part:FindFirstChild("ProximityPrompt") ~= nil)
		local stowed, all = 0, 0
		for seed = 1, 20000 do
			local id, _, inside = Finds.roll(seed, 5)
			all += if id then 1 else 0
			stowed += if inside then 1 else 0
			assert(id or not inside, "nothing lies in a locker")
		end
		ok(`some of them are in a locker, not most: {stowed / all}`, math.abs(stowed / all - Finds.Stowed) < 0.02 and Finds.Stowed < 0.5)
		local inside, outside = 0, 0
		for seed = 1, 10 do
			local id, _, want = Finds.roll(seed * 31, 5)
			local one, spot = school("x", 10 + seed, seed * 31)
			inside += if spot then 1 else 0
			outside += if one and not spot then 1 else 0
			ok("as many as anywhere else", (one ~= nil) == (id ~= nil) and (spot ~= nil) == want)
		end
		ok(`in a school they are in both: {inside} and {outside}`, inside > 0 and outside > 0)
		Gears.Fresh(nil)

		-- Two hands on the same thing --------------------------------------------------------------------------------------------------------
		own({ User_3 = { xp = Ladder.at(3) } })
		local cleo = t.here.join(3, "Cleo")
		here.run(2)
		here.begin(function()
			Perks.pack(cleo, "run-1")
		end)
		here.run(2)
		part = contract("DeskFan", 1)
		beside(ann, part)
		beside(cleo, part)
		prompt = part:FindFirstChild("ProximityPrompt")
		prompt.PromptButtonHoldBegan:Fire(ann); prompt.PromptButtonHoldBegan:Fire(cleo)
		here.run(0.6)
		prompt.Triggered:Fire(cleo); prompt.Triggered:Fire(ann)
		here.run(0.1)
		ok("the first one gets it", has(cleo, "Item1") == "DeskFan" and has(ann, "Item1") == nil)

		-- Contracts without one, and every place of the crew's list ------------------------------------------------------------------------------
		ok("none when there is none", contract("Off", 2) == nil)
		ok("a mythic one cannot be wished for", (function()
			local one = contract("Termination", 3)
			return one == nil or one:GetAttribute("Copy") ~= "Termination"
		end)())
		local seen = 0
		for seed = 1, 8 do
			local one = contract(nil, 10 + seed, seed * 31)
			seen += if one then 1 else 0
			ok("out of the way of the door", not one or (one.Position - world(0, 0)).Magnitude > 24)
		end
		ok(`by itself: {seen} of 8`, seen >= 3)

		-- How it is drawn ------------------------------------------------------------------------------------------------------------------
		local client, lights = "src/run/client/", 0
		local calm = false
		local function make(class: string, props: any, on: any): any
			local item = here.make(class, props.Name or class, on)
			for key, value in props do
				item[key] = value
			end
			lights += if class == "PointLight" then 1 else 0
			return item
		end
		here.players.LocalPlayer = ann
		local heard = {}
		here.stand(client .. "Sfx.luau", { at = function(_, file)
			table.insert(heard, file)
		end })
		local Published = here.load("src/common/shared/Published.luau")
		for _, name in { "Common", "Uncommon", "Rare", "Epic", "Legendary" } do
			ok(`the sound for {name} is one the game has`, Published.Sounds[Finds.Sounds[name]] ~= nil)
		end
		here.stand(client .. "GearShow.luau", { Models = { DeskFan = "GearFanHand" } })
		here.stand("src/lobby/client/Ui.luau", { calm = function()
			return calm
		end, make = make })
		here.stand("src/lobby/client/Kit.luau", { IVORY = "ivory" })
		here.stand("src/lobby/client/Icons.luau", { goods = function(on, item)
			return here.make("Frame", item.id, on)
		end })
		here.stand(client .. "Props.luau", { has = function(name)
			return name == "GearFanHand"
		end, make = function()
			return { scale = 1, pieces = { { part = here.make("Part", "Piece", here.workspace), at = here.CFrame.new() } } }
		end, put = function(item, at)
			for _, piece in item.pieces do
				piece.part.CFrame = at
			end
		end })
		local came, went = here.signal(), here.signal()
		local Collection = here.services.CollectionService
		Collection.GetTagged, Collection.GetInstanceAddedSignal, Collection.GetInstanceRemovedSignal = function()
			return { lying() }
		end, function()
			return came
		end, function()
			return went
		end
		part = contract("DeskFan", 30)
		here.begin(here.load(client .. "Controllers/GearFindController.luau").Start)
		here.run(0.5)
		ok("the model lies there", part:FindFirstChild("Piece") ~= nil and part:FindFirstChild("FindLamp") ~= nil and part:FindFirstChild("FindCard") == nil)
		local piece = part:FindFirstChild("Piece")
		went:Fire(part)
		ok("and goes with it", piece.Parent == nil and part:FindFirstChild("FindLamp") == nil)
		ok("nothing is heard when it is only cleared away", #heard == 0)
		part = contract("LunchBreak", 31)
		came:Fire(part)
		here.run(0.5)
		ok("a card for what has no model", part:FindFirstChild("FindCard") ~= nil and part.FindCard.Plate:FindFirstChild("LunchBreak") ~= nil)
		part:SetAttribute("By", 3)
		went:Fire(part)
		ok("taking it is heard, a rare one more than others", #heard == 1 and heard[1] == "FindLegendary")
		part = school("DeskFan:Locker", 32)
		came:Fire(part)
		here.run(0.5)
		ok("in a locker there is only its light", part:FindFirstChild("FindLamp") ~= nil and part:FindFirstChild("Piece") == nil and part:FindFirstChild("FindCard") == nil)
		calm = true
		here.run(0.5)
		ok("one light for each", lights == 3)
		ok("no errors: " .. table.concat(here.errors, "\n"), #here.errors == 0)
		ok("none that were caught: " .. tostring(Guard.Seen[1]), #Guard.Seen == 0)
		return `{checks} checks, 0 failed`
	end)
end
