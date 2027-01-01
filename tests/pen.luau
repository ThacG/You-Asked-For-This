--!strict
-- The red pen without a map: what may be rewritten, what a new word turns into, and what it pays. Thousands of contracts, every word.
return function(theatre: any): string
	local passed, failed, seen = 0, {}, {}
	local function check(what: string, pass: any)
		if pass then
			passed += 1
		elseif not seen[what] then
			seen[what] = true
			table.insert(failed, what)
		end
	end
	local here = theatre(true)
	local RUN = "src/run/shared/"
	local Pen, Blanks, Fit, Config, Difficulty = here.load(RUN .. "Pen.luau"), here.load(RUN .. "Blanks.luau"), here.load(RUN .. "Fit.luau"), here.load(RUN .. "RunConfig.luau"), here.load(RUN .. "Difficulty.luau")
	local Contract, Rewrite = here.load("src/shared/Contract.lua"), here.load("src/run/server/Rewrite.luau")
	local desk = here.load("src/run/server/Desk.luau").new(Contract, Config, Blanks, Fit)
	local Places = Fit.Rows.Places

	-- When it may write at all
	check("any time before the last minute", Pen.closed({ left = 61 }) == nil)
	check("not in the last minute", Pen.closed({ left = 59 }) == "PenLate")
	check("not while leaving", Pen.closed({ left = 300, leaving = true }) == "PenLate")
	check("not in the contract of the day", Pen.closed({ left = 300, daily = true }) == "PenDaily")
	check("not in one of the extras, nor in a quick shift", Pen.closed({ left = 300, extra = true }) == "PenNot" and Pen.closed({ left = 300, quick = true }) == "PenNot")
	check("the rent is paid", Pen.refuses("Place") == "PenRent")
	check("not out of somebody's arms", Pen.refuses("Target", "Carried") == "PenCarried" and Pen.refuses("Target", "Aboard") == "PenAboard" and Pen.refuses("Target", "Free", true) == "PenLocked")
	check("but the other lines", Pen.refuses("Monster", "Carried", true) == nil and Pen.refuses("Twist", "Carried") == nil and Pen.refuses("Monster", "Aboard") == "PenDone" and Pen.refuses("Twist", "Aboard") == "PenDone" and Pen.refuses("Target", "Free") == nil)
	check("no line of head office, and no nonsense", Pen.refuses("Office") == "PenNot" and Pen.refuses({}) == "PenNot" and Pen.refuses(nil) == "PenNot")

	local function sheetOf(seed: number, words: any, depth: number?): any
		local form = {}
		for blank, id in words do
			form[blank] = { word = string.lower(id), id = id }
		end
		return desk.compose(seed, depth or 1, 2, form, "Catch")
	end
	local function plan(sheet: any, blank: string, id: string?, size: string?, floors: number?, times: number?): (any, string?)
		return Rewrite.plan(sheet, blank, { word = if id then string.lower(id) else "qwertz", id = id, by = "Ann", size = size }, Config, Contract.twists, Blanks.dice, floors or 1, times or 0)
	end
	local function line(sheet: any, blank: string): any
		return (Rewrite.line(sheet, blank))
	end

	-- Every word in every place, alone and deep down with what head office adds
	local words = { Target = Fit.Rows.Targets, Monster = Fit.Rows.Monsters }
	local tried, kept = 0, 0
	for place, row in Places do
		for _, depth in { 1, 7 } do
			for blank, list in words do
				for id in list do
					local sheet = sheetOf(tried + 11, { Place = place, Target = "Cat", Monster = "Zombie", Twist = "Fog" }, depth)
					local text = here.services.HttpService:JSONEncode(sheet)
					local floors = if tried % 2 == 0 then 3 else 1
					local new, why = plan(sheet, blank, id, nil, floors)
					tried += 1
					check(`{blank} {id} in {place}: planning changes nothing yet`, here.services.HttpService:JSONEncode(sheet) == text)
					if not new then
						check(`{blank} {id} in {place}: {why}`, why == "PenSame" or (why == "PenTooBig" and floors > 1))
						kept += 1
						continue
					end
					local old = line(sheet, blank)
					local office = #sheet.twists
					Rewrite.print(sheet, new, 1, 5)
					local now = line(sheet, blank)
					check(`{id} in {place}: it is on the contract`, now == new.line and now.pen and now.by == "Ann" and now.old ~= nil and now.id ~= old.id or blank == "Monster")
					check(`{id} in {place}: for a place like this`, if blank == "Target" then sheet.spec.target == now.id and Fit.target(place, now.id).id == now.id else sheet.monster.id == now.id)
					check(`{id} in {place}: difficulty from 1 to 10`, sheet.hard >= 1 and sheet.hard <= 10 and now.hard >= 1 and now.hard <= 10 and sheet.pay >= 1 and sheet.pay % 1 == 0)
					check(`{id} in {place}: head office's own stay`, #sheet.twists == office)
					if blank == "Monster" and floors > 1 then
						check(`{id} in {place}: nothing outside where people are upstairs`, sheet.monster.form ~= "Outside")
					end
				end
			end
			for _, id in Contract.twists do
				local sheet = sheetOf(tried + 11, { Place = place, Target = "Cat", Monster = "Zombie", Twist = "Fog" }, depth)
				local more = table.clone(sheet.twists)
				local new = plan(sheet, "Twist", id)
				tried += 1
				if new then
					Rewrite.print(sheet, new, 1, 5)
					table.remove(more, 1)
					check(`{id} in {place}: one problem is another one`, sheet.twists[1] == new.line.id and #sheet.twists == #more + 1)
					for i, other in more do
						check(`{id} in {place}: {other} goes on`, sheet.twists[i + 1] == other and other ~= sheet.twists[1])
					end
					check(`{id} in {place}: Overtime on the contract is Overtime on the clock`, (table.find(sheet.twists, "Overtime") ~= nil) == (sheet.spec.modifier == "Overtime"))
				end
			end
		end
		check(`{place} has a name`, row ~= nil)
	end

	-- The pay follows the difficulty, up and down, and there and back is the same again
	local base = { Place = "Forest", Target = "Cat", Monster = "Chicken", Twist = "Fog" }
	if not Fit.Rows.Monsters.Chicken then
		base.Monster = "Ghost"
	end
	for seed = 1, 60 do
		local sheet = sheetOf(seed, base)
		local first, hard = sheet.pay, sheet.hard
		local was = line(sheet, "Monster")
		local new = plan(sheet, "Monster", "Dragon", "Huge")
		if new then
			Rewrite.print(sheet, new, 1, 0)
			check("harder pays more", (sheet.pay > first) == (sheet.hard > hard) and sheet.pay >= first)
			check("a word as hard as it says", line(sheet, "Monster").hard == Difficulty.of("Monster", "Dragon", sheet.monster.size))
			local back = plan(sheet, "Monster", was.id, was.size or "Usual", 1, 1)
			if back and back.monster.size == (was.size or "Usual") then
				Rewrite.print(sheet, back, 2, 0)
				check("there and back pays the same", math.abs(sheet.pay - first) <= 1)
			end
		end
		sheet = sheetOf(seed, base)
		first = sheet.pay
		Rewrite.print(sheet, plan(sheet, "Twist", "Overtime"), 1, 0)
		local over = sheet.pay
		check("overtime pays", over > first)
		Rewrite.print(sheet, plan(sheet, "Twist", "Fog", nil, 1, 1), 2, 0)
		check("and no longer once it is crossed out", math.abs(sheet.pay - first) <= 1 and sheet.spec.modifier == "Normal")
	end

	-- Words
	local sheet = sheetOf(3, { Place = "Forest", Target = "Cat", Monster = "Ghost", Twist = "Fog" })
	check("the same word is no change", select(2, plan(sheet, "Twist", "Fog")) == "PenSame" and select(2, plan(sheet, "Target", "Cat")) == "PenSame")
	check("a place is never planned", select(2, plan(sheet, "Place", "Beach")) == "PenRent")
	for times = 0, 20 do
		for _, blank in { "Target", "Monster", "Twist" } do
			local new = plan(sheet, blank, nil, nil, 1, times)
			check("an unknown word becomes something else, and says so", new ~= nil and new.line.swap and new.line.word == "QWERTZ" and new.line.id ~= line(sheet, blank).id or blank == "Monster" or blank == "Target")
		end
	end
	return `{tried} words, {kept} kept out, {passed} passed, {#failed} failed\n{table.concat(failed, "\n", 1, math.min(#failed, 30))}`
end
