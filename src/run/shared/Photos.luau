--!strict
-- What a borrowed camera sees: whether the model is in the picture, how good the picture is, and which one is the best of a contract.
-- The viewfinder asks the same question as the server, so what it says is what counts.
local Photos = {}

Photos.Reach = 22 -- how near the model has to be, the same as Rules.Lens
Photos.Zoom = { 1, 1.6, 2.4 } -- the steps of the lens
Photos.Least, Photos.Most = 15, 100 -- degrees from the top to the bottom of the picture. Whatever a client says stays in between
Photos.Slack = 12 -- degrees forgiven on the server, because the model walked on while the message was on its way

-- range: studs to the model. off: degrees between the middle of the picture and the model. field: how much the lens takes in.
function Photos.view(range: number, off: number, field: number, slack: number?): string -- "Off", "Far" or "Ready"
	if off > field / 2 * 0.85 + (slack or 0) then
		return "Off"
	end
	return if range > Photos.Reach then "Far" else "Ready"
end

function Photos.field(value: any): number
	return if type(value) == "number" and value == value then math.clamp(value, Photos.Least, Photos.Most) else 70
end

-- 0 to 100. In the middle and filling a good part of the picture is best. tall: how high the model is.
function Photos.score(range: number, off: number, field: number, tall: number): number
	local fills = math.deg(2 * math.atan(tall / 2 / math.max(range, 1))) / field
	local size = 1 - math.clamp(math.abs(fills - 0.55) / 0.55, 0, 1)
	local middle = 1 - math.clamp(off / (field / 2), 0, 1)
	return math.floor(100 * (0.55 * size + 0.45 * middle) + 0.5)
end

return Photos
