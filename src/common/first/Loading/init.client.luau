--!strict
-- The loading screen at the start of every place. The bar shows real work: first what the game needs, then every picture, model and sound,
-- which are counted beside it, then the opening film. At 100% the game starts at once.
-- Skip appears once the needed part is done and drops only the rest. A place with a cinematic keeps it at ReplicatedFirst.Run.Cinematic.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Screen = require(script:WaitForChild("Screen")) :: any

local MIN = 1 -- a screen that only flashes by looks like a fault
local NEEDED_LIMIT, LIMIT = 12, 30 -- nobody waits longer than this. What is missing then goes on loading during the game, and the bar does not claim 100%.
local LESSON_LIMIT = 10 -- the same for the training, which should begin at once
local NEEDED_SHARE, FILES_SHARE = 0.2, 0.98 -- where on the bar the needed part ends and the files end. The film is the rest.
local PICTURE_FIRST = 3 -- seconds in which the picture of this screen has the line almost for itself, so nobody looks at an empty screen
local ALMOST, STALL = 0.95, 1 -- with this share there, nobody waits longer than so many seconds for a file that does not answer
local LANES, BATCH = 8, 12 -- how many batches are requested side by side, and how many things are in one
local me = Players.LocalPlayer
local start = os.clock()
local screen = Screen.show()
ReplicatedFirst:RemoveDefaultLoadingScreen()

local film: any = nil
local function findFilm()
	local folder = ReplicatedFirst:FindFirstChild("Run")
	local module = folder and folder:FindFirstChild("Cinematic")
	if module and not film then
		local ok, result = pcall(require :: any, module)
		film = if ok then result else nil
	end
end

local steps: { () -> boolean } = {
	function()
		return game:IsLoaded()
	end,
	function()
		return me.Character ~= nil and me.Character:FindFirstChild("HumanoidRootPart") ~= nil
	end,
	function()
		findFilm()
		return game:IsLoaded() and (film == nil or film.ready())
	end,
}
local needed = false
repeat
	local done = 0
	for _, step in steps do
		done += if step() then 1 else 0
	end
	screen.progress(done / #steps * NEEDED_SHARE)
	needed = done == #steps
	task.wait(0.05)
until needed or os.clock() - start >= NEEDED_LIMIT
if not needed then
	warn("[Loading] gave up waiting for the needed part")
end

local skipped = false
screen.allowSkip(function()
	skipped = true
end)

-- Every file of the place, each counted once however often it is used: first the pictures that scripts name, then what is in the world, then the rest.
local KINDS = {
	ImageLabel = { "Image" }, ImageButton = { "Image" }, Decal = { "Texture" }, Texture = { "Texture" }, MeshPart = { "MeshId", "TextureID" }, SpecialMesh = { "MeshId", "TextureId" },
	SurfaceAppearance = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }, Sound = { "SoundId" }, AudioPlayer = { "Asset" }, Animation = { "AnimationId" },
	ParticleEmitter = { "Texture" }, Beam = { "Texture" }, Trail = { "Texture" },
} :: { [string]: { string } }
type Want = { item: any, ids: { string } }
local wants: { Want }, known: { [string]: boolean }, total = {}, {}, 0
local function want(item: any, ids: { string })
	local new = {}
	for _, id in ids do
		if id ~= "" and not known[id] then
			known[id] = true
			table.insert(new, id)
		end
	end
	if #new > 0 then
		total += #new
		table.insert(wants, { item = item, ids = new })
	end
end
local common = ReplicatedStorage:FindFirstChild("Common")
local published = common and common:FindFirstChild("Published")
local numbers: any = if published then (require :: any)(published) else { Pictures = {}, Sounds = {} }
local lobby = ReplicatedFirst:FindFirstChild("Run") == nil
local lesson = ReplicatedStorage:FindFirstChild("Tutorial") ~= nil
local function mine(name: string): boolean -- the numbers of all places are in one list, those of the lobby with their folder
	if lesson then -- the training is one small contract. Whatever else the run has goes on loading when it is needed
		for _, word in { "^Ui", "^Paper", "^Pencil", "^Boss", "^Room", "^Shop", "^Fx", "School", "Hospital", "Supermarket", "Zombie", "Chicken" } do
			if string.find(name, word) and not string.find(name, "/", 1, true) then
				return true
			end
		end
		return false
	end
	return (string.find(name, "/", 1, true) ~= nil) == lobby
