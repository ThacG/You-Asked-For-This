--!strict
-- The body of a doppelganger: a copy of the avatar somebody of the crew is wearing right now, with their own way of walking. What gives it
-- away is that it has no name, jumps half a second after the one it copies, and turns violet when it is after somebody. Only looks,
-- the server decides who it is after and says whose face it wears, in the attribute Wears.
-- Whoever was copied has no face for a while: their colleagues see a blank, see the attribute Copied.
local Players = game:GetService("Players")

local Doubles = {}

type Double = {
	wears: number, model: Model, root: BasePart, foot: number, scale: number, jump: number,
	tracks: { [string]: AnimationTrack }, playing: string, hops: { number }, links: { RBXScriptConnection }, tint: Highlight, clear: number, waveAt: number, waits: number,
}
local LATE = 0.5 -- seconds until it copies a jump
local HOP = 0.62 -- seconds in the air
local ANGRY = { Notice = true, Chase = true, Windup = true, Air = true, Won = true } :: { [string]: boolean }
local VIOLET, BLANK = Color3.fromHex("6D4FD6"), Color3.fromHex("C9CCD3")
local GONE = { "LuaSourceContainer", "LayerCollector", "Highlight", "Tool", "Sound", "SoundGroup", "AudioEmitter", "AudioListener", "AudioPlayer", "Wire", "ProximityPrompt", "ForceField", "Light", "ParticleEmitter", "Trail" } -- no constraints: newer avatars are held together by them
local doubles: { [Model]: Double } = {}
local folder: Folder?

local function drop(double: Double)
	for _, link in double.links do
		link:Disconnect()
	end
	double.model:Destroy()
end

function Doubles.Remove(model: Model)
	local double = doubles[model]
	if double then
		doubles[model] = nil
		drop(double)
	end
end

-- The movements of the avatar itself, whatever its owner has bought.
local function movements(character: Model, animator: Animator): { [string]: AnimationTrack }
	local tracks = {}
	local script_ = character:FindFirstChild("Animate")
	for _, name in if script_ then { "idle", "walk", "run", "wave" } else {} do
		local set = (script_ :: Instance):FindFirstChild(name)
		local animation = set and set:FindFirstChildWhichIsA("Animation")
		if animation and animation.AnimationId ~= "" then
			local ok, track = pcall(animator.LoadAnimation, animator, animation)
			if ok then
				track.Looped = name ~= "wave"
				track.Priority = if name == "wave" then Enum.AnimationPriority.Action else Enum.AnimationPriority.Core
				tracks[name] = track
			end
		end
	end
	return tracks
end

local function put(id: number, scale: number): Double?
	local owner = Players:GetPlayerByUserId(id)
	local character = owner and owner.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not character or not humanoid or not root or not character:FindFirstChild("Head") then
		return nil
	end
	local before = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = before
	copy.Name = "Double"
	for _, thing in copy:GetDescendants() do
		for _, kind in GONE do
			if thing:IsA(kind) then
				thing:Destroy()
				break
			end
		end
		if thing:IsA("BasePart") then
			thing.CanCollide, thing.CanTouch, thing.CanQuery, thing.Massless, thing.Anchored = false, false, false, true, false
			thing.LocalTransparencyModifier = 0
		end
	end
	local body = copy:FindFirstChildOfClass("Humanoid") :: Humanoid
	local base = copy:FindFirstChild("HumanoidRootPart") :: BasePart
	body.DisplayDistanceType, body.HealthDisplayType, body.EvaluateStateMachine = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff, false
	base.Anchored = true
	local usual = copy:GetScale() -- a frog, or somebody in a problem that shrinks people
	copy:ScaleTo(math.max(0.05, usual * scale))
	local tint = Instance.new("Highlight")
	tint.FillColor, tint.FillTransparency, tint.OutlineTransparency, tint.DepthMode, tint.Parent = VIOLET, 1, 1, Enum.HighlightDepthMode.Occluded, copy
	if not folder then
		local new = Instance.new("Folder")
		new.Name, new.Parent = "Doubles", workspace
		folder = new
	end
	copy.Parent = folder
	local animator = body:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = body
	local double: Double = {
		wears = id, model = copy, root = base, scale = scale, jump = 0, tracks = movements(character, animator), playing = "", hops = {}, links = {}, tint = tint, clear = 0, waveAt = 0, waits = 0,
		foot = if humanoid.RigType == Enum.HumanoidRigType.R15 then body.HipHeight + base.Size.Y / 2 else 3 * scale * usual,
	}
	table.insert(double.links, humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function() -- seen on every screen, also for colleagues
		if humanoid.FloorMaterial == Enum.Material.Air and root.AssemblyLinearVelocity.Y > 12 then
			table.insert(double.hops, os.clock() + LATE)
		end
	end))
	return double
