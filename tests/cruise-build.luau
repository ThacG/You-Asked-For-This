--!strict
-- The cruise ship as it is built, part by part, on the pretend server: that there is a floor under everybody on all three decks, that the
-- grand stairs and the way into the hold can be walked as the server thinks, that nobody gets off the open deck, and that the
-- chandelier has room to swing.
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
	here.make("Terrain", "Terrain", here.workspace)
	here.stand("src/run/server/Services/CapsuleService.luau", { Threshold = here.CFrame.new(0, 10, 0), Origin = here.CFrame.new(0, 10, -10) })
	local Cruise = here.load("src/run/shared/Cruise.luau")
	local Rooms = here.load("src/run/server/Maps/Rooms.luau")
	local ShipHall = here.load("src/run/server/Maps/ShipHall.luau")
	local Floor = here.load("src/run/server/Floor.luau")
	local Styles = here.load("src/run/server/Maps/Styles.luau")
	local Places = here.load("src/run/shared/Places.luau")
	check("decks lie as far apart as the rules say", Styles.List.Cruise.high + 2 == Cruise.Lift)
	check("three floors", Places.Floors.Cruise == 3)
	local total, built = 0, 0
	for seed = 1, 5 do
		local flat, dressed = seed == 4, seed == 5 -- one for something that is too big for a ceiling, and the last one with its models
		if dressed then
			local set = here.make("Folder", "CruisePieces", here.replicated)
			for kind in here.load("src/run/shared/ShipPieces.luau") do
				local names = { kind }
				for _, one in here.load("src/run/shared/Furniture.luau").List[kind].moving or {} do
					table.insert(names, one[1])
				end
				for _, name in names do
					if not set:FindFirstChild(name) and kind ~= "ShipVoid" and kind ~= "ShipHatch" then
						local part = here.make("Part", name, set)
						part.Size, part.CanCollide = V.one, false
						part:SetAttribute("Centre", V.new(1, 2, 0))
						part:SetAttribute("Surface", "Body")
					end
				end
			end
			for _, name in { "ShipDoorPost", "ShipDoorBeam", "ShipGlobeLamp", "ShipLampArm", "ShipPartyLitter", "ShipDeckLitter", "Feed" } do
				local part = here.make("Part", name, set)
				part.Size, part.CanCollide = V.one, false
				part:SetAttribute("Centre", V.new(0, 0, 0))
				part:SetAttribute("Surface", if name == "ShipGlobeLamp" then "Glow_warm" else "Body")
			end
		end
		local map = Rooms.Build(here.CFrame.new(0, 10, 0), seed, if flat then { flat = true } else nil, "Cruise")
		built += 1
		local net = map.plan.ship
		local cells: { [string]: { any } } = {}
		for _, part in map.folder:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide ~= false then
				total += 1
				local box = part.CFrame
				local r, u, l = box.RightVector * part.Size.X / 2, box.UpVector * part.Size.Y / 2, box.LookVector * part.Size.Z / 2
				local hx, hz, hy = math.abs(r.X) + math.abs(u.X) + math.abs(l.X), math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z), math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y)
				local p = box.Position
				local one = { box = box, half = part.Size / 2, name = part.Name, low = p.Y - hy - 10, high = p.Y + hy - 10 }
				for cx = (p.X - hx) // 16, (p.X + hx) // 16 do
					for cz = (p.Z - hz) // 16, (p.Z + hz) // 16 do
						local key = `{cx},{cz}`
						cells[key] = cells[key] or {}
						table.insert(cells[key], one)
					end
				end
			end
		end
		local function hit(x: number, y: number, z: number): any -- x, z: on the ground plan. y: over the deck of the capsule
			x, z = x + 0.13, z + 0.17
			local world = V.new(-x, y + 10, z)
			for _, one in cells[`{-x // 16},{z // 16}`] or {} do
				if y >= one.low - 0.01 and y <= one.high + 0.01 then
					local at = one.box:PointToObjectSpace(world)
					if math.abs(at.X) < one.half.X - 0.01 and math.abs(at.Y) < one.half.Y - 0.01 and math.abs(at.Z) < one.half.Z - 0.01 then
						return one
					end
				end
			end
			return nil
		end
		local function under(x: number, y: number, z: number): number?
			for down = 0, 30, 0.1 do
				if hit(x, y - down, z) then
					return y - down + 0.05
				end
			end
			return nil
		end

		-- A floor under everybody, and room for a head over it.
		local foot = maze.walk(map.plan, maze.Body.Player)
		local wells: { any } = map.plan.stairs or {}
		for at in foot do
			if (at * 7 + seed) % 7 ~= 0 then
				continue
			end
			local x, z = (at - 1) % 181 * 2 - 180, (at - 1) // 181 * 2
			local k = (z + 20) // 400
			local base = if k == net.lower then -19 elseif k == net.upper then 19 else 0
			if math.abs(map.place(V.new(x, 0, z)).Position.Y - 10 - base) > 0.01 then
				continue -- on the stairs
			end
			local found = under(x, base + 2, z - k * 400)
			check("there is a floor under everybody", found and math.abs(found - (base - 0.1)) < 0.25, `seed {seed} at {x}, {z}: {found} instead of {base}, {(hit(x, base + 2, z - k * 400) or {}).name}`)
			check("nobody bumps a head", not hit(x, base + 5, z - k * 400), `seed {seed} at {x}, {z}: {(hit(x, base + 5, z - k * 400) or {}).name}`)
			-- The server finds the same deck again.
			local mapX, mapZ = Floor.map(V.new(-x, base + 10 + 3, z - k * 400))
			check("the server knows the deck", math.abs(mapX - x) < 0.01 and math.abs(mapZ - z) < 0.01, `{x} {z}: {mapZ}`)
		end

		-- Up the grand stairs and onto the gallery, on both flights, one stud at a time.
		for _, side in { -1, 1 } do
			for _, aside in { -4, 0, 4 } do
				local before = 0
				for v = 46, 4, -1 do
					local x, z = ShipHall.at(net, side * (Cruise.flight(v - 10) + aside), v)
					local y = under(x, before + 3, z)
					check("the grand stairs have no gap and no step too high", y and y - before < 1.2 and y - before > -0.3, `seed {seed} {side} {aside} {v}: {y} after {before}`)
					if y then
						if v > 11 then
							check("the server knows how high they are", math.abs(Floor.at(V.new(-x, y + 10 + 3, z)) - 10 - y) < 0.9, `{v}: {Floor.at(V.new(-x, y + 13, z)) - 10} {y}`)
						end
						check("free over the stairs", not hit(x, y + 2, z) and not hit(x, y + 5, z), `seed {seed} {v}: {(hit(x, y + 5, z) or {}).name}`)
						before = y
					end
				end
				for far = 1, 29 do -- the railings stand on both sides of it
					local middle, half = Cruise.flight(far)
					local stopped = false
					for off = -0.8, 0.8, 0.2 do
						local x, z = ShipHall.at(net, side * (middle + (if aside < 0 then -half else half) + off), 10 + far)
						stopped = stopped or hit(x, 19 - 19 * far / 30 + 2, z) ~= nil
					end
					check("a railing along the grand stairs", stopped, `seed {seed} {side} {aside} {far}`)
				end
				check("they end on the gallery", math.abs(before - 18.9) < 0.1, tostring(before))
			end
		end
		-- Round the gallery.
		for u = -35, 35 do
			for _, v in { 5, 75 } do
				local x, z = ShipHall.at(net, u, v)
				check("the gallery goes all the way round", math.abs((under(x, 21, z) or 0) - 18.9) < 0.1, `{u} {v} {under(x, 21, z)}`)
			end
			local x, z = ShipHall.at(net, u, 40)
			if math.abs(u) < 29 then
				check("its middle is open", not hit(x, 18.5, z))
			end
		end
		for v = 12, 68 do
			for _, u in { -30, 30 } do
				local x, z = ShipHall.at(net, u, v)
				check("a railing round the hole", hit(x, 21, z) ~= nil, `{u} {v}`)
			end
		end

		-- Down into the hold, between the two flights.
		if flat then
			local x, z = ShipHall.at(net, 0, 25)
			check("the way down is closed", math.abs((under(x, 2, z) or -9)) < 0.3)
			check("no deck below and none above", #(map.plan.storeys or { 0 }) == 1 and map.ship.wheel == nil)
		else
			for _, aside in { -4, 0, 4 } do
				local before = 0
				for v = 42, 6, -1 do
					local x, z = ShipHall.at(net, aside, v)
					local y = under(x, before + 3, z)
					check("the way down has no gap and no step", y and math.abs(y - before) < 1.2, `seed {seed} {aside} {v}: {y} after {before}`)
					if y then
						check("free over the way down", not hit(x, y + 2, z) and not hit(x, y + 5, z), `seed {seed} {aside} {v}: {y} {(hit(x, y + 5, z) or hit(x, y + 2, z) or {}).name}`)
						if y < -1 then
							local _, mapZ = Floor.map(V.new(-x, y + 13 - 2, z))
							check("whoever is on it is in the hold", (mapZ + 20) // 400 == net.lower or y > -3, `{y} {mapZ}`)
						end
						before = y
					end
				end
				check("it ends in the hold", math.abs(before + 19.1) < 0.1, tostring(before))
			end
			-- From the open deck nobody falls into the sea, not even with a jump of 15 studs.
			local room = nil :: any
			for _, one in map.plan.rooms do
				if one.storey == net.upper and one.kind ~= "Stairs" and one.kind ~= "Gallery" then
					room = one
					for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
						for y = 20, 35, 5 do
							local stopped, x, z = false, one.box.x, one.box.z - 800
							for _ = 1, 400 do
								x, z = x + way[1] * 0.9, z + way[2] * 0.9
								stopped = stopped or hit(x, y, z) ~= nil
							end
							check("nobody gets off the open deck", stopped, `seed {seed} {one.kind} {way[1]} {way[2]} {y}`)
						end
					end
				end
			end
			check("the deck is open to the sky", map.sky(room.box.z) and not map.sky(room.box.z - 400) and not map.sky(room.box.z - 800))
			check("one roof over the ballroom, and it is found from below", map.over(net.hall.x, net.hall.z) == net.hall.z + 800)
		end
		check("all that can be used is there", map.ship.safe and #map.ship.domes == 6 and #map.ship.holes >= 4 and map.ship.guest and map.ship.stage and #map.ship.pumps == (if flat then 0 else 2), `{#map.ship.domes} {#map.ship.pumps}`)
		check("the whale of this hall is its chandelier", map.whale and map.whale.kind == "ShipChandelier" and map.whale.high > 10)

		-- The chandelier and whoever stands on it never touch anything.
		for offset = -Cruise.Light.wide, Cruise.Light.wide, 3 do
			for seat = 1, 4 do
				local across, along, high = Cruise.seat(offset, seat)
				for up = 0.2, 6, 1.4 do
					local block = hit(net.hall.x + across, high + up, net.hall.z + along)
					check("room to swing", not block, `seed {seed} {offset} seat {seat}: {block and block.name} {up}`)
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
		if dressed then -- the frames of the openings, the lamps and the litter of the ship, all the right way round
			local found: { [string]: { any } } = {}
			for _, part in map.folder:GetDescendants() do
				if part:IsA("BasePart") then
					found[part.Name] = found[part.Name] or {}
					table.insert(found[part.Name], part)
				end
			end
			local wide = 0
			for _, link in map.plan.links do
				wide += if link.kind == "Wide" then 1 else 0
			end
			check("a frame round every wide opening", wide > 0 and #(found.ShipDoorBeam or {}) == wide and #(found.ShipDoorPost or {}) == wide * 2 and not found.Post)
			for _, post in found.ShipDoorPost or {} do
				local near = math.huge
				for _, beam in found.ShipDoorBeam or {} do
					local way = beam.Position - post.Position
					if math.abs(way.Y) < 14 and math.abs(way.Y) > 11 and V.new(way.X, 0, way.Z).Magnitude < 14 then
						near = math.min(near, (V.new(way.X, 0, way.Z).Unit - post.CFrame.RightVector).Magnitude)
					end
				end
				check("the post of an opening looks into it", near < 0.05)
			end
			check("four lamps on the wall of the gallery", #(found.ShipLampArm or {}) == 4)
			local heart = V.new(-net.hall.x, 0, net.hall.z)
			for _, arm in found.ShipLampArm or {} do
				local way = heart - arm.Position
				check("they look into the ballroom", -arm.CFrame.LookVector:Dot(way) > 38)
			end
			local hung = 0
			for _, lamp in found.Lamp or {} do
				hung += if lamp:FindFirstChildOfClass("PointLight") and math.abs(lamp.Position.X - heart.X) < 41 and math.abs(lamp.Position.Z - heart.Z) < 41 and lamp.Size.Y == 1 then 1 else 0
			end
			check("eight lamps shine in the ballroom", hung >= 8, `{hung}`)
			for _, one in found.Feed or {} do
				check("the sack of corn is only in the hold", one.Position.Y < 5)
			end
			for _, name in { "ShipPartyLitter", "ShipDeckLitter" } do
				for _, one in found[name] or {} do
					check("the party was not in the hold", one.Position.Y > 5)
				end
			end
			check("the ship has its own litter", #(found.ShipPartyLitter or {}) + #(found.ShipDeckLitter or {}) > 0)
		end
		if dressed then -- what moves is there, and the blocks that only stop people are not seen
			local seen: { [string]: number } = {}
			for _, part in map.folder:GetDescendants() do
				if part:IsA("BasePart") then
					seen[part.Name] = (seen[part.Name] or 0) + 1
					if part.Name == "BuffetJelly" then
						check("the jelly of the model trembles too", part:HasTag("ShipJelly"))
					end
					check("the railings of the stairs are the model's", part.Name ~= "Rail" or part.Position.Y < 9 or math.abs(-part.Position.X - net.hall.x) > 31 or math.abs(part.Position.Z - net.hall.z) > 31 or part.Transparency == 1, `{part.Position}`)
				end
			end
			for _, name in { "ShipWheel", "ShipLever", "EnginePiston", "EngineCrank", "PumpHandle", "StageDrums", "StageSax", "StageBass", "BuffetJelly", "CabinLeaf", "SafeDoor", "DomeLid", "PortholeGlass", "BrassRail" } do
				check("every moving part is on board", seen[name], name)
			end
			check("two levers and three pistons", seen.ShipLever == 2 * (seen.ShipWheel or 0) and seen.EnginePiston == 3 * (seen.EngineCrank or 0), `{seen.ShipLever} {seen.EnginePiston}`)
		end
		local home = map.gate(map.folder, map.plan.shifts[1].wall)
		check("a door fills its opening", home:FindFirstChild("Stop") and math.max(home.Stop.Size.X, home.Stop.Size.Z) == math.max(map.plan.shifts[1].wall.w, map.plan.shifts[1].wall.d))
		map.folder:Destroy()
	end
	if next(failed) then
		local list = {}
		for rule, count in failed do
			table.insert(list, `{count} times: {rule}`)
		end
		table.sort(list)
		error(`{table.concat(list, "\n")}\n{table.concat(notes, "\n")}`, 0)
	end
	return `{checks} checks on {built} ships of {total // built} solid parts each, all pass`
end
