--!strict
-- Where everybody has put the parts of the run screen: the clock, the crew, the pockets and so on. Only numbers, no screen objects, so that
-- the server can check what it saves, the editor (ThumbView) and the run (Layer) come to the same place, and all of it can be tested.
-- Saved is one short text for a touch screen and one for everything else, such as "C500,1000,80,20;R,,100,0h": the sign of a part, how far
-- right and down it lies in thousandths of the free room (0 is one edge, 1000 the other, nothing is its usual place), its size and how
-- see-through it is, both in percent, and h when it is hidden. Parts nobody touched are not in it.
local Layout = {}

Layout.Least, Layout.Most = 60, 160 -- percent of the usual size. Smaller could not be read.
Layout.Faint, Layout.Fade = 60, 20 -- as see-through as it gets, and one step
Layout.Longest = 160 -- letters that are read at all
local EDGE, SNAP, NEAR = 4, 10, 14 -- pixels to the edge of the screen, and how close to an edge, the middle or the usual place a part is drawn to it

export type Id = "Clock" | "Tips" | "Messages" | "Crew" | "Pockets" | "Settings" | "TorchKey"
export type Own = { x: number?, y: number?, size: number, see: number, off: boolean }
export type Plan = { [string]: Own }
-- base: the usual scale of the HUD, touch and phone: what the screen is, compass: does a strip hang below the clock, bar: from where to where
-- the top bar of Roblox is free, if that is known.
export type Env = { w: number, h: number, base: number, touch: boolean, phone: boolean, compass: boolean, bar: { from: number, to: number }? }
export type Spot = { x: number, y: number, w: number, h: number, ax: number, ay: number, scale: number } -- the box, its anchor, and its scale
-- Something on the screen. Those of one group belong together and may touch.
export type Item = { name: string, x: number, y: number, w: number?, h: number?, r: number?, group: string? }

-- hides: may be switched off. still: goes where the clock goes.
Layout.List = {
	{ id = "Clock", sign = "C", name = "CLOCK" },
	{ id = "Tips", sign = "H", name = "TIPS", hides = true, still = true },
	{ id = "Messages", sign = "M", name = "MESSAGES" },
	{ id = "Crew", sign = "R", name = "CREW", hides = true },
	{ id = "Pockets", sign = "P", name = "POCKETS" },
	{ id = "Settings", sign = "S", name = "SETTINGS" },
	{ id = "TorchKey", sign = "T", name = "TORCH KEY", hides = true },
} :: { { id: string, sign: string, name: string, hides: boolean?, still: boolean? } }
Layout.Parts = {} :: { [string]: { id: string, sign: string, name: string, hides: boolean?, still: boolean? } }
local signs: { [string]: string } = {}
for _, part in Layout.List do
	Layout.Parts[part.id], signs[part.sign] = part, part.id
end

local function usual(own: Own): boolean
	return own.x == nil and own.size == 100 and own.see == 0 and not own.off
end

-- Nobody has to trust what comes in: numbers are brought into their limits, and whatever makes no sense is left out.
local function check(id: string, x: number?, y: number?, size: number, see: number, off: boolean): Own
	local part = Layout.Parts[id]
	if part.still then
		return { size = 100, see = 0, off = off }
	end
	local moved = x ~= nil and y ~= nil
	return {
		x = if moved then math.clamp(math.round(x :: number), 0, 1000) else nil, y = if moved then math.clamp(math.round(y :: number), 0, 1000) else nil,
		size = math.clamp(math.round(size), Layout.Least, Layout.Most), see = math.clamp(math.round(see / Layout.Fade) * Layout.Fade, 0, Layout.Faint),
		off = off and part.hides == true,
	}
end

function Layout.read(text: any): Plan
	local plan: Plan = {}
	if type(text) ~= "string" or #text > Layout.Longest then
		return plan
	end
	for entry in string.gmatch(text, "[^;]+") do
		local sign, x, y, size, see, off = string.match(entry, "^(%u)(%d*),(%d*),(%d+),(%d+)(h?)$")
		local id = sign and signs[sign]
		if id and not plan[id] then
			plan[id] = check(id, tonumber(x), tonumber(y), tonumber(size) :: number, tonumber(see) :: number, off == "h")
		end
	end
	return plan
