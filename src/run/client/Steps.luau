--!strict
-- Something else moves a thing in steps, and a screen has more frames than that. This remembers the last words and says where the thing is
-- shown: a moment late, so that there is always a next word to go towards. How late follows how often the words arrive. It goes at an even
-- pace, never turns back by itself, and ends exactly where the last word put it. Pure sums: nobody writes a part in here.
local Steps = {}

local FIRST = 0.1 -- seconds late, before anybody knows how often the words arrive
local LEAST, MOST = 0.05, 0.3
local REST = 0.35 -- seconds without a word, and it has stood still
local JUMP = 14 -- studs. Whoever moves that far at once is meant to be there at once
local KEPT = 10 -- words
local CHANGE = 0.25 -- of every second it may catch up or fall back, so the picture never stops or runs backwards for it

export type Track = { words: { { at: number, cframe: CFrame } }, late: number, gap: number, spoke: number, seen: number, said: CFrame }

function Steps.new(at: CFrame, now: number): Track
	return { words = {}, late = FIRST, gap = FIRST / 1.3, spoke = -math.huge, seen = now, said = at }
end

-- A new word, while the screen still shows the other place.
function Steps.hear(track: Track, said: CFrame, shown: CFrame, now: number)
	local words, since = track.words, now - track.spoke
	track.spoke, track.said = now, said
	if (said.Position - shown.Position).Magnitude > JUMP then
		table.clear(words)
		table.insert(words, { at = now - MOST, cframe = said })
		return
	end
	if since < REST then
		track.gap += (since - track.gap) * 0.25
	end
	local last = words[#words]
	if last then -- words arrive unevenly, so each one counts from nearly the time it was due
		local due = last.at + track.gap
		table.insert(words, { at = math.max(due + (now - due) * 0.5, last.at + 1e-3), cframe = said })
	else
		table.insert(words, { at = now - track.late, cframe = shown })
		table.insert(words, { at = now, cframe = said })
	end
	if #words > KEPT then
		table.remove(words, 1)
	end
end

-- Where it is shown now. Nothing: it rests where the last word put it.
function Steps.at(track: Track, now: number): CFrame?
	local words, most = track.words, math.max(0, now - track.seen) * CHANGE
	track.seen = now
	track.late += math.clamp(math.clamp(track.gap * 1.3 + 0.015, LEAST, MOST) - track.late, -most, most)
	local last, moment = words[#words], now - track.late
	if not last then
		return nil
	elseif moment >= last.at then
		table.clear(words)
		return last.cframe
	end
	for i = #words - 1, 1, -1 do
		local a, b = words[i], words[i + 1]
		if moment >= a.at then
			return a.cframe:Lerp(b.cframe, (moment - a.at) / math.max(b.at - a.at, 1e-4))
		end
	end
	return words[1].cframe
end

function Steps.forget(track: Track, at: CFrame)
	table.clear(track.words)
	track.said = at
end

-- For a thing that is only read and never written here: give it what the server says in every frame, and take what to draw.
function Steps.follow(track: Track, said: CFrame, now: number): CFrame
	if said ~= track.said then
		local before = track.said
		Steps.hear(track, said, Steps.at(track, now) or before, now)
	end
	return Steps.at(track, now) or track.said
end

return Steps
