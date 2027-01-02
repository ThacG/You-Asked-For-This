--!strict
-- Notes that hang on walls, loot, vehicles, monsters and colleagues, and move along with them. The same button sticks one up, takes one back
-- and jumps to one, see Rules.note. Only the jump makes anybody wait. Whoever jumps lands on the floor beside the note, where there is room
-- and a way home, and never with the arms full, or the target would be in the capsule at once.
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local StickyNote = { early = true } -- it may be pressed while it waits: a new note can always go up

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local HIPS = 3
local DEEP = 40 -- a note may hang this high over the floor
local LOUD = 24

-- What it hangs on. off: from there to the note, which looks out along its front.
type Host = { at: CFrame, off: CFrame?, part: BasePart?, model: Model?, mate: Player?, loot: number?, size: number }
type Note = { by: Player, mark: Part, host: Host, at: CFrame, seen: CFrame, id: number, level: number }
type Cast = { player: Player, note: Note, hit: number, grade: any, level: number }
local notes: { Note } = {}
local casts: { Cast } = {}
local count = 0

local function facing(at: Vector3, out: Vector3, way: Vector3): CFrame
	if math.abs(out.Y) < 0.7 then
		return CFrame.lookAlong(at, out)
	end
	local flat = way * FLAT
	return CFrame.lookAlong(at, out, if flat.Magnitude > 0.05 then flat.Unit else Vector3.zAxis)
end

-- What somebody looks at that a note would stick to.
local function seek(ask: Reach.Ask): Host?
	local list: { any } = {}
	for _, one in Reach.mates(ask.player, ask.now) do
		table.insert(list, { at = one.at, mate = one.player, frame = one.root.CFrame, half = 0.62, size = 0.55 })
	end
	for _, one in Reach.beasts() do
		local model = one.beast.model :: Model
		local part = model.PrimaryPart
		table.insert(list, { at = one.at, model = model, frame = model:GetPivot(), half = (if part then math.max(part.Size.X, part.Size.Z) else 3) * (if one.power >= 3 then 0.4 else 0.24), size = if one.power >= 3 then 0.8 else 0.55 }) -- the body is thinner than the box that it walks in
	end
	for _, item in StorageService.Lying() do
		if not StorageService.Weight(item.id) and not CapsuleService.Contains(item.position) then
			table.insert(list, { at = item.position, loot = item.id })
		end
	end
	local one = Rules.pick(list, ask.from, ask.way, Rules.Note.Reach, 3, function(what)
		return Reach.clear(ask.from, what.at + UP * 0.4)
	end)
	if one and one.loot then
		return { at = facing(one.at + UP * (StorageService.High(one.loot) / 2 + 0.1), UP, ask.way), loot = one.loot, size = 0.5 }
	elseif one then
		local back = ((ask.from - one.at) * FLAT)
		local out = if back.Magnitude > 0.1 then back.Unit else -ask.way
		local at = CFrame.lookAlong(one.at + UP * 0.6 + out * one.half, out)
		return { at = at, off = one.frame:ToObjectSpace(at), mate = one.mate, model = one.model, size = one.size }
	end
	local hit = Reach.cast(ask.from, ask.way * Rules.Note.Reach)
	if not hit or (hit.Instance.Transparency >= 1 and not hit.Instance.CanQuery) then -- not on the edge of the world
		return nil
	end
	local part = hit.Instance
	local at = facing(hit.Position + hit.Normal * 0.06, hit.Normal, ask.way)
	local solid = part:IsA("BasePart") and not part:IsA("Terrain")
	return { at = at, off = if solid then part.CFrame:ToObjectSpace(at) else nil, part = if solid then part else nil, size = 0.8 }
end

-- Where it is now, or nil when what it hung on is gone.
local function where(note: Note): CFrame?
	local host = note.host
	if host.part then
		return if host.part.Parent and host.part.CanCollide ~= false then host.part.CFrame * host.off :: CFrame else nil
	elseif host.mate then
		local root = Body.root(host.mate)
		return if root then root.CFrame * host.off :: CFrame else nil
	elseif host.model then
		return if host.model.Parent then host.model:GetPivot() * host.off :: CFrame else nil
	elseif host.loot then
		local lies = StorageService.At(host.loot)
		if lies then
			note.mark:SetAttribute("Pocket", nil)
			return note.at.Rotation + lies + UP * (StorageService.High(host.loot) / 2 + 0.1)
		end
		local held = StorageService.Trace(host.loot) -- in somebody's pocket: it goes where they go
		note.mark:SetAttribute("Pocket", true)
		return if held then note.at.Rotation + held else nil
	end
	return note.at
end