end

function Layout.write(plan: Plan): string
	local list = {}
	for _, part in Layout.List do
		local own = plan[part.id]
		if own and not usual(own) then
			table.insert(list, `{part.sign}{own.x or ""},{own.y or ""},{own.size},{own.see}{if own.off then "h" else ""}`)
		end
	end
	return table.concat(list, ";")
end

-- A text from outside. nil when it is none of ours.
function Layout.clean(text: any): string?
	if type(text) ~= "string" or #text > Layout.Longest or string.find(text, "[^%u%dh,;]") then
		return nil
	end
	local clean = Layout.write(Layout.read(text))
	return if clean == "" and text ~= "" and not string.find(text, "^%u%d*,%d*,%d+,%d+h?") then nil else clean
end

function Layout.own(plan: Plan, id: string): Own
	return plan[id] or { size = 100, see = 0, off = false }
end

-- The same plan with one part changed.
function Layout.with(plan: Plan, id: string, change: { [string]: any }): Plan
	local new, own = table.clone(plan), table.clone(Layout.own(plan, id)) :: any
	for key, value in change do
		own[key] = value
	end
	new[id] = check(id, own.x, own.y, own.size, own.see, own.off)
	return new
end
function Layout.home(plan: Plan, id: string): Plan -- back to its usual place. Its size stays.
	local own = Layout.own(plan, id)
	local new = table.clone(plan)
	new[id] = { size = own.size, see = own.see, off = own.off }
	return new
end

-- The usual place of the anchor of each part: a share of the screen and pixels, to the right and down. Messages hang below the clock.
function Layout.start(id: string, env: Env): (number, number, number, number)
	if id == "Clock" then
		return 0.5, 0, 0, if env.phone then -14 else 6 -- a phone has a strip of free space beside the buttons of Roblox
	elseif id == "Crew" then
		return 0, 10, 0, 10
	elseif id == "Pockets" then
		return 0.5, 0, 1, if env.touch then 6 else -4 -- a thumb needs no room for keys below them
	elseif id == "Settings" then
		return 1, -10, 0, 10
	elseif id == "TorchKey" then
		return 1, -16, 1, -16
	end
	return 0.5, 0, 0, 98
end

-- How far a part reaches from its anchor to the left, up, right and down, at scale 1.
function Layout.reach(id: string, env: Env): (number, number, number, number)
	if id == "Clock" then -- the ticket, and the clock that stands on it
		local k = Layout.ticket(env.phone)
		return -188 * k, -71 * k, 188 * k, 62
	elseif id == "Crew" then
		return 0, 0, 158, if env.phone then 173 else 188
	elseif id == "Pockets" then
		return -240, -106, 240, 0
	elseif id == "Settings" then
		return -44, 0, 0, if env.touch then 44 else 58 -- with its key below it
	elseif id == "TorchKey" then
		return -53, -46, 7, 3
	end
	return -210, -8, 210, 58
end
function Layout.ticket(phone: boolean): number -- how large the ticket and the clock are drawn
	return if phone then 0.7 else 0.86
end

local function spot(id: string, own: Own, env: Env, px: number, py: number): Spot
	local l, t, r, b = Layout.reach(id, env)
	local scale = math.min(env.base * own.size / 100, math.max(env.base * 0.4, math.min((env.w - EDGE * 2) / (r - l), (env.h - EDGE * 2) / (b - t))))
	if own.size == 100 then
		scale = env.base -- whoever changed nothing sees what everybody sees
	end
	return { x = px + l * scale, y = py + t * scale, w = (r - l) * scale, h = (b - t) * scale, ax = px, ay = py, scale = scale }
end