end

local function play(double: Double, name: string, pace: number)
	if double.playing ~= name then
		local last, new = double.tracks[double.playing], double.tracks[name]
		if last then
			last:Stop(0.2)
		end
		if new then
			new:Play(0.2)
		end
		double.playing = name
	end
	local track = double.tracks[name]
	if track then
		track:AdjustSpeed(pace)
	end
end

-- Every frame. at: where its feet are, looking the way it goes. Returns false as long as there is nobody to copy.
function Doubles.Draw(model: Model, at: CFrame, scale: number, speed: number, mode: string, clear: number, dt: number): boolean
	local id = model:GetAttribute("Wears")
	if type(id) ~= "number" then
		return false
	end
	local double = doubles[model]
	if not double or double.wears ~= id or math.abs(double.scale - scale) > 0.02 or not double.root.Parent then
		local new = put(id, scale)
		if new then
			if double then
				drop(double)
			end
			doubles[model], double = new, new
		elseif not double or not double.root.Parent then
			return false
		end
	end
	local one = double :: Double
	local now, angry = os.clock(), ANGRY[mode] == true
	local high = 0
	local hop = one.hops[1]
	if hop and now >= hop then
		high = math.sin(math.clamp((now - hop) / HOP, 0, 1) * math.pi) * 6 * scale
		if now - hop >= HOP then
			table.remove(one.hops, 1)
		end
	end
	one.root.CFrame = at * CFrame.new(0, one.foot + high, 0)
	if speed > 1.5 then
		one.waits = 0
		if speed > 11 and one.tracks.run then
			play(one, "run", speed / 16 / scale)
		else
			play(one, if one.tracks.walk then "walk" else "run", speed / 14 / scale)
		end
	else
		one.waits += dt
		play(one, "idle", 1)
		if one.waits > 1.5 and now > one.waveAt and not angry then -- it waves. A colleague would, too
			one.waveAt = now + 9
			if one.tracks.wave then
				one.tracks.wave:Play(0.2)
			end
		end
	end
	local goal = if angry then 0.62 else 1
	one.tint.FillTransparency += (goal - one.tint.FillTransparency) * (1 - math.exp(-6 * dt))
	one.tint.Enabled = one.tint.FillTransparency < 0.97 and clear < 0.5
	if math.abs(clear - one.clear) > 0.01 then
		one.clear = clear
		for _, part in one.model:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				part.LocalTransparencyModifier = clear
			end
		end
	end
	return true
end

local function blank(player: Player)
	local mark: Highlight?
	local function check()
		local character = player.Character
		local on = player:GetAttribute("Copied") ~= nil and character ~= nil
		if mark then
			mark:Destroy()
			mark = nil
		end
		if on then
			local new = Instance.new("Highlight")
			new.Name, new.FillColor, new.FillTransparency, new.OutlineTransparency, new.DepthMode, new.Parent = "NoFace", BLANK, 0, 1, Enum.HighlightDepthMode.Occluded, character
			mark = new
		end
	end
	player:GetAttributeChangedSignal("Copied"):Connect(check)
	player.CharacterAdded:Connect(check)
	check()
end

function Doubles.Start()
	Players.PlayerAdded:Connect(blank)
	for _, player in Players:GetPlayers() do
		blank(player)
	end
end

return Doubles
