--!strict
-- Parts the server moves a few times a second, on a screen: the real GlideController. They go evenly, arrive exactly and never turn back,
-- also when a word from the server lands in the middle of a frame.
return function(theatre: any): string
	local passed, failed = 0, {} :: { string }
	local function check(rule: string, ok: any)
		passed += if ok then 1 else 0
		if not ok then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local CF, run = here.CFrame, here.services.RunService
	local came, gone = here.signal(), here.signal()
	here.services.CollectionService.GetInstanceAddedSignal = function()
		return came
	end
	here.services.CollectionService.GetInstanceRemovedSignal = function()
		return gone
	end
	local door, still = here.make("Part", "Door", here.workspace), here.make("Part", "Still", here.workspace)
	door.CFrame, still.CFrame = CF.new(0, 5, 0), CF.new(50, 5, 0)
	door.Anchored, still.Anchored = true, true -- what stands on its own feet is left alone, see the suite carried
	here.tag(door, "Glide")
	here.tag(still, "Glide")
	here.load("src/run/client/Controllers/GlideController.luau").Start()
	check("before the camera", run.Bound.Glide and run.Bound.Glide.at < here.Enum.RenderPriority.Camera.Value)

	local seen = {} :: { number }
	local function frame(at: number?)
		here.run(1 / 60)
		if at then
			door.CFrame = CF.new(at, 5, 0) -- the word of the server
		end
		run.Stepped:Fire(here.now, 1 / 60)
		run.PreRender:Fire(1 / 60)
		table.insert(seen, door.CFrame.Position.X)
	end
	local real = 0
	for i = 1, 90 do -- 12 studs a second, told 15 times a second
		real = i / 60 * 12
		frame(if i % 4 == 0 then real else nil)
	end
	local worst, back, most = 0, 0, 0
	for i = 21, 90 do
		local step = seen[i] - seen[i - 1]
		back = math.min(back, step)
		most = math.max(most, step)
		worst = math.max(worst, i / 60 * 12 - seen[i])
	end
	check(`never back, {back}`, back >= -1e-4)
	check(`no leap, {most}`, most < 0.2 * 2.2)
	check(`not late, {worst}`, worst < 12 * 0.2)
	for _ = 1, 30 do
		frame()
	end
	check("arrives exactly where the server put it", math.abs(seen[#seen] - 88 / 60 * 12) < 1e-4)
	frame(100)
	check("what is put far away is there at once", math.abs(seen[#seen] - 100) < 1e-4)
	check("what rests is left alone", still.CFrame.Position.X == 50)
	gone:Fire(door)
	frame(101)
	check("without the mark nobody touches it", seen[#seen] == 101)

	local all = #failed == 0
	return `{if all then "PASS " else ""}glide-parts ({passed} checks){if all then "" else ": " .. table.concat(failed, "; ")}`
end
