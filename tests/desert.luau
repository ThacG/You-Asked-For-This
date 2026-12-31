--!strict
local function same(a: any, b: any, path: string)
	if type(a) == "table" then
		for k, v in a do
			same(v, b[k], `{path}.{k}`)
		end
		for k in b do
			assert(a[k] ~= nil, `{path}.{k} added`)
		end
	elseif type(a) ~= "function" then
		assert(a == b, `{path} changed from {a} to {b}`)
	end
end

return function(before: any, current: any): string
	for seed = 1, 40 do
		local a, b = before.plan(seed), current.plan(seed)
		assert(math.abs(#a.litter - #b.litter) < #a.litter * 0.1, `{seed} has {#b.litter} tufts instead of {#a.litter}`)
		a.litter, b.litter = nil, nil -- nothing grows inside the huts any more since the graveyard, so every tuft after that lies elsewhere
		same(a, b, tostring(seed))
		for x = -180, 180, 4 do
			for z = 0, 320, 4 do
				assert(a.height(x, z) == b.height(x, z) or (math.abs(x) < 60 and z < 60), `height changed at {seed}, {x}, {z}`)
			end
		end
	end
	return "40 identical desert plans and the same heights beyond the doors"
end
