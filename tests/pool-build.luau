--!strict
-- The swimming pool as it is built, part by part, on the pretend server: that there is a floor under everybody, that the water is as deep
-- as the rules say, that nothing is in the way of a slide, a canal or the capsule, and that the tower can be climbed as the server thinks.
return function(maze: any, theatre: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local notes: { string } = {}
	local function check(rule: string, pass: any, note: string?)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
			if note and #notes < 40 and (failed[rule] or 0) < 5 then
				table.insert(notes, `{rule}: {note}`)
			end
		end
	end
	local here = theatre(true)
	here.services.MaterialService, here.services.Debris = here.make("MaterialService"), here.make("Debris")
	local V = here.Vector3
	local Pool = here.load("src/run/shared/Pool.luau")
	local Rooms = here.load("src/run/server/Maps/Rooms.luau")
	local Styles = here.load("src/run/server/Maps/Styles.luau")
	local Places = here.load("src/run/shared/Places.luau")
	local water: { any } = {}
	local ground = here.make("Terrain", "Terrain", here.workspace)
	;(ground :: any).FillBlock = function(_, at, size, what)
		table.insert(water, { at = at, size = size, what = what.Name })
	end
	check("slides begin on the floor upstairs", Styles.List.Pool.high + 2 == Pool.Slide.top)
	check("two floors", Places.Floors.Pool == 2)
	local total = 0
	for seed = 1, 5 do
		local map = Rooms.Build(here.CFrame.new(0, 10, 0), seed, nil, "Pool")
		local net = map.plan.pool
		-- Everything solid, in squares of 16 studs, by its corners
		local cells: { [string]: { any } } = {}
		for _, part in map.folder:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide ~= false then
				total += 1
				local reach = part.Size.Magnitude / 2
				local box = part.CFrame
				local r, u, l = box.RightVector * part.Size.X / 2, box.UpVector * part.Size.Y / 2, box.LookVector * part.Size.Z / 2
				local hx, hz = math.min(reach, math.abs(r.X) + math.abs(u.X) + math.abs(l.X)), math.min(reach, math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z))
				local p, hy = box.Position, math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y)
				local one = { part = part, box = box, half = part.Size / 2, name = part.Name, low = p.Y - hy - 10, high = p.Y + hy - 10 }
				for cx = (p.X - hx) // 16, (p.X + hx) // 16 do
					for cz = (p.Z - hz) // 16, (p.Z + hz) // 16 do
						local key = `{cx},{cz}`
						cells[key] = cells[key] or {}
						table.insert(cells[key], one)
					end
				end
			end
		end
		-- What is at this point? x, z: on the map of the ground floor. y: over the deck.
		local function hit(x: number, y: number, z: number, skip: { [string]: boolean }?): any
			x, z = x + 0.13, z + 0.17 -- never on the line between two parts
			local world = V.new(-x, y + 10, z)
			for _, one in cells[`{-x // 16},{z // 16}`] or {} do
				if y >= one.low - 0.01 and y <= one.high + 0.01 and not (skip and skip[one.name]) then
					local at = one.box:PointToObjectSpace(world)
					if math.abs(at.X) < one.half.X - 0.01 and math.abs(at.Y) < one.half.Y - 0.01 and math.abs(at.Z) < one.half.Z - 0.01 then
						return one
					end
				end
			end
			return nil
		end
		-- The height of the first solid thing under a point
		local function under(x: number, y: number, z: number, skip: { [string]: boolean }?): number?
			for down = 0, 26, 0.1 do
				if hit(x, y - down, z, skip) then
					return y - down + 0.05
				end
			end
			return nil
		end

		local foot = maze.walk(map.plan, maze.Body.Player)
		for at in foot do
			local x, z = (at - 1) % 181 * 2 - 180, (at - 1) // 181 * 2
			if (at * 7 + seed) % 5 ~= 0 then
				continue
			end
			local upstairs = z > 390
			local base = if upstairs then Pool.Slide.top else 0
			if map.place(V.new(x, 0, z)).Position.Y - 10 - base > 0.01 or map.place(V.new(x, 0, z)).Position.Y - 10 - base < -0.01 then
				continue -- on the stairs
			end
			local deep = if upstairs then 0 else Pool.depth(net, x + 0.13, z + 0.17)
			local found = under(x, base + 2, if upstairs then z - 400 else z)
			check("there is a floor under everybody, as deep as the rules say", found and math.abs(found - (base - deep - 0.1)) < 0.25, `seed {seed} at {x}, {z}: {found} instead of {base - deep}, {(hit(x, base + 2, if upstairs then z - 400 else z) or {}).name}`)
		end
		for x = net.basin.x - 33, net.basin.x + 33, 6 do
			for z = net.basin.z - 24, net.basin.z + 24, 3 do
				if (x - net.plug.x) ^ 2 + (z - net.plug.z) ^ 2 > 50 then
					local found = under(x, -1, z, { Ladder = true })
					check("the basin", found and math.abs(found + Pool.depth(net, x, z) + 0.1) < 0.3, `seed {seed} at {x - net.basin.x}, {z - net.basin.z}: {found}, {Pool.depth(net, x, z)}`)
				end
			end
		end
		-- The pump room has a way in, a floor and a roof. Its door fills the opening.
		for x = net.door.x - 3, net.door.x + 3 do
			for y = -13, -6 do
				check("the door is shut", hit(x, y, net.door.z + 0.5) and hit(x, y, net.door.z + 0.5).name == "PumpDoor", `{x - net.door.x}, {y}`)
				check("and nothing else is there", not hit(x, y, net.door.z + 0.5, { PumpDoor = true }))
			end
		end
		for x = net.pump.x - 10, net.pump.x + 10, 4 do
			check("a floor in the pump room", math.abs((under(x, -10, net.pump.z - 2) or 0) + 14.1) < 0.2)
			check("its roof is under the deck", hit(x, -4.6, net.pump.z) ~= nil and math.abs((under(x, 1, net.pump.z, { DivingTower = true }) or -9) + 0.8) < 0.9, `{x - net.pump.x}: {hit(x, -4.6, net.pump.z) ~= nil}, {under(x, 1, net.pump.z)}`)
		end
		-- Canals are free, all the way.
		for _, one in net.canals do
			for far = 0, one.long, 2 do
				for side = -3, 3, 1.5 do
					local x, z = one.a.x + one.dx * far + one.dz * side, one.a.z + one.dz * far + one.dx * side
					for y = -0.5, 5, 1 do
						local block = hit(x, y, z)
						check("nothing stands in a canal", not block or Pool.within(net.basin, x, z, 1), `seed {seed} {block and block.name} at {x}, {y}, {z}`)
					end
				end
			end
		end
		for x = -6, 6, 2 do
			for z = 1, 22, 2 do
				for y = 0.5, 8 do
					check("nothing in front of the capsule", not hit(x, y, z), `{hit(x, y, z) and hit(x, y, z).name}`)
				end
			end
		end
		-- Slides: the rails lie where the rules ride, and there is room for somebody who sits.
		check("three slides", #net.slides == 3)
		for index, slide in net.slides do
			local own = { SlideStraight = true, SlideCurve = true }
			for far = 0.5, Pool.whole(slide) - 0.5, 0.5 do
				local x, z, y, dx, dz = Pool.at(slide, far)
				for side = -1.5, 1.5, 1.5 do
					for up = 0.4, 3.6, 0.8 do
						local block = hit(x + dz * side, y + up, z - dx * side, own)
						check("nothing in the way of a slide", not block, `seed {seed} slide {index} at {far} of {slide.long}: {block and block.name}, {up} up`)
					end
				end
				local piece = nil
				for _, one in slide.chutes do
					piece = if far >= one.from then one else piece
				end
				if far > piece.from + 1.6 and far < piece.from + piece.long - 0.6 then
					if piece.kind == "Straight" then
						check("the way down lies in the trough", hit(x, y - 0.5, z) and not hit(x, y + 0.3, z), `seed {seed} slide {index} at {far}`)
						for _, side in { -3.25, 3.25 } do
							check("between its sides", hit(x + dz * side, y + 2, z - dx * side) ~= nil, `seed {seed} slide {index} at {far} {side}`)
						end
					else
						check("the curve is under it", hit(x, y - 0.6, z) ~= nil, `seed {seed} slide {index} at {far}`)
					end
				end
			end
			for far = Pool.whole(slide), Pool.whole(slide) + 3 do
				local x, z = Pool.at(slide, far)
				check("people land on the floor", math.abs((under(x, 2, z) or -9) + Pool.depth(net, x + 0.13, z + 0.17) + 0.1) < 0.2, `seed {seed} slide {index}: {under(x, 2, z)} {(hit(x, 1, z) or {}).name}`)
			end
			-- The curve: its model goes in at (8, 4, -4.5) and out at (-4.5, 1, 8), see JOINTS in solids.py
			for _, one in slide.chutes do
				if one.kind == "Curve" then
					local found = false
					for _, part in map.folder:GetDescendants() do
						if part.Name == "SlideCurve" and part:IsA("BasePart") then
							local foot = part.CFrame * here.CFrame.new(0, -2, 0)
							local from, to = foot * V.new(8, 4, -4.5), foot * V.new(-4.5, 1, 8)
							local ax, az, ay = Pool.at(slide, one.from)
							local bx, bz, by = Pool.at(slide, one.from + one.long - 0.001)
							found = found or ((from - V.new(-ax, ay + 10, az)).Magnitude < 0.1 and (to - V.new(-bx, by + 10, bz)).Magnitude < 0.1)
						end
					end
					check("the curve joins both ends", found)
				end
			end
		end
		-- The tower, and the board that comes off.
		local tower = nil :: any
		for _, thing in map.plan.things do
			tower = if thing.kind == "DivingTower" then thing else tower
		end
		local stood = 0
		for x = tower.x - 13, tower.x + 13, 1.5 do
			for z = tower.z - 13, tower.z + 13, 1.5 do
				for _, y in { 3, 9, 13, 18, 25, 30, 37 } do
					local says = map.deck(x + 0.13, z + 0.17, y)
					if says and not hit(x, says + 1, z) then
						local really = under(x, says + 1, z)
						stood += 1
						check("the server knows where somebody stands on the tower", really and math.abs(really - says) < 0.5, `seed {seed} at {x - tower.x}, {y}, {z - tower.z}: {says}, really {really}, turn {tower.turn}`)
					end
				end
			end
		end
		check("one can stand on it", stood > 100)
		local boards = net.tower * -6
		check("the boards hang over the water", map.deck(tower.x + boards, tower.z, 13) == 12 and map.deck(tower.x + boards, tower.z, 25) == 24 and Pool.depth(net, tower.x + boards, tower.z) > 4)
		check("the highest board", map.deck(tower.x + boards, tower.z, 37) == 36)
		map.pool.top:SetAttribute("Broken", 1)
		check("and it is gone when it is broken", map.deck(tower.x + boards, tower.z, 37) ~= 36)
		check("the pump room is a floor of its own", map.deck(net.pump.x, net.pump.z, -12) == -14 and map.deck(net.pump.x, net.pump.z, 2) == nil)

		-- Water
		check("the basin is filled", #water == 1 and water[1].what == "Water" and water[1].size.X == 70 and math.abs(water[1].at.Y + water[1].size.Y / 2 - 10 + Pool.Top) < 0.01)
		map.pool.set(0.5)
		check("it sinks", water[2].what == "Air" and map.pool.height(net.plug.x, net.plug.z) < -8)
		map.pool.set(0)
		check("it is gone", map.pool.height(net.plug.x, net.plug.z) == -14)
		map.pool.set(1)
		check("it is back", water[#water].what == "Water" and map.pool.height(net.plug.x, net.plug.z) > -3)
		for i = 1, #map.pool.plates do
			for j = i + 1, #map.pool.plates do
				local a, b = map.pool.plates[i], map.pool.plates[j]
				local gap = a.Position - b.Position
				check("no water twice", math.abs(gap.X) >= (a.Size.X + b.Size.X) / 2 - 0.01 or math.abs(gap.Z) >= (a.Size.Z + b.Size.Z) / 2 - 0.01)
			end
		end
		map.folder:Destroy()
		check("no water is left behind", water[#water].what == "Air")
		table.clear(water)
	end
	if next(failed) then
		local list = {}
		for rule, count in failed do
			table.insert(list, `{count} times: {rule}`)
		end
		table.sort(list)
		error(`{table.concat(list, "\n")}\n{table.concat(notes, "\n")}`, 0)
	end
	return `{checks} checks on 5 buildings of {total // 5} solid parts each, all pass`
end
