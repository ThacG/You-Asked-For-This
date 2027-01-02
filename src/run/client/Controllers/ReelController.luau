--!strict
-- Plays a short film that the server sends at that moment, see Notes.reel and shared/Reel. It has none of its own. Everything in it is a copy
-- on this device, far above the real map. Whoever does not want to watch skips it, and the server hears when they are through.
-- finish() is the only way out: it puts back the camera, the light, the controls and the mouse, whatever ended the film.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local BossBody = require(Common:WaitForChild("Client"):WaitForChild("BossBody")) :: any
local Reel = require(Common:WaitForChild("Reel"))
local Art = require(Common:WaitForChild("Art")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local State = require(Client:WaitForChild("State")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local ReelController = {}
local me = Players.LocalPlayer
local STAGE = CFrame.new(0, 3000, 0)
local DARK, PAPER = Color3.fromHex("20262D"), Color3.fromHex("FFF9EC")
local PLAIN = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local HEAVY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local HAND = Font.new("rbxasset://fonts/families/PatrickHand.json")
local SIT = { [Enum.HumanoidRigType.R15] = "rbxassetid://2506281703", [Enum.HumanoidRigType.R6] = "rbxassetid://178130996" }

type Thing = { row: Reel.Row, model: PVInstance?, parts: { [BasePart]: number }, lamp: Light?, label: TextLabel?, rain: ParticleEmitter?, fire: { ParticleEmitter | Beam }?, shutter: { BasePart }?, body: any, up: Thing?, at: CFrame, size: Vector3? }
local stop: ((string) -> ())? = nil -- ends the film that is on

local function quiet(model: Instance)
	for _, item in model:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("ProximityPrompt") or item:IsA("AudioPlayer") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.LocalTransparencyModifier = true, false, false, false, 0
		end
	end
end

-- The things -----------------------------------------------------------------------------------------------------------------------------
-- Pieces as the staged models have them: every part knows where its middle is.
local function piece(folder: string, name: string): Model?
	local pieces, model = ReplicatedStorage:FindFirstChild(folder), Instance.new("Model")
	for _, ready in if pieces then pieces:GetChildren() else {} do
		if ready.Name == name and ready:IsA("BasePart") then
			local copy = ready:Clone()
			copy.CFrame, copy.Parent = CFrame.new((copy:GetAttribute("Centre") or Vector3.zero) :: Vector3), model
		end
	end
	model.WorldPivot = CFrame.identity
	return if #model:GetChildren() > 0 then model else nil
end

-- What closes the doorway of a capsule, in front of the lit frame around it. The opening film does the same.
local function shutter(model: Instance): { BasePart }
	for _, frame in model:GetChildren() do
		if frame:IsA("BasePart") and frame:GetAttribute("Surface") == "Glow_state" then
			local door, list = piece("FilmPieces", "FilmShutter"), {}
			if door then
				door:PivotTo(CFrame.new(frame.Position.X, 1.5, frame.Position.Z + 0.35))
				for _, part in door:GetChildren() do
					table.insert(list, part :: BasePart)
					part.Parent = model
				end
				door:Destroy()
			end
			return list
		end
	end
	return {}
end

-- Engine fire, downwards. A painted flame that runs, and rolling balls of film fire around it.
local function burn(part: BasePart, wide: number, long: number): { ParticleEmitter | Beam }
	local top, tip, flame, fire = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam"), Instance.new("ParticleEmitter")
	tip.Position, top.Parent, tip.Parent = Vector3.new(0, -long, 0), part, part
	flame.Texture, flame.TextureMode, flame.TextureLength, flame.TextureSpeed = Art.of("FilmFxtorn.png"), Enum.TextureMode.Static, long, 3.4
	flame.Attachment0, flame.Attachment1, flame.FaceCamera, flame.Segments = top, tip, true, 6
	flame.Width0, flame.Width1, flame.LightEmission, flame.LightInfluence, flame.Brightness = wide * 0.8, wide * 0.4, 0.4, 0, 1.6
	flame.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.55, 0.2), NumberSequenceKeypoint.new(1, 1) })
	flame.Enabled, flame.Parent = false, part
	fire.Texture, fire.FlipbookLayout, fire.FlipbookMode = Art.of("FilmFxjet.png"), Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.OneShot
	fire.Enabled, fire.Rate, fire.Lifetime, fire.Speed, fire.SpreadAngle = false, 30, NumberRange.new(0.35, 0.6), NumberRange.new(long * 0.9, long * 1.5), Vector2.new(9, 9)
	fire.EmissionDirection, fire.Rotation, fire.LightEmission, fire.LightInfluence, fire.Brightness = Enum.NormalId.Bottom, NumberRange.new(150, 210), 0.3, 0, 1.5
	fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, wide * 0.9), NumberSequenceKeypoint.new(0.5, wide * 1.5), NumberSequenceKeypoint.new(1, wide * 0.5) })
	fire.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	fire.LockedToPart, fire.Parent = true, part
	return { flame :: any, fire }
