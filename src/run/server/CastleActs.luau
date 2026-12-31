--!strict
-- What the castle does: catapults throw loot home, and a gate falls shut behind you. Two levers move the gate, one on each side of the wall.
-- The hole in the wall is the other way in, through the moat. PlaceService runs this and hands over its tools, the numbers are in Places.
local CreatureService = require(script.Parent.Services.CreatureService)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)

return function(tools: any): { [string]: any }
	local function later(now: any): number
		return now.now + now.random:NextNumber(now.row.open[1], now.row.open[2])
	end

	-- A gatehouse that lies in ruins has no gate any more.
	local function ruined(now: any): boolean
		local broken = SmashService.Broken() or {}
		return broken[now.house] == true
	end

	local function throw(now: any, index: number, player: Player)
		local row, spot = now.row, now.spots[index]
		if not player:GetAttribute("Holding") then
			StateService.Tell(player, "NoAmmo")
			return
		end
		local to = now.map.place(Vector3.new(now.random:NextNumber(-row.wide, row.wide), 3, now.random:NextNumber(row.near, row.far))) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
		local item = StorageService.Fling(player, to)
		if not item then
			StateService.Tell(player, "NoAmmo")
			return
		end
		tools.rest(now, index, row.rest)
		local thing = now.map.plan.things[spot.at.thing]
		local starts = workspace:GetServerTimeNow() + 0.35
		local mark = Instance.new("Configuration") -- clients draw the way it takes
		mark.Name = "Shot"
		mark:SetAttribute("Item", item)
		mark:SetAttribute("From", now.map.place(Vector3.new(thing.x, 7, thing.z)).Position)
		mark:SetAttribute("Starts", starts)
		mark.Parent = now.map.folder
		task.delay(row.flight + 2, mark.Destroy, mark)
		spot.part:SetAttribute("Fires", starts)
		table.insert(now.shots, { lands = now.now + 0.35 + row.flight, at = to.Position })
		StateService.Tell(player, "Flung")
	end

	return { Siege = {
		action = "Throw loot home", hold = 0.35,
		load = function(now: any)
			now.shots, now.falls, now.warned, now.house = {}, nil, false, 0
			for i, thing in now.map.plan.things do
				if thing.kind == "GateHouse" then
					now.house = i
					break
				end
			end
			for _, spot in now.spots do
				if spot.at.kind == "Lever" and spot.prompt then
					spot.prompt.ActionText, spot.prompt.HoldDuration = "Drop gate", 0.6
				end
			end
			tools.soak(now)
		end,
		use = function(now: any, index: number, player: Player)
			if now.spots[index].at.kind ~= "Lever" then
				throw(now, index, player)
			elseif not ruined(now) and tools.pull(now, 1, player) then
				now.falls, now.warned = later(now), false
				now.map.folder:SetAttribute("GateFalls", nil)
			end
		end,
		step = function(now: any, clock: number)
			for i = #now.shots, 1, -1 do
				if clock >= now.shots[i].lands then
					CreatureService.Noise("Clatter", now.shots[i].at, now.row.loud)
					table.remove(now.shots, i)
				end
			end
			tools.wade(now)
			if now.gone then
				return
			elseif ruined(now) then
				now.gone = true
				if now.gates[1] then
					tools.pull(now, 1)
				end
				now.map.folder:SetAttribute("GateFalls", nil)
				local raised = now.map.folder:FindFirstChild("GateRaised") -- nothing holds it up there any more
				if raised then
					raised:Destroy()
				end
				for i, spot in now.spots do
					if spot.at.kind == "Lever" then
						tools.rest(now, i, math.huge)
					end
				end
				return
			end
			-- The rope is old. It creaks, and then the gate comes down by itself.
			now.falls = now.falls or later(now)
			if now.gates[1] then
				return
			elseif clock >= now.falls then
				-- With somebody right under it, it holds once more. It never comes down without having creaked.
				now.falls, now.warned = if tools.pull(now, 1) then later(now) else clock + now.row.warn, false
				now.map.folder:SetAttribute("GateFalls", nil)
			elseif not now.warned and clock >= now.falls - now.row.warn then
				now.warned = true
				now.map.folder:SetAttribute("GateFalls", workspace:GetServerTimeNow() + now.falls - clock)
			end
		end,
		unload = function()
			tools.dry()
		end,
	} }
end
