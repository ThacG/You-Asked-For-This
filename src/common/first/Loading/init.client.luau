--!strict
-- The loading screen at the start of every place. The bar shows real work: first what the game needs, then pictures, meshes and sounds.
-- Skip appears once the needed part is done and drops only the rest. A place with a cinematic keeps it at ReplicatedFirst.Run.Cinematic.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Screen = require(script:WaitForChild("Screen")) :: any

local MIN = 2.5 -- long enough to read, unless the player skips
local NEEDED_LIMIT, LIMIT = 12, 25 -- nobody waits longer than this, whatever is missing
local NEEDED_SHARE = 0.4 -- how much of the bar the needed part fills
local LANES = 6 -- files requested side by side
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

-- Every file the place already refers to, once each.
local KINDS = { "ImageLabel", "ImageButton", "Decal", "Texture", "MeshPart", "SpecialMesh", "SurfaceAppearance", "Sound", "AudioPlayer", "Animation", "ParticleEmitter", "Beam", "Trail" }
local files: { Instance } = {}
for _, root in { ReplicatedStorage, workspace, SoundService } :: { Instance } do
	for _, item in root:GetDescendants() do
		if table.find(KINDS, item.ClassName) then
			table.insert(files, item)
		end
	end
end
local loaded, lanes, taken = 0, 0, 0
for _ = 1, math.min(LANES, #files) do
	lanes += 1
	task.spawn(function()
		while taken < #files and not skipped do
			taken += 1
			pcall(ContentProvider.PreloadAsync, ContentProvider, { files[taken] })
			loaded += 1
			screen.progress(NEEDED_SHARE + (1 - NEEDED_SHARE) * loaded / #files)
		end
		lanes -= 1
	end)
end
while not skipped and os.clock() - start < LIMIT and (lanes > 0 or os.clock() - start < MIN) do
	if lanes == 0 then
		screen.progress(1)
	end
	task.wait(0.05)
end
me:SetAttribute("LoadingTook", math.floor((os.clock() - start) * 10) / 10) -- for tests
me:SetAttribute("LoadingFiles", `{loaded}/{#files}`)

-- The film is built behind this screen, so its set never pops into view.
local ok, play = pcall(function()
	return film and film.ready() and film.wanted() and film.prepare() or nil
end)
if not ok then
	warn("[Loading] the cinematic could not be built:", play)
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
				task.wait()
			end
			again.close()
			busy = false
		end
	end)
end
