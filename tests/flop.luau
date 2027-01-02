--!strict
-- Who trips goes down, lies on the floor and not in it or over it, and gets up in time. Every kind of body, every length.
return function(Flop: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	for _, lasts in { 0.5, 1, 2, 2.4, 5 } do
		for _, calm in { false, true } do
			local least, most, last, jump = 9, 0, 0, 0
			for i = 0, 1000 do
				local now = 10 + lasts * i / 1000
				local down = Flop.down(10, 10 + lasts, now, calm)
				least, most, jump, last = math.min(least, down), math.max(most, down), math.max(jump, math.abs(down - last)), down
			end
			check(`{lasts} s: between standing and lying`, least >= 0 and most <= 1 and most > 0.99)
			check(`{lasts} s: nothing jumps, {jump}`, jump < 0.05)
			check(`{lasts} s: stands at the end`, last < 0.01)
		end
	end
	check("nobody fell", Flop.down(nil, nil, 5) == 0 and Flop.down(5, 6, 4.9) == 0 and Flop.down(5, 6, 6) == 0)
	local bodies = {
		Zombie = { { at = CFrame.new(0, 2.5, 0), size = Vector3.new(2.4, 5, 1.4) }, { at = CFrame.new(0, 4, 1.6), size = Vector3.new(2, 0.6, 3) } },
		Dinosaur = { { at = CFrame.new(0, 4, 0), size = Vector3.new(3, 4, 5) }, { at = CFrame.new(0, 4, -5), size = Vector3.new(1, 1, 8) }, { at = CFrame.new(0, 1, 0), size = Vector3.new(3, 2, 2) } },
		Giant = { { at = CFrame.new(0, 10, 0), size = Vector3.new(8, 20, 5) } },
	}
	for name, parts in bodies do
		for _, scale in { 0.6, 1, 1.4 } do
			local shape = Flop.shape(parts, scale)
			local low, lowest, highest = 99, 99, -99
			for _, down in { 1, 0.5, 0 } do
				local feet = Flop.lay(CFrame.new(7, 3, 5) * CFrame.Angles(0, 1, 0), shape, down, scale, 2)
				low = 99
				for _, one in parts do
					for x = -1, 1, 2 do
						for y = -1, 1, 2 do
							for z = -1, 1, 2 do
								local corner = (one.at * CFrame.new(one.size * Vector3.new(x, y, z) / 2)).Position
								low = math.min(low, (feet * CFrame.new(corner * scale)).Position.Y)
							end
						end
					end
				end
				if down == 1 then
					lowest, highest = low, feet.UpVector.Y
				end
				check(`{name} × {scale}, {down}: not deep in the floor, {low - 3}`, low - 3 > -1.3 * scale)
			end
			if name == "Giant" and scale >= 1 then
				check("a giant keeps its feet", highest > 0.9)
			else
				check(`{name} × {scale}: lies, {highest}`, highest < 0.3)
				check(`{name} × {scale}: on the floor, {lowest - 3}`, math.abs(lowest - 3) < 0.9 * scale)
			end
		end
	end
	check("a long tail rolls onto its side", Flop.shape(bodies.Dinosaur, 1).rolls and not Flop.shape(bodies.Zombie, 1).rolls)
	return if #failed == 0 then `{checks} checks, 0 failed` else error(`{#failed} of {checks} failed: {table.concat(failed, "; ")}`)
end