end

local function person(id: number, sits: boolean?): Model?
	local player = Players:GetPlayerByUserId(id)
	local character = player and player.Character
	if not character then
		return nil
	end
	local could = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = could
	local root, body = copy:FindFirstChild("HumanoidRootPart") :: BasePart?, copy:FindFirstChildOfClass("Humanoid")
	if not root or not body then
		return nil
	end
	quiet(copy)
	for _, item in copy:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = item == root
		end
	end
	body.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	copy.PrimaryPart = root
	if sits then
		local animation, animator = Instance.new("Animation"), body:FindFirstChildOfClass("Animator") or Instance.new("Animator")
		animator.Parent, animation.AnimationId = body, SIT[body.RigType]
		copy.AncestryChanged:Once(function() -- it has to stand in the world first
			task.defer(pcall, function()
				local track = (animator :: Animator):LoadAnimation(animation)
				track.Looped = true
				track:Play(0)
			end)
		end)
	end
	return copy
end

local function build(film: Reel.Film, home: Instance): { Thing }
	local list: { Thing }, names: { [string]: Thing }, missing: { [string]: boolean } = {}, {}, {}
	local crate = if film.crate then ReplicatedStorage:WaitForChild(film.crate, 3) else nil
	for _, row in film.set do
		if row.instead and not missing[row.instead] then
			continue
		end
		local thing: Thing = { row = row, parts = {}, at = CFrame.identity }
		local model: PVInstance?
		if row.figure then
			thing.body = BossBody.new(home, row.scale or 1, if row.shade then row.color else nil)
			if thing.body then
				thing.body.feel(row.mood or "Rest")
			end
		elseif row.piece then
			model = piece(row.piece[1], row.piece[2])
		elseif row.model then
			local source = crate and crate:FindFirstChild(row.model)
			model = if source and source:IsA("PVInstance") then source:Clone() else nil
		elseif row.person then
			model = person(row.person, row.sits)
		else
			local part = Instance.new("Part")
			part.Shape = (Enum.PartType :: any)[row.shape or "Block"]
			part.Material, part.CastShadow = (Enum.Material :: any)[row.material or "SmoothPlastic"], row.material ~= "Neon"
			part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
			model = part
		end
		if not model and not thing.body then
			if row.name then
				missing[row.name] = true
			end
			continue
		end
		if model then
			if model:IsA("Model") then
				if not row.person then
					quiet(model)
				end
				if row.scale then
					model:ScaleTo(row.scale)
				end
			else
				thing.size = Vector3.zero
			end
			if row.door then
				thing.shutter = shutter(model)
			end
			if row.flame and model:IsA("BasePart") then
				thing.fire = burn(model, row.flame[1], row.flame[2])
			end
			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") then
					thing.parts[part] = part.Transparency
				end
			end
			if row.outline then
				local line = Instance.new("Highlight")
				line.FillTransparency, line.OutlineColor, line.DepthMode, line.Adornee, line.Parent = 1, row.outline, Enum.HighlightDepthMode.Occluded, model, model
			end
			if row.text and model:IsA("BasePart") then
				local gui, label = Instance.new("SurfaceGui"), Instance.new("TextLabel")
				gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence = (Enum.NormalId :: any)[row.face or "Front"], 60, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.4
				label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.9, 0.86), UDim2.fromScale(0.05, 0.07), 1
				label.Text, label.TextColor3, label.TextScaled, label.TextWrapped, label.FontFace = row.text, row.ink or DARK, true, true, if row.hand then HAND else HEAVY
				if gui.Face == Enum.NormalId.Top then -- what lies on a table is read from in front of it, not from the side
					label.AnchorPoint, label.Position, label.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 90
					label.Size = UDim2.fromOffset(row.size.X * 54, row.size.Z * 52)
				end
				label.Parent, gui.Parent = gui, model
				thing.label = label
			end
			for _, side in if row.paper and model:IsA("BasePart") then Enum.NormalId:GetEnumItems() else {} do
				local skin = Instance.new("Texture")
				skin.Texture, skin.Face, skin.StudsPerTileU, skin.StudsPerTileV, skin.Parent = row.paper :: string, side, 12, 12, model
				if side == Enum.NormalId.Back and row.at and row.size then -- pieces of one wall go on where the other one ends
					skin.OffsetStudsU, skin.OffsetStudsV = (row.at.X - row.size.X / 2) % 12, -(row.at.Y + row.size.Y / 2) % 12
				end
			end
			if row.light then
				local lamp = Instance.new("PointLight")
				lamp.Range, lamp.Color, lamp.Shadows = row.light.range, row.light.color, false
				lamp.Parent = if model:IsA("Model") then model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart") else model
				thing.lamp = lamp
			end
			if row.rain then
				local rain = Instance.new("ParticleEmitter")
				rain.Texture, rain.Color = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(Color3.fromHex("B9CDF2"))
				rain.Size, rain.Squash, rain.Transparency = NumberSequence.new(0.5), NumberSequence.new(3), NumberSequence.new(0.45)
				rain.Rate, rain.Lifetime, rain.Speed, rain.EmissionDirection, rain.SpreadAngle = 60, NumberRange.new(0.5, 0.8), NumberRange.new(20, 26), Enum.NormalId.Bottom, Vector2.new(2, 2)
				rain.Orientation, rain.LightInfluence, rain.Parent = Enum.ParticleOrientation.FacingCameraWorldUp, 0.3, model
			end
			model.Parent = home
		end
		thing.model, thing.up = model, if row.on then names[row.on] else nil
		if row.name then
			names[row.name] = thing
		end
		table.insert(list, thing)
	end
	return list