-- Free floor beside the note, first on the side it looks to.
local function arrival(note: Note, from: Vector3): (Vector3?, Vector3)
	local at, out = note.at.Position, note.at.LookVector
	local way = if math.abs(out.Y) > 0.7 then (from - at) * FLAT else out * FLAT
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
	local start = at + out * 0.6
	for _, far in { 3, 4.6 } do
		for _, turn in { 0, 40, -40, 80, -80, 130, -130, 180 } do
			local go = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(way)
			local to = at + go * far + UP * 0.6
			local feet = if Reach.clear(start, to) then Reach.ground(to, DEEP) else nil
			if feet and Reach.free(feet + UP * HIPS) and not CapsuleService.Contains(feet + UP * HIPS) and Reach.home(feet) then
				return feet, way
			end
		end
	end
	return nil, way
end

local function away(note: Note)
	local index = table.find(notes, note)
	if index then
		table.remove(notes, index)
	end
	note.mark:Destroy()
end

local function fits(player: Player, note: Note, reach: number): (Vector3?, string?, Vector3?)
	local root = Body.root(player)
	if player:GetAttribute("Carrying") then
		return nil, "GearArms"
	elseif player:GetAttribute("Promoted") then -- a giant does not fit there
		return nil, "GearNot"
	elseif not root or not table.find(notes, note) or (note.at.Position - root.Position).Magnitude > reach then
		return nil, "GearFar"
	end
	local feet, way = arrival(note, root.Position)
	return feet, if feet then nil else "GearRoom", way
end

function StickyNote.use(ask: Reach.Ask, waits: boolean?): (string?, boolean?)
	local mine: { any } = {}
	for _, note in notes do
		if note.by == ask.player then
			table.insert(mine, { at = note.at.Position, note = note })
		end
	end
	local host = if #mine < ask.grade.count then seek(ask) else nil
	local one, what = Rules.note(mine, ask.from, ask.way, host ~= nil)
	if what == "Stick" and host then
		count += 1
		local mark = Reach.lay("Note", host.at, { By = ask.player.UserId, From = ask.now, Id = count, Level = ask.level, Size = host.size, Who = if host.mate then host.mate.UserId else nil, Off = host.off })
		local body = host.model or host.part
		if body then
			local link = Instance.new("ObjectValue")
			link.Name, link.Value, link.Parent = "Body", body, mark
		end
		table.insert(notes, { by = ask.player, mark = mark, host = host, at = host.at, seen = host.at, id = count, level = ask.level })
		Reach.tell("StickyNote", "Stick", ask.player, host.at.Position, ask.now, ask.level)
		return nil, true
	elseif not one then
		return "GearFar"
	elseif what == "Take" then
		away(one.note)
		Reach.tell("StickyNote", "Take", ask.player, one.at, ask.now, ask.level)
		return nil, true
	elseif waits then
		return "GearWait"
	end
	local feet, why = fits(ask.player, one.note, ask.grade.range)
	if not feet then
		return why
	end
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, note = one.note, hit = hit, grade = ask.grade, level = ask.level })
	Reach.tell("StickyNote", "Cast", ask.player, ask.root.Position - UP * HIPS, hit, ask.level, { from = ask.now, to = feet, id = one.note.id })
	return nil
end

local function jump(one: Cast, now: number)
	local root = Body.root(one.player)
	local feet, _, way = nil :: Vector3?, nil, nil :: Vector3?
	if root and Reach.able(one.player, now) then
		feet, _, way = fits(one.player, one.note, one.grade.range + 14)
	end
	if not root or not feet then -- it is ready again, and nobody has moved
		if Reach.Again then
			Reach.Again(one.player, "StickyNote")
		end
		Reach.tell("StickyNote", "Off", one.player, if root then root.Position else Vector3.zero, now, one.level)
		return
	end
	local from = Reach.ground(root.Position, 14) or root.Position - UP * HIPS
	local hangs = math.abs(one.note.at.LookVector.Y) < 0.7
	Reach.put(one.player, feet, if hangs then way else nil)
	Reach.tell("StickyNote", "Jump", one.player, from, now, one.level, { who = one.player.UserId, to = feet, note = one.note.at.Position, id = one.note.id, face = if hangs then way else nil })
	CreatureService.Noise("Clatter", feet, LOUD)
end

function StickyNote.step(now: number)
	for i = #notes, 1, -1 do
		local note = notes[i]
		local at = if note.by.Parent then where(note) else nil
		if not at then
			away(note)
			continue
		end
		note.at = at
		if (at.Position - note.seen.Position).Magnitude > 0.3 or at.LookVector:Dot(note.seen.LookVector) < 0.98 then
			note.seen, note.mark.CFrame = at, at
		end
	end
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one and now >= one.hit then
			table.remove(casts, i)
			jump(one, now)
		end
	end
end

-- Whoever goes down does not jump any more. Their notes still hang there when they are back up.
function StickyNote.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		if casts[i].player == player then
			local one = table.remove(casts, i) :: Cast
			Reach.tell("StickyNote", "Off", player, Vector3.zero, now, one.level)
		end
	end
end

function StickyNote.clear()
	table.clear(casts)
	while #notes > 0 do
		away(notes[#notes])
	end
end

return StickyNote
