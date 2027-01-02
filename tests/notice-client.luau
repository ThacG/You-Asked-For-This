--!strict
-- The form of the notice of termination on a screen: the real NoticeController with the real kit, and a server that only says what it would say.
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
	local asked = {} :: { any }
	here.services.RunService.BindToRenderStep = function() end
	here.stand("src/run/client/Sfx.luau", { play = function() end, at = function() end })
	here.stand("src/common/shared/Art.luau", { of = function(name: string)
		return name
	end })
	here.stand("src/common/client/MutationLook.luau", {})
	here.stand("src/common/client/Keys.luau", { attach = function() end })
	local hooks = { Form = nil :: any, Done = nil :: any }
	here.stand("src/run/client/GearFxNotice.luau", hooks)
	local me = here.join(1, "Ann")
	here.players.LocalPlayer = me
	here.make("PlayerGui", "PlayerGui", me)
	local state = here.make("Configuration", "RunState", here.replicated)
	local notice = here.make("RemoteEvent", "Notice", state)
	here.make("RemoteEvent", "Request", state).FireServer = function(_, ...: any)
		table.insert(asked, { ... })
	end
	here.make("Camera", "CurrentCamera", here.workspace)
	state:SetAttribute("Phase", "Contract")
	local controller = here.load("src/run/client/Controllers/NoticeController.luau")
	local words = here.load("src/run/shared/RunText.luau")
	coroutine.wrap(controller.Start)()
	here.run(0.3)
	local form = me.PlayerGui:FindFirstChild("RunNotice"):FindFirstChild("NoticeForm")
	local function find(name: string, class: string?): any
		for _, item in form:GetDescendants() do
			if item.Name == name and (not class or item.ClassName == class) then
				return item
			end
		end
		error(`no {name}`)
	end
	local function says(text: string): boolean
		for _, item in form:GetDescendants() do
			if item.Text == text and item.Visible ~= false then
				return true
			end
		end
		return false
	end
	local field = find("Name", "TextBox")
	local function typed(word: string)
		field.Text = word
		field:GetPropertyChangedSignal("Text"):Fire()
	end
	local function press(name: string)
		find(name).Face.Activated:Fire()
		here.run(0.05)
	end
	local function clock(): number
		return here.workspace:GetServerTimeNow()
	end
	eq("nothing before", form.Visible, false)
	me:SetAttribute("Item1", "Termination")
	hooks.Form({ kinds = { "IceMan", "Robot" }, stops = clock() + 15 })
	here.run(0.3)
	eq("the form unfolds", form.Visible, true)
	eq("with everybody on duty", says(words.name("IceMan")) and says(words.name("Robot")), true)
	eq("and no more than that", find("Kind3").Visible, false)
	press("SIGN IT")
	eq("nothing is sent empty", #asked, 0)
	eq("and it says why", says("Write a name, or pick one."), true)
	find("Kind2").Activated:Fire()
	eq("a pick writes the name", field.Text, words.name("Robot"))
	press("SIGN IT")
	eq("sent", `{#asked}/{asked[1] and asked[1][1]}/{asked[1] and asked[1][2]}/{asked[1] and asked[1][3]}`, "1/Termination/Item1/Robot")
	press("SIGN IT")
	eq("not twice at once", #asked, 1)
	notice.OnClientEvent:Fire("GearName")
	here.run(0.1)
	eq("a name nobody has leaves the paper open", form.Visible and says(words.Notices.GearName[2]), true)
	here.run(1)
	typed("somebody else")
	press("SIGN IT")
	eq("a typed name goes as it is, the server decides", asked[2] and asked[2][3], "somebody else")
	typed(string.rep("x", 90))
	eq("not too long", #field.Text, 64)
	hooks.Done()
	here.run(0.3)
	eq("signed, and the paper is folded up", form.Visible, false)
	hooks.Form({ kinds = { "IceMan" }, stops = clock() + 15 })
	here.run(0.3)
	eq("one name writes itself", field.Text, words.name("IceMan"))
	here.run(15)
	eq("the time is up", form.Visible, false)
	hooks.Form({ kinds = {}, stops = clock() + 15 })
	here.run(0.3)
	eq("nobody there", says("Nobody here can be let go."), true)
	press("PUT AWAY")
	here.run(0.3)
	eq("put away", form.Visible, false)
	hooks.Form({ kinds = { "IceMan" }, stops = clock() + 15 })
	here.run(0.2)
	state:SetAttribute("Phase", "Vote")
	here.run(0.3)
	eq("nothing after the contract", form.Visible, false)
	eq("no errors", table.concat(here.errors, "\n"), "")
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
