--!strict
return function(run: any, server: any)
	local N = require(run.Nerve)
	local K = require(server.Creatures.Kinds)
	local H = require(server.Creatures.Hunter)
	local H_ = require(run.Huge).List
	local seen, count = {}, 0
	for id in N.List do
		if H_[id] then
			continue -- the huge ones have their own suites
		end
		local s = N.new(id)
		local r = s.kind
		assert(id == "Dinosaur" or K.List[id])
		for _, key in { r.trophy.name, r.joke, r.weak .. r.laughs, r.trophy.line } do
			assert(not seen[key], key)
			seen[key] = true
		end
		assert(N.Loss[r.laughs] and r.weak ~= r.laughs and N.hit(s, 0, r.laughs) == 0)
		assert(N.hit(s, 0, r.weak) == 2 * N.Loss[r.weak])
		s = N.new(id)
		N.miss(s, 0)
		assert(N.hit(s, 2.49, r.weak) == 4 * N.Loss[r.weak])
		s = N.new(id)
		N.miss(s, 0)
		assert(N.hit(s, 2.5, "Trip", 1) == 18)
		assert(N.hit(s, 5.5, "Trip", 2) == 18 * 1.2)
		local left = s.left
		N.step(s, 17.5)
		assert(left == s.left)
		N.step(s, 18.5)
		assert(s.left > left)
		for i = 1, 3 do
			local now = 20 * i
			local value = 0
			while s.wake == 0 do
				_, value = N.hit(s, now, "Trip")
			end
			assert(value == math.round(r.trophy.value * ({ 1, 0.4, 0 })[i]))
			assert(N.hit(s, now + 1, "Trip") == 0 and not N.step(s, now + 13.99))
			assert(N.step(s, now + 14) and s.left == r.nerve / 2)
		end
		assert(N.new(id).falls == 0)
		if K.List[id] then
			local m = H.new(id, 0, 0, 31)
			H.anger(m, N.Warn, N.Pace)
			assert(m.kind.attack.warn < K.List[id].attack.warn and m.kind.roam > K.List[id].roam)
		end
		count += 1
	end
	for _, source in { "Horn", "Rover", "Something new" } do -- whatever hits a monster, it never stops the contract
		assert(N.hit(N.new("Bear"), 0, source) > 0, source)
	end
	for id in K.List do
		assert(N.List[id], id)
	end
	return `{count} unique trophies, weaknesses and jokes. Three collapses each.`
end
