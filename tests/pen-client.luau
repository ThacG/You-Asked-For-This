--!strict
-- The red pen on a screen: the real PenController with the real kit, and a server that only says what it would say.
return function(theatre: any): string
	local passed, failed = 0, {}
	local function eq(what: string, got: any, want: any)
		if got == want then
			passed += 1
		else
			table.insert(failed, `{what}: expected {want}, got {got}`)
		end
	end
	local here = theatre(true)
	local sounds, asked = {} :: { string }, {} :: { any }
	local json = here.services.HttpService
	here.services.RunService.BindToRenderStep = function() end
	here.stand("src/run/client/Sfx.luau", { play = function(file: string)
		table.insert(sounds, file)
	end })
	here.stand("src/common/shared/Art.luau", {})
	here.stand("src/common/client/MutationLook.luau", {})
	here.stand("src/common/client/Keys.luau", { attach = function() end })
	local me = here.join(1, "Ann")
	here.players.LocalPlayer = me
	here.make("PlayerGui", "PlayerGui", me)
	local state = here.make("Configuration", "RunState", here.replicated)
	local notice = here.make("RemoteEvent", "Notice", state)
	here.make("RemoteEvent", "Request", state).FireServer = function(_, ...: any)
		table.insert(asked, { ... })
	end
	here.make("Camera", "CurrentCamera", here.workspace)
	local controller = here.load("src/run/client/Controllers/PenController.luau")
	local function sheet(change: ((any) -> ())?)
		local new: any = {
			pay = 100, hard = 4, seed = 5,
			lines = { { blank = "Target", id = "Cat", word = "CAT", by = "Ann" }, { blank = "Place", id = "Forest", word = "FOREST" }, { blank = "Monster", id = "Zombie", word = "ZOMBIE", by = "Bob" }, { blank = "Twist", id = "Fog", word = "FOG" } },
		}
		if change then
			change(new)
		end
		state:SetAttribute("Sheet", json:JSONEncode(new))
	end
	local function corrected(n: number, word: string, was: string, at: number)
		sheet(function(new)
			new.pay, new.hard, new.pen = 150, 7, { n = n, blank = "Monster", by = "Bob", at = at }
			new.lines[3] = { blank = "Monster", id = "Ghost", word = word, old = was, by = "Bob", pen = true }
		end)
	end
	local function clock(): number
		return here.workspace:GetServerTimeNow()
	end
	state:SetAttribute("RunId", "run")
	state:SetAttribute("Depth", 1)
	state:SetAttribute("Phase", "Contract")
	sheet()
	local pen = here.make("Part", "ToolPen", here.workspace)
	here.tag(pen, "RedPen")
	coroutine.wrap(controller.Start)()
	here.run(0.3)
	local gui = me.PlayerGui:FindFirstChild("RunPen")
	local form, slip = gui:FindFirstChild("PenForm"), gui:FindFirstChild("PenSlip")
	local function find(root: any, name: string, class: string?): any
		for _, item in root:GetDescendants() do
			if item.Name == name and (not class or item.ClassName == class) then
				return item
			end
		end
		error(`no {name}`)
	end
	local function says(root: any, words: string): boolean
		for _, item in root:GetDescendants() do
			if item.Text == words and item.Visible ~= false then
				return true
			end
		end
		return false
	end
	local field = find(form, "Word", "TextBox")
	for _, root in { form, slip } do
		for _, item in root:GetDescendants() do
			if item.ClassName == "TextLabel" then
				item.TextBounds = { X = 60, Y = 20 }
			end
		end
	end
	local function typed(word: string)
		field.Text = word
		field:GetPropertyChangedSignal("Text"):Fire()
	end
	local function press(name: string)
		find(form, name, if name == "Monster" or name == "Place" then "TextButton" else nil).Activated:Fire()
		here.run(0.05)
	end

	eq("nothing before", form.Visible or slip.Visible, false)
	eq("the pen glints", pen:FindFirstChild("PenLamp") ~= nil and pen:FindFirstChild("PenStar") ~= nil, true)
	me:SetAttribute("PenUntil", clock() + 15); here.run(0.3)
	eq("the contract unfolds", form.Visible, true); eq("with its words", says(form, "ZOMBIE") and says(form, "HUNTED BY A"), true); eq("no word to write yet", field.Visible, false)
	press("Place"); eq("the rent is a question for head office", asked[1] and asked[1][3], "Place")
	notice.OnClientEvent:Fire("PenRent"); here.run(0.1); eq("and it answers on the paper", says(form, "WE ALREADY PAID THE RENT."), true)
	press("Monster"); eq("a line is picked", field.Visible, true)
	field.Text = ""; find(form, "WRITE IT").Face.Activated:Fire(); eq("nothing is sent empty", #asked, 1)
	typed("giant ghost of doom"); eq("one word and a size", field.Text, "giant ghost")
	find(form, "WRITE IT").Face.Activated:Fire(); here.run(0.1)
	eq("sent once", #asked, 2); eq("as Pen", `{asked[2][1]}/{asked[2][2]}/{asked[2][3]}/{asked[2][4]}`, "Pen/Write/Monster/giant ghost")
	find(form, "WRITE IT").Face.Activated:Fire(); eq("not twice", #asked, 2)
	notice.OnClientEvent:Fire("PenCensored"); here.run(0.1); eq("a refused word leaves it open", form.Visible and says(form, "NOT THAT WORD"), true)
	typed("ghost"); find(form, "WRITE IT").Face.Activated:Fire(); eq("and another one can be sent", #asked, 3)
	me:SetAttribute("PenUntil", nil); sounds = {}; corrected(1, "GHOST", "ZOMBIE", clock()); here.run(0.3)
	eq("the paper is folded up", form.Visible, false); eq("everybody sees the slip", slip.Visible, true); eq("the old word", says(slip, "ZOMBIE"), true); eq("not yet the new one", says(slip, "GHOST"), false)
	here.run(1.2); eq("the new word", says(slip, "GHOST"), true); eq("who it was", says(slip, "by Bob"), true); eq("what it pays", says(slip, "PAYS $150 (WAS $100)"), true); eq("three sounds", #sounds, 3)
	here.run(7); eq("the slip goes", slip.Visible, false)
	sheet(); here.run(0.2); corrected(2, "GHOST", "ZOMBIE", clock() - 20); here.run(0.3); eq("a late joiner is not shown an old one", slip.Visible, false)
	me:SetAttribute("PenUntil", clock() + 15); here.run(0.2); press("Monster"); corrected(3, "ROBOT", "GHOST", clock()); here.run(0.3)
	eq("somebody else was faster", form.Visible and not slip.Visible and says(form, "ROBOT"), true); eq("and the line has to be picked again", field.Visible, false)
	find(form, "PUT AWAY").Face.Activated:Fire(); eq("put away", asked[#asked][2], "Close")
	state:SetAttribute("Phase", "Vote"); here.run(0.3); eq("nothing after the contract", form.Visible or slip.Visible, false)
	pen:Destroy(); here.run(0.2)
	eq("no errors", table.concat(here.errors, "\n"), "")
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
