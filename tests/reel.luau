--!strict
-- Short films as data: what Reel works out from the time, and that a server always hears the end of one. With made-up films. See Notes.reel.
return function(theatre: any): string
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local good, problem = pcall(fn)
		if good then
			passed += 1
		else
			table.insert(failed, `{name}: {problem}`)
		end
	end
	local function eq(got: any, want: any)
		if got ~= want then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local function near(got: number, want: number)
		if math.abs(got - want) > 1e-3 then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local Reel = theatre(false).load("src/common/shared/Reel.luau")
	local here = theatre(false)
	local CF, V = here.CFrame.new, here.Vector3.new
	local function film(more: any?): any
		local raw: any = { length = 10, shots = { { t = 4, from = CF(0, 0, 10), ease = "Linear" }, { t = 0, from = CF(0, 0, 0), to = CF(8, 0, 0), fov = 60, till = 40, ease = "Linear" } } }
		for key, value in more or {} do
			raw[key] = value
		end
		return raw
	end

	test("only what can be played", function()
		for _, bad in { 4, "x", {}, { length = 3 }, { length = 0 / 0, shots = { { t = 0, from = CF(0, 0, 0) } } }, { length = -1, shots = {} }, { length = 5, shots = {} }, { length = 5, shots = { { t = 0 } } } } :: { any } do
			eq(Reel.clean(bad), nil)
		end
		local good = Reel.clean(film({ length = 900, lines = { { t = 5, seconds = 1, text = "b" }, { t = 1, seconds = 1, text = "a" }, "x" } }))
		eq(good.length, Reel.Most.length); eq(good.shots[1].t, 0); eq(#good.lines, 2); eq(good.lines[1].text, "a"); eq(#good.set, 0)
	end)
	test("the camera goes from shot to shot, and stands still for whoever wants that", function()
		local one = Reel.clean(film())
		local at, fov = Reel.camera(one, 2)
		near(at.X, 4); near(fov, 50)
		near(Reel.camera(one, 3.999).X, 7.998); near(Reel.camera(one, 4).Z, 10); near(Reel.camera(one, 99).Z, 10)
		near(Reel.camera(one, 0.1, true).X, 4); near(Reel.camera(one, 3.9, true).X, 4)
	end)
	test("each side of a thing goes from key to key on its own", function()
		local row = { at = CF(0, 0, 0), clear = 1, keys = { { t = 2, at = CF(10, 0, 0), ease = "Linear" }, { t = 4, clear = 0, ease = "Linear" }, { t = 6, at = CF(10, 6, 0), ease = "Linear" }, { t = 8, size = V(3, 3, 3), ease = "Hold" } } }
		near(Reel.look(row, 0).at.X, 0); near(Reel.look(row, 1).at.X, 5); near(Reel.look(row, 1).clear, 0.75)
		near(Reel.look(row, 4).at.Y, 3); near(Reel.look(row, 5).clear, 0); near(Reel.look(row, 7.9).size.X, 1); near(Reel.look(row, 8).size.X, 3); near(Reel.look(row, 50).at.Y, 6)
		near(Reel.look({}, 3).clear, 0); near(Reel.look({}, 3).glow, 1)
	end)
	test("lines, fades and light", function()
		local one = Reel.clean(film({ lines = { { t = 1, seconds = 2, text = "a" } }, covers = { { t = 0, clear = 0 }, { t = 2, clear = 1 }, { t = 8, clear = 1 }, { t = 10, clear = 0 } } }))
		eq(Reel.line(one, 0.9), nil); eq(Reel.line(one, 1).text, "a"); eq(Reel.line(one, 3), nil)
		near(Reel.cover(one, 0), 0); near(Reel.cover(one, 1), 0.5); near(Reel.cover(one, 5), 1); near(Reel.cover(one, 9), 0.5); near(Reel.cover(one, 11), 0)
		near(Reel.cover(Reel.clean(film()), 5), 1); eq(Reel.light(one, 3), nil)
	end)
	local function stage(count: number): (any, any, any, { any })
		local h = theatre(false)
		local Notes = h.load("src/common/server/Notes.luau")
		Notes.start()
		local crew = {}
		for i = 1, count do
			crew[i] = h.join(i, `P{i}`)
		end
		return h, Notes, h.replicated:FindFirstChild("Notes"), crew
	end
	test("it is over when everybody is through, and only once", function()
		local h, Notes, remote, crew = stage(2)
		local times = 0
		local id = Notes.reel(crew, film(), function()
			times += 1
		end)
		eq(#h.post(crew[1], "Notes"), 1)
		remote.OnServerEvent:Fire(crew[1], id + 5); remote.OnServerEvent:Fire(crew[1], "x"); remote.OnServerEvent:Fire(crew[1], nil); remote.OnServerEvent:Fire(crew[1], id); remote.OnServerEvent:Fire(crew[1], id)
		eq(times, 0)
		remote.OnServerEvent:Fire(crew[2], id); eq(times, 1)
		h.run(60); eq(times, 1); eq(#h.errors, 0)
	end)
	test("somebody who leaves, and a device that never answers", function()
		local h, Notes, remote, crew = stage(2)
		local times = 0
		local id = Notes.reel(crew, film(), function()
			times += 1
		end)
		remote.OnServerEvent:Fire(crew[1], id); h.quit(crew[2]); eq(times, 1)
		Notes.reel({ crew[1] }, film(), function()
			times += 1
		end)
		h.run(12); eq(times, 1); h.run(6); eq(times, 2)
		Notes.reel({}, film(), function()
			times += 1
		end)
		eq(times, 3)
	end)
	test("its own models come with it and go again", function()
		local h, Notes, remote, crew = stage(1)
		local raw = film()
		local id = Notes.reel(crew, raw, nil, { h.make("Model", "Teapot") })
		local sent = h.post(crew[1], "Notes")[1][1]
		eq(raw.crate, nil)
		local crate = h.replicated:FindFirstChild(sent.film.crate)
		eq(crate:FindFirstChild("Teapot") ~= nil, true)
		remote.OnServerEvent:Fire(crew[1], id); eq(h.replicated:FindFirstChild(sent.film.crate), nil)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