end

local function draw(list: { Thing }, t: number, dt: number, still: boolean)
	for _, thing in list do -- whatever something hangs on comes before it
		local now = Reel.look(thing.row, t)
		thing.at = (if thing.up then thing.up.at else STAGE) * now.at
		local model = thing.model
		if thing.body then
			thing.body.talk(now.glow > 1)
			thing.body.step(thing.at, dt, still)
		elseif model and model:IsA("BasePart") then
			if thing.size ~= now.size then
				thing.size, model.Size = now.size, now.size
			end
			model.CFrame, model.Transparency, model.Color = thing.at, if thing.fire then 1 else now.clear, now.color
			for _, item in thing.fire or {} do
				(item :: any).Enabled = now.clear < 1
			end
		elseif model then
			model:PivotTo(thing.at)
			for part, clear in thing.parts do
				part.Transparency = clear + (1 - clear) * now.clear
			end
			for _, part in thing.shutter or {} do
				if t >= (thing.row.door :: number) then
					part.Transparency = 1
				end
			end
		end
		if thing.lamp then
			thing.lamp.Brightness = now.glow
		end
		if thing.label then
			thing.label.TextTransparency = now.clear
		end
	end
end

-- The screen ------------------------------------------------------------------------------------------------------------------------------
local function screen(): (Instance, Frame, TextButton, (Reel.Line?) -> ())
	local both = Ui.make("Folder", { Name = "Reel" })
	local gui = Ui.make("ScreenGui", { Name = "ReelPicture", DisplayOrder = 880, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, both)
	local cover = Ui.make("Frame", { Name = "Cover", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BackgroundColor3 = Color3.new() }, gui)
	for _, y in { 0, 1 } do
		Ui.make("Frame", { Name = "Bar", AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.08), BackgroundColor3 = Color3.new(), ZIndex = 2 }, gui)
	end
	local safe = Ui.make("ScreenGui", { Name = "ReelWords", DisplayOrder = 881, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, both)
	local skip = Ui.make("TextButton", {
		Name = "Skip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 16), Size = UDim2.fromOffset(124, 50), BackgroundColor3 = Color3.new(1, 1, 1), TextColor3 = DARK,
		Text = "Skip  »", TextSize = 22, FontFace = HEAVY, Modal = true,
	}, safe)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 8) }, skip)
	Ui.make("UIStroke", { Color = DARK, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, skip) -- the picture may be white too
	local strip = Ui.make("Frame", { Name = "Line", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.new(0.86, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = DARK, BackgroundTransparency = 0.15, Visible = false }, safe)
	Ui.make("UISizeConstraint", { MaxSize = Vector2.new(760, math.huge) }, strip)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 10) }, strip)
	Ui.make("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, strip)
	Ui.make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, strip)
	local name = Ui.make("TextLabel", { Name = "Who", LayoutOrder = 1, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = Color3.fromHex("FFCA38"), FontFace = HEAVY, TextSize = 16 }, strip)
	local words = Ui.make("TextLabel", { Name = "Words", LayoutOrder = 2, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = PAPER, FontFace = PLAIN, TextSize = 23, TextWrapped = true, RichText = true }, strip)
	local shown: Reel.Line? = nil
	return both, cover, skip, function(line)
		if line ~= shown then
			shown = line
			strip.Visible = line ~= nil
			if line then
				local size = Ui.text()
				name.Visible, name.Text, name.TextSize = line.name ~= nil, line.name or "", 16 * size
				words.Text, words.TextSize = line.text, 23 * size
			end
		end
	end
