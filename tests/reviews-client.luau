--!strict
-- The review on a screen: the real ReviewController with the real kit, and a server that only says what it would say.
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
	local sounds: { string } = {}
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
	here.make("RemoteEvent", "Request", state)
	here.make("Camera", "CurrentCamera", here.workspace)
	local controller = here.load("src/run/client/Controllers/ReviewController.luau")
	coroutine.wrap(controller.Start)()
	here.run(0.3)
	local hud = here.make("ScreenGui", "RunHud", me.PlayerGui)
	local toast = here.make("Frame", "Toast", hud)
	toast.Visible = false
	local slip = me.PlayerGui:FindFirstChild("RunReview"):FindFirstChild("Review")
	local function says(words: string): any
		for _, item in slip:GetDescendants() do
			if type(item.Text) == "string" and string.find(item.Text, words, 1, true) then
				return item
			end
		end
		return nil
	end
	local function gold(): number
		local lit, colors = 0, {}
		for _, item in slip:GetDescendants() do
			if item.Text == "★" then
				table.insert(colors, item.TextColor3)
			end
		end
		for _, color in colors do
			lit += if color == here.gold then 1 else 0
		end
		return lit
	end
	local function review(stars: number, tip: number): string
		return here.services.HttpService:JSONEncode({ of = "Cat", by = "THE CAT", stars = stars, text = "It was fine.", own = "You walk like a wardrobe.", tip = tip, wish = false })
	end

	state:SetAttribute("Phase", "Contract"); here.run(0.3); eq("nothing before", slip.Visible, false)
	state:SetAttribute("Review", review(5, 40)); here.run(0.3); eq("nothing until the vote", slip.Visible, false)
	toast.Visible = true
	state:SetAttribute("Phase", "Vote"); here.run(0.3); eq("a message goes first", slip.Visible, false); eq("and quietly", #sounds, 0)
	toast.Visible = false; here.run(0.3)
	if #here.errors > 0 then
		error(table.concat(here.errors, "; "))
	end
	eq("there it is", slip.Visible, true); eq("from whom", says("THE CAT") ~= nil, true); eq("its own line", says("wardrobe") ~= nil, true); eq("the tip", says("TIP") ~= nil, true); eq("stars", says("5/5") ~= nil, true)
	for _, item in slip:GetDescendants() do
		if item.Text == "★" then
			here.gold = item.TextColor3
			break
		end
	end
	eq("five lit", gold(), 5); eq("one sound", #sounds, 1)
	state:SetAttribute("Phase", "Travel"); here.run(0.6); eq("gone again", slip.Visible, false)
	state:SetAttribute("Review", nil); state:SetAttribute("Phase", "Vote"); here.run(0.3); eq("a failed one has none", slip.Visible, false)
	state:SetAttribute("Phase", "Contract"); here.run(0.3)
	state:SetAttribute("Review", review(2, 0)); state:SetAttribute("Phase", "Vote"); here.run(0.3)
	eq("the second round", slip.Visible, true); eq("two lit", gold(), 2); eq("no tip", says("NO TIP") ~= nil, true); eq("its sound again", #sounds, 2)
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
