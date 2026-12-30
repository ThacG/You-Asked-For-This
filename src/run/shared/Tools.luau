--!strict
local Tools = {}
Tools.Order = { "Camera", "Net", "Trap", "Glove", "Crackers", "Duck" }
Tools.List = {
	Camera = { name = "Evidence camera", uses = 0, wait = 10, price = 5, reach = 32, hold = 2.2, source = "Flash" },
	Net = { name = "Paper jam", uses = 2, wait = 1.5, price = 4, reach = 46, hold = 4, source = "Net" },
	Trap = { name = "Staple trap", uses = 2, wait = 1, price = 4, reach = 4, hold = 5, source = "Trap" },
	Glove = { name = "Motivator", uses = 3, wait = 1.8, price = 5, reach = 10, hold = 1.2, source = "Glove" },
	Crackers = { name = "Party crackers", uses = 2, wait = 2, price = 4, reach = 14, hold = 1, source = "Crackers" },
	Duck = { name = "Squeaky duck", uses = 2, wait = 2, price = 3, reach = 38, hold = 10, source = "Duck" },
} :: { [string]: { name: string, uses: number, wait: number, price: number, reach: number, hold: number, source: string } }
Tools.Friendly, Tools.Push, Tools.Noise, Tools.Radius = 0.85, 12, 150, 4

function Tools.cabinets(seed: number, force: string?): { string }
	local rng = Random.new(seed + 91)
	local list = table.clone(Tools.Order)
	rng:Shuffle(list)
	local picks = {}
	for i = 1, rng:NextInteger(2, 3) do
		table.insert(picks, if force and Tools.List[force] then force else list[i])
	end
	return picks
end

function Tools.new(name: string)
	return { name = name, left = Tools.List[name].uses, ready = 0 }
end

function Tools.use(tool: any, now: number): boolean
	local row = Tools.List[tool.name]
	if now < tool.ready or (row.uses > 0 and tool.left <= 0) then
		return false
	end
	tool.ready = now + row.wait
	if row.uses > 0 then
		tool.left -= 1
	end
	return true
end

function Tools.aim(name: string, range: number, dot: number): boolean
	return range <= Tools.List[name].reach
		and (name == "Crackers" or name == "Trap" or range < 1 or dot >= (if name == "Net" then 0.99 elseif name == "Camera" then 0.66 else 0.45))
end
return Tools
