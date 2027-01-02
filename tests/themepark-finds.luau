--!strict
-- The two finds of the theme park on the pretend server: whose present lies at the desk, and how the thirteenth car gets onto the track.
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
	local services = "src/run/server/Services/"
	local told, spawned, presses = {} :: { [any]: string }, 0, {} :: { [string]: (any) -> () }
	here.stand("src/run/server/DepthAccess.luau", { new = function()
		return {}
	end })
	here.stand(services .. "CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
		return false
	end })
	here.stand(services .. "CompassService.luau", { Reveal = function() end })
	here.stand(services .. "CreatureService.luau", { Noise = function() end, Hunters = function()
		return {}
	end })
	here.stand("src/run/server/Maps/ShopDress.luau", { Load = function()
		return false
	end, Has = function()
		return false
	end })
	here.stand("src/run/shared/LootArt.luau", { ready = function()
		return true
	end, height = function()
		return 1
	end })
	here.stand(services .. "StateService.luau", { Tell = function(player, why, detail)
		told[player] = `{why} {detail or ""}`
	end })
	here.stand(services .. "StorageService.luau", { Spawn = function()
		spawned += 1
	end })
	here.stand("src/run/server/Tally.luau", { secret = function() end, add = function() end })
	here.stand(services .. "DepthWorld.luau", { dev = function()
		return nil
	end, prompt = function(_, part, _, action, _, act)
		presses[part:GetAttribute("Find")] = act
		local prompt = here.make("ProximityPrompt", "Find", part)
		prompt.ActionText = action
		return prompt
	end })
	local FindService = here.load(services .. "FindService.luau")
	local desk, car = here.make("Folder", "InfoDesk"), here.make("Folder", "CoasterTrain")
	local body = here.make("Part", "Body", car)
	local function load()
		spawned = 0
		FindService.Load({
			folder = here.make("Folder", "ContractMap", here.workspace), homes = { desk, car }, place = function(at)
				return CF.new(-at.X, at.Y, at.Z)
			end,
			plan = { things = {}, finds = { { id = "LostChild", x = 0, z = 50, outX = 0, outZ = -1, thing = 1 }, { id = "ThirteenthCar", x = 60, z = 250, outX = 0, outZ = -1, thing = 2 } } },
		}, { depth = 1, seed = 5, spec = { location = "ThemePark" } })
	end
	local one, two = here.join(1, "ann", V.new(0, 3, 48)), here.join(2, "bob", V.new(2, 3, 48))
	load()
	two.Character:ScaleTo(0.9)
	presses.LostChild(one)
	check("only the smallest", spawned == 0 and told[one] == "ParkLostNot bob")
	here.run(2)
	presses.LostChild(two)
	check("gets the present", spawned == 1)
	presses.LostChild(two)
	check("once", spawned == 1)
	two.Character:ScaleTo(1)
	local hung = 0
	FindService.Thirteen = function()
		hung += 1
	end
	local function at(player: any, x: number, z: number)
		player.Character:PivotTo(CF.new(-x, 3, z))
	end
	at(one, 60, 247)
	presses.ThirteenthCar(one)
	presses.ThirteenthCar(one)
	check("one alone pushes three times", hung == 0 and told[one] == "ParkPush ")
	presses.ThirteenthCar(one)
	check("then it hangs on the train, and no longer stands there", hung == 1 and body.Transparency == 1 and body.CanCollide == false)
	presses.ThirteenthCar(one)
	check("only once", hung == 1)
	load()
	at(two, 62, 247)
	presses.ThirteenthCar(one)
	presses.ThirteenthCar(two)
	check("two people push twice", hung == 2)
	presses.LostChild(one)
	check("of two who are as tall, whoever asks first", spawned == 1)
	FindService.Unload()
	check(table.concat(here.errors, "; "), #here.errors == 0)
	if #failed > 0 then
		error(table.concat(failed, "\n"), 0)
	end
	return `{checks} checks, all pass`
end
