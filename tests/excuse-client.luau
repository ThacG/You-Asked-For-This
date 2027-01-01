--!strict
-- The excuse form and the boss's stamps on a screen: the real ExcuseController with the real kit, and a server that only says what it would say.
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
	here.make("RemoteEvent", "Notice", state)
	here.make("RemoteEvent", "Request", state).FireServer = function(_, ...: any)
		table.insert(asked, { ... })
	end
	here.make("Camera", "CurrentCamera", here.workspace)
	local controller = here.load("src/run/client/Controllers/ExcuseController.luau")
	local function tell(excuse: any, ends: number?)
		state:SetAttribute("EndsAt", ends)
		state:SetAttribute("Excuse", if excuse then json:JSONEncode(excuse) else nil)
	end
	state:SetAttribute("RunId", "run")
	state:SetAttribute("Crew", json:JSONEncode({ { id = 1, name = "Ann", here = true }, { id = 2, name = "Bob", here = true } }))
	coroutine.wrap(controller.Start)()
	here.run(0.2)
	local gui = me.PlayerGui:FindFirstChild("RunExcuse")
	local form, paper = gui:FindFirstChild("ExcuseForm"), gui:FindFirstChild("ExcuseSheet")
	local function find(root: any, name: string): any
		for _, item in root:GetDescendants() do
			if item.Name == name then
				return item
			end
		end
		error(`no {name}`)
	end
	local left, right = find(form, "Left"), find(form, "Right")
	local function says(root: any, words: string): boolean
		for _, item in root:GetDescendants() do
			if item.Text == words then
				return true
			end
		end
		return false
	end

	eq("nothing before", form.Visible, false)
	state:SetAttribute("Phase", "Excuse")
	tell({ stage = "Wait", at = 1000 }); here.run(0.2); eq("nothing while the doors shut", form.Visible or paper.Visible, false)
	tell({ stage = "Write", at = 1000, asks = { Left = 1, Right = 2 }, sent = {} }, 1000 + here.now + 20); here.run(0.2)
	eq("the form is there", form.Visible, true); eq("the own half", left.TextEditable, true); eq("not the other one", right.TextEditable, false); eq("who writes it", right.PlaceholderText, "BOB WRITES THIS")
	left.Text = "the chicken"
	tell({ stage = "Write", at = 1000, asks = { Left = 1, Right = 1 }, sent = {} }, 1000 + here.now + 10); here.run(0.2)
	eq("Bob has left, and the words stay", left.Text, "the chicken"); eq("the other half is free", right.TextEditable, true)
	right.Text = "cold beer"; find(form, "HAND IT IN").Face.Activated:Fire(); eq("no such word is sent", #asked, 0)
	right.Text = "my shoes"; find(form, "HAND IT IN").Face.Activated:Fire(); here.run(0.2)
	if #asked == 0 then
		error(table.concat(here.errors, "; "))
	end
	eq("handed in once", #asked, 1); eq("as Excuse", asked[1][1], "Excuse"); eq("with both halves", asked[1][2].Right, "my shoes"); eq("the form is gone", form.Visible, false)
	tell({ stage = "Read", at = 1000, asks = { Left = 1, Right = 1 }, sent = { Left = true, Right = true } }); here.run(0.2); eq("the sheet", paper.Visible, true)
	local stamps = { { id = "Both", got = true, why = "BOTH BLANKS" }, { id = "Fits", got = true, why = "IT FITS" }, { id = "New", got = true, why = "IT IS NEW" }, { id = "Funny", got = true, why = "FUNNY" }, { id = "Very", got = false, why = "He only smiled" } }
	tell({ stage = "Stamps", at = 1000 + here.now, asks = { Left = 1, Right = 1 }, sent = {}, left = "the chicken", right = "my shoes", stamps = stamps, accepted = true, line = "Carry on." })
	sounds = {}
	here.run(1); eq("one stamp after the other", #sounds, 1); eq("the words", says(paper, "THE CHICKEN"), true); eq("no answer yet", find(paper, "Answer").Visible, false)
	here.run(5); eq("five stamps and the answer", #sounds, 6); eq("his answer", says(paper, "ACCEPTED"), true); eq("his words", says(paper, "Carry on."), true); eq("why one is missing", says(paper, "He only smiled"), true)
	state:SetAttribute("Phase", "Vote"); tell(nil); here.run(0.2); eq("all gone", form.Visible or paper.Visible, false)
	state:SetAttribute("RunId", "next"); state:SetAttribute("Phase", "Excuse"); tell({ stage = "Write", at = 2000, asks = { Left = 2, Right = 1 }, sent = {} }, 1000 + here.now + 1); here.run(0.3)
	eq("empty in the next run", left.Text .. right.Text, ""); right.Text = "a wall"; here.run(1); eq("the time is up, and it is sent", #asked, 2)
	eq("no errors", table.concat(here.errors, "\n"), "")
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