end
for name, id in numbers.Pictures do
	if mine(name) then
		want(`rbxassetid://{id}`, { `rbxassetid://{id}` })
	end
end
for name, at in numbers.Sounds do
	if mine(name) and not known[`rbxassetid://{at[1]}`] then
		local player = Instance.new("AudioPlayer")
		player.Asset = `rbxassetid://{at[1]}`
		want(player, { player.Asset })
	end
end
for _, root in (if lesson then { workspace } else { workspace, SoundService, ReplicatedStorage }) :: { Instance } do
	for _, item in root:GetDescendants() do
		local names = KINDS[item.ClassName]
		if names then
			local ids = {}
			for _, name in names do
				local ok, id = pcall(function()
					return (item :: any)[name]
				end)
				if ok and type(id) == "string" then
					table.insert(ids, id)
				end
			end
			want(item, ids)
		end
	end
end

local loaded, lanes, taken, countedAt = 0, 0, 0, os.clock()
local function count(id: string)
	if known[id] and loaded < total then
		known[id] = false
		loaded += 1
		countedAt = os.clock()
		screen.files(loaded, total)
		screen.progress(NEEDED_SHARE + (FILES_SHARE - NEEDED_SHARE) * loaded / total)
	end
end
screen.files(0, total)
for lane = 1, LANES do
	lanes += 1
	task.spawn(function()
		while lane > 1 and not screen.painted() and os.clock() - start < PICTURE_FIRST do
			task.wait()
		end
		while taken < #wants and not skipped do
			local batch, ids = {}, {}
			for _ = 1, math.min(BATCH, #wants - taken) do
				taken += 1
				table.insert(batch, wants[taken].item)
				table.move(wants[taken].ids, 1, #wants[taken].ids, #ids + 1, ids)
			end
			pcall(ContentProvider.PreloadAsync, ContentProvider, batch, count)
			for _, id in ids do -- a file that failed will not get better by waiting, and some kinds never report back
				count(id)
			end
		end
		lanes -= 1
	end)
end
local stalled = false
while lanes > 0 and not skipped and not stalled and os.clock() - start < (if lesson then LESSON_LIMIT else LIMIT) do
	task.wait()
	stalled = loaded >= total * ALMOST and os.clock() - countedAt > STALL
end
if stalled then -- the last few never answer. They go on in the background and are no longer part of what is counted.
	total = loaded
	screen.files(loaded, total)
	screen.progress(FILES_SHARE)
end
me:SetAttribute("LoadingTook", math.floor((os.clock() - start) * 10) / 10) -- for tests
me:SetAttribute("LoadingFiles", `{loaded}/{total}`)

-- The film is built behind this screen, so its set never pops into view. It belongs to the bar too: 100% means that it starts now.
local ok, play = pcall(function()
	return film and film.ready() and film.wanted() and film.prepare() or nil
end)
if not ok then
	warn("[Loading] the cinematic could not be built:", play)
end
while not skipped and os.clock() - start < MIN do
	task.wait()
end
if (lanes == 0 or stalled) and not skipped then
	screen.full()
end
screen.close(if ok then play else nil)
while me:GetAttribute("InCinematic") do
	me:GetAttributeChangedSignal("InCinematic"):Wait()
end
me:SetAttribute("Loaded", true) -- the place itself decides who waits for this

-- Studio only: L plays the cinematic again, K shows this screen again for ten seconds.
if RunService:IsStudio() then
	local busy = false
	game:GetService("UserInputService").InputBegan:Connect(function(input, taken2)
		if taken2 or busy or me:GetAttribute("InCinematic") then
			return
		elseif input.KeyCode == Enum.KeyCode.L and film and film.ready() then
			film.prepare()()
		elseif input.KeyCode == Enum.KeyCode.K then
			busy = true
			local again, over = Screen.show(), false
			again.allowSkip(function()
				over = true
			end)
			local from = os.clock()
			while not over and os.clock() - from < 10 do
				again.progress((os.clock() - from) / 10)
				again.files(math.floor((os.clock() - from) * 156), 1560)
				task.wait()
			end
			again.close()
			busy = false
		end
	end)
end
