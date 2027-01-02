--!strict
-- The real drawing of every huge one over the real server, on the pretend game: no mood it cannot draw, no piece that flies off or is
-- nowhere, whoever it has is moved along on their own screen, and nothing stays when it goes.
-- What somebody does so that it shows everything it can, and everything it has to show in the open and in a building.
local function held(it: any, one: any): boolean
	return it.Huge.Holds(one)
end
local function before(it: any, one: any, far: number) -- to a spot it looks at
	local mind = it.mind
	local yaw = mind.gaze or mind.yaw
	it.at(one, mind.x + math.sin(yaw) * far, mind.z + math.cos(yaw) * far)
	local x, z = it.spot(one)
	it.face[one] = { mind.x - x, mind.z - z }
end
local function press(it: any, name: string, one: any)
	for _, item in it.folder:GetDescendants() do
		if item.ClassName == "ProximityPrompt" and item.Name == name and item.Enabled then
			item.Triggered:Fire(one)
		end
	end
end
local ALL = {
	Sandworm = { open = "Arc Deep Hunt Rise Roam", halls = "Arc Deep Hunt Rise Roam", lure = function(it, one, tick)
		if not held(it, one) and tick % 200 < 120 then
			it.at(one, math.sin(tick / 12) * 30, 100 + math.cos(tick / 12) * 30)
		end
	end },
	Cyclops = { open = "Aim Blind Pick Rest Walk", halls = "Aim Away Blind Lean Pick Rest", lure = function(it, one, tick)
		one:SetAttribute("TorchOff", tick < 900)
		before(it, one, if it.mind.side then 24 else 45)
	end },
	HauntedHouse = { open = "Sit Sleep Still Stir Walk", halls = "Away Carry Lean Sleep Still Stir", lure = function(it, one, tick)
		local mind = it.mind
		if mind.mode == "Still" and not held(it, one) then
			it.at(one, if mind.side then mind.side.x + mind.side.outX * 4 else mind.x, if mind.side then mind.side.z + mind.side.outZ * 4 else mind.z)
		end
		if tick > 800 and tick % 5 == 0 then
			press(it, "Knock", one)
		end
	end },
	Colossus = { open = "Sit Sleep Still Wake Walk", halls = "Away Hand Lift Reach Sleep", lure = function(it, one, tick)
		if held(it, one) then
			if tick > 900 and tick % 8 == 0 then
				press(it, "Scratch", one)
			end
		elseif tick > 400 and tick % 10 == 0 then
			local at = it.load("Creatures/Huge/Colossus.luau").ladder(it.mind)
			it.at(one, at.x, at.z)
			press(it, "Climb", one)
		end
	end },
	Flytrap = { open = "Awake Droop Seed", halls = "Awake Droop Seed", lure = function(it, one, tick)
		if held(it, one) or #it.mind.vines < 4 then
			return
		end
		local vines = it.mind.vines
		local vine = vines[tick // 60 % #vines + 1]
		it.at(one, vine.x + 3, vine.z)
		if tick > 1000 and tick % 4 == 0 then
			press(it, "Close", one)
		end
	end },
	Hydra = { open = "Quarrel Roam Sulk", halls = "Away Lean Sulk Visit", lure = function(it, one, tick)
		if tick > 300 then -- stands there until two of them want it
			local side = it.mind.side
			it.at(one, if side then side.x - side.outX * 16 else it.mind.x, if side then side.z - side.outZ * 16 else math.max(30, it.mind.z - 24))
		end
	end },
	Jellyfish = { open = "Charge Dim Drift", halls = "Away Charge Dim Drift Peek", lure = function(it, one, tick)
		if held(it, one) then
			if tick > 500 then
				press(it, "Take the cord", one)
			end
		else
			for _, thread in it.mind.threads do
				if not thread.cargo and thread.x ^ 2 + thread.z ^ 2 > 50 ^ 2 and tick % 90 < 30 then
					it.at(one, thread.x, thread.z)
				end
			end
		end
	end },
	Centipede = { open = "Away Knot Rest Run Trip", halls = "Away Knot Rest Run Trip", lure = function(it, one, tick)
		for i, lace in if it.mind.mode == "Rest" and tick % 30 == 0 then it.mind.laces else {} do
			if not lace.tied then
				local at = it.load("Creatures/Huge/Centipede.luau").shoe(it.mind, lace.seg, lace.side)
				it.at(one, at.x, at.z)
				press(it, "Tie together", one)
				return
			end
		end
	end },
	SkyWhale = { open = "Dizzy Sneeze Suck Swim", halls = "Away Dizzy Peek Sneeze Suck Swim", lure = function(it, one, tick)
		if held(it, one) then
			if tick > 700 and tick % 6 == 0 then
				press(it, "Grind", one)
			end
		elseif it.mind.mouth then
			it.at(one, it.mind.mouth.x, it.mind.mouth.z)
		elseif tick % 60 == 0 and it.mind.x ^ 2 + it.mind.z ^ 2 > 50 ^ 2 then
			it.at(one, it.mind.x, it.mind.z)
		end
	end },
	WalkingVolcano = { open = "Daze Heave Nap Sit Walk", halls = "Away Daze Heave Lean Look Nap Sit", lure = function(it, one, tick)
		local mind = it.mind
		local side = mind.side
		if side then
			local off = math.sin(tick * 0.12) * 14
			it.at(one, side.x - side.outX * 14 + side.outZ * off, side.z - side.outZ * 14 + side.outX * off)
		elseif mind.mode == "Sit" or mind.mode == "Heave" or mind.mode == "Daze" then
			it.at(one, mind.x + math.sin(tick * 0.07) * 26, mind.z + math.cos(tick * 0.07) * 26)
		else
			it.at(one, mind.x + 30, mind.z)
		end
	end },
} :: { [string]: { open: string, halls: string, lure: (any, any, number) -> () } }
-- What one has to hear in the open. HydraBonk, HydraRip and HydraPop need their own luck, vfx/GearStamp/film shows them.
local HEARD = {
	Centipede = "LongStop LongPuff LongRun LongLace LongWiggle LongShoes LongGiggle", SkyWhale = "WhaleAchoo WhalePop WhaleHic WhaleBubble",
	WalkingVolcano = "PeakHeave PeakHic PeakSpew PeakSteam PeakDizzy PeakFall PeakSnore",
} :: { [string]: string }
return function(T: any)
	for id, row in ALL do
		for _, place in { "Desert", "Backrooms" } do
			local it = T.stage(id, place)
			local here, name = it.here, `{id} {place}`
			local client, sounds, tripped, knocks, fell, loud = "src/run/client/", {}, {}, 0, {}, {}
			for file, api in {
				["Fx.luau"] = { Step = function() end, Roar = function() end, Chips = function() end },
				["Ui.luau"] = { calm = function()
					return false
				end },
				["Obey.luau"] = { look = function()
					return { particles = 1 }
				end },
				["Sfx.luau"] = { at = function(_, sound, volume)
					sounds[sound] = true
					if sound == "LongTrip" then
						table.insert(tripped, here.now)
					elseif sound == "SurpriseCrash" and volume < 0.3 then
						knocks += 1
					elseif sound == "PeakFall" then
						table.insert(fell, here.now)
					elseif sound == "SurpriseCrash" or sound == "HouseSit" then
						table.insert(loud, here.now)
					end
				end },
				["Controllers/MoodController.luau"] = { Thump = function() end },
			} do
				here.stand(client .. file, api)
			end
			local one = it.join(1, "One", it.V.new(0, 3, 90))
			here.players.LocalPlayer = one
			local root = one.Character.PrimaryPart
			here.workspace.CurrentCamera = here.workspace.CurrentCamera or here.make("Camera", "Camera", here.workspace)
			here.workspace.CurrentCamera.CFrame = here.CFrame.new(0, 10, 60)
			function here.workspace:BulkMoveTo(parts: { any }, frames: { any })
				for i, part in parts do
					part.CFrame = frames[i]
				end
			end
			here.services.MaterialService, here.services.Debris, here.services.Lighting = here.make("MaterialService"), here.make("Debris"), here.make("Lighting", "Lighting")
			local Art = here.load(client .. "HugeArt.luau")
			here.change(client .. "Controllers/HugeController.luau", function(source) -- it has to know everybody in the folder HugeBodies
				return (string.gsub(source, 'for _, name in { "Colossus"[^}]*}', 'for _, name in { "Colossus", "Flytrap", "Hydra", "Jellyfish", "Centipede", "SkyWhale", "WalkingVolcano" }'))
			end)
			local Controller = here.load(client .. "Controllers/HugeController.luau")
			Controller.Start()
			local bound = here.services.RunService.Bound.HugeOnes
			T.check("whoever it holds is moved before the camera looks at them", bound and bound.at < here.Enum.RenderPriority.Camera.Value)
			local falls = (id == "Centipede" or id == "WalkingVolcano") and place == "Desert"
			if falls then
				here.stand(client .. "State.luau", { on = function() end, Notice = { OnClientEvent = here.signal() } })
				here.workspace.ChildRemoved = here.signal()
				here.load(client .. "Controllers/SurpriseController.luau").Start()
			end
			it.begin()
			it.state:SetAttribute("EndsAt", 4000)
			if falls then -- the pretend game does not say by itself that something was added
				it.folder.ChildAdded, it.folder.ChildRemoved = here.signal(), here.signal()
				here.workspace.ChildAdded:Fire(it.folder)
			end
			local modes, worst, frames = {}, 0, 0
			local rig: any
			local rigs = {} -- with all the smaller ones, such as vines
			local build = Art.build
			Art.build = function(...: any)
				local new = build(...)
				table.insert(rigs, new)
				if ... == id then
					rig = new
				end
				return new
			end
			local shown = here.services.RunService.PreRender
			for tick = 1, 1800 do
				local body = T.part(it)
				it.step(0.1)
				local mind = it.mind
				modes[mind.mode] = true
				row.lure(it, one, tick)
				for _, item in if falls then it.folder:GetChildren() else {} do
					it.folder.ChildAdded:Fire(item) -- it knows the ones it has
				end
				shown:Fire(0.1)
				local at = root.Position
				T.check(`{name}: whoever it has is at {at}`, at.X == at.X and math.abs(at.X) < 400 and at.Y > -150 and at.Y < 120)
				if rig and body then
					frames += 1
					for joint, row in rig.joints do
						local at = row.frame.Position
						T.check(`{name}: {joint} is nowhere in {mind.mode}`, at.X == at.X and at.Y == at.Y and at.Z == at.Z)
						if at.Y > -400 then
							worst = math.max(worst, (at - body.Position).Magnitude)
						end
					end
				end
			end
			local list = {}
			for mode in modes do
				table.insert(list, mode)
			end
			T.check(`{name}: it was drawn`, frames > 500)
			T.check(`{name}: a piece is {math.round(worst)} studs away from it`, worst < 170)
			it.Giant.Unload()
			shown:Fire(0.1)
			for _, item in here.workspace:GetChildren() do
				T.check(`{name}: an effect stays on the screen`, item.Name ~= "GearFx" and item.Name ~= "Lump")
			end
			T.check(`{name}: it stays on the screen`, rig and rig.folder.Parent == nil)
			for _, other in rigs do
				T.check(`{name}: a piece stays on the screen`, other.folder.Parent == nil)
			end
			T.check(`{name}: {here.errors[1]}`, #here.errors == 0)
			T.check(`{name}: {here.warned[1]}`, #here.warned == 0) -- an effect that broke
			table.sort(list)
			local want = if place == "Desert" then row.open else row.halls
			T.check(`{name}: it only did {table.concat(list, " ")}`, table.concat(list, " ") == want)
			for _, sound in if place == "Desert" and HEARD[id] then string.split(HEARD[id], " ") else {} do
				T.check(`{name}: nobody heard {sound}`, sounds[sound])
			end
			if id == "WalkingVolcano" and falls then
				T.check(`{name}: it falls over and its own sitting down is still heard`, #fell > 0 and #loud > 0)
				for _, at in fell do
					for _, other in loud do
						T.check(`{name}: something loud at {other} beside the fall at {at}`, math.abs(other - at) > 0.6)
					end
				end
			elseif falls then -- up to eight rings land at the same moment
				T.check(`{name}: the fall is heard {#tripped} times, with {knocks} quiet knocks`, #tripped > 0 and knocks >= #tripped)
				for i = 2, #tripped do
					T.check(`{name}: two falls at {tripped[i]}`, tripped[i] - tripped[i - 1] > 5)
				end
			end
		end
	end
end
