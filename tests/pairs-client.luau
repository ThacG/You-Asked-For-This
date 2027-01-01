--!strict
-- Two words that head office advised against, on the two papers that show it: the printed contract and the slip of the red pen.
return function(theatre: any): string
	local passed, failed = 0, {}
	local function check(what: string, pass: any)
		if pass then
			passed += 1
		else
			table.insert(failed, what)
		end
	end
	local here = theatre(true)
	local json = here.services.HttpService
	here.services.RunService.BindToRenderStep = function() end
	here.stand("src/run/client/Sfx.luau", { play = function() end })
	here.stand("src/common/shared/Art.luau", {})
	here.stand("src/common/client/MutationLook.luau", {})
	here.stand("src/common/client/Keys.luau", { attach = function() end })
	local me = here.join(1, "Ann")
	here.players.LocalPlayer = me
	here.make("PlayerGui", "PlayerGui", me)
	local state = here.make("Configuration", "RunState", here.replicated)
	here.make("RemoteEvent", "Notice", state)
	here.make("RemoteEvent", "Request", state).FireServer = function() end
	here.make("Camera", "CurrentCamera", here.workspace)
	here.services.UserInputService.GetFocusedTextBox = function() return nil end
	local Text = here.load("src/run/shared/RunText.luau")
	local function clock(): number
		return here.workspace:GetServerTimeNow()
	end
	local function sheet(change: ((any) -> ())?)
		local new: any = {
			pay = 100, hard = 4, seed = 5, depth = 2,
			lines = { { blank = "Target", id = "Cat", word = "CAT", by = "Ann" }, { blank = "Place", id = "Forest", word = "FOREST" }, { blank = "Monster", id = "Zombie", word = "ZOMBIE", by = "Ann" }, { blank = "Twist", id = "Fog", word = "FOG" } },
		}
		if change then
			change(new)
		end
		state:SetAttribute("Sheet", json:JSONEncode(new))
	end
	local function within(name: string): any
		for _, item in me.PlayerGui:GetDescendants() do
			if item.Name == name then
				return item
			end
		end
		error(`no {name}`)
	end
	local function measured()
		for _, item in me.PlayerGui:GetDescendants() do
			if item.ClassName == "TextLabel" then
				item.TextBounds = { X = 60, Y = 20 }
			end
		end
	end
	local function rings(root: any): number
		local count = 0
		for _, item in root:GetDescendants() do
			count += if item.Name == "AdviceRing" then 1 else 0
		end
		return count
	end
	local function says(root: any, words: string): boolean
		for _, item in root:GetDescendants() do
			if item.Text == words and item.Visible ~= false then
				return true
			end
		end
		return false
	end
	state:SetAttribute("RunId", "run")
	state:SetAttribute("Depth", 2)
	state:SetAttribute("Phase", "Travel")
	sheet()
	coroutine.wrap(here.load("src/run/client/Controllers/WriteController.luau").Start)()
	coroutine.wrap(here.load("src/run/client/Controllers/PenController.luau").Start)()
	here.run(0.2)
	measured()

	-- The contract is printed
	local Config = here.load("src/run/shared/RunConfig.luau")
	local function reveal(change: ((any) -> ())?)
		state:SetAttribute("Phase", "Travel"); here.run(0.2)
		sheet(change)
		state:SetAttribute("EndsAt", clock() + 4 * Config.RevealStep + Config.RevealRest)
		state:SetAttribute("Phase", "Reveal"); here.run(0.1)
	end
	local function odd(new: any)
		new.pair, new.stamp = { blanks = { "Target", "Twist" } }, Text.Advice
	end
	local paper = within("RunPaper"):FindFirstChild("Paper")
	reveal(odd)
	check("nothing at first", paper.Visible and rings(paper) == 0 and not says(paper, Text.Advice))
	here.run(4 * Config.RevealStep + 0.75)
	check("then the two words are circled", rings(paper) == 2)
	check("and the stamp waits a moment", not says(paper, Text.Advice)); here.run(0.6)
	check("before it comes down", says(paper, Text.Advice)); check("once", rings(paper) == 2)
	reveal(nil); here.run(4 * Config.RevealStep + 1.5)
	check("the next contract has none of it", paper.Visible and rings(paper) == 0 and not says(paper, Text.Advice))
	state:SetAttribute("Shown", true); reveal(odd); state:SetAttribute("EndsAt", clock() + Config.RevealRest); here.run(0.3)
	check("a skipped one still shows it", rings(paper) == 2 and says(paper, Text.Advice))
	state:SetAttribute("Shown", nil)

	-- The red pen brought them together
	state:SetAttribute("Phase", "Contract"); sheet(); here.run(0.3)
	local slip = within("PenSlip")
	local function corrected(n: number, pair: any)
		sheet(function(new)
			new.pen = { n = n, blank = "Monster", by = "Ann", at = clock() }
			new.lines[3] = { blank = "Monster", id = "Robot", word = "ROBOT", old = "ZOMBIE", by = "Ann", pen = true }
			new.pair = pair
		end)
	end
	corrected(1, { blanks = { "Target", "Monster" }, at = clock() }); here.run(1.5)
	check("first the new word", says(slip, "ROBOT") and rings(slip) == 0); here.run(0.8)
	check("then the circles", rings(slip) == 2); here.run(1)
	check("then the stamp", says(slip, Text.Advice)); here.run(4)
	check("it stays longer, to be read", slip.Visible); here.run(5); check("and goes", not slip.Visible)
	corrected(2, { blanks = { "Target", "Place" }, at = clock() - 30 }); here.run(3)
	check("another line does not say it again", slip.Visible and rings(slip) == 0 and not says(slip, Text.Advice))
	check("no errors", #here.errors == 0)
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}\n{table.concat(here.errors, "\n")}`
end
