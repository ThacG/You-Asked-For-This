--!strict
-- The button of loot in ToolController, with a mouse, a thumb and a controller: when it is there, what it says, when it asks once more,
-- and what is sent. The tools beside it go on as before.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	for _, with in { "KeyboardAndMouse", "Touch", "Gamepad" } do
		local function say(rule: string): string
			return `{with}: {rule}`
		end
		local here = theatre(true)
		local client = "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local none = function() end
		local white: any = {}
		white.Lerp = function()
			return "grey"
		end
		local asked, items, phase = {} :: { any }, {} :: { any }, "Contract"
		local buttons: { [string]: any } = {}
		local function words(parent: any): any
			return here.make("TextLabel", "Words", parent)
		end
		here.stand("src/lobby/client/Ui.luau", { make = function(class, _, parent)
			return here.make(class, class, parent)
		end })
		here.stand("src/lobby/client/Kit.luau", setmetatable({
			text = words, box = function(parent)
				return here.make("Frame", "Box", parent)
			end,
		}, { __index = function()
			return white
		end }))
		here.stand(client .. "Hardware.luau", { INK = white, glass = none, key = function(parent, text, _, _, _, _, _, act)
			local base = here.make("Frame", text, parent)
			local face = here.make("TextButton", "Face", base)
			face.Text, buttons[text] = text, { face = face, press = act }
			return face
		end, round = function(parent, name, _, _, act)
			local base = here.make("Frame", name, parent)
			local push: any = { base = base, label = here.make("TextLabel", "Label", base), press = act }
			push.tint = function(color)
				push.color = color
			end
			buttons["Thumb" .. name] = push
			return push
		end })
		here.stand(client .. "Thumbs.luau", { SIZE = 56, place = none })
		here.stand(client .. "Sfx.luau", { at = none, play = none })
		here.stand(client .. "Fx.luau", {})
		here.stand("src/run/shared/DepthPieces.luau", {})
		here.stand(client .. "Controllers/HandsController.luau", { Jab = none })
		here.stand(client .. "Controllers/PhotoController.luau", { Raised = none, Toggle = none, Zoom = none, Shutter = none })
		here.stand("src/common/client/Keys.luau", { code = function(name)
			return if name == "PadTool" then here.Enum.KeyCode.ButtonR2 else nil
		end, name = function(name)
			return name
		end })
		here.stand(client .. "State.luau", { get = function(name)
			return if name == "Phase" then phase else nil
		end, items = function()
			return items
		end, ask = function(...)
			table.insert(asked, { ... })
		end, Notice = { OnClientEvent = here.signal() } })
		local input = here.services.UserInputService
		input.PreferredInput, input.InputBegan, input.InputChanged = here.Enum.PreferredInput[with], here.signal(), here.signal()
		here.services.ProximityPromptService = here.services.ProximityPromptService or {}
		here.services.ProximityPromptService.PromptButtonHoldBegan = here.signal()
		local me = here.join(1, "me", V.new(0, 3, 60))
		here.players.LocalPlayer = me
		here.workspace.CurrentCamera = { CFrame = CF.lookAt(V.new(0, 5, 0), V.new(0, 5, 10)) }
		local Controller = here.load(client .. "Controllers/ToolController.luau")
		local gui = here.make("ScreenGui", "Run", me)
		here.begin(function()
			Controller.Attach(gui)
		end)
		local use, thumb = buttons.USE, buttons.ThumbUse
		local function fire()
			if with == "Touch" then
				thumb.press()
			else
				input.InputBegan:Fire(if with == "Gamepad"
					then { KeyCode = here.Enum.KeyCode.ButtonR2, UserInputType = here.Enum.UserInputType.Gamepad1 }
					else { UserInputType = here.Enum.UserInputType.MouseButton1 }, false)
			end
		end
		local function seen(): boolean
			Controller.Draw()
			local right, wrong = thumb.base.Visible, use.face.Parent.Visible
			if with ~= "Touch" then
				right, wrong = wrong, right
			end
			check(say("never both buttons"), not wrong)
			return right == true
		end
		local function text(): string
			Controller.Draw()
			return if with == "Touch" then thumb.label.Text else use.face.Text
		end
		local function hold(kind: string?, id: number?, slot: number?)
			items = if kind then { { id = id or 7, kind = kind, slot = slot or 1 } } else {}
			me:SetAttribute("Slot", 1)
			me:SetAttribute("Holding", kind)
		end
		local now = function(): number
			return here.workspace:GetServerTimeNow()
		end

		check(say("empty hands, no button"), not seen())
		hold("Mug")
		check(say("nothing before the server has said so"), not seen())
		me:SetAttribute("LootReady", 0)
		me:SetAttribute("LootUses", 3)
		me:SetAttribute("LootCost", 3)
		check(say("a mug has one"), seen())
		check(say(`it says what and how often: {text()}`), string.find(text(), "SIP", 1, true) and (with == "Touch" or string.find(text(), "×3", 1, true) and string.find(text(), "$3", 1, true)))
		check(say("and which key"), with == "Touch" or string.find(text(), if with == "Gamepad" then "RT" else "CLICK", 1, true))
		fire()
		check(say("one press asks once, for this thing and this way"), #asked == 1 and asked[1][1] == "UseTool" and asked[1][2] == 7 and math.abs(asked[1][3]) < 0.01)
		me:SetAttribute("LootReady", now() + 2)
		fire()
		check(say(`it waits: {text()}`), #asked == 1 and string.find(text(), "2s", 1, true))
		me:SetAttribute("LootReady", 0)

		hold("Weekend", 8)
		me:SetAttribute("LootUses", 1)
		me:SetAttribute("LootCost", 160)
		fire()
		check(say(`a dear one asks first: {text()}`), #asked == 1 and string.find(text(), "$160", 1, true) and string.find(text(), "?", 1, true))
		fire()
		check(say("and then does it"), #asked == 2 and asked[2][2] == 8)
		fire()
		check(say("and asks again the next time"), #asked == 2)
		here.now += 4
		check(say("the question does not stay"), not string.find(text(), "?", 1, true))
		fire()
		check(say("a late answer is a new question"), #asked == 2)
		hold("Printer", 9)
		fire()
		check(say("yes to one thing is no yes to another"), #asked == 2)

		-- Both arms full, and out of use
		hold("CastleHeavy", 10)
		me:SetAttribute("Carrying", "Drawbridge winch")
		me:SetAttribute("LootCost", 4)
		here.now += 4
		fire()
		check(say("heavy things have one as well"), #asked == 3 and seen())
		me:SetAttribute("LootReady", nil)
		check(say("used up, it goes"), not seen())
		fire()
		check(say("and a press does nothing"), #asked == 3)
		me:SetAttribute("LootReady", 0)
		phase = "Ended"
		check(say("not after the contract"), not seen())
		phase = "Contract"
		me:SetAttribute("Carrying", nil)
		hold("Parachute", 11)
		check(say("loot with a habit and no button has none"), not seen())

		-- The tools go on as before
		me:SetAttribute("LootReady", nil)
		hold("ToolNet", 12)
		me:SetAttribute("ToolReady", 0)
		me:SetAttribute("ToolUses", 2)
		check(say(`a tool still works: {text()}`), seen())
		fire()
		check(say("and asks for itself"), #asked == 4 and asked[4][2] == 12)
		check(say(`no errors: {here.errors[1]}`), #here.errors == 0)
	end
	for i, rule in failed do
		failed[i] = "FAILED " .. rule
	end
	table.insert(failed, `{checks} checks, {#failed} failed`)
	return table.concat(failed, "\n")
end
