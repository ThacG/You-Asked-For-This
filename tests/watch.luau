--!strict
-- Whom somebody who is down may watch: never themselves, nobody who is down or away, and the arrows go round. And the Guard: a rule that
-- fails or waits never keeps the ones after it from running, because those are the clock, the doors and LEAVE.
return function(Watch: any, Guard: any): string
	local failed: { string } = {}
	local checks = 0
	local function check(ok: any, what: string)
		checks += 1
		if not ok then
			table.insert(failed, what)
		end
	end
	local function crew(words: string): { any } -- u is up, d is down, a is away. Seats from 1, IDs from 11
		local list = {}
		for i = 1, #words do
			local sign = words:sub(i, i)
			table.insert(list, 1, { id = 10 + i, seat = i, here = sign ~= "a", down = sign == "d", name = sign, aboard = false })
		end
		return list
	end

	local signs = { "u", "d", "a" }
	for a = 1, 3 do
		for b = 1, 3 do
			for c = 1, 3 do
				local mates = crew(`d{signs[a]}{signs[b]}{signs[c]}`)
				local up = 0
				for _, mate in mates do
					up += if mate.id ~= 11 and mate.here and not mate.down then 1 else 0
				end
				check(Watch.count(mates, 11) == up, "wrong number to watch")
				for now = 10, 14 do -- 10 is nobody
					local watched = if now == 10 then nil else now
					local kept = Watch.keep(mates, 11, watched)
					check((kept == nil) == (up == 0), "somebody to watch and nobody shown, or the other way round")
					check(not kept or (kept.id ~= 11 and kept.here and not kept.down), "watches somebody who is not up")
					if kept and watched and mates[15 - now].here and not mates[15 - now].down and now ~= 11 then
						check(kept.id == now, "changes by itself although they are still up")
					end
					for _, by in { -1, 1 } do
						local seen, at, count = {}, if kept then kept.id else nil, 0
						for _ = 1, up do
							at = Watch.after(mates, 11, at, by)
							if at and not seen[at] then
								seen[at] = true
								count += 1
							end
						end
						check(count == up, "the arrows miss somebody")
					end
				end
			end
		end
	end
	check(Watch.after(crew("duuu"), 11, 12, 1) == 13 and Watch.after(crew("duuu"), 11, 12, -1) == 14, "the arrows go the wrong way")
	check(Watch.keep(crew("dudu"), 11, 13).id == 14, "not the next one when somebody goes down")

	local rang = 0
	local function round()
		check(Guard.run("Broken", function()
			error("on purpose")
		end) == nil, "a broken rule gives something back")
		Guard.run("Waits", function()
			coroutine.yield()
		end)
		check(Guard.run("Works", function(a: number, b: number): number
			return a + b
		end, 2, 3) == 5, "a good rule loses its answer")
		rang += 1
	end
	for _ = 1, 50 do
		round()
	end
	check(rang == 50, "the clock stopped")
	check(#Guard.Seen == 2, `{#Guard.Seen} reports, one for each fault is enough`)
	check(Guard.Seen[1] and Guard.Seen[1]:find("on purpose") and Guard.Seen[1]:find("Broken"), "the report does not say what went wrong")
	check(Guard.wait("Saving", function()
		error("no")
	end) == nil, "a failed wait gives something back")
	return `{checks} checks, {if #failed == 0 then "0 failed" else `{#failed} FAILED\n{table.concat(failed, "\n", 1, math.min(#failed, 20))}`}`
end