-- The highest a part may lie. Only the clock reaches into the top bar, and only where Roblox has no buttons.
local function roof(id: string, env: Env, at: Spot, x: number): number
	if id == "Clock" and env.bar then
		local middle, half = x + at.w / 2, 100 * Layout.ticket(env.phone) * at.scale
		if middle - half >= env.bar.from and middle + half <= env.bar.to then
			local _, _, _, down = Layout.start(id, env)
			return down + at.y - at.ay
		end
	end
	return EDGE
end

-- Where a part lies. below: for messages in their usual place, see Layout.below.
function Layout.place(id: string, own: Own, env: Env, below: { x: number, y: number }?): Spot
	local sx, ox, sy, oy = Layout.start(id, env)
	local at = spot(id, own, env, if below then below.x else env.w * sx + ox, if below then below.y else env.h * sy + oy)
	local x, y = at.x, at.y
	if own.x and own.y then
		x = EDGE + own.x / 1000 * math.max(0, env.w - at.w - EDGE * 2)
		local top = roof(id, env, at, x)
		y = top + own.y / 1000 * math.max(0, env.h - at.h - EDGE - top)
	elseif own.size ~= 100 or below then -- a larger one grows out of its usual corner, but never out of the screen
		x = math.clamp(x, EDGE, math.max(EDGE, env.w - at.w - EDGE))
	end
	at.ax, at.ay, at.x, at.y = at.ax + x - at.x, at.ay + y - at.y, x, y
	return at
end

-- The clock has room for what hangs under it, such as the compass and the closing doors, either below it or, when it lies low, at the top.
-- Returns where the first of them starts, and whether that is the top of the screen.
function Layout.below(plan: Plan, env: Env): ({ x: number, y: number }, boolean)
	local own = Layout.own(plan, "Clock")
	local clock = Layout.place("Clock", own, env)
	local strip = if env.compass then 44 * env.base else 0
	if own.x and clock.y > env.h - clock.y - clock.h then
		return { x = env.w / 2, y = 6 + strip + 8 * env.base }, true
	end
	return { x = clock.ax, y = math.max(clock.ay + 68 * clock.scale * 1.08 + 7 + strip, clock.ay + 68 * clock.scale + 18) }, false
end
-- Is there enough of it? The trouble level, the closing doors, a message and the compass would cover the clock otherwise.
function Layout.room(plan: Plan, env: Env): boolean
	if not Layout.own(plan, "Clock").x then
		return true
	end
	local clock = Layout.place("Clock", Layout.own(plan, "Clock"), env)
	local need = 34 + 94 + (if env.compass then 44 else 0) + (if Layout.own(plan, "Messages").x then 0 else 62 * Layout.own(plan, "Messages").size / 100)
	return math.max(clock.y, env.h - clock.y - clock.h) >= need * env.base
end

function Layout.spot(id: string, plan: Plan, env: Env): Spot
	local own = Layout.own(plan, id)
	return Layout.place(id, own, env, if id == "Messages" and not own.x then (Layout.below(plan, env)) else nil)
end

-- Is this part on this kind of screen at all? A touch screen has a thumb button for the torch.
function Layout.there(id: string, env: Env): boolean
	return not (id == "TorchKey" and env.touch)
end

-- Puts a part where its box has been dragged to. It is drawn gently to the edges, to the middle and to its usual place.
function Layout.drag(id: string, plan: Plan, env: Env, x: number, y: number): Plan
	local home = Layout.spot(id, Layout.home(plan, id), env)
	if math.abs(home.x - x) < NEAR * env.base and math.abs(home.y - y) < NEAR * env.base then
		return Layout.home(plan, id)
	end
	local function share(at: number, from: number, room: number): number
		if room <= 0 then
			return 0
		end
		local near = SNAP * env.base
		local far = at - from
		return if far < near then 0 elseif far > room - near then 1000 elseif math.abs(far - room / 2) < near then 500 else far / room * 1000
	end
	local across = share(x, EDGE, env.w - home.w - EDGE * 2)
	local top = roof(id, env, home, EDGE + math.round(across) / 1000 * math.max(0, env.w - home.w - EDGE * 2))
	return Layout.with(plan, id, { x = across, y = share(y, top, env.h - home.h - EDGE - top) })
