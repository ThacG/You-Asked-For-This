--!strict
-- What a goose does with something in its beak: away from people, loudly, until it is cornered or bored.
return function(Layout: any, creatures: any): string
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Grid = require(creatures.Grid) :: any
	local DT = 1 / 20
	local plan = Layout.plan(5)
	local floor = Hunter.floor(Layout, plan, Kinds.List.Goose.body)
	local rooms = {}
	for _, list in { plan.loot, plan.food } do
		for i = 1, #list, 4 do
			local id = Grid.nearest(floor, list[i].x, list[i].z)
			if id then
				table.insert(rooms, Grid.at(floor, id))
			end
		end
	end
	local function play(chase: (any, any, number) -> (), seconds: number): (number, number, number, any)
		local start = rooms[#rooms // 2]
		local mind = Hunter.new("Goose", start.x, start.z, 7)
		mind.haul = { id = 1, at = 0 }
		local person = { id = 1, x = start.x + 5, z = start.z, speed = 0, crouched = false, high = 0 }
		local world = { floor = floor, now = 0, people = { person }, noises = { noises = {}, count = 0 }, crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} }
		local honks, most = 0, 0
		for i = 1, seconds / DT do
			world.now = i * DT
			chase(person, mind, world.now)
			if i % 4 == 0 then
				Hunter.think(mind, world)
			end
			Hunter.move(mind, world, DT)
			for _, event in mind.events do
				if event[1] == "Drop" then
					return world.now, honks, most, mind
				elseif event[1] == "Honk" then
					honks += 1
				end
			end
			table.clear(mind.events)
			most = math.max(most, math.sqrt((mind.x - person.x) ^ 2 + (mind.z - person.z) ^ 2))
		end
		return math.huge, honks, most, mind
	end
	local bored, honks, far, mind = play(function() end, 60)
	assert(bored >= Kinds.Beak.keeps and bored < Kinds.Beak.keeps + 1, `it keeps it for {bored} s`)
	assert(honks >= 6, `only {honks} honks`)
	assert(far > 45, `it only got {far} studs away`)
	assert(mind.haul == nil, "it still thinks it has something")
	local caught = play(function(person: any, goose: any, now: number)
		if now > 6 then
			person.x, person.z = goose.x + 3, goose.z
		end
	end, 60)
	assert(caught >= 6 and caught < 6.5, `cornered after 6 s, it let go after {caught}`)
	local early = play(function(person: any, goose: any)
		person.x, person.z = goose.x + 3, goose.z
	end, 60)
	assert(early >= Kinds.Beak.grace and early < Kinds.Beak.grace + 0.6, `it let go after {early} s of somebody right beside it`)
	return `bored after {string.format("%.1f", bored)} s, {honks} honks, up to {math.round(far)} studs away`
end
