--!strict
-- What being out of breath sounds like, and when.
return function(Breath: any): string
	local passed, failed = 0, {}
	local function check(name: string, ok: any)
		if ok then
			passed += 1
		else
			table.insert(failed, name)
		end
	end
	check("somebody rested is not heard", Breath.of(1, false) == nil and Breath.of(Breath.Low, false) == nil)
	local last, loud = math.huge, 0
	for step = 1, 20 do
		local wait_, volume = Breath.of(Breath.Low - step * 0.02, false)
		check(`the less is left, the faster and louder, {step}`, wait_ and wait_ < last and volume > loud)
		last, loud = wait_ or last, volume
	end
	local wait_, volume = Breath.of(0.1, true)
	check("out of breath is the fastest and the loudest", wait_ < last and volume > loud)
	check("the hands follow", Breath.tired(1, false) == 0 and Breath.tired(0, true) == 1 and Breath.tired(0.1, false) < 1)
	if #failed > 0 then
		error(table.concat(failed, "\n"), 0)
	end
	return `{passed} passed, 0 failed`
end
