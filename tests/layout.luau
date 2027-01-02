--!strict
-- Where everybody has put the parts of their screen: what is saved, old saves, edges, what may not cover what, and the ready layouts.
return function(Layout: any, Settings: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local function env(w: number, h: number, touch: boolean?, compass: boolean?): any -- as Thumbs.screen measures it
		return { w = w, h = h, base = math.max(0.4, math.min(w / 830, h / 345, math.clamp(h / 660, 1, 1.5))), touch = touch == true, phone = touch == true and math.min(w, h) < 500, compass = compass == true, bar = { from = 180, to = w - 60 } }
	end
	local SCREENS = {
		desktop = env(1920, 1022), laptop = env(1280, 662), console = env(3840, 2102), compass = env(1920, 1022, false, true),
		phone = env(844, 332, true), small = env(667, 317, true), tablet = env(1180, 762, true), owner = env(844, 332, true, true),
	} :: { [string]: any }

	-- Saving
	check("nothing is nothing", Layout.clean("") == "" and next(Layout.read("")) == nil and Layout.write({}) == "")
	check("as it was written", Layout.clean("C500,1000,80,20;R,,100,0h") == "C500,1000,80,20;R,,100,0h")
	check("into its limits", Layout.clean("C5000,2,999,99") == "C1000,2,160,60" and Layout.clean("R1,2,3,11") == "R1,2,60,20")
	check("half a place is none", Layout.clean("C500,,80,0") == "C,,80,0")
	check("the usual is not saved", Layout.clean("C,,100,0;M,,100,0") == "")
	check("always in the same order, every part once", Layout.clean("R1,1,100,0;C2,2,100,0;R9,9,100,0") == "C2,2,100,0;R1,1,100,0")
	check("a part we no longer know is left out, the rest stays", Layout.clean("X1,1,100,0;C2,2,100,0") == "C2,2,100,0" and Layout.clean("X1,1,100,0") == "")
	for _, bad in { "x", "C", "hello;you", "C1,2", "C-1,2,100,0", "C1.5,2,100,0", string.rep("C1,1,100,0;", 30), 5, true, {} } :: { any } do
		check(`refused: {tostring(bad)}`, Layout.clean(bad) == nil)
	end
	for _, part in Layout.List do
		local hidden = Layout.own(Layout.read(part.sign .. ",,80,0h"), part.id).off
		check(`hidden only if allowed: {part.id}`, hidden == (part.id == "Crew" or part.id == "TorchKey" or part.id == "Tips"))
	end
	check("tips have no place of their own", Layout.clean("H10,10,80,20h") == "H,,100,0h")
	local long = {}
	for _, part in Layout.List do
		table.insert(long, part.sign .. "1000,1000,160,60h")
	end
	local longest = Layout.clean(table.concat(long, ";"))
	check("the longest one is short enough to be read again", longest and #longest <= 130 and Layout.clean(longest) == longest)

	-- Settings: the two of them, and old saves
	for _, id in { "ScreenKeys", "ScreenTouch" } do
		check(`{id} is a setting`, Settings.clean(id, "C1,2,80,0") == "C1,2,80,0" and Settings.clean(id, "") == "" and Settings.clean(id, "nonsense") == nil and Settings.clean(id, 7) == nil)
	end
	local old = Settings.all({ Music = 30, SpotDrop = "100,900,120", Hints = false })
	check("an old save", old.ScreenKeys == "" and old.ScreenTouch == "" and old.SpotDrop == "100,900,120" and old.Music == 30 and old.Hints == false)
	local both = Settings.all({ ScreenTouch = "C1,2,80,0", ScreenKeys = {} })
	check("touch and the rest are kept apart", both.ScreenTouch == "C1,2,80,0" and both.ScreenKeys == "")
	check("the server takes 80 at once", #Settings.List <= 80)

	-- Places
	for name, screen in SCREENS do
		local base = screen.base
		for _, part in Layout.List do
			local id = part.id
			if part.still or not Layout.there(id, screen) then
				continue
			end
			local usual = Layout.spot(id, {}, screen)
			if id ~= "Messages" then
				local sx, ox, sy, oy = Layout.start(id, screen)
				check(`{name}: {id} untouched lies where it always did`, math.abs(usual.ax - sx * screen.w - ox) < 0.01 and math.abs(usual.ay - sy * screen.h - oy) < 0.01 and usual.scale == base)
			end
			for _, x in { 0, 137, 500, 1000 } do
				for _, y in { 0, 333, 1000 } do
					for _, size in { 60, 100, 160 } do
						local plan = Layout.with({}, id, { x = x, y = y, size = size })
						local at = Layout.spot(id, plan, screen)
						local top = if id == "Clock" then -100 * base else 0 -- the clock may stand in the top bar
						check(`{name}: {id} stays on the screen`, at.x >= 3.9 and at.x + at.w <= screen.w - 3.9 and at.y >= top and at.y + at.h <= screen.h - 3.9)
						check(`{name}: {id} never too small to read`, at.scale >= base * 0.4)
						-- Dragged to where it is, it stays there.
						local again = Layout.spot(id, Layout.drag(id, plan, screen, at.x, at.y), screen)
						check(`{name}: {id} does not creep`, math.abs(again.x - at.x) <= 16 * base and math.abs(again.y - at.y) <= 16 * base)
					end
				end
			end
			local off = Layout.drag(id, {}, screen, usual.x + 5 * base, usual.y - 5 * base)
			check(`{name}: {id} finds home`, off[id].x == nil)
			local edge = Layout.drag(id, {}, screen, 9, screen.h * 0.6)
			check(`{name}: {id} finds the edge`, edge[id].x == 0)
			local middle = Layout.drag(id, {}, screen, (screen.w - usual.w) / 2 + 6 * base, screen.h * 0.6)
			check(`{name}: {id} finds the middle`, middle[id].x == 500 or middle[id].x == nil)
		end
		-- What hangs under the clock never covers it.
		for x = 0, 1000, 100 do
			for y = 0, 1000, 50 do
				local plan = Layout.with({}, "Clock", { x = x, y = y })
				local clock, at, high = Layout.spot("Clock", plan, screen), Layout.below(plan, screen)
				if Layout.room(plan, screen) then
					local message = Layout.spot("Messages", plan, screen)
					check(`{name}: messages beside the clock`, if high then message.y + message.h <= clock.y else message.y >= clock.ay + 62 * clock.scale)
					check(`{name}: messages on the screen`, message.x >= 3.9 and message.x + message.w <= screen.w - 3.9 and message.y >= 0 and message.y + message.h <= screen.h)
					check(`{name}: they follow it`, high or math.abs(at.x - clock.ax) < 0.01)
				end
			end
		end
		check(`{name}: the clock may lie low`, Layout.room(Layout.with({}, "Clock", { x = 0, y = 1000, size = if name == "owner" then 80 else 100 }), screen)) -- on a phone the compass needs its share
	end
	local desk = SCREENS.desktop
	check("not into the buttons of Roblox", Layout.spot("Clock", Layout.with({}, "Clock", { x = 0, y = 0 }), desk).y >= 0 and Layout.spot("Clock", Layout.with({}, "Clock", { x = 400, y = 0 }), desk).y < 0)

	-- What covers what
	local function clash(plan: any, before: any?, screen: any?): string?
		return (Layout.clash(Layout.items(plan, screen or desk), Layout.items(before or {}, screen or desk)))
	end
	check("the torch on the crew", clash(Layout.with({}, "TorchKey", { x = 0, y = 150 })))
	check("the pockets in the lower left corner", not clash(Layout.with({}, "Pockets", { x = 0, y = 1000 })))
	check("nobody covers the middle", clash(Layout.with({}, "Crew", { x = 500, y = 500 })))
	local hidden = Layout.with({}, "Crew", { off = true })
	check("what is hidden is in nobody's way", not clash(Layout.with(hidden, "TorchKey", { x = 0, y = 150 }), hidden))
	local low = Layout.with({}, "Clock", { x = 0, y = 1000 })
	check("the clock in the lower left corner", not clash(low))
	local worse = { { name = "A", x = 0, y = 0, w = 100, h = 100 }, { name = "B", x = 90, y = 0, w = 100, h = 100 } }
	local better = { worse[1], { name = "B", x = 95, y = 0, w = 100, h = 100 } }
	check("what touches already may move apart", Layout.clash(better, worse) == nil and Layout.clash(worse, better) == "A")
	check("round things", Layout.depth({ name = "", x = 0, y = 0, r = 10 }, { name = "", x = 15, y = 0, r = 10 }) == 5 and Layout.depth({ name = "", x = 0, y = 0, r = 10 }, { name = "", x = 8, y = -5, w = 10, h = 10 }) == 2 and Layout.depth({ name = "", x = 0, y = 0, r = 10 }, { name = "", x = 20, y = -5, w = 10, h = 10 }) < 0)

	-- The ready ones
	for name, screen in SCREENS do
		check(`{name}: standard`, Layout.write(Layout.ready("Standard", screen)) == "")
		local small, large = Layout.ready("Small", screen), Layout.ready("Large", screen)
		check(`{name}: small`, small.Clock.size == 80 and small.Pockets.size == 80 and small.Tips.off and not clash(small, {}, screen))
		check(`{name}: large covers nothing`, not clash(large, {}, screen))
		for id, own in large do
			check(`{name}: large is larger`, own.size > 100 and own.size <= 125 and not own.x)
		end
		for _, plan in { small, large } do
			check(`{name}: they can be saved`, Layout.clean(Layout.write(plan)) == Layout.write(plan))
		end
	end
	for _, id in { "Clock", "Crew", "Pockets", "Settings", "TorchKey", "Messages" } do
		check(`large on a desktop: {id}`, Layout.own(Layout.ready("Large", desk), id).size == 125)
	end
	return `{checks} checks, {#failed} failed{if #failed > 0 then "\n" .. table.concat(failed, "\n") else ""}`
end
