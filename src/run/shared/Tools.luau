--!strict
-- Every tool there is, and the rules they share: how often, how far, how long to wait. Order holds the six tools against trouble, which
-- come out of cabinets and lie in a pocket. For names the tool of each task. It stands on the rack in the capsule, is only borrowed,
-- and hangs from the belt while the hand holds something else. Who has which one right now is in Rack on the server.
-- The two groups share no name: the paper jam is Jam and the butterfly net is Net, the evidence camera is Flash and the instant camera
-- is Camera. Their models are found by DepthPieces and LootArt.
local Tools = {}

export type Row = {
	name: string, uses: number, wait: number, price: number, reach: number, hold: number, source: string, -- uses: 0 is without end
	tip: string?, -- under the pockets: what it is good for
	pair: boolean?, -- a crew of three or four gets two of them
	quick: number?, on: string?, -- for its owner a hold at this kind of post takes only this share of the time
	room: number?, -- so many more fit into the arms
	size: Vector3?, color: string?, -- of the stand-in, until the model is there
}
export type Tool = { name: string, left: number, ready: number }

Tools.Order = { "Flash", "Jam", "Trap", "Glove", "Crackers", "Duck" }
Tools.List = {
	Flash = { name = "Evidence camera", uses = 0, wait = 10, price = 5, reach = 32, hold = 2.2, source = "Flash", size = Vector3.new(1.3, 1, 0.9), color = "EFE6D2" },
	Jam = { name = "Paper jam", uses = 2, wait = 1.5, price = 4, reach = 46, hold = 4, source = "Net", color = "65F5BE" },
	Trap = { name = "Staple trap", uses = 2, wait = 1, price = 4, reach = 4, hold = 5, source = "Trap" },
	Glove = { name = "Motivator", uses = 3, wait = 1.8, price = 5, reach = 10, hold = 1.2, source = "Glove" },
	Crackers = { name = "Party crackers", uses = 2, wait = 2, price = 4, reach = 14, hold = 1, source = "Crackers" },
	Duck = { name = "Squeaky duck", uses = 2, wait = 2, price = 3, reach = 38, hold = 10, source = "Duck" },
	-- Of the tasks. What has no wait works by itself as long as it is yours.
	Camera = { name = "Instant camera", uses = 0, wait = 1.5, price = 0, reach = 22, hold = 0, source = "Photo", tip = "Point it and take the picture", pair = true, size = Vector3.new(1.3, 1, 0.9), color = "EFE6D2" },
	Net = { name = "Butterfly net", uses = 0, wait = 9, price = 0, reach = 20, hold = 2.5, source = "Slow", tip = "Slows it down for a moment", pair = true, size = Vector3.new(1.4, 0.3, 3), color = "65F5BE" },
	Whistle = { name = "Staff whistle", uses = 0, wait = 6, price = 0, reach = 60, hold = 0, source = "Whistle", tip = "Calls it back to you", size = Vector3.new(0.9, 0.5, 0.5), color = "FFCA38" },
	Horn = { name = "Air horn", uses = 3, wait = 3, price = 0, reach = 30, hold = 1.5, source = "Horn", tip = "Point it at a monster", pair = true, size = Vector3.new(0.7, 1.5, 0.7), color = "C92F2F" },
	Cover = { name = "Parcel cosy", uses = 25, wait = 0.4, price = 0, reach = 0, hold = 0, source = "Cover", tip = "Keeps a parcel quiet", pair = true, size = Vector3.new(1.3, 0.6, 1.1), color = "398AFF" },
	Lunchbox = { name = "Lunchbox", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Room", tip = "Three snacks at once", pair = true, room = 1, size = Vector3.new(1.5, 1, 0.8), color = "C93A32" },
	Basket = { name = "Collection basket", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Room", tip = "Four small ones at once", pair = true, room = 1, size = Vector3.new(1.7, 1, 1.3), color = "C98F4E" },
	Wrench = { name = "Allen wrench", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Quick", tip = "Builds a lot faster", quick = 0.6, on = "Bench", size = Vector3.new(0.7, 0.3, 1.9), color = "8B93A3" },
	Key = { name = "Winding key", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Quick", tip = "Rings a clock in half the time", pair = true, quick = 0.5, on = "Clock", size = Vector3.new(1.1, 0.3, 1.5), color = "FFCA38" },
	Detector = { name = "Truth detector", uses = 0, wait = 1, price = 0, reach = 90, hold = 0, source = "Signal", tip = "Beeps near the real one", pair = true, size = Vector3.new(0.9, 0.5, 1.6), color = "65F5BE" },
	Stick = { name = "Party stick", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Bonk", tip = "Every bonk counts twice", pair = true, size = Vector3.new(0.35, 0.35, 3), color = "E0439B" },
	Prism = { name = "Company prism", uses = 0, wait = 1, price = 0, reach = 0, hold = 0, source = "Glow", tip = "Your end stays lit longer", pair = true, size = Vector3.new(1, 1, 1), color = "BFE3F2" },
	-- One in every contract, lying far out. It is used up by writing, not by pressing, see Pen.
	Pen = { name = "Red pen", uses = 1, wait = 0, price = 0, reach = 0, hold = 0, source = "Pen", tip = "Rewrites one line of the contract", size = Vector3.new(0.45, 0.45, 2.2), color = "C92F2F" },
} :: { [string]: Row }
Tools.Friendly, Tools.Push, Tools.Noise, Tools.Radius = 0.85, 12, 150, 4

-- What stands on the rack for each task. Replacing has none: its cardboard copy is a thing of the task itself.
Tools.For = {
	Catch = "Net", Photo = "Camera", Escort = "Whistle", Feed = "Lunchbox", Collect = "Basket", Assemble = "Wrench", Deliver = "Cover", Guard = "Horn",
	Wake = "Key", Find = "Detector", Pinata = "Stick", Rainbow = "Prism",
} :: { [string]: string }

Tools.Back = 20 -- seconds until a lost one is on the rack again
Tools.Slow = 0.45 -- how fast something in the net still is
Tools.Blow = 26 -- studs an air horn drives a monster back
Tools.HornNoise, Tools.WhistleNoise = 60, 45

-- Does it do something when you press the button?
function Tools.active(name: string): boolean
	local source = Tools.List[name].source
	return not (source == "Room" or source == "Quick" or source == "Signal" or source == "Bonk" or source == "Glow")
end

function Tools.many(name: string, crew: number): number
	return if Tools.List[name].pair and crew >= 3 then 2 else 1
end

-- What lies in the cabinets of a contract. count: how many of them there are, see Workload.
function Tools.cabinets(seed: number, count: number, force: string?): { string }
	local rng = Random.new(seed + 91)
	local list = table.clone(Tools.Order)
	rng:Shuffle(list)
	local picks = {}
	for i = 1, count do
		table.insert(picks, if force and table.find(Tools.Order, force) then force else list[i])
	end
	return picks
end

function Tools.new(name: string): Tool
	return { name = name, left = Tools.List[name].uses, ready = 0 }
end

function Tools.use(tool: Tool, now: number): boolean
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
		and (name == "Crackers" or name == "Trap" or range < 1 or dot >= (if name == "Jam" then 0.99 elseif name == "Net" then 0.9 elseif name == "Flash" then 0.66 else 0.45))
end

-- How strongly the detector answers, 0 to 1, in steps: nothing at the end of its reach and everything right beside it.
function Tools.signal(range: number): number
	return math.floor(math.clamp(1 - (range - 4) / Tools.List.Detector.reach, 0, 1) * 20 + 0.5) / 20
end

-- Seconds between two beeps, or nothing when it is quiet.
function Tools.beep(signal: number): number?
	return if signal <= 0 then nil else 1.5 - 1.35 * signal
end

return Tools