end

-- Playing ---------------------------------------------------------------------------------------------------------------------------------
local function play(film: Reel.Film, over: () -> ())
	local still = Ui.calm()
	local set = Instance.new("Folder")
	set.Name = "ReelSet"
	local things = build(film, set)
	local gui, cover, skip, say = screen()
	local camera = workspace.CurrentCamera
	local old = {
		ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient, bright = Lighting.Brightness, fog = Lighting.FogColor, fogFrom = Lighting.FogStart, fogTo = Lighting.FogEnd,
		fov = camera.FieldOfView, prompts = ProximityPromptService.Enabled, touch = GuiService.TouchControlsEnabled, mouse = UserInputService.MouseIconEnabled,
	}
	local core: { [Enum.CoreGuiType]: boolean } = {}
	for _, kind in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health } do
		core[kind] = StarterGui:GetCoreGuiEnabled(kind)
		StarterGui:SetCoreGuiEnabled(kind, false)
	end
	local ended, controls, links = false, nil :: any, {} :: { RBXScriptConnection }
	task.spawn(pcall, function()
		local scripts = me:WaitForChild("PlayerScripts", 5) :: any
		controls = (require :: any)(scripts:WaitForChild("PlayerModule", 5)):GetControls()
		if not ended then
			controls:Disable()
		end
	end)

	local function finish(why: string)
		if ended then
			return
		end
		ended, stop = true, nil
		pcall(RunService.UnbindFromRenderStep, RunService, "Reel")
		for _, link in links do
			link:Disconnect()
		end
		for _, thing in things do
			if thing.body then
				pcall(thing.body.destroy)
			end
		end
		set:Destroy()
		if GuiService.SelectedObject == skip then
			GuiService.SelectedObject = nil
		end
		gui:Destroy()
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = old.ambient, old.outdoor, old.bright, old.fogFrom, old.fogTo, old.fog
		ProximityPromptService.Enabled, GuiService.TouchControlsEnabled, UserInputService.MouseIconEnabled = old.prompts, old.touch, old.mouse
		for kind, on in core do
			StarterGui:SetCoreGuiEnabled(kind, on)
		end
		camera.FieldOfView, camera.CameraType = old.fov, Enum.CameraType.Custom
		local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
		end
		me:SetAttribute("InCinematic", nil)
		me:SetAttribute("ReelEnd", why)
		if controls then
			pcall(controls.Enable, controls)
		end
		over()
	end

	stop = finish
	me:SetAttribute("InCinematic", true)
	ProximityPromptService.Enabled, GuiService.TouchControlsEnabled, UserInputService.MouseIconEnabled = false, false, true
	Lighting.FogStart, Lighting.FogEnd = 4000, 9000
	set.Parent, gui.Parent = workspace, me:WaitForChild("PlayerGui")
	local function pick() -- also when the controller is picked up in the middle of it
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = skip
		end
	end
	pick()
	table.insert(links, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(pick))
	table.insert(links, me.CharacterAdded:Connect(function()
		finish("respawn")
	end))
	table.insert(links, skip.Activated:Connect(function()
		finish("skipped")
	end))
	task.delay(film.length + 4, finish, "timeout")
	local t, cue, arrived = 0, 1, false
	RunService:BindToRenderStep("Reel", Enum.RenderPriority.Last.Value, function(dt)
		local ok, problem = pcall(function()
			t += math.min(dt, 0.1)
			if RunService:IsStudio() then
				t = me:GetAttribute("CinematicAt") or t -- freezes it at one moment, to look at it
			end
			if t >= film.length then
				finish("finished")
				return
			elseif film.phase then -- the phase may arrive a moment after the film
				if State.get("Phase") == film.phase then
					arrived = true
				elseif arrived or t > 3 then
					finish("late")
					return
				end
			end
			draw(things, t, dt, still)
			local at, fov = Reel.camera(film, t, still)
			camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, STAGE * at, fov
			camera.Focus = camera.CFrame * CFrame.new(0, 0, -10)
			local clear, color = Reel.cover(film, t)
			cover.BackgroundTransparency, cover.BackgroundColor3 = clear, color
			local air, bright, haze = Reel.light(film, t)
			if air then
				Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness = air, air, bright
				Lighting.FogStart, Lighting.FogEnd = if haze then haze.from else 4000, if haze then haze.to else 9000
				Lighting.FogColor = if haze then haze.color else old.fog
			end
			say(Reel.line(film, t))
			while film.sounds[cue] and film.sounds[cue].t <= t do
				if t - film.sounds[cue].t < 0.5 then
					Sfx.play(film.sounds[cue].sound, film.sounds[cue].loud or 0.6)
				end
				cue += 1
			end
		end)
		if not ok then
			warn("[ReelController] stopped early:", problem)
			finish("error")
		end
	end)
end

function ReelController.Start()
	local remote = ReplicatedStorage:WaitForChild("Notes") :: RemoteEvent
	Ui.freeMouse("ReelPointer", function()
		return stop ~= nil
	end)
	remote.OnClientEvent:Connect(function(note: any)
		if type(note) ~= "table" or note.kind ~= "Reel" then
			return
		end
		local function over()
			remote:FireServer(note.id)
		end
		local film = Reel.clean(note.film)
		if stop then
			stop("next")
		end
		if not film or me:GetAttribute("InCinematic") then -- the film into the run is still on
			over()
			return
		end
		local ok, problem = pcall(play, film, over)
		if not ok then
			warn("[ReelController] could not start:", problem)
			if stop then
				(stop :: any)("error")
			else
				me:SetAttribute("InCinematic", nil)
				over()
			end
		end
	end)
end

return ReelController
