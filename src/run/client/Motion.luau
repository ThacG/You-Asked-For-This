--!strict
-- Shows loot that the server moves in steps at the full frame rate: on the river, in the tornado, on a belt, dropped or thrown. The body
-- itself is moved, only on this screen, so its prompt, its glow and everything welded to it come along. In the end it is exactly where
-- the server says. Costs nothing while nothing moves. The sums are in shared/Glide.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Glide = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Glide")) :: any

local Motion = {}

Motion.Started = nil :: ((BasePart) -> ())? -- something else may be moving this body as well. It has to let go of it now.

type Toss = { from: Vector3, to: CFrame, starts: number, lasts: number, gravity: number }
type Move = { track: any, wrote: CFrame, toss: Toss? }
local moves: { [BasePart]: Move } = {}
local frame: RBXScriptConnection?

-- Not loot, but the server moves it the same way and nobody draws it smoothly yet: by tag, or by name on the map.
local ALSO = { "AirportCase" }
local NAMED = { GoldenBall = true } :: { [string]: boolean }

local function moved(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude > 1e-3 or (a.LookVector - b.LookVector).Magnitude > 1e-3 or (a.UpVector - b.UpVector).Magnitude > 1e-3
end

local function draw()
	local now, clock = os.clock(), workspace:GetServerTimeNow()
	for body, move in moves do
		if not body:IsDescendantOf(workspace) or not body.Anchored then -- taken, or out of sight
			moves[body] = nil
			continue
		end
		local is = body.CFrame
		if moved(is, move.wrote) and not (move.toss and not moved(is, move.toss.to)) then -- news from the server, and not only where its throw ends
			if move.toss then -- something else has got hold of it in the air
				move.toss = nil
				move.track = Glide.new(move.wrote, now)
			end
			Glide.push(move.track, is, now)
		end
		local to: CFrame, rests = is, true
		local toss = move.toss
		if toss then
			local since = clock - toss.starts
			rests = since >= toss.lasts
			if rests then
				to, move.toss = toss.to, nil
				move.track = Glide.new(to, now - 1)
			else
				local left = 1 - math.max(since, 0) / toss.lasts
				to = CFrame.new(Glide.fall(toss.from, toss.to.Position, toss.lasts, toss.gravity, since)) * CFrame.Angles(left * 0.5, left * 1.2, 0) * toss.to.Rotation
			end
		else
			to, rests = Glide.at(move.track, now)
		end
		if to ~= is then
			body.CFrame = to
		end
		move.wrote = to
		if rests and now - move.track.last > 0.5 and not CollectionService:HasTag(body, Glide.Moves) then
			moves[body] = nil
		end
	end
	if not next(moves) and frame then
		frame:Disconnect()
		frame = nil
	end
end

local function wake(body: Instance): Move?
	if not body:IsA("BasePart") or not body.Anchored or not body:IsDescendantOf(workspace) then
		return nil
	end
	local move = moves[body]
	if not move then
		local at = body.CFrame
		if Motion.Started then
			Motion.Started(body)
			body.CFrame = at
		end
		local new: Move = { track = Glide.new(at, os.clock()), wrote = at, toss = nil }
		moves[body], move = new, new
		if not frame then
			frame = RunService.PreRender:Connect(draw)
		end
	end
	return move
end

local function tossed(body: Instance)
	local starts, lasts, from = body:GetAttribute("Toss"), body:GetAttribute("TossTime"), body:GetAttribute("TossFrom")
	if not body:IsA("BasePart") or type(starts) ~= "number" or type(lasts) ~= "number" or typeof(from) ~= "Vector3" or workspace:GetServerTimeNow() >= starts + lasts then
		return
	end
	local goal = body:GetAttribute("TossTo")
	if typeof(goal) ~= "CFrame" then
		return
	end
	local move = wake(body)
	if move then
		move.toss = { from = from, to = goal, starts = starts, lasts = lasts, gravity = workspace.Gravity }
		body.CFrame = CFrame.new(from) * goal.Rotation -- not one frame on the ground first
		move.wrote = body.CFrame
	end
end

-- Is this screen moving it right now?
function Motion.On(body: BasePart): boolean
	return moves[body] ~= nil
end

local function also(item: Instance)
	if item:IsA("BasePart") then
		item:GetPropertyChangedSignal("CFrame"):Connect(function()
			if not moves[item] then
				wake(item)
			end
		end)
	end
end

local function tagged(tag: string, act: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(act)
	for _, item in CollectionService:GetTagged(tag) do
		act(item)
	end
end

local function map(new: Instance)
	if new.Name == "ContractMap" then
		local function look(item: Instance)
			if NAMED[item.Name] then
				also(item)
			end
		end
		new.ChildAdded:Connect(look)
		for _, item in new:GetChildren() do
			look(item)
		end
	end
end

function Motion.Start()
	tagged(Glide.Moves, wake :: any)
	tagged(Glide.Falls, function(body)
		body:GetAttributeChangedSignal("Toss"):Connect(function()
			tossed(body)
		end)
		tossed(body)
	end)
	for _, tag in ALSO do
		tagged(tag, also)
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
end

return Motion
