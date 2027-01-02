--!strict
-- Where pictures and sounds come from. Everything that is uploaded has its Roblox number in Published, which scripts/publish writes.
-- What has no number yet is a local copy that only shows in Studio on the computer that staged it.
-- Sounds share a few long files, because Roblox limits how many can be uploaded in a month. So a sound is a stretch of one of them.
local Published = require(script.Parent.Published)

local Art = {}
local RUN = "doubleg_run"

local function key(file: string, folder: string?): string
	return if folder and folder ~= RUN then `{folder}/{file}` else file
end

-- file: the name with its ending, such as FxStar.png. folder: only for the lobby.
function Art.of(file: string, folder: string?): string
	local id = Published.Pictures[key(file, folder)]
	return if id then `rbxassetid://{id}` else `rbxasset://textures/{folder or RUN}/{file}`
end

-- Is this picture there to be shown? In a live game only what is uploaded, in Studio everything.
function Art.known(file: string, folder: string?): boolean
	return game:GetService("RunService"):IsStudio() or Published.Pictures[key(file, folder)] ~= nil
end

-- The newer picture as soon as it is uploaded, and until then the older one in a live game.
function Art.either(new: string, old: string): string
	return Art.of(if Art.known(new) then new else old)
end

-- What is heard for as long as the sound itself has not been uploaded, so that nothing ever happens in silence.
local UNTIL = {
	TrollAsk = "ThingMumble", TurtleStep = "doubleg_bossdesk/PadStep", MirrorTurn = "LeverPull",
	WormDig = "SurpriseRumble", WormBurst = "KaijuRoar", WormDive = "SurpriseCrash", WormSpit = "SnakeGulp",
	CyclopsGrunt = "YetiRoar", CyclopsPick = "ElephantLean", CyclopsThrow = "KaijuTail", CyclopsBlind = "TrollAsk", BoulderLand = "SurpriseCrash",
	JellyHum = "BabySnore", JellyLift = "KaijuTail", JellyCharge = "SurpriseRumble", JellyShock = "RobotZap", JellyOut = "SnakeGulp", JellyHoist = "CeilingCreak", JellyDown = "KaijuTail",
	WhaleSuck = "TornadoLift", WhaleSlurp = "SnakeGulp", WhaleCrumb = "StoneFall", WhaleSpout = "SurpriseCrash", WhaleAhh = "YetiRoar", WhaleAchoo = "CannonFire", WhaleSong = "ElephantTrumpet", WhaleHic = "SlimeBlorp", WhaleMill = "PencilTick1", WhaleSpit = "TornadoFling", WhalePop = "NinjaSmoke", WhaleBubble = "OrbPop",
	PeakStep = "KaijuStep", PeakRumble = "SurpriseRumble", PeakHeave = "ProblemYawn", PeakSpew = "ProblemMeteor", PeakBurp = "SnakeGulp", PeakSplat = "SlimeSplat", PeakDizzy = "TrollAsk", PeakSnore = "BabySnore", PeakHic = "SlimeBlorp", PeakFall = "StoneFall", PeakSteam = "ProblemLava",
	LongRun = "CrabScuttle", LongPuff = "BabySnore", LongTap = "doubleg_bossdesk/PadStep", LongLace = "PageFlip1", LongTrip = "SmashWood", LongGiggle = "TrollAsk", LongWiggle = "CeilingCreak", LongStop = "CarBump", LongShoes = "LootThud",
	HydraPeck = "KaijuBite", HydraShuffle = "ElephantLean", HydraMutter = "TrollAsk", HydraQuarrel = "YetiRoar", HydraSulk = "BabySnore", HydraTear = "SmashWood", HydraBonk = "GateBonk", HydraRip = "SmashWood", HydraPop = "OrbPop",
	PlantGrow = "CeilingCreak", PlantWhip = "KaijuTail", PlantSnap = "KaijuBite", PlantSqueeze = "SmashWood", PlantShut = "doubleg_bossdesk/PadStep", PlantYawn = "BabySnore", PlantSpit = "SnakeGulp",
	ColossusWake = "CeilingCreak", ColossusStep = "KaijuStep", ColossusRock = "SurpriseRumble", ColossusHum = "BabySnore", ColossusScratch = "ElephantLean",
	HouseShutter = "doubleg_bossdesk/PadStep", HouseRise = "CeilingCreak", HouseStep = "ElephantLean", HouseSit = "SmashWood", HouseKnock = "DoorKnock", HouseSnore = "BabySnore", HouseThrow = "KaijuTail",
	GlSquirt = "SlimeSquish", GlFly = "PassageWhoosh", GlSplat = "SlimeSplat", GlCreep = "SlimeBlorp", GlStep = "SlimeSquish", GlStretch = "SlimeBlorp", GlSnap = "SlimeSplat", GlDry = "SlimeBlorp",
	PenOpen = "PageFlip1", PenCross = "ErrorRip", PenWord = "ContractStamp", PenStamp = "ContractStamp", CheerPop = "RewardPop1", CheerFirework = "ClownPop",
	PsThrow = "PageFlip1", PsFold = "ScrollPaper1", PsWrap = "PassageWhoosh", PsFlock = "BatsSwarm", PsDrop = "PageFlip3",
	DfThud = "LootThud", DfClick = "SwitchOn", DfGust = "ProblemGust", DfBlow = "ProblemGust", DfStop = "SwitchOff", DfCrash = "ErrorRip",
	ShipWarn = "TideHorn", ShipGlasses = "SurpriseChime", ShipLean = "CeilingCreak", ShipSafeRoll = "StatueScrape", ShipSafeStop = "SurpriseCrash", ShipSafeOpen = "ChestLoot", ShipHorn = "AirHorn", ShipDome = "DetectorBeep", ShipPorthole = "FlaskSmash", ShipSpray = "ProblemSplash",
	ShipWheel = "LeverPull", ShipChandelier = "PassageWhoosh", ShipPump = "WadeStep", ShipDry = "ToiletFlush", ShipEncore = "WinnerFanfare", ShipBand = "Museum", ShipGuest = "LockerDoor", ClosingCruise = "AirHorn", RoomCruise = "RoomStation",
	RideLever = "LeverPull", RideStart = "SurpriseChime", RideStop = "SwitchOff", RideOutOfOrder = "SmashCans", RideMusic = "Circus", CoasterLift = "CrabScuttle", CoasterRush = "PassageWhoosh", CoasterBrake = "CeilingCreak", CoasterFlash = "SwitchOn", CoasterCheer = "WinnerFanfare",
	WheelCreak = "CeilingCreak", BumperHit = "CarBump", BumperHum = "CarPass", FlumeSplash = "ProblemSplash", FlumeRun = "TideRush", CupSpin = "PassageWhoosh", GhostHello = "TrollAsk", GhostFold = "PageFlip1", GhostGift = "ChestLoot",
	QueueTear = "ErrorRip", QueueSigh = "BabySnore", BearSorry = "ThingMumble", StallThrow = "PassageWhoosh", StallTins = "SmashCans", StallMiss = "LootThud", StallWin = "WinnerFanfare", BellRing = "GateBonk", BalloonUp = "ClownPop", ParkVoice = "SurpriseChime", ClosingThemePark = "ClosingCircus", RoomThemePark = "RoomCircus",
	SwFlick = "PageFlip2", SwInk = "SlimeSquish", SwTear = "ErrorRip", SwPop = "NinjaSmoke", SwClick = "TypeBack",
	BoSlap = "SlimeSquish", BoFill = "PassageWhoosh", BoCreak = "HouseTear", BoBang = "ClownPop", BoRasp = "SlimeBlorp", BoFlop = "SlimeSplat", BoTalk = "SlimeSquish",
	LoDraw = "MirrorTurn", LoSwing = "FilmTear", LoClick = "SwitchOn", LoSlide = "HouseTear", LoCrash = "LootThud",
	SdClick = "SwitchOn", SdUnroll = "PassageWhoosh", SdHit = "LootThud", SdRide = "SlimeSquish", SdSlip = "BoneThrow", SdLeak = "ProblemGust", SdWind = "ScrollPaper1", SdShut = "LockerDoor", SdBurp = "SnakeGulp",
	LbTick = "PencilTick1", LbWind = "ScrollPaper1", LbGong = "GateBonk", LbFreeze = "MirrorTurn", LbHum = "BabySnore", LbCrack = "FlaskSmash", LbBurst = "FilmTear", LbMunch = "SlimeSquish",
	SpIn = "PassageWhoosh", SpHit = "GateBonk", SpSlabs = "HouseTear", SpSign = "StSlam", SpSink = "CeilingCreak", SpThud = "LootThud",
	SkRoll = "ScrollPaper1", SkPull = "PassageWhoosh", SkHit = "GateBonk", SkTunnel = "TornadoFling", SkPlough = "HouseTear", SkSky = "MirrorTurn",
	GuDing = "SurpriseChime", GuBump = "GateBonk", GuBurst = "TornadoFling", GuStop = "StSlam", GuMusic = "SurpriseChime", GuDown = "StatueScrape", GuTile = "LootThud",
	NsSlap = "BoSlap", NsUnroll = "StatueScrape", NsWrite = "StPeel", NsStill = "StTick", NsStaple = "StSlam", NsStrain = "StCreak", NsRip = "StSnap", NsTing = "OfferChime",
	MgPop = "ClownPop", MgHum = "MirrorTurn", MgPull = "TornadoFling", MgClank = "SmashCans", MgDrop = "SmashCans", MgOff = "SwitchOn", MgTing = "OfferChime", MgDrag = "StatueScrape",
	CzKeys = "SwClick", CzTrail = "PageFlip1", CzSnap = "PassageWhoosh", CzIn = "ScrollPaper1", CzMint = "OfferChime", CzCrumple = "PageFlip3",
	NoSlap = "SlimeSquish", NoPeel = "PageFlip3", NoFold = "ScrollPaper1", NoRip = "ErrorRip", NoLand = "LootThud", NoFall = "PageFlip2",
	EsGulp = "SnakeGulp", EsGo = "TornadoFling", EsSteam = "FuseHiss", EsStep = "SlimeSquish", EsDry = "PageFlip2", EsYawn = "ProblemYawn", EsPop = "OrbPop",
	FdlCrumple = "ScrollPaper1", FdlStep = "StSlam", FdlSuck = "TornadoFling", FdlBeam = "SmashWall", FdlRoar = "ProblemLava", FdlAsh = "NinjaSmoke", FdlLate = "ContractStamp",
	ClStop = "MirrorTurn", ClRoll = "ScrollPaper1", ClSign = "PencilTick1", ClSeal = "ContractStamp", ClWings = "TornadoFling", ClFlap = "PageFlip2", ClLand = "LootThud", ClEnd = "NinjaSmoke", ClBreak = "OrbPop",
	NtWrite = "PencilTick1", NtFlip = "PageFlip1", NtStamp = "StSlam", NtTick = "StTick", NtHush = "MirrorTurn", NtBox = "LootThud", NtDoor = "StSlam", NtOpen = "TornadoFling", NtWave = "NinjaSmoke", NtMug = "TypeBack", NtShut = "LockerDoor",
	AwOpen = "MirrorTurn", AwSuck = "TornadoFling", AwHit = "OrbPop", AwRipple = "WadeStep", AwBack = "NinjaSmoke", AwSpit = "OrbPop",
	CiCharge = "TornadoFling", CiTouch = "GateBonk", CiRoll = "ProblemLava", CiWall = "SmashWall", CiGone = "OrbPop", CiShut = "MirrorTurn",
	PrLetter = "PageFlip3", PrGrow = "GlStretch", PrBoom = "ColossusStep", PrStep = "DinosaurStep2", PrButton = "ClownPop", PrShrink = "PassageWhoosh", PrTie = "LootThud",
	HhCap = "TypeBack", HhDash = "NinjaSmoke", HhClick = "SwClick", HhBurst = "TornadoFling", HhRain = "SlimeSplat",
	FdHand = "CallBell", FdPipe = "StatueScrape", FdDrop = "StTick", FdBell = "RaceBell", FdRain = "TideRush", FdUmbrella = "ClownPop", FdSlip = "SlimeSplat", FdSteam = "FuseHiss", FdLast = "GateBonk",
	SfToss = "NinjaSmoke", SfStop = "StTick", SfSlam = "StSlam", SfShake = "GateBonk", SfLamp = "SwitchOn", SfOpen = "TornadoFling", SfBlink = "StTick", SfShut = "StSlam", SfLock = "LeverPull", SfTing = "OfferChime", SfFall = "StatueScrape", SfGo = "PassageWhoosh", SfOut = "NinjaSmoke",
	DoClink = "TypeBack", DoBuild = "LeverPull", DoOpen = "TornadoFling", DoGo = "PassageWhoosh", DoOut = "NinjaSmoke", DoSlow = "CeilingCreak", DoFold = "StatueScrape", DoSpit = "OrbPop", DoShoe = "LootThud",
	-- The habits of loot and Overtime, pack 18.
	LtHop = "RabbitSqueak", LtTrolley = "SkeletonRattle", LtTin = "SmashCans", LtPine = "SnowRoll", LtCurl = "SnowRoll", LtWinch = "WrenchTurn", LtChute = "NetThrow", LtTill = "CoinJingle", LtApplause = "WinnerFanfare", LtLava = "WhaleBubble", LtCamel = "WhaleSpit",
	LtHug = "RabbitSqueak", LtSign = "ProblemSplash", LtGongHouse = "LbGong", LtGongShip = "LbGong", LtPeacock = "ElephantTrumpet", LtCanary = "RabbitSqueak", LtTape = "NetThrow", LtChalk = "NinjaSmoke", LtOrgan = "WinnerFanfare", OtSurge = "FireLight", OtSnuff = "OtRip",
} :: { [string]: string }

-- Gives a player its sound, by name without an ending. Sounds that come with Roblox are named by their whole address.
function Art.hear(player: AudioPlayer, name: string, folder: string?)
	if string.find(name, "://", 1, true) then
		player.Asset = name
		return
	end
	local at = Published.Sounds[key(name, folder)] or Published.Sounds[UNTIL[name] or ""]
	if at then
		player.Asset = `rbxassetid://{at[1]}`
		player.PlaybackRegion = NumberRange.new(at[2], at[3])
		player.LoopRegion = player.PlaybackRegion
	else
		player.Asset = `rbxasset://textures/{folder or RUN}/{name}.mp3`
	end
end

return Art
