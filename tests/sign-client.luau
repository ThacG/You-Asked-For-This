--!strict
-- The sign somebody wears, on a screen: the real SignController. The own one is hidden and a label says the same, the others stay.
return function(theatre: any): string
	local passed, failed = 0, {} :: { string }
	local function check(rule: string, ok: any)
		passed += if ok then 1 else 0
		if not ok then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local client = "src/run/client/"
	here.stand("src/common/client/Keys.luau", {})
	local me = here.join(1, "Me", here.Vector3.new(0, 3, 100))
	here.make("Folder", "PlayerGui", me)
	here.players.LocalPlayer = me
	local Collection = here.services.CollectionService
	local came = here.signal()
	Collection.GetInstanceAddedSignal = function()
		return came
	end
	local function sign(id: number): (any, any)
		local part = here.make("Part", "Sign", here.workspace)
		part:SetAttribute("Wearer", id)
		local gui = here.make("SurfaceGui", "Words", part)
		gui.Enabled, part.LocalTransparencyModifier = true, 0
		here.tag(part, "WornSign")
		came:Fire(part)
		return part, gui
	end
	local first, words = sign(1)
	here.load(client .. "Controllers/SignController.luau").Start()
	local second, others = sign(2)
	local third = sign(1)
	check("the own sign is hidden", first.LocalTransparencyModifier == 1 and words.Enabled == false)
	check("the next one too", third.LocalTransparencyModifier == 1)
	check("everybody else's is there", second.LocalTransparencyModifier == 0 and others.Enabled == true)
	check("no label without a sign", me.PlayerGui:FindFirstChild("RunSign") == nil)
	me:SetAttribute("SignText", "ONE")
	local gui = me.PlayerGui:FindFirstChild("RunSign")
	local function says(text: string): boolean
		for _, item in if gui then gui:GetDescendants() else {} do
			if item:IsA("TextLabel") and item.Text == text then
				return true
			end
		end
		return false
	end
	check("a label says it", gui and gui.Enabled and says("YOU ARE") and says("ONE"))
	me:SetAttribute("SignText", "ANOTHER")
	check("and changes with it", says("ANOTHER") and not says("ONE"))
	me:SetAttribute("SignText", nil)
	check("it goes with the sign", gui and not gui.Enabled)
	me:SetAttribute("SignText", "ANOTHER")
	check("and comes back", gui and gui.Enabled and says("ANOTHER"))
	check(`no errors: {here.errors[1]}`, #here.errors == 0)
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