end

-- Everything that takes room, without what is hidden and without the tips, which are a part of the clock.
function Layout.items(plan: Plan, env: Env): { Item }
	local list: { Item } = {}
	for _, part in Layout.List do
		local own = Layout.own(plan, part.id)
		if not part.still and not own.off and Layout.there(part.id, env) then
			local at = Layout.spot(part.id, plan, env)
			table.insert(list, { name = part.name, x = at.x, y = at.y, w = at.w, h = at.h, group = if part.id == "Clock" or (part.id == "Messages" and not own.x) then "Clock" else nil })
		end
	end
	if env.compass then
		local at, high = Layout.below(plan, env)
		local wide = math.min(480 * env.base, env.w - EDGE * 2)
		local y = if high then 6 else at.y - 44 * env.base
		table.insert(list, { name = "COMPASS", x = math.clamp(at.x - wide / 2, EDGE, math.max(EDGE, env.w - EDGE - wide)), y = y, w = wide, h = 34 * env.base, group = "Clock" })
	end
	table.insert(list, { name = "MIDDLE", x = env.w / 2, y = env.h / 2, r = 36 * env.base }) -- where you look
	return list
end

-- How deep two things lie in each other, in pixels. 0 or less when they do not.
function Layout.depth(a: Item, b: Item): number
	if a.r and b.r then
		return a.r + b.r - math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
	elseif a.r then
		local w, h = b.w :: number, b.h :: number
		local dx, dy = a.x - math.clamp(a.x, b.x, b.x + w), a.y - math.clamp(a.y, b.y, b.y + h)
		if dx == 0 and dy == 0 then -- its middle is inside
			return a.r + math.min(a.x - b.x, b.x + w - a.x, a.y - b.y, b.y + h - a.y)
		end
		return a.r - math.sqrt(dx * dx + dy * dy)
	elseif b.r then
		return Layout.depth(b, a)
	end
	return math.min(
		math.min(a.x + (a.w :: number), b.x + (b.w :: number)) - math.max(a.x, b.x),
		math.min(a.y + (a.h :: number), b.y + (b.h :: number)) - math.max(a.y, b.y)
	)
end

-- Which two would cover each other, if it is worse than before. What already touches on a small screen may stay, and may always be moved apart.
function Layout.clash(new: { Item }, old: { Item }): (string?, string?)
	local before: { [string]: Item } = {}
	for _, item in old do
		before[item.name] = item
	end
	for i, a in new do
		for j = i + 1, #new do
			local b = new[j]
			if a.group and a.group == b.group then
				continue
			end
			local deep = Layout.depth(a, b)
			if deep > 0.5 then
				local was, were = before[a.name], before[b.name]
				if not was or not were or deep > Layout.depth(was, were) + 0.5 then
					return a.name, b.name
				end
			end
		end
	end
	return nil, nil
end

-- The ready ones. more: what else lies on the screen, such as the thumb buttons. A large part is as large as its neighbours allow.
Layout.Ready = { "Standard", "Small", "Large" }
function Layout.ready(name: string, env: Env, more: { Item }?): Plan
	local plan: Plan = {}
	if name == "Standard" then
		return plan
	end
	local function all(now: Plan): { Item }
		local list = Layout.items(now, env)
		return table.move(more or {}, 1, #(more or {}), #list + 1, list)
	end
	local usually = all({})
	for _, part in Layout.List do
		if part.still then
			if name == "Small" then
				plan = Layout.with(plan, part.id, { off = true })
			end
		elseif not Layout.there(part.id, env) then
			continue
		elseif name == "Small" then
			plan = Layout.with(plan, part.id, { size = 80 })
		else
			for size = 125, 105, -5 do
				local try = Layout.with(plan, part.id, { size = size })
				if not Layout.clash(all(try), usually) then
					plan = try
					break
				end
			end
		end
	end
	return plan
end

return Layout
