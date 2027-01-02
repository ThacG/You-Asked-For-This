--!strict
-- How vehicles feel, and whether the screen of the driver and the server agree: a pretend line with delay, jitter and lost messages.
return function(run: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local function near(a: number, b: number, by: number?): boolean
		return math.abs(a - b) < (by or 0.01)
	end
	local get = require :: any
	local Vehicles, Pilot, Moon, Tractor = get(run.Vehicles), get(run.Pilot), get(run.Moon), get(run.Tractor)
	local function never(): boolean
		return false
	end

	-- Speed and steering -------------------------------------------------------------------------------------------
	for id, row in Vehicles.List do
		for _, fps in { 20, 30, 60, 240 } do
			local function say(rule: string): string
				return `{id} at {fps}: {rule}`
			end
			local dt, speed, seconds = 1 / fps, 0, 0
			local first = Vehicles.pace(row, 0, 1, dt)
			check(say("it answers in the same frame"), first > 0)
			while speed < row.top - 0.01 and seconds < 10 do
				local new = Vehicles.pace(row, speed, 1, dt)
				check(say("never faster than allowed"), new <= row.top + 1e-6 and new >= speed)
				speed, seconds = new, seconds + dt
			end
			check(say("top speed after one to four seconds"), seconds > 1 and seconds < 4)
			local function stops(gas: number): number
				local now, far = row.top, 0
				while now > 0.01 do
					now = math.max(0, Vehicles.pace(row, now, gas, dt))
					far += now * dt
				end
				return far
			end
			check(say("braking is much shorter than rolling out"), stops(-1) < stops(0) * 0.5 and stops(-1) > 2)
			check(say("half the gas is half the speed"), (function()
				local now = 0
				for _ = 1, fps * 6 do
					now = Vehicles.pace(row, now, 0.5, dt)
				end
				return near(now, row.top / 2, 0.01)
			end)())
			local back = 0
			for _ = 1, fps * 4 do
				back = Vehicles.pace(row, back, -1, dt)
			end
			check(say("slower backwards"), near(back, -row.back, 0.01))
			local wheel, frames = 0, 0
			while wheel < 1 and frames < 1000 do
				wheel, frames = Vehicles.wheel(wheel, 1, dt), frames + 1
			end
			check(say("the wheel is round in a quarter of a second"), near(frames * dt, 1 / Vehicles.Wheel.go, dt + 0.001))
		end
		check("nothing turns on the spot", Vehicles.turn(row, 0, 1) == 0)
		check("right is right, and the other way in reverse", Vehicles.turn(row, 10, 1) > 0 and Vehicles.turn(row, -8, 1) < 0)
		check("a wider bend at speed", Vehicles.turn(row, row.top, 1) / row.top < Vehicles.turn(row, 5, 1) / 5 * 0.75)
	end
	check("the outer wheel rolls further", Vehicles.roll(10, 0.2, 4, 2) > Vehicles.roll(10, 0.2, -4, 2) and near(Vehicles.roll(2 * math.pi * 2, 0, 3, 2), 2 * math.pi))
	check("who rides what", select(1, Vehicles.of("RoverSeat")) == "Rover" and select(2, Vehicles.of("Drive")) == true and Vehicles.of("Duck") == nil and Vehicles.of(nil) == nil)
	check("only numbers", Vehicles.input(5) == 1 and Vehicles.input(-0.5) == -0.5 and Vehicles.input("1") == nil and Vehicles.input(0 / 0) == nil and Vehicles.input(math.huge) == nil)
	check("only newer messages", Vehicles.newer(3, 2) and not Vehicles.newer(2, 2) and not Vehicles.newer(2.5, 2) and not Vehicles.newer(nil, 0) and not Vehicles.newer(0 / 0, 0) and not Vehicles.newer(1e12, 0))

	-- The body -----------------------------------------------------------------------------------------------------
	for _, fps in { 10, 30, 240 } do
		local sway, most = Vehicles.sway(), 0
		for i = 1, fps * 6 do
			Vehicles.lean(sway, 1 / fps, if i % fps < fps / 2 then 50 else -50, if i % (fps * 2) < fps then 40 else -40, if i % 3 == 0 then 20 else -20)
			most = math.max(most, math.abs(sway.pitch), math.abs(sway.roll))
			check("the springs hold at every frame rate", math.abs(sway.pitch) < 0.09 and math.abs(sway.roll) < 0.11 and math.abs(sway.up) < 0.45)
		end
		check("it does sway", most > 0.01)
		for _ = 1, fps * 3 do
			Vehicles.lean(sway, 1 / fps, 0, 0, 0)
		end
		check("and comes to rest", math.abs(sway.pitch) + math.abs(sway.roll) + math.abs(sway.up) < 0.001)
		Vehicles.lean(sway, 1 / fps, 50, 40, 20, true)
		check("held still when asked", sway.pitch == 0 and sway.roll == 0 and sway.up == 0)
	end
	local nose, out = Vehicles.sway(), Vehicles.sway()
	for _ = 1, 30 do
		Vehicles.lean(nose, 1 / 60, 24, 0, 0)
		Vehicles.lean(out, 1 / 60, 0, 30, 0)
	end
	check("gas lifts the nose, a right bend leans it to the left", nose.pitch > 0 and out.roll < 0)

	-- What travels ----------------------------------------------------------------------------------------------------
	local sample = { t = 1234567.25, x = -12.5, z = 200.125, yaw = 1.5, speed = -3.25, wheel = 0.5, ack = 17, held = 0.1, stop = -1, bend = -2, high = 4.5 }
	local same = Vehicles.read(Vehicles.pack(sample))
	for name, value in sample do
		check("a message arrives whole", same and near(same[name], value, 0.006))
	end
	check("nonsense is no message", Vehicles.read("1;2;3") == nil and Vehicles.read(5) == nil and Vehicles.read("a;b;c;d;e;f;g;h;i;j;k") == nil and Vehicles.read(nil) == nil)

	-- Passengers and onlookers see it glide, at 30 messages a second of uneven age.
	do
		local film, dice = {}, Random.new(4)
		local rover = Moon.rover(0, 0, 0)
		local post, t, last, arrived = {} :: { any }, 100, nil :: any, 0
		for tick = 1, 60 * 6 do
			t += 1 / 60
			if tick % 2 == 0 then
				Moon.drive(rover, 1 / 30, math.sin(tick / 40), 1, never)
				table.insert(post, { at = t + 0.03 + dice:NextNumber() * 0.04, one = { t = t, x = rover.x, z = rover.z, yaw = rover.yaw, speed = rover.speed, wheel = rover.wheel, ack = 0, held = 0, stop = 0, bend = 0, high = 0 } })
			end
			for i = #post, 1, -1 do
				if post[i].at <= t then
					Vehicles.film(film, table.remove(post, i).one)
					arrived += 1
				end
			end
			local now = Vehicles.look(film, t - Vehicles.Late)
			if now and last and tick > 30 then
				local step = math.sqrt((now.x - last.x) ^ 2 + (now.z - last.z) ^ 2)
				check("no jump for onlookers", step <= 34 / 60 * 1.25 and step >= last.speed / 60 * 0.6)
			end
			last = now
		end
		check("they arrived", arrived > 100)
		local stand = { t = 500, x = 0, z = 0, yaw = 0, speed = 0, wheel = 0, ack = 0, held = 0, stop = 0, bend = 0, high = 0 }
		film = {}
		Vehicles.film(film, stand)
		local go = table.clone(stand)
		go.t, go.z = 510, 3
		Vehicles.film(film, go)
		check("after a rest it leaves from where it stood", near((Vehicles.look(film, 509.9) :: any).z, 0) and near((Vehicles.look(film, 510) :: any).z, 3))
	end

	-- A driver on a line with delay ------------------------------------------------------------------------------------
	local worst = 0
	for id in Vehicles.List do
		for _, line in { { lag = 0.01, lost = 0 }, { lag = 0.06, lost = 0.05 }, { lag = 0.15, lost = 0.1 } } do
			for _, fps in { 30, 60, 144 } do
				local function say(rule: string): string
					return `{id}, {line.lag * 1000} ms, {fps} fps: {rule}`
				end
				local dice = Random.new(7)
				local start = { t = 0, x = 0, z = 100, yaw = 0.4, speed = 0, wheel = 0, ack = 0, held = 0, stop = 0, bend = 0.4, high = 0 }
				-- The server, as MoonActs and FarmActs do it
				local rig: any = if id == "Tractor" then Tractor.new(0, 100, 0.4, never) else Moon.rover(0, 100, 0.4)
				rig.fuel = math.huge
				local theirs = { steer = 0, gas = 0, ack = 0, ackAt = 0, time = 0, due = 0, beat = if id == "Tractor" then Tractor.Beat else 1 / 30 }
				local wall = math.huge -- nothing goes beyond this z
				local function solid(_: number, z: number): boolean
					return z > wall
				end
				local pilot = Pilot.new(id, start, 0, 0)
				local up, down = {} :: { any }, {} :: { any }
				local t, drawn, off, sentCount = 0, nil :: any, 0, 0
				local function go(seconds: number, want: (number) -> (number, number), watch: ((any, any) -> ())?)
					for _ = 1, math.floor(seconds * fps + 0.5) do
						local dt = 1 / fps
						t += dt
						for i = #down, 1, -1 do
							if down[i].at <= t then
								local error_ = Pilot.hear(pilot, (Vehicles.read(down[i].text) :: any), t)
								off = math.max(off, error_ or 0)
								table.remove(down, i)
							end
						end
						local steer, gas = want(t)
						local number = Pilot.step(pilot, t, dt, steer, gas, never)
						if number then
							sentCount += 1
							if dice:NextNumber() >= line.lost then
								table.insert(up, { at = t + line.lag + dice:NextNumber() * 0.015, steer = steer, gas = gas, number = number })
							end
						end
						for i = #up, 1, -1 do
							local one = up[i]
							if one.at <= t then
								if Vehicles.newer(one.number, theirs.ack) then
									theirs.steer, theirs.gas, theirs.ack, theirs.ackAt = one.steer, one.gas, one.number, theirs.time
								end
								table.remove(up, i)
							end
						end
						theirs.due += dt
						while theirs.due >= theirs.beat do
							theirs.due -= theirs.beat
							theirs.time += theirs.beat
							local was, stop = rig.speed, 0
							if id == "Tractor" then
								local done = Tractor.step(rig, theirs.beat, theirs.steer, theirs.gas, solid, never)
								stop = if done == "Bump" then math.sign(if was ~= 0 then was else theirs.gas) else 0
							else
								Moon.drive(rig, theirs.beat, theirs.steer, theirs.gas, solid, Vehicles.List[id])
								stop = rig.stop
							end
							table.insert(down, { at = t + line.lag + dice:NextNumber() * 0.015, text = Vehicles.pack({ t = t, x = rig.x, z = rig.z, yaw = rig.yaw, speed = rig.speed, wheel = rig.wheel, ack = theirs.ack, held = theirs.time - theirs.ackAt, stop = stop, bend = rig.tyaw or 0, high = 0 }) })
						end
						Pilot.ease(pilot.slip, dt)
						local now = Pilot.shown(pilot)
						if drawn and watch then
							watch(now, drawn)
						end
						drawn = now
					end
				end
				local row = Vehicles.List[id]
				local z = pilot.rig.z
				go(1 / fps, function()
					return 0, 1
				end)
				check(say("it moves in the very first frame"), pilot.rig.z > z)
				go(8, function(now)
					return math.sin(now * 1.3), if now % 5 < 4 then 1 else -0.3
				end, function(now, last)
					local step = math.sqrt((now.x - last.x) ^ 2 + (now.z - last.z) ^ 2)
					check(say("no jerk for the driver"), step < row.top / fps * 1.45 + 0.03)
					check(say("no jerk of the view"), math.abs(Vehicles.fold(now.yaw - last.yaw)) < 3 / fps)
				end)
				worst = math.max(worst, off)
				check(say(`the two agree within two studs, not {math.round(off * 10) / 10}`), off < 2)
				check(say("no more messages than the server takes"), sentCount / 8 < 29)
				go(3, function()
					return 0, 0
				end)
				check(say("both stand in the same place"), rig.speed == 0 and math.sqrt((rig.x - drawn.x) ^ 2 + (rig.z - drawn.z) ^ 2) < 0.15 and math.abs(Vehicles.fold(rig.yaw - drawn.yaw)) < 0.02)
				go(1.5, function()
					return 0, -1
				end)
				go(3, function()
					return 0, 0
				end)
				check(say("also after going backwards"), math.sqrt((rig.x - drawn.x) ^ 2 + (rig.z - drawn.z) ^ 2) < 0.3)
				-- A wall only the server knows
				wall = rig.z + 40
				local deepest = 0
				go(8, function()
					return 0, 1
				end, function(now)
					deepest = math.max(deepest, now.z + math.abs(math.cos(now.yaw)) * row.long - wall)
				end)
				if math.cos(rig.yaw) > 0.4 then
					check(say("it is held at the wall, not deep inside it"), deepest < 2 + row.top * (line.lag * 2 + 0.1))
					local rest = drawn
					go(1, function()
						return 0, 1
					end)
					check(say("and does not tremble there"), math.abs(rest.z - drawn.z) + math.abs(rest.x - drawn.x) < 0.2)
				end
				z = drawn.z
				local x = drawn.x
				go(0.1, function()
					return 0, -1
				end)
				check(say("backwards it gets away at once"), math.sqrt((drawn.x - x) ^ 2 + (drawn.z - z) ^ 2) > 0.02)
			end
		end
	end

	return `{checks} checks, the line was off by {math.round(worst * 100) / 100} studs at most, {#failed} failed` .. (if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else "")
end
