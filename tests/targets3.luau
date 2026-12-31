--!strict
-- The balloon, the football and the magnet: the pure rules, and a football kicked home across real maps.
local function check(what: string, fine: boolean)
	assert(fine, what)
end

return function(M: { Items: any, Lifting: any, Rolling: any, Row: any, Pulling: any, Tricks: any, Pets: any, Layout: any, Grid: any }): string
	local Lifting, Rolling, Row, Pulling, Grid = M.Lifting, M.Rolling, M.Row, M.Pulling, M.Grid
	local done = 0
	local function test(name: string, run: () -> ())
		local ok, why = pcall(run)
		assert(ok, `{name}: {why}`)
		done += 1
	end

	test("the three have a brain and a trick of their own", function()
		local tricks = {}
		for id, row in M.Tricks.List do
			check(`{row.trick} is used twice`, not tricks[row.trick])
			tricks[row.trick] = id
		end
		for _, id in { "Balloon", "Football", "Magnet" } do
			check(id, M.Pets[id] ~= nil and M.Tricks.List[id] ~= nil)
		end
	end)

	test("a balloon lifts and slows a fall, but never into a ceiling", function()
		check("higher", Lifting.jump(7.2) == Lifting.Jump and Lifting.jump(7.2, 30) == Lifting.Jump)
		check("low ceiling", Lifting.jump(7.2, 10) == 10)
		check("a better jump stays", Lifting.jump(15, 30) == 15 and Lifting.jump(15, 10) == 15)
		check("below the invisible edge, which is 56 studs up", Lifting.Jump < 20)
		check("slow", Lifting.fall(-80) == -Lifting.Fall and Lifting.fall(30) == 30 and Lifting.fall(-3) == -3)
	end)

	test("the next balloon comes up far from the pop when the map allows it", function()
		local random = Random.new(4)
		local spots = { { X = 5, Z = 10 }, { X = 10, Z = 90 }, { X = 70, Z = 10 }, { X = 30, Z = 30 } }
		local function fine()
			return true
		end
		for _ = 1, 40 do
			local at = Lifting.spot(spots, 0, 10, fine, random)
			check("too close", math.sqrt(at.x ^ 2 + (at.z - 10) ^ 2) >= Lifting.Away)
		end
		local near = Lifting.spot({ spots[1], spots[4] }, 0, 10, fine, random)
		check("else the farthest", near.x == 30 and near.z == 30)
		check("never where it may not be", Lifting.spot(spots, 0, 10, function()
			return false
		end, random) == nil)
	end)

	-- A room 40 wide and 60 deep, the capsule below its near wall. A doorway as deep as the capsule's wall leads in.
	local function room(extra: ((number, number) -> boolean)?): any
		local function open(x: number, z: number): boolean
			if z < 0 then
				return z > -3 and math.abs(x) <= 3.5
			end
			return math.abs(x) <= 20 and z <= 60 and not (extra and extra(x, z))
		end
		return {
			drag = 1, open = open,
			inside = function(x: number, z: number): boolean
				return z <= -1 and z > -10 and math.abs(x) < 4
			end,
			way = open,
		}
	end
	local function run(ball: any, world: any, seconds: number): { [string]: number }
		local seen: { [string]: number } = {}
		for _ = 1, seconds * 10 do
			local event = Rolling.step(ball, world, 0.1)
			if event then
				seen[event] = (seen[event] or 0) + 1
				if event == "Inside" or event == "Home" then
					break
				end
			end
			check("it left the room", world.inside(ball.x, ball.z) or (math.abs(ball.x) <= 20.01 and ball.z >= -1.6 and ball.z <= 60.01))
		end
		return seen
	end

	test("it rolls, loses speed and bounces off walls", function()
		local world, ball = room(), Rolling.new(0, 30)
		check("kick", Rolling.kick(ball, world, 1, 0, Row.Kick) == "Roll")
		local seen = run(ball, world, 6)
		check("bounced", (seen.Bounce or 0) >= 1)
		check("came to rest", Rolling.speed(ball) == 0)
	end)

	test("it stops in the capsule and counts", function()
		local world, ball = room(), Rolling.new(0, 14)
		Rolling.kick(ball, world, 0, -1, Row.Kick)
		check("inside", run(ball, world, 6).Inside == 1 and Rolling.speed(ball) == 0)
		local beside = Rolling.new(12, 14) -- next to the doors there is a wall
		Rolling.kick(beside, world, 0, -1, Row.Kick)
		check("not through the wall", not run(beside, world, 6).Inside and beside.z >= 0)
	end)

	test("it rolls down a slope", function()
		local world, ball = room(), Rolling.new(0, 30)
		world.height = function(x: number)
			return x * 0.4
		end
		run(ball, world, 3)
		check("downhill", ball.x < -10)
	end)

	test("a kick lifts it out of a corner it has lain in", function()
		local world, ball = room(), Rolling.new(-19.5, 59.5)
		check("a corner", Rolling.cornered(world, ball.x, ball.z))
		run(ball, world, Row.Corner + 1)
		check("still there", ball.corner >= Row.Corner)
		check("lifted", Rolling.kick(ball, world, -1, 1, Row.Kick) == "Lift")
		Rolling.step(ball, world, Row.Air / 2)
		check("in the air", ball.high > 2)
		run(ball, world, 2)
		check("out", not Rolling.cornered(world, ball.x, ball.z) and ball.high == 0)
	end)

	test("with no way at all it comes back to its start", function()
		-- A wall goes up across the room after it has rolled behind it.
		local shut = false
		local world = room(function(_, z)
			return shut and z > 38 and z < 42
		end)
		world.way = function(_, z: number)
			return not shut or z <= 38
		end
		local ball = Rolling.new(0, 20)
		ball.z, shut = 50, true
		local early = run(ball, world, Row.Lost - 2)
		check("too early", not early.Home)
		check("back", run(ball, world, 4).Home == 1 and ball.x == 0 and ball.z == 20)
	end)

	test("only metal is pulled, and only light furniture creeps", function()
		check("loot", Pulling.metal("Stapler") and Pulling.metal("Register") and not Pulling.metal("Cake") and not Pulling.metal("Plush"))
		for kind in Pulling.Loot do
			check(`{kind} is a real item`, M.Items.Rows[kind] ~= nil)
		end
		check("furniture", Pulling.furniture("SchoolChair", "Light", "Metal") and Pulling.furniture("Basket", "Light") and not Pulling.furniture("Shelf", "Tall", "Metal") and not Pulling.furniture("PupilDesk", "Light", "Wood"))
		check("creeps a little", Pulling.Creep < 1 and Pulling.Clear > Pulling.Creep + 3)
	end)

	test("loot slides to the holder and stops before them", function()
		local x, z = 15, 0
		for _ = 1, 100 do
			local nx, nz = Pulling.slide(x, z, 0, 0, 0.1)
			if not nx then
				break
			end
			x, z = nx, nz
		end
		check("beside", math.abs(x - Pulling.Stop) < 0.01 and z == 0)
		check("too far", Pulling.slide(Pulling.Reach + 1, 0, 0, 0, 0.1) == nil)
	end)

	-- On real maps: there is a way to the doors, and kicks along it bring the ball home.
	local kicks, maps = 0, 0
	test("on real maps it can be kicked home", function()
		for _, seed in { 3, 8, 21 } do
			local plan = M.Layout.plan(seed)
			local floor = Grid.new(M.Layout, plan, Row.Body)
			local world = {
				drag = 1,
				open = function(x: number, z: number)
					if z < 0 then
						return z > -3 and math.abs(x) <= 3.5
					end
					return Grid.open(floor, x, z)
				end,
				inside = function(x: number, z: number)
					return z <= -1 and z > -10 and math.abs(x) < 6
				end,
				way = function(x: number, z: number)
					return Grid.path(floor, { x = x, z = z }, { x = 0, z = 2 }) ~= nil
				end,
			}
			local from = Grid.at(floor, Grid.nearest(floor, plan.chicken.x, plan.chicken.z))
			local ball = Rolling.new(from.x, from.z)
			check(`seed {seed} has no way`, world.way(ball.x, ball.z))
			local home = false
			for _ = 1, 400 do
				local path = Grid.path(floor, ball, { x = 0, z = 2 })
				check(`seed {seed} lost its way at {ball.x} {ball.z}`, path ~= nil)
				local to = { x = 0, z = -3 }
				for _, point in path do
					if (point.x - ball.x) ^ 2 + (point.z - ball.z) ^ 2 > 4 then
						to = if point.z <= 2.5 and math.abs(point.x) < 3 then { x = 0, z = -3 } else point
						break
					end
				end
				local far = math.sqrt((to.x - ball.x) ^ 2 + (to.z - ball.z) ^ 2)
				Rolling.kick(ball, world, to.x - ball.x, to.z - ball.z, math.min(Row.Kick, math.sqrt(2 * Row.Friction * far) + 4))
				kicks += 1
				for _ = 1, 40 do
					if Rolling.step(ball, world, 0.1) == "Inside" then
						home = true
						break
					elseif Rolling.speed(ball) < 1 and ball.air == 0 then
						break
					end
				end
				if home then
					break
				end
			end
			check(`seed {seed} never got home, it lies at {ball.x} {ball.z}`, home)
			maps += 1
		end
	end)

	return `{done} tests, {maps} maps played home in {kicks} kicks`
end
