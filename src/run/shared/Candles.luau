--!strict
-- The two candles. The pumpkin's keeps hunters out of its light until somebody sprints with it. The birthday candle on every head burns
-- down until a friend comes close. Pure rules, the caller supplies the time and says what is going on around the candle.
local Candles = {}

-- light: studs from the pumpkin to the edge of its light, which is 14 wide. still: seconds of standing still that light it.
-- run: faster than this it blows out, also when the pumpkin runs on its own legs.
Candles.Pumpkin = { light = 7, still = 4, run = 17, holds = 1.5 } -- holds: slower than this counts as standing still
-- wax: seconds. friend: how close a colleague has to be. song: how far hunters hear it. again: seconds until it relights by itself.
Candles.Birthday = { wax = 40, friend = 6, still = 5, again = 8, song = 130, holds = 1.5 }

export type Candle = { lit: boolean, left: number, still: number, out: number } -- left: seconds of wax. out: seconds since it went out
export type Around = { blown: boolean?, still: boolean?, warm: boolean?, friend: boolean? } -- warm: a fire or a lamp is beside it

function Candles.new(): Candle
	return { lit = true, left = Candles.Birthday.wax, still = 0, out = 0 }
end

-- The pumpkin. "Out" or "Lit" in the moment it changes.
function Candles.pumpkin(candle: Candle, dt: number, around: Around): string?
	candle.still = if around.still and not around.blown then candle.still + dt else 0
	if candle.lit then
		if around.blown then
			candle.lit = false
			return "Out"
		end
	elseif not around.blown and (around.warm or candle.still >= Candles.Pumpkin.still) then
		candle.lit, candle.still = true, 0
		return "Lit"
	end
	return nil
end

-- The birthday candle. "Out" when it goes out, which is when everybody sings, and "Lit" when it burns again.
function Candles.birthday(candle: Candle, dt: number, around: Around): string?
	local rules = Candles.Birthday
	candle.still = if around.still then candle.still + dt else 0
	local helped = around.friend or around.warm or candle.still >= rules.still
	if candle.lit then
		if helped then
			candle.left = rules.wax
			return nil
		end
		candle.left = math.max(0, candle.left - dt)
		if candle.left <= 0 then
			candle.lit, candle.out, candle.still = false, 0, 0
			return "Out"
		end
		return nil
	end
	candle.out += dt
	if helped or candle.out >= rules.again then
		candle.lit, candle.left, candle.still, candle.out = true, rules.wax, 0, 0
		return "Lit"
	end
	return nil
end

return Candles
