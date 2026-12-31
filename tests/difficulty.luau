--!strict
-- Every word of the game has its difficulty, and a harder contract pays more.
return function(run: any, server: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local function check(pass: any, rule: string)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local Difficulty = require(run.Difficulty)
	local Blanks, Objectives, Config, Fit = require(run.Blanks), require(run.Objectives), require(run.RunConfig), require(run.Fit)
	local Contract = require(server.Parent.Parent.shared.Contract)
	local Desk = require(server.Desk)

	-- One number for every word, and none for something that does not exist.
	local real = { Task = {} } :: { [string]: { [string]: boolean } }
	for _, id in Objectives.Order do
		real.Task[id] = true
	end
	for _, blank in Blanks.Order do
		real[blank] = {}
		for _, thing in Blanks.Things[blank] do
			real[blank][thing.id] = true
		end
	end
	for _, id in Contract.twists do
		real.Twist[id] = true
	end
	for blank, ids in real do
		for id in ids do
			local of = Difficulty.List[blank][id]
			check(of ~= nil, `{blank} {id} has no difficulty`)
			check(of and of >= 1 and of <= 10 and of % 1 == 0, `{blank} {id} is not from 1 to 10`)
		end
		for id in Difficulty.List[blank] do
			check(ids[id], `{blank} {id} does not exist`)
		end
	end

	-- The pay.
	local function pay(place: string, monster: string, twist: string, task: string, target: string, size: string?): number
		return Difficulty.sum({ Place = place, Monster = monster, Twist = twist, Task = task, Target = target }, size).pay
	end
	local easy, usual, hard = pay("Beach", "Loafer", "Birthday", "Photo", "Cake"), pay("Hotel", "Dinosaur", "Slippery", "Catch", "Cat"), pay("Volcano", "Kaiju", "Lava", "Assemble", "NestEgg")
	check(easy == Difficulty.Least, "the easiest pays the least")
	check(usual > 0.85 and usual < 1.2, `a usual contract pays {usual}`)
	check(hard >= 5 * easy and hard < 5, `the hardest pays {hard}, the easiest {easy}`)
	check(pay("Hotel", "Bear", "Slippery", "Catch", "Cat", "Giant") > pay("Hotel", "Bear", "Slippery", "Catch", "Cat", "Small"), "a giant pays more than a small one")
	check(Difficulty.sum({ Place = "Hotel", Monster = "Bear", Twist = "Fog", Task = "Catch", Target = "Cat" }, nil, { 8 }).pay > pay("Hotel", "Bear", "Fog", "Catch", "Cat"), "what head office adds pays too")
	-- Every word on its own: harder never pays less.
	for blank, list in Difficulty.List do
		for a, first in list do
			for b, second in list do
				local base: any = { Place = "Hotel", Monster = "Bear", Twist = "Fog", Task = "Catch", Target = "Cat" }
				local other = table.clone(base)
				base[blank], other[blank] = a, b
				check(first <= second or Difficulty.sum(base).pay >= Difficulty.sum(other).pay, "harder pays less")
			end
		end
	end
	check(Difficulty.word(1) == "EASY" and Difficulty.word(5) == "FAIR" and Difficulty.word(7) == "HARD" and Difficulty.word(9.5) == "BRUTAL", "the words")

	-- What the number of the target does to its job.
	local Toughness = require(run.Toughness)
	local last: any = nil
	for number = 1, 10 do
		local tough = Toughness.at(number)
		check(not last or (tough.live >= last.live and tough.carry <= last.carry and tough.more >= last.more), "harder is easier")
		check(tough.live >= 0.85 and tough.live <= 1.35 and tough.carry >= 0.8 and tough.carry <= 1 and tough.more <= 2, "out of range")
		last = tough
	end
	for _, number in { 4, 5 } do
		local tough = Toughness.at(number)
		check(tough.live == 1 and tough.carry == 1 and tough.more == 0 and not tough.slips and not tough.far and not tough.near, "4 and 5 are the usual game")
	end
	check(Toughness.at(1).near and Toughness.at(1).live < 1 and Toughness.at(6).slips == 18 and Toughness.at(7).slips == 13, "the steps")
	check(Toughness.at(6).more == 1 and Toughness.at(8).more == 2 and Toughness.at(10).live == 1.35 and Toughness.at(10).carry == 0.8, "the ends")
	-- In somebody's arms: it wriggles, then jumps down unless that person stands still or lets go.
	local function hold(still: boolean, change: boolean): { string }
		local arms, tough, said = Toughness.arms(), Toughness.at(7), {}
		for step = 1, 200 do
			local word = Toughness.hold(arms, tough, if change and step > 120 then "two" else "one", still, 0.1)
			if word then
				table.insert(said, `{word}@{step}`)
				if word == "Jump" then
					break
				end
			end
		end
		return said
	end
	check(table.concat(hold(false, false), " ") == "Wriggle@130 Jump@150", "moving on lets it jump")
	check(hold(true, false)[2] == "Settle@150", "standing still calms it")
	check(#hold(false, true) == 0, "handing over starts afresh")
	check(Toughness.hold(Toughness.arms(), Toughness.at(5), "one", false, 100) == nil, "easy ones never slip out")

	-- On the paper of real contracts.
	local desk = Desk.new(Contract, Config, Blanks, Fit)
	local total, low, high, n = 0, math.huge, 0, 0
	for seed = 1, 3000 do
		local depth = 1 + seed % 12
		local sheet = desk.compose(seed, depth, 1 + seed % 4, {})
		local share = sheet.pay / (Config.ContractPay * Config.depth(depth).reward)
		check(sheet.hard >= 1 and sheet.hard <= 10, "no difficulty on the paper")
		for _, line in sheet.lines do
			check(line.hard and line.hard >= 1 and line.hard <= 10, "a line without its difficulty")
		end
		if depth == 1 then
			total, n, low, high = total + share, n + 1, math.min(low, share), math.max(high, share)
		end
	end
	local mean = total / n
	check(mean > 0.9 and mean < 1.35, `what the dice write pays {mean} on average`)
	local lines = {}
	for rule, count in failed do
		table.insert(lines, `{rule} x{count}`)
	end
	table.sort(lines)
	return string.format("%d checks, %d failed. easiest x%.2f, usual x%.2f, hardest x%.2f. dice at depth 1: x%.2f on average, %.2f to %.2f", checks, #lines, easy, usual, hard, mean, low, high) .. (if #lines > 0 then "\nFAILED: " .. table.concat(lines, " | ") else "")
end
