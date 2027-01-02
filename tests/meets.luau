--!strict
-- The complete reviewed rectangle. Every entry outside the exceptions keeps the ordinary rule.
local places =
	"Supermarket Backrooms School Hospital Prison Mansion Station City Forest Beach Hotel Museum Airport Cruise Pool Circus Candyland Underwater Volcano Jungle Moon Arctic ThemePark Zoo Castle Cavern Desert Graveyard Farm"
local problems =
	"GiantHeads Birthday Gold Bubbles LowGravity Speed Hiccups Sneeze Sticky Quiz Slippery Overtime Wind Swap Dance Friendship Tiny Snow Meeting Echoes Fog Sleepy Tag Flood TrafficLight Loudspeaker Freeze Earthquake Lag Backwards Blackout Rage Meteors Double Invisible Lava"
local rows = {
	Flood = "Volcano Moon Underwater Desert",
	Snow = "Desert Beach Volcano",
	Lava = "Underwater Pool Cruise Arctic",
	Wind = "Moon Underwater Backrooms Supermarket Hospital School Prison Mansion Hotel Museum Station Airport Pool",
	Fog = "Moon Underwater",
	Meteors = "Underwater Moon",
}
local reviewed: { [string]: { [string]: string } } = {}
for problem in problems:gmatch("%w+") do
	reviewed[problem] = {}
	for place in places:gmatch("%w+") do
		reviewed[problem][place] = "fine as it is"
	end
end
for problem, list in rows do
	for place in list:gmatch("%w+") do
		reviewed[problem][place] = "row"
	end
end

