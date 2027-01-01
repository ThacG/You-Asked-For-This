--!strict
-- One player's copy of the course in the world, and their character in it. Only what has to be true for everybody stands on the server: floors,
-- walls, invisible boxes, and the tags to press. Dress puts the looks over it on the client of the player it belongs to.
-- It decides nothing. LessonService does, and the tests put a pretend stage in its place.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Course = require(ReplicatedStorage.Tutorial.Course)

local Stage = {}

export type Stage = { player: Player, origin: Vector3, model: Model, anchors: { [string]: BasePart }, prompts: { [string]: ProximityPrompt }, doors: { [number]: BasePart }, died: RBXScriptConnection? }

-- What the tag of each thing says: what it does, and what it is.
local TAGS = { Bell = { "Ring", "Bell" }, Mug = { "Pick up", "Company mug" }, Counter = { "Put down", "Counter" }, Hen = { "Catch", "Chicken" }, Pad = { "Set down", "Capsule" } } :: { [string]: { string } }

local function block(parent: Instance, name: string, at: Vector3, size: Vector3, shown: boolean, color: string?): BasePart
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Size, part.CFrame = name, true, size, CFrame.new(at)
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Material, part.Color = Enum.Material.Cardboard, Color3.fromHex(color or "C79A66")
	part.Transparency, part.CastShadow, part.CanTouch = if shown then 0 else 1, shown, false
	part.Parent = parent
	return part
end

-- copy: which one, see Course.origin. used: called when they press a tag.
function Stage.new(player: Player, copy: number, used: (Player, string) -> ()): Stage
	player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam -- a wall between the camera and the player turns to glass
	local origin = Course.origin(copy)
	local all = workspace:FindFirstChild("TutorialCourses") or Instance.new("Folder")
	all.Name, all.Parent = "TutorialCourses", workspace
	local model = Instance.new("Model")
	model.Name = tostring(player.UserId)
	model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	model:SetAttribute("Origin", origin)
	local stage: Stage = { player = player, origin = origin, model = model, anchors = {}, prompts = {}, doors = {}, died = nil }
	local pieces = ReplicatedStorage:FindFirstChild("CoursePieces")
	local painted = pieces ~= nil and pieces:FindFirstChild("WallReception") ~= nil -- the client puts the painted cardboard there
	for _, wall in Course.walls() do
		local part = block(model, wall.name, origin + wall.at, wall.size, wall.shown and not painted, wall.color)
		local door = tonumber(string.match(wall.name, "^Door(%d)$"))
		if door then
			stage.doors[door] = part
		end
	end
	for _, thing in Course.Things do
		if thing.solid then
			block(model, thing.piece, origin + Course.place(thing.room, thing.at) + Vector3.yAxis * thing.size.Y / 2, thing.size, false)
		end
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Anchors", model
	for name in Course.Anchors do
		local part = block(folder, name, origin + Course.anchor(name), Vector3.one, false)
		part.CanCollide, part.CanQuery = false, false
		stage.anchors[name] = part
		local tag = TAGS[name]
		if tag then
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText, prompt.ObjectText, prompt.Enabled, prompt.Style = tag[1], tag[2], false, Enum.ProximityPromptStyle.Custom
			prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = if name == "Hen" then Course.Grab else Course.Reach, false, 0
			prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
			prompt.Parent = part
			prompt.Triggered:Connect(function(who)
				if who == player then -- nobody else is near, but anybody may say so
					used(who, name)
				end
			end)
			stage.prompts[name] = prompt
		end
	end
	model.Parent = all
	model:AddPersistentPlayer(player)
	return stage
end

local function root(stage: Stage): (BasePart?, Humanoid?)
	local character = stage.player.Character
	local part, humanoid = character and character:FindFirstChild("HumanoidRootPart"), character and character:FindFirstChildOfClass("Humanoid")
	if part and part:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return part, humanoid
	end
	return nil, nil
end

-- Back to the flag of this room, looking to the right, where everything goes on.
function Stage.flag(stage: Stage, room: number)
	local part, humanoid = root(stage)
	local character = stage.player.Character
	if part and humanoid and character then
		local at = stage.origin + Course.place(room, Course.Flag) + Vector3.yAxis * (humanoid.HipHeight + part.Size.Y / 2 + 0.3)
		part.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(CFrame.lookAt(at, at + Vector3.xAxis))
	end
end

-- A new character at the flag of this room. died: called once when it falls or is reset. Yields.
function Stage.wake(stage: Stage, room: number, died: () -> ())
	local player = stage.player
	pcall(function()
		player:RequestStreamAroundAsync(stage.origin + Course.place(room, Course.Flag), 5)
	end)
	if player.Parent ~= Players or not stage.model.Parent then
		return
	end
	player:LoadCharacterAsync()
	local humanoid = player.Character and player.Character:WaitForChild("Humanoid", 10)
	task.wait()
	if player.Parent == Players and humanoid and humanoid:IsA("Humanoid") then
		Stage.flag(stage, room)
		if stage.died then
			stage.died:Disconnect()
		end
		stage.died = humanoid.Died:Once(died)
	end
end

-- Where they are in the course, and nil without a living character.
function Stage.where(stage: Stage): Vector3?
	local part = root(stage)
	return if part then part.Position - stage.origin else nil
end

function Stage.pace(stage: Stage, speed: number)
	local _, humanoid = root(stage)
	if humanoid and humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

function Stage.open(stage: Stage, room: number)
	local door = stage.doors[room]
	if door then
		door.CanCollide = false
	end
end

-- Only this thing can be used now. word: what the chicken is called.
function Stage.show(stage: Stage, name: string?, word: string?)
	for id, prompt in stage.prompts do
		prompt.Enabled = id == name
	end
	stage.prompts.Hen.ObjectText = word or "Chicken"
end

function Stage.move(stage: Stage, name: string, at: Vector3)
	stage.anchors[name].Position = stage.origin + at
end

-- x and z in the course, and where it looks, for the toy and the chicken. Their own client draws them.
function Stage.pose(stage: Stage, name: string, pose: Vector3)
	stage.model:SetAttribute(name, pose)
end

-- Their word as it may be printed, or nil if Roblox's filter has something against it or does not answer. Yields.
function Stage.filter(player: Player, word: string): string?
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(word, player.UserId):GetNonChatStringForUserAsync(player.UserId)
	end)
	if not ok then
		warn("[Stage] the filter did not answer:", result)
	end
	return if ok and result == word then word else nil
end

function Stage.remove(stage: Stage)
	if stage.died then
		stage.died:Disconnect()
	end
	stage.model:Destroy()
end

return Stage
