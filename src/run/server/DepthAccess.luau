--!strict
-- Timers are per player and per prompt. A new life cannot complete an old hold.
local Access = {}
function Access.new()
	return { nextUse = {} :: { [any]: number }, holds = {} :: { [any]: any } }
end
function Access.begin(s: any, p: any, key: any, life: any, now: number)
	s.holds[p] = { key = key, life = life, at = now }
end
function Access.cancel(s: any, p: any, key: any)
	local h = s.holds[p]
	if h and h.key == key then
		s.holds[p] = nil
	end
end
-- The button is up again. For a full hold this arrives just before Triggered, which still needs it, so only an early release counts.
function Access.ended(s: any, p: any, key: any, now: number, hold: number)
	local h = s.holds[p]
	if h and now - h.at < hold - 0.12 then
		Access.cancel(s, p, key)
	end
end
function Access.accept(s: any, p: any, key: any, life: any, now: number, hold: number): boolean
	local h = s.holds[p]
	s.holds[p] = nil
	if not life or now < (s.nextUse[p] or 0) then
		return false
	end
	if hold > 0 and (not h or h.key ~= key or h.life ~= life or now - h.at < hold - 0.12 or now - h.at > hold + 1) then
		return false
	end
	s.nextUse[p] = now + 0.25
	return true
end
function Access.remove(s: any, p: any)
	s.holds[p], s.nextUse[p] = nil, nil
end
return Access