-- part, of: every suite plays its share of the contracts, so that they run side by side.
return function(theatre: any, shared: any, play: any, part: number, of: number): string
	return play(theatre, shared, "meets", function(t: any)
		local here = t.here
		here.players.LocalPlayer = t.ann
		here.services.Lighting = {
			GetSunDirection = function()
				return here.Vector3.new(-1, 1, 0)
			end,
		}
		local sounds = {}
		here.stand("src/run/client/Sfx.luau", {
			at = function(_, id)
				sounds[id] = true
			end,
		})
		here.load("src/run/client/Controllers/MeetController.luau").Start()
		local function draw()
			here.heartbeat:Fire(0.1)
			assert(#here.errors == 0, table.concat(here.errors, "\n"))
			return here.workspace:FindFirstChild("MeetArt")
		end
		local function run(name: string): any
			return here.load("src/run/shared/" .. name .. ".luau")
		end
		local Meets, Fit, Blanks, Difficulty = run("Meets"), run("Fit"), run("Blanks"), run("Difficulty")
		local Grid = here.load("src/run/server/Creatures/Grid.luau")
		local Index = here.load("src/common/shared/Index.luau")
		local Meet = here.load("src/run/server/Services/MeetService.luau")
		local Field = here.load("src/run/server/Open/Field.luau")
		local Stop = here.load("src/run/server/LunchClock.luau")
		local Brain = here.load("src/run/server/Creatures/Brain.luau")
		local Stimuli = here.load("src/run/server/Creatures/Stimuli.luau")
		local noises = Stimuli.new()
		noises.hush = function()
			return true
		end
		local walker = { id = 1, x = 3, z = 2, speed = 9, quiet = 1.3, crouched = false }
		local world = { noises = noises, people = { walker }, now = 1 }
		Brain.footsteps(world)
		assert(#noises.noises == 0, "Ordinary steps carry no sound outside on the Moon")
		walker.wetBoots = true
		Brain.footsteps(world)
		assert(noises.noises[1].loud == Brain.Loud.Walk * 1.3, "Wet steps carry 30 percent farther")
		local Tally = here.load("src/run/server/Tally.luau")
		Tally.start(nil)
		for _, place in { "Desert", "Moon" } do
			local layout, row = Field.of(place), Meets.Rows.Flood[place]
			for seed = 1, 24 do
				local plan, loot = layout.plan(seed), {}
				for _, spot in plan.loot do
					table.insert(loot, here.Vector3.new(spot.x, 1, spot.z))
				end
				local list = Meet.patches({ layout = layout, plan = plan }, row, seed, loot)
				assert(#list >= row.least and #list <= row.most, `{place} seed {seed}: {#list} patches`)
				for _, p in list do
					assert(
						p.r >= row.small and p.r <= row.big and p.x ^ 2 + p.z ^ 2 >= (row.clear + p.r + (row.travel or 0)) ^ 2,
						"Patch size and door clearance"
					)
				end
			end
		end
		local book = Index.clean({ PWind = { 2, 4, 100 } })
		assert(book.PWind and #Index.view(book, "Clashes").open == 0, "Old saves keep entries and start with an empty page")
		local count, contracts = 0, 0
		local function check(problem: string, place: string)
			local verdict = reviewed[problem] and reviewed[problem][place]
			assert(verdict, "Unreviewed " .. problem .. " + " .. place)
			assert((verdict == "row") == (Meets.get(problem, place) ~= nil), problem .. " + " .. place)
			assert(Fit.problem(place, problem, {}), "Place refused a problem")
		end
		for _, a in Blanks.Things.Twist do
			for _, b in Blanks.Things.Place do
				check(a.id, b.id)
			end
		end
		for problem in Fit.Rows.Problems do
			for place in Fit.Rows.Places do
				check(problem, place)
				count += 1
			end
		end
		local mask = Meets.survey(12, function(x, _z)
			return x == 14.5
		end)
		assert(
			Meets.snow(mask, 1, 28) and not Meets.snow(mask, -1, 28) and Meets.snow(mask, 65, 7),
			"Shade reaches twelve studs and the capsule side always holds snow"
		)
		local dx, dz, warn = Meets.current(9, 18)
		local a, b, after = Meets.current(9, 20)
		assert(warn and not after and (dx ~= a or dz ~= b), "Two seconds of warning before a new direction")
		local function finish()
			t.home(t.ann)
			t.home(t.bob)
			t.service.Extend(0.3 - t.service.Left(here.workspace:GetServerTimeNow()))
			t.pass(0.6)
			assert(t.result(), "contract never ended")
			t.service.Unload()
			here.run(0.1)
			assert(not draw(), "art survived closing")
			assert(not Grid.Steam and not t.creatures.Meet and not t.ann:GetAttribute("MeetPace"), "No sight or movement hooks after closing")
			assert(#here.errors == 0, table.concat(here.errors, "\n"))
			assert(#t.guard.Seen == 0, table.concat(t.guard.Seen, "\n"))
			contracts += 1
		end
		local turn = {}
		for problem, all in Meets.Rows do
			for place in all do
				table.insert(turn, problem .. " + " .. place)
			end
		end
		table.sort(turn)
		for problem, all in Meets.Rows do
			for place, row in all do
				if (table.find(turn, problem .. " + " .. place) :: number) % of ~= part % of then
					if place ~= "Cruise" then
						Index.add(book, Meets.id(problem, place), 1, nil, 1)
					end
					continue
				end
				local name = problem .. " + " .. place
				local real = { Place = place, Twist = problem, Target = "Cat", Monster = "Zombie", Task = "Catch" }
				local total, weight = row.change, 0
				for blank, w in Difficulty.Weight do
					total += Difficulty.of(blank, real[blank]) * w
					weight += w
				end
				local sum = Difficulty.sum(real)
				assert(sum.of == math.round(total / weight * 10) / 10, name .. " difficulty")
				assert(sum.pay == math.max(Difficulty.Least, 2 ^ ((sum.of - Difficulty.Middle) / Difficulty.Double)), name .. " pay")
				check(problem, place)
				assert(#row.line <= 60, name)
				local id = Meets.id(problem, place)
				if place ~= "Cruise" then
					assert(Index.add(book, id, 1, nil, 1), name)
				end
				t.begin({ Place = place, Twist = problem, Target = "Cat", Monster = "Zombie" }, 71)
				local folder, sheet = t.folder(), t.sheet()
				Tally.contract({ 1, 2 }, sheet, false)
				if place ~= "Cruise" then
					local career = Tally.close({ 1, 2 })
					assert(career["1"].index[id][1] == 1 and career["2"].index[id][1] == 1, name)
				end
				assert(sheet.lines[4].clash == row.line and sheet.lines[4].hard == Difficulty.problem(place, problem), name)
				t.put(t.ann, t.world(0, 55))
				t.pass(0.4)
				local art = draw()
				if problem == "Flood" then
					assert(art, name)
					assert(not folder:GetAttribute("Flood") and folder:GetAttribute("MeetFlood") == place, name)
					if row.least then
						assert(art:FindFirstChild(if place == "Moon" then "Ball1" else "Mud1"), name)
						local list = string.split(folder:GetAttribute("MeetSpots"), ";")
						assert(#list >= row.least and #list <= row.most, name .. " count " .. #list)
						local p = string.split(list[1], ",")
						local x, z, y, r = tonumber(p[1]), tonumber(p[2]), tonumber(p[3]), tonumber(p[4])
						if place == "Moon" then
							x, z, y = Meets.ball({ x = x, z = z, y = y, r = r }, 0.5)
							y -= 3
						end
						t.put(t.ann, t.world(x, z) + here.Vector3.new(0, y, 0))
						t.pass(0.3)
						assert(t.ann:GetAttribute("MeetPace") == row.pace, name)
						assert(t.creatures.Meet(x, z) == row.pace, name)
						local resume = Stop.start(t.ann.Character.HumanoidRootPart.Position, 14, here.workspace:GetServerTimeNow())
						t.pass(0.3)
						assert(not t.ann:GetAttribute("MeetPace") and t.creatures.Meet(x, z) == 1, name)
						resume(here.workspace:GetServerTimeNow())
						t.pass(0.3)
						assert(t.ann:GetAttribute("MeetPace") == row.pace, name)
						t.put(t.ann, t.world(0, 16))
						t.pass(0.3)
						assert(not t.ann:GetAttribute("MeetPace"), name)
						if place == "Moon" then
							assert(t.ann:GetAttribute("MeetNoise") == 1.3, "Wet steps persist outside the ball")
							t.pass(6.1)
							assert(not t.ann:GetAttribute("MeetNoise"), "Dry after six seconds")
						end
					elseif place == "Volcano" then
						assert(art:FindFirstChild("Water4/1") and sounds.FuseHiss, "Water on the low terrace and a hiss before the first cloud")
						t.pass(1.2)
						draw()
						assert(Grid.Steam and folder:FindFirstChild("Crust"), name)
						local p = string.split(folder:GetAttribute("Steam"), ",")
						local x, z = tonumber(p[1]), tonumber(p[2])
						assert(Grid.hidden({}, { x = x - 20, z = z }, { x = x + 20, z = z }), "Steam blocks the sight line through it")
						t.pass(6)
						draw()
						assert(sounds.NutCrack, "The crack is audible")
						assert(string.find(folder:GetAttribute("Steam"), ",2,"), name)
						t.pass(2)
						assert(not folder:FindFirstChild("Crust"), name)
					else
						t.pass(18)
						draw()
						assert(sounds.ProblemGust, name)
						t.pass(2)
						assert(t.ann:GetAttribute("Air"), name)
					end
				elseif problem == "Snow" then
					assert(#folder:GetAttribute("SnowMask") == 5184, name)
					t.pass(21)
					assert(folder:GetAttribute("SnowDeep") == 1, "Snow builds up on the clock")
				elseif problem == "Lava" then
					t.pass(if row.limit then 20 else 13.1)
					assert(folder:GetAttribute("AfterLava") and #draw():GetChildren() > 0, name)
					if row.limit then
						for i = 1, 13 do
							Meet.cool({ why = "Lava", x = i, z = 55, radius = 5 })
						end
						local list = string.split(folder:GetAttribute("AfterLava"), ";")
						assert(#list == 12 and tonumber(string.split(list[1], ",")[1]) == 2, "Thirteenth hole displaces the oldest")
						t.put(t.ann, t.world(12, 55))
						t.pass(0.3)
						assert(t.ann:GetAttribute("ColdHole") and t.ann:GetAttribute("MeetPace") == 0.5, "Cold water slows and chills")
					end
				end
				finish()
				t.begin({ Place = "Supermarket", Twist = "Speed", Target = "Cat", Monster = "Zombie" }, 32)
				t.pass(0.3)
				assert(not t.folder():GetAttribute("MeetFlood"), "The next contract has a dry floor")
				finish()
			end
		end
		assert(#Index.view(Index.clean(book), "Clashes").locked == 0, "All live pairs survive a save and reload")
		return `{count} pairs, {contracts} contracts through closing`
	end)
end
