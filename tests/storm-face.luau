--!strict
-- The tornado on a screen: the real script of a client with stand-in parts. His face has to be there, look where he goes, stand in front of the
-- funnel, change its mood with what happens, and nothing of it may be left when he goes.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	for _, case in { { calm = false, touch = false, small = false }, { calm = true, touch = false, small = false }, { calm = false, touch = true, small = false }, { calm = false, touch = true, small = true } } do
		local high = if case.small then 38 else 72
		local function say(rule: string): string
			return `{if case.small then "indoors" else "outdoors"}{if case.calm then ", calm" else ""}{if case.touch then ", phone" else ""}: {rule}`
		end
		local here = theatre(true)
		local client, V, CF = "src/run/client/", here.Vector3, here.CFrame
		local none = function() end
		here.services.Lighting, here.services.Debris = here.make("Lighting", "Lighting"), { AddItem = none }
		for name, value in {
			Ui = { calm = function()
				return case.calm
			end },
			Sfx = { at = none, play = none, make = function()
				local sound = here.make("AudioPlayer", "Sound")
				sound.Play = none
				return sound
			end },
			Obey = { look = function()
				return { particles = 1, extras = not case.touch }
			end },
			Poses = { apply = none },
			Fx = { Wind = function(parent)
				return here.make("ParticleEmitter", "Wind", parent)
			end },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" or name == "Obey" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		here.stand(client .. "Controllers/MoodController.luau", { Thump = none })
		here.stand("src/common/shared/Art.luau", { of = tostring, either = tostring })
		here.services.UserInputService.PreferredInput = "Keyboard"
		local frames: { any }, parts: { any } = {}, {}
		here.workspace.BulkMoveTo = function(_, list, places)
			parts, frames = list, places
		end
		local me = here.join(1, "me", V.new(0, 3, 90))
		here.players.LocalPlayer = me
		here.workspace.CurrentCamera = { CFrame = CF.new(0, 6, 90) }
		local Face = here.load(client .. "StormFace.luau")
		local controller = here.load(client .. "Controllers/StormController.luau")
		controller.Start()
		check(say("whoever it whirls is moved before the camera looks at them"), here.services.RunService.Bound.Storms and here.services.RunService.Bound.Storms.at < here.Enum.RenderPriority.Camera.Value)

		local map = here.make("Folder", "ContractMap")
		local model = here.make("Model", "Tornado", map)
		local body = here.make("Part", "Body", model)
		body.Position, body.CFrame = V.new(0, 1.5, 0), CF.lookAlong(V.new(0, 1.5, 0), V.new(0, 0, 1))
		for name, value in { Creature = "Tornado", High = high, Base = if case.small then 6 else 10, Top = if case.small then 24 else 40, Pull = 45, Core = 7, Small = case.small, Storm = 1, Lands = here.workspace:GetServerTimeNow() } :: { [string]: any } do
			model:SetAttribute(name, value)
		end
		map.Parent = here.workspace
		here.workspace.ChildAdded:Fire(map)
		for _, item in here.workspace:FindFirstChild("Storm"):GetDescendants() do
			if item.ClassName == "ParticleEmitter" then
				item.Emit = none
			end
		end
		local function pass(seconds: number)
			for _ = 1, math.round(seconds * 30) do
				here.run(1 / 30)
				here.services.RunService.PreRender:Fire(1 / 30)
			end
		end
		pass(1)
		check(say(`no error: {here.errors[1]}`), #here.errors == 0)
		local scale = Face.scale(high, case.small)
		-- Each stand-in part knows its colour, so the pieces are found by what they are.
		local function of(color: string): any
			for i, part in parts do
				if part.Color and part.Color:ToHex():upper() == color then
					return frames[i], part
				end
			end
			return nil
		end
		local function there(place: any): boolean
			return place ~= nil and place.Position.Y > -100
		end
		local function numbers()
			for i = 1, #parts do
				local p = frames[i] and frames[i].Position
				check(say("every piece has a place"), p and p.X == p.X and p.Y == p.Y and p.Z == p.Z and p.Magnitude < 600)
			end
		end
		pass(3)
		numbers()
		local head, skull = of("8D837D")
		local nose = of("B27745")
		local arms = 0
		for i, part in parts do
			arms += if part.Size.Y > 1.1 * scale and part.Color and part.Color:ToHex():upper() == "C6AC92" and part.Size.X < 1.8 * scale and math.abs(frames[i].Position.Z) < 60 then 1 else 0
		end
		check(say(`a phone gets shorter chains for the arms, {arms}`), arms == (if case.touch then 6 else 8))
		check(say("the face is there"), there(head) and there(nose) and there(of("FFE169")) and there(of("F0DEC6")))
		check(say("it looks where he goes"), nose.Position.Z > head.Position.Z + 2 * scale)
		check(say("about half of the whole height, or what fits under a ceiling"), if case.small then skull.Size.Y > 4 else skull.Size.Y + 2 * scale > high * 0.4)
		check(say("under the ceiling"), not case.small or of("F5772A").Position.Y < 12)
		local belt, band = of("E03A30")
		check(say("the belt goes around the funnel"), belt and band.Size.X / 2 > (if case.small then 3.4 else 7.3))
		for i, part in parts do
			if part.ClassName == "Part" and there(frames[i]) and (part.Transparency or 0) < 1 and part.Color:ToHex():upper() == "A08872" then
				check(say("no funnel in front of the face"), math.abs(frames[i].Position.Y - nose.Position.Y) > scale)
			end
		end
		-- He turns smoothly.
		body.CFrame = CF.lookAlong(V.new(0, 1.5, 0), V.new(1, 0, 0))
		pass(0.1)
		local soon = of("B27745").Position - of("8D837D").Position
		pass(4)
		local later = of("B27745").Position - of("8D837D").Position
		check(say("he turns, but not at once"), soon.Z > soon.X and later.X > later.Z and later.X > 2 * scale)
		-- Moods
		local face = Face.make(high, case.small, case.touch, function()
			return 1
		end, none)
		check(say("furious by itself"), Face.mood(face, 5, false) == "Glare")
		Face.Took(face, 5, "FF0000")
		check(say("sucks while he takes something"), Face.mood(face, 5.5, false) == "Suck" and Face.mood(face, 8, false) == "Glare")
		Face.Shout(face, 5.2)
		check(say("shouts when he throws"), Face.mood(face, 5.5, false) == "Shout")
		check(say("without breath he droops, whatever else happens"), Face.mood(face, 5.5, true) == "Tired")
		local proud, tipped = of("F5772A").Position.Y, 0
		model:SetAttribute("Took", "FF0000,00FF00")
		pass(0.6)
		numbers()
		local cheeks = false -- their stand-in is the only thing of this colour that is so much wider than it is high
		for i, part in parts do
			cheeks = cheeks or (part.Color and part.Color:ToHex():upper() == "C6AC92" and part.Size.X > 5.5 * scale and there(frames[i]))
		end
		check(say("round cheeks while he takes something"), cheeks)
		pass(2)
		model:SetAttribute("DownUntil", 1e9)
		pass(3)
		tipped = of("F5772A").Position.Y
		numbers()
		check(say("the cone slips"), tipped < proud - 0.5 * scale)
		check(say(`no error at the end: {here.errors[1]}`), #here.errors == 0)
		-- He is gone.
		map.Parent = nil
		pass(0.2)
		check(say("nothing is left"), here.workspace:FindFirstChild("Storm") == nil)
	end
	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
