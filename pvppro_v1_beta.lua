
-- ARI Hub v1.5 Beta | Full Banana + Maru + Sea Event + Raid/Fruit + Mastery + Race V1-V4 + Teleport/Shop + Pink UI
return (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Lighting = game:GetService("Lighting")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TeleportService = game:GetService("TeleportService")
	local HttpService = game:GetService("HttpService")
	local VirtualInputManager = game:GetService("VirtualInputManager")
	local VirtualUser = game:GetService("VirtualUser")

	for _, key in ipairs({
		"AriHubV15BetaCleanup",
		"AriHubV14BetaCleanup",
		"AriHubV13BetaCleanup",
		"AriHubV12BetaCleanup",
		"AriHubV11BetaCleanup",
		"AnokaV11BetaCleanup",
		"PvpproV1BetaCleanup",
	}) do
		if _G[key] then
			pcall(_G[key])
		end
	end

	local connections = {}
	local function trackConn(conn)
		if conn then
			table.insert(connections, conn)
		end
		return conn
	end

	local player = Players.LocalPlayer
	if not player then
		player = Players.PlayerAdded:Wait()
	end
	local rng = Random.new()

	local function getCamera()
		return workspace.CurrentCamera
	end

	local function getWorldPosition(inst)
		if not inst or not inst.Parent then return nil end
		if inst:IsA("BasePart") then
			return inst.Position
		elseif inst:IsA("Tool") then
			local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
			return handle and handle.Position or nil
		elseif inst:IsA("Model") then
			local ok, cf = pcall(function() return inst:GetPivot() end)
			if ok and cf then return cf.Position end
			local part = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
			return part and part.Position or nil
		end
		return nil
	end

	local HUB_TITLE = "ARI Hub v1.5 Beta · Full Pink"
	local DEFAULT_BUBBLE_POS = UDim2.fromOffset(18, 68)
	local savedBubblePos = DEFAULT_BUBBLE_POS

	local BF_MODE_ORDER = { "FARM", "SEA_EVENT", "RAID", "PVP" }
	local BF_MODE_LABELS = {
		FARM = "CÀY QUÁI",
		SEA_EVENT = "SEA & EVENT",
		RAID = "RAID & FRUIT",
		PVP = "PVP",
	}

	local FARM_TARGET_ORDER = {
		"NEAREST",
		"BOSS",
		"MOB",
		"MASTERY",
		"SEA_BEAST",
		"TERRORSHARK",
		"LEVIATHAN",
		"KITSUNE_MIRAGE",
		"SHIP_RAID",
		"PIRATE_RAID",
		"FRUIT_RAID",
	}
	local FARM_TARGET_LABELS = {
		NEAREST = "GẦN NHẤT",
		BOSS = "CHỈ BOSS",
		MOB = "QUÁI THƯỜNG",
		MASTERY = "CÀY MASTERY",
		SEA_BEAST = "SEA BEAST",
		TERRORSHARK = "TERRORSHARK",
		LEVIATHAN = "LEVIATHAN",
		KITSUNE_MIRAGE = "KITSUNE / MIRAGE",
		SHIP_RAID = "TÀU ĐỘT KÍCH",
		PIRATE_RAID = "ĐỘT KÍCH CƯỚP BIỂN",
		FRUIT_RAID = "TRÁI & SỰ KIỆN",
	}

	local FARM_POS_ORDER = { "ABOVE", "BACK" }
	local FARM_POS_LABELS = {
		ABOVE = "TRÊN ĐẦU",
		BACK = "PHÍA SAU",
	}

	local WEAPON_TYPE_ORDER = { "MELEE", "SWORD", "FRUIT", "GUN" }
	local WEAPON_TYPE_LABELS = {
		MELEE = "CẬN CHIẾN",
		SWORD = "KIẾM",
		FRUIT = "TRÁI ÁC QUỶ",
		GUN = "SÚNG",
	}

	local RAID_CHIP_ORDER = {
		"Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough"
	}

	local MASTERY_HP_PRESETS = { 20, 30, 40, 55 }

	local RACE_TARGET_ORDER = { "HUMAN", "RABBIT", "SHARK", "ANGEL", "GHOUL", "CYBORG", "DRACO" }
	local RACE_TARGET_LABELS = {
		HUMAN = "HUMAN (NGƯỜI)",
		RABBIT = "RABBIT / MINK",
		SHARK = "SHARK / FISHMAN",
		ANGEL = "ANGEL / SKYPIEAN",
		GHOUL = "GHOUL",
		CYBORG = "CYBORG",
		DRACO = "DRACO",
	}

	local RACE_STAGE_ORDER = { "V1_TO_V2", "V2_TO_V3", "MIRAGE_LEVER", "V3_TO_V4_TRIAL", "FULL_V4_GEAR" }
	local RACE_STAGE_LABELS = {
		V1_TO_V2 = "NÂNG V1 -> V2",
		V2_TO_V3 = "NÂNG V2 -> V3",
		MIRAGE_LEVER = "TÌM MIRAGE / GẠT CẦN",
		V3_TO_V4_TRIAL = "TRIAL V3 -> V4",
		FULL_V4_GEAR = "CÀY GEAR V4",
	}

	local STAT_BUILD_ORDER = { "MELEE_DEF", "SWORD_DEF", "FRUIT_DEF", "GUN_DEF", "HYBRID_3" }
	local STAT_BUILD_LABELS = {
		MELEE_DEF = "MELEE + DEF",
		SWORD_DEF = "SWORD + DEF",
		FRUIT_DEF = "FRUIT + DEF",
		GUN_DEF = "GUN + DEF",
		HYBRID_3 = "MELEE + DEF + MAIN",
	}

	local TELEPORT_LOCATIONS = {
		{ name = "Sea 1 · Starter Island", pos = Vector3.new(1055, 16, 1425) },
		{ name = "Sea 1 · Jungle", pos = Vector3.new(-1612, 37, 149) },
		{ name = "Sea 1 · Marine Fortress", pos = Vector3.new(-4855, 21, 4260) },
		{ name = "Sea 1 · Skylands Upper", pos = Vector3.new(-7894, 5547, -380) },
		{ name = "Sea 2 · Kingdom of Rose", pos = Vector3.new(-387, 73, 298) },
		{ name = "Sea 2 · Green Zone", pos = Vector3.new(-2448, 73, -3210) },
		{ name = "Sea 2 · Hot and Cold (Raid)", pos = Vector3.new(-6020, 16, -5090) },
		{ name = "Sea 2 · Cursed Ship", pos = Vector3.new(923, 126, 32852) },
		{ name = "Sea 3 · Port Town", pos = Vector3.new(-290, 44, 5368) },
		{ name = "Sea 3 · Castle on the Sea", pos = Vector3.new(-5075, 315, -3150) },
		{ name = "Sea 3 · Mansion (Turtle)", pos = Vector3.new(-12550, 337, -7470) },
		{ name = "Sea 3 · Sea of Treats (Katakuri)", pos = Vector3.new(-2080, 38, -12120) },
		{ name = "Sea 3 · Tiki Outpost", pos = Vector3.new(-16220, 10, 440) },
		{ name = "Sea 3 · Temple of Time (V4)", pos = Vector3.new(28286, 14896, 105) },
	}

	local SHOP_ITEMS = {
		{ label = "Mua Black Leg", args = { "BuyBlackLeg" } },
		{ label = "Mua Electro", args = { "BuyElectro" } },
		{ label = "Mua Fishman Karate", args = { "BuyFishmanKarate" } },
		{ label = "Mua Dragon Claw", args = { "BlackbeardReward", "DragonClaw", "2" } },
		{ label = "Mua Superhuman", args = { "BuySuperhuman" } },
		{ label = "Mua Death Step", args = { "BuyDeathStep" } },
		{ label = "Mua Sharkman Karate", args = { "BuySharkmanKarate" } },
		{ label = "Mua Electric Claw", args = { "BuyElectricClaw" } },
		{ label = "Mua Dragon Talon", args = { "BuyDragonTalon" } },
		{ label = "Mua Godhuman", args = { "BuyGodhuman" } },
		{ label = "Mua Sanguine Art", args = { "BuySanguineArt" } },
		{ label = "Đổi Tộc (Reroll Race · F)", args = { "BlackbeardReward", "Reroll", "2" } },
		{ label = "Reset Điểm Stats (F)", args = { "BlackbeardReward", "Refund", "2" } },
	}

	local FARM_RADIUS_PRESETS = { 250, 400, 650, 1000, 1600 }
	local SAFE_FARM_DIST_PRESETS = { 6, 9, 13, 18 }
	local BRING_RADIUS_PRESETS = { 30, 45, 70, 105 }

	local PRESET_ORDER = { "CLOSE", "MID", "FAR" }
	local PRESET_LABELS = {
		CLOSE = "GẦN",
		MID = "VỪA",
		FAR = "XA",
	}
	local PRESETS = {
		CLOSE = {
			FOVRadius = 260, MaxAimDistance = 135, ProjectileSpeed = 280,
			MaxLeadClamp = 0.22, BaseTurnSpeed = 28, AimOffsetStuds = 0.20,
			EquipDelay = 0.05, StepDelay = 0.085,
		},
		MID = {
			FOVRadius = 220, MaxAimDistance = 240, ProjectileSpeed = 215,
			MaxLeadClamp = 0.36, BaseTurnSpeed = 23, AimOffsetStuds = 0.28,
			EquipDelay = 0.07, StepDelay = 0.12,
		},
		FAR = {
			FOVRadius = 175, MaxAimDistance = 360, ProjectileSpeed = 165,
			MaxLeadClamp = 0.48, BaseTurnSpeed = 19, AimOffsetStuds = 0.36,
			EquipDelay = 0.09, StepDelay = 0.16,
		},
	}

	local ENEMY_FOLDER_CANDIDATES = { "Enemies", "NPCs", "Mobs", "Monsters", "Bots", "SeaBeasts" }
	local AIM_PRIORITY_ORDER = { "BALANCED", "FOV", "DISTANCE" }
	local AIM_PRIORITY_LABELS = {
		BALANCED = "CÂN BẰNG",
		FOV = "TÂM FOV",
		DISTANCE = "KHOẢNG CÁCH",
	}
	local AIM_PART_ORDER = { "ROOT", "HEAD", "TORSO" }
	local AIM_PART_LABELS = {
		ROOT = "THÂN GIỮA",
		HEAD = "ĐẦU",
		TORSO = "NGỰC",
	}
	local AIM_SMOOTH_ORDER = { "SMOOTH", "FAST", "SNAP" }
	local AIM_SMOOTH_LABELS = {
		SMOOTH = "MƯỢT",
		FAST = "NHANH",
		SNAP = "CHỤP",
	}
	local AIM_SMOOTH_MULTIPLIERS = {
		SMOOTH = 1.0,
		FAST = 1.8,
		SNAP = 5.0,
	}
	local LEAD_MODE_ORDER = { "NORMAL", "HIGH", "OFF" }
	local LEAD_MODE_LABELS = {
		NORMAL = "THƯỜNG",
		HIGH = "CAO",
		OFF = "TẮT",
	}
	local LEAD_MODE_MULTIPLIERS = {
		NORMAL = 1.0,
		HIGH = 1.35,
		OFF = 0.0,
	}
	local AIM_OFFSET_ORDER = { "NORMAL", "LOW", "OFF" }
	local AIM_OFFSET_LABELS = {
		NORMAL = "THƯỜNG",
		LOW = "THẤP",
		OFF = "TẮT",
	}
	local AIM_OFFSET_MULTIPLIERS = {
		NORMAL = 1.0,
		LOW = 0.45,
		OFF = 0.0,
	}
	local ESP_RANGE_PRESETS = { 300, 550, 900, 1500, 2500 }
	local ESP_COLOR_ORDER = { "SAKURA", "HOT_PINK", "ROSE", "ORCHID" }
	local ESP_COLOR_LABELS = {
		SAKURA = "HỒNG PHẤN",
		HOT_PINK = "HỒNG SEN",
		ROSE = "HỒNG ĐẬM",
		ORCHID = "HỒNG TÍM",
	}
	local ESP_COLOR_PALETTES = {
		SAKURA = {
			Normal = Color3.fromRGB(244, 114, 182),
			Locked = Color3.fromRGB(255, 182, 217),
			Text = Color3.fromRGB(255, 242, 248),
		},
		HOT_PINK = {
			Normal = Color3.fromRGB(236, 72, 153),
			Locked = Color3.fromRGB(255, 128, 196),
			Text = Color3.fromRGB(255, 240, 248),
		},
		ROSE = {
			Normal = Color3.fromRGB(219, 39, 119),
			Locked = Color3.fromRGB(251, 113, 133),
			Text = Color3.fromRGB(255, 241, 245),
		},
		ORCHID = {
			Normal = Color3.fromRGB(217, 70, 239),
			Locked = Color3.fromRGB(240, 171, 252),
			Text = Color3.fromRGB(253, 244, 255),
		},
	}

	local FOV_COLOR_ORDER = { "HOT_PINK", "SAKURA", "ROSE", "ORCHID" }
	local FOV_COLOR_LABELS = ESP_COLOR_LABELS
	local FOV_COLOR_PALETTES = {
		HOT_PINK = { Stroke = Color3.fromRGB(244, 114, 182) },
		SAKURA = { Stroke = Color3.fromRGB(255, 182, 217) },
		ROSE = { Stroke = Color3.fromRGB(251, 113, 133) },
		ORCHID = { Stroke = Color3.fromRGB(232, 121, 249) },
	}

	local TRACER_COLOR_ORDER = { "HOT_PINK", "SAKURA", "ROSE", "ORCHID" }
	local TRACER_COLOR_LABELS = ESP_COLOR_LABELS
	local TRACER_COLOR_PALETTES = {
		HOT_PINK = { Line = Color3.fromRGB(244, 114, 182) },
		SAKURA = { Line = Color3.fromRGB(255, 182, 217) },
		ROSE = { Line = Color3.fromRGB(251, 113, 133) },
		ORCHID = { Line = Color3.fromRGB(232, 121, 249) },
	}

	local BF_QUEST_TIERS = {
		{ minLv = 1,    questName = "BanditQuest1",      questNum = 1, mob = "Bandit" },
		{ minLv = 10,   questName = "JungleQuest",       questNum = 1, mob = "Monkey" },
		{ minLv = 30,   questName = "BuggyQuest1",       questNum = 1, mob = "Pirate" },
		{ minLv = 60,   questName = "DesertQuest",       questNum = 1, mob = "Desert Bandit" },
		{ minLv = 90,   questName = "SnowQuest",         questNum = 1, mob = "Snow Bandit" },
		{ minLv = 120,  questName = "MarineQuest2",      questNum = 1, mob = "Chief Petty Officer" },
		{ minLv = 150,  questName = "SkyQuest",          questNum = 1, mob = "Sky Bandit" },
		{ minLv = 190,  questName = "PrisonerQuest",     questNum = 1, mob = "Prisoner" },
		{ minLv = 250,  questName = "ColosseumQuest",    questNum = 1, mob = "Gladiator" },
		{ minLv = 300,  questName = "MagmaQuest",        questNum = 1, mob = "Military Soldier" },
		{ minLv = 375,  questName = "FishmanQuest",      questNum = 1, mob = "Fishman Warrior" },
		{ minLv = 450,  questName = "SkyExp1Quest",      questNum = 1, mob = "God's Guard" },
		{ minLv = 625,  questName = "FountainQuest",     questNum = 1, mob = "Galley Pirate" },
		{ minLv = 700,  questName = "Area1Quest",        questNum = 1, mob = "Raider" },
		{ minLv = 775,  questName = "Area2Quest",        questNum = 1, mob = "Mercenary" },
		{ minLv = 875,  questName = "MarineQuest3",      questNum = 1, mob = "Marine Lieutenant" },
		{ minLv = 950,  questName = "ZombieQuest",       questNum = 1, mob = "Zombie" },
		{ minLv = 1050, questName = "SnowMountainQuest", questNum = 1, mob = "Snow Trooper" },
		{ minLv = 1150, questName = "IceSideQuest",      questNum = 1, mob = "Lab Subordinate" },
		{ minLv = 1250, questName = "ShipQuest1",        questNum = 1, mob = "Ship Engineer" },
		{ minLv = 1425, questName = "ForgottenQuest",    questNum = 1, mob = "Forgotten Island" },
		{ minLv = 1500, questName = "PiratePortQuest",   questNum = 1, mob = "Pirate Millionaire" },
		{ minLv = 1575, questName = "AmazonQuest",       questNum = 1, mob = "Dragon Crew Warrior" },
		{ minLv = 1775, questName = "TikiQuest1",        questNum = 1, mob = "Reef Bandit" },
		{ minLv = 2000, questName = "TikiQuest2",        questNum = 1, mob = "Isle Outlaw" },
		{ minLv = 2200, questName = "TikiQuest3",        questNum = 1, mob = "Sun-kissed Warrior" },
	}

	local DEFAULT_TOGGLES = {
		BfMode = "FARM",
		FarmTargetMode = "NEAREST",
		FarmPosMode = "ABOVE",
		WeaponTypeMode = "MELEE",
		MasteryWeaponMode = "FRUIT",
		MasteryHpPercent = 30,
		RaidChipMode = "Flame",
		RaceTargetMode = "HUMAN",
		RaceStageMode = "V1_TO_V2",
		StatBuildMode = "MELEE_DEF",
		SelectedTeleportIdx = 1,
		SelectedShopIdx = 1,
		FarmRadius = 400,
		AutoFarmStart = false,
		AutoMasteryEnabled = false,
		AutoSeaEventFarm = false,
		AutoKitsuneMirageCollect = false,
		AutoFruitRaidEvent = false,
		AutoBuyRaidChip = false,
		AutoStartRaid = false,
		AutoNextRaidIsland = false,
		AutoAwakenFruit = false,
		AutoRandomFruit = false,
		AutoStoreFruit = false,
		AutoHopFruit = false,
		AutoSecondThirdSea = false,
		AutoRaceUpgrade = false,
		AutoPullMirageLever = false,
		AutoTrialV4 = false,
		AutoAwakenV4Skill = true,
		AutoStatsEnabled = false,
		AutoEquipWeapon = true,
		AutoFastAttack = true,
		AntiAfkEnabled = true,
		WhiteScreenEnabled = false,
		IgnoreKatakuri = false,
		AutoQuestKatakuriBone = false,
		AutoQuestEnabled = false,
		BringMobEnabled = true,
		BringMobRadius = 45,
		AutoHakiEnabled = true,
		AutoKenEnabled = false,
		AutoRaceSkillEnabled = false,
		AutoSkillZ = true,
		AutoSkillX = true,
		AutoSkillC = true,
		AutoSkillV = false,
		AutoSkillSpamEnabled = false,
		AutoCollectLootEnabled = true,
		AutoPvpOnAttackEnabled = false,
		SafeFarmEnabled = true,
		SafeFarmBackOffset = 7,
		ShowFOVCircle = true,
		FOVColorMode = "HOT_PINK",
		ShowTracerLine = true,
		TracerColorMode = "HOT_PINK",
		AimEnabled = false,
		DisableAimInSafeZone = true,
		AimPriorityMode = "BALANCED",
		AimPartMode = "ROOT",
		AimSmoothMode = "SMOOTH",
		LeadMode = "NORMAL",
		AimOffsetMode = "NORMAL",
		AimPlayers = true,
		AimNPCs = true,
		AutoEnableAimOnCombo = true,
		FullSkillAimAllTools = true,
		AutoFireEnabled = true,
		AutoSwitchOnKill = true,
		LockCamera = true,
		LockCharacterFacing = true,
		VerticalCharacterAim = true,
		CheckLineOfSight = false,
		IgnoreTeamMates = true,
		CycleToolsInCombo = true,
		ReturnToFirstTool = true,
		ESPEnabled = true,
		ShowESPText = true,
		ShowHighlight = true,
		IncludePlayers = true,
		IncludeNPCs = true,
		IncludeLootESP = true,
		IncludeIslandESP = true,
		EnemiesFolderName = "Enemies",
		MaxESPDistance = 550,
		ESPColorMode = "HOT_PINK",
		AutoEvadeEnabled = true,
		AntiPhysicsEnabled = true,
		WalkOnWaterEnabled = true,
		FastSpeedEnabled = false,
		HighJumpEnabled = false,
		FpsBoostEnabled = false,
	}

	local CFG = {
		StartExpanded = true, BfMode = "FARM", FarmTargetMode = "NEAREST", FarmPosMode = "ABOVE",
		WeaponTypeMode = "MELEE", MasteryWeaponMode = "FRUIT", MasteryHpPercent = 30,
		RaidChipMode = "Flame",
		RaceTargetMode = "HUMAN", RaceStageMode = "V1_TO_V2", StatBuildMode = "MELEE_DEF",
		SelectedTeleportIdx = 1, SelectedShopIdx = 1,
		ActivePreset = "CLOSE", FarmRadius = 400, FarmMoveSpeed = 140,
		AutoFarmStart = false, AutoMasteryEnabled = false,
		AutoSeaEventFarm = false, AutoKitsuneMirageCollect = false,
		AutoFruitRaidEvent = false,
		AutoBuyRaidChip = false, AutoStartRaid = false, AutoNextRaidIsland = false, AutoAwakenFruit = false,
		AutoRandomFruit = false, AutoStoreFruit = false, AutoHopFruit = false,
		AutoSecondThirdSea = false,
		AutoRaceUpgrade = false, AutoPullMirageLever = false, AutoTrialV4 = false,
		AutoAwakenV4Skill = true, AutoStatsEnabled = false,
		AutoEquipWeapon = true, AutoFastAttack = true, AntiAfkEnabled = true,
		WhiteScreenEnabled = false,
		IgnoreKatakuri = false, AutoQuestKatakuriBone = false,
		AutoQuestEnabled = false, LastQuestClock = 0, QuestInterval = 1.5,
		LastEquipClock = 0, EquipInterval = 0.75,
		LastStatsClock = 0, StatsInterval = 1.1,
		LastRaceClockStep = 0, RaceStepInterval = 2.0,
		LastRaidClock = 0, RaidInterval = 2.2,
		LastFruitClock = 0, FruitInterval = 2.5,
		LastSeaProgressClock = 0, SeaProgressInterval = 3.5,
		BringMobEnabled = true, BringMobRadius = 45, LastBringClock = 0, BringInterval = 0.25,
		AutoHakiEnabled = true, LastHakiClock = 0, HakiInterval = 3.0,
		AutoKenEnabled = false, LastKenClock = 0, KenInterval = 6.0,
		AutoRaceSkillEnabled = false, LastRaceClock = 0, RaceInterval = 8.0,
		AutoSkillZ = true, AutoSkillX = true, AutoSkillC = true, AutoSkillV = false,
		AutoSkillSpamEnabled = false, LastSkillClock = 0, SkillInterval = 0.55,
		AutoCollectLootEnabled = true, LastLootClock = 0, LootInterval = 0.55,
		AutoPvpOnAttackEnabled = false, AutoPvpDetectRange = 85, AutoPvpHpDropThreshold = 8, AutoPvpCooldown = 1.5,
		SafeFarmEnabled = true, SafeFarmBackOffset = 7, SafeFarmSideOffset = 3, SafeFarmMaxEngageDist = 1200,
		ShowFOVCircle = true, FOVColorMode = "HOT_PINK", ShowTracerLine = true, TracerColorMode = "HOT_PINK",
		FOVRadius = 260, MinFOVRadius = 50, MaxFOVRadius = 600, FOVStep = 30,
		AimEnabled = false, DisableAimInSafeZone = true,
		AimPriorityMode = "BALANCED", AimPartMode = "ROOT", AimSmoothMode = "SMOOTH", LeadMode = "NORMAL", AimOffsetMode = "NORMAL",
		AimPlayers = true, AimNPCs = true, AutoEnableAimOnCombo = true, FullSkillAimAllTools = true, SkillTurnBoost = 1.35,
		AutoFireEnabled = true, AutoFireInterval = 0.10, AutoSwitchOnKill = true, MaxAimDistance = 135,
		ProjectileSpeed = 280, MaxLeadClamp = 0.22, BaseTurnSpeed = 28, BurstTurnSpeed = 35,
		AimOffsetStuds = 0.20, BurstAimOffset = 0.10,
		LockCamera = true, LockCharacterFacing = true, VerticalCharacterAim = true,
		CheckLineOfSight = false, IgnoreTeamMates = true,
		CycleToolsInCombo = true, MaxToolsInCycle = 6, EquipDelay = 0.05, StepDelay = 0.085,
		HoldCheckInterval = 0.01, ReturnToFirstTool = true,
		ESPEnabled = true, ShowESPText = true, ShowHighlight = true,
		MaxESPDistance = 550, ESPColorMode = "HOT_PINK", ESPUpdateInterval = 0.12,
		IncludePlayers = true, IncludeNPCs = true, IncludeLootESP = true, IncludeIslandESP = true, EnemiesFolderName = "Enemies",
		AutoEvadeEnabled = true, HpDropThreshold = 20, LowHpRatioTrigger = 0.28,
		UpwardLiftSpeed = 72, GlideForwardSpeed = 30, AscendDuration = 0.42, HoverDuration = 0.35,
		SkyEvadeCooldown = 3.2, MaxCeilingCheck = 75,
		AntiPhysicsEnabled = true, MaxHorizontalImpulseSpeed = 165, MaxVerticalImpulseSpeed = 165,
		DampenExternalForces = true, PreventRagdollStates = true,
		WalkOnWaterEnabled = true, WaterScanDepth = 18, WaterFloorThickness = 1.2, WaterFloorSizeXZ = 22,
		FastSpeedEnabled = false, NormalWalkSpeed = 16, FastWalkSpeed = 38,
		HighJumpEnabled = false, NormalJumpPower = 50, HighJumpPower = 95, NormalJumpHeight = 7.2, HighJumpHeight = 22,
		FpsBoostEnabled = false,
	}

	local isUnloaded = false
	local isExpanded = CFG.StartExpanded
	local activeTab = "FARM"
	local searchQuery = ""
	local lockedCharacter, skippedTargets = nil, {}
	local targetGraceClock, lastValidAimPos, smoothedAimPos = 0, nil, nil
	local lastSafeZoneCache, lastSafeZoneCheckClock = false, 0
	local safeZonePartsCache, lastSafeZoneScanClock = {}, 0
	local isRunningCombo, cancelCombo, isExecutingSkill = false, false, false
	local lastAutoFireClock = 0
	local espEntries, lootEspEntries, islandEspEntries, lastESPClock = {}, {}, {}, 0
	local delayedVel, aimOffset, nextOffsetClock = Vector3.zero, Vector3.zero, 0
	local lastSkyEvadeClock, isSkyEvading = 0, false
	local lastKnownHealth, lastHealthSampleClock = nil, 0
	local lastAutoPvpClock = 0
	local waterPlatform, lastWaterCheckClock = nil, 0
	local safeFarmPosObj, safeFarmSideSign, nextSafeSideClock = nil, 1, 0
	local lastSafeHorizontalVel = Vector3.zero
	local savedLightingState = nil
	local activeQuestTargetMob = nil
	local lastFastSpeedApplied = false
	local lastRaceStatusText = "Sẵn sàng"
	local lastRaidStatusText = "Chưa bật Raid"
	local serverHopBusy = false
	local visitedServerIds = {}
	local statHybridStep = 1

	local lockedTargetValue = Instance.new("ObjectValue")
	lockedTargetValue.Name = "CurrentLockedTarget"
	lockedTargetValue.Parent = player

	local lockMarkerGui, lockMarkerLabel = nil, nil

	local THEME = {
		PanelBg = Color3.fromRGB(46, 14, 34),
		RowBg = Color3.fromRGB(70, 22, 52),
		RowHoverBg = Color3.fromRGB(102, 32, 76),
		InputBg = Color3.fromRGB(58, 18, 43),
		SidebarItem = Color3.fromRGB(60, 18, 45),
		AccentPink = Color3.fromRGB(255, 105, 180),
		BrightPink = Color3.fromRGB(255, 166, 214),
		SoftPink = Color3.fromRGB(255, 198, 228),
		BorderPink = Color3.fromRGB(236, 72, 153),
		TextWhite = Color3.fromRGB(255, 245, 250),
		TextMuted = Color3.fromRGB(245, 188, 218),
	}

	local function styleLabelSharp(lbl)
		if not lbl then return end
		lbl.TextStrokeColor3 = Color3.fromRGB(28, 6, 20)
		lbl.TextStrokeTransparency = 0.32
	end

	local function formatHpCompact(hp)
		local n = math.floor(math.max(0, tonumber(hp) or 0))
		if n >= 1000000 then
			return string.format("%.1fM", n / 1000000)
		elseif n >= 1000 then
			return string.format("%.1fk", n / 1000)
		end
		return tostring(n)
	end

	local function shortNameCompact(name, maxLen)
		local s = tostring(name or "")
		local limit = maxLen or 12
		if #s <= limit then return s end
		return string.sub(s, 1, limit) .. ".."
	end

	local function isKatakuriModel(model)
		if not model then return false end
		local n = string.lower(model.Name)
		return string.find(n, "katakuri", 1, true) ~= nil or string.find(n, "dough king", 1, true) ~= nil
	end

	local function isSeaBeastModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		return string.find(n, "sea beast", 1, true) ~= nil or string.find(n, "seabeast", 1, true) ~= nil
	end

	local function isLeviathanModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		return string.find(n, "leviathan", 1, true) ~= nil or string.find(n, "frozen", 1, true) ~= nil
	end

	local function isTerrorSharkModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		return string.find(n, "terrorshark", 1, true) ~= nil or string.find(n, "shark", 1, true) ~= nil or string.find(n, "piranha", 1, true) ~= nil
	end

	local function isShipRaidModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		return string.find(n, "ship", 1, true) ~= nil or string.find(n, "boat", 1, true) ~= nil or string.find(n, "cannon", 1, true) ~= nil
	end

	local function isPirateRaidOrFruitEventModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		return string.find(n, "raid", 1, true) ~= nil
			or string.find(n, "pirate", 1, true) ~= nil
			or string.find(n, "event", 1, true) ~= nil
			or string.find(n, "fruit", 1, true) ~= nil
			or string.find(n, "ghost", 1, true) ~= nil
			or string.find(n, "skeleton", 1, true) ~= nil
			or string.find(n, "pumpkin", 1, true) ~= nil
			or string.find(n, "candy", 1, true) ~= nil
			or string.find(n, "elf", 1, true) ~= nil
			or string.find(n, "prehistoric", 1, true) ~= nil
			or string.find(n, "kitsune", 1, true) ~= nil
			or string.find(n, "mirage", 1, true) ~= nil
	end

	local function isBossModel(model)
		if not model or not model.Parent then return false end
		local n = string.lower(model.Name)
		if string.find(n, "boss", 1, true)
			or string.find(n, "admiral", 1, true)
			or string.find(n, "king", 1, true)
			or string.find(n, "queen", 1, true)
			or string.find(n, "lord", 1, true)
			or string.find(n, "rip_indra", 1, true)
			or string.find(n, "katakuri", 1, true)
			or string.find(n, "dough", 1, true)
			or string.find(n, "cake", 1, true)
			or string.find(n, "beast", 1, true)
			or string.find(n, "tyrant", 1, true)
			or string.find(n, "leviathan", 1, true)
		then
			return true
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum and hum.MaxHealth >= 50000 then
			return true
		end
		return false
	end

	local function isPointInsidePart(pos, part)
		if not part or not part.Parent or not part:IsA("BasePart") then return false end
		local ok, localPos = pcall(function() return part.CFrame:PointToObjectSpace(pos) end)
		if not ok or not localPos then return false end
		local half = part.Size * 0.5
		return math.abs(localPos.X) <= half.X
			and math.abs(localPos.Y) <= half.Y
			and math.abs(localPos.Z) <= half.Z
	end

	local function hasSafeZoneAttrOrTag(inst)
		if not inst then return false end
		local n = string.lower(inst.Name)
		if string.find(n, "safezone", 1, true)
			or string.find(n, "safe_zone", 1, true)
			or string.find(n, "safe zone", 1, true)
			or string.find(n, "no_pvp", 1, true)
			or string.find(n, "nopvp", 1, true)
			or string.find(n, "sanctuary", 1, true)
			or string.find(n, "safearea", 1, true)
			or string.find(n, "safe_area", 1, true)
		then
			return true
		end
		for _, attrName in ipairs({ "SafeZone", "IsSafeZone", "NoPvP", "Safe" }) do
			local ok, val = pcall(function() return inst:GetAttribute(attrName) end)
			if ok and val == true then return true end
		end
		return false
	end

	local function refreshSafeZonePartsCache()
		local now = os.clock()
		if (now - lastSafeZoneScanClock) < 2.0 then
			return safeZonePartsCache
		end
		lastSafeZoneScanClock = now
		table.clear(safeZonePartsCache)

		local function collectFromContainer(container)
			if not container then return end
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("BasePart") and hasSafeZoneAttrOrTag(child) then
					table.insert(safeZonePartsCache, child)
				elseif (child:IsA("Folder") or child:IsA("Model")) then
					if hasSafeZoneAttrOrTag(child) then
						for _, desc in ipairs(child:GetDescendants()) do
							if desc:IsA("BasePart") then
								table.insert(safeZonePartsCache, desc)
							end
						end
					else
						collectFromContainer(child)
					end
				end
			end
		end

		pcall(function()
			collectFromContainer(workspace)
		end)
		return safeZonePartsCache
	end

	local function isCharacterInSafeZone(char)
		if not char or not char.Parent then return false end
		if char:FindFirstChildOfClass("ForceField") ~= nil then
			return true
		end
		local plr = Players:GetPlayerFromCharacter(char)
		if plr then
			for _, attrName in ipairs({ "SafeZone", "IsSafeZone", "InSafeZone", "NoPvP" }) do
				local ok, val = pcall(function() return plr:GetAttribute(attrName) end)
				if ok and val == true then return true end
			end
			local statusVal = plr:FindFirstChild("SafeZone") or plr:FindFirstChild("InSafeZone") or plr:FindFirstChild("NoPvP")
			if statusVal and statusVal:IsA("BoolValue") and statusVal.Value == true then
				return true
			end
		end
		local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
		if not root then return false end
		local pos = root.Position
		local parts = refreshSafeZonePartsCache()
		for i = #parts, 1, -1 do
			local part = parts[i]
			if not part or not part.Parent then
				table.remove(parts, i)
			elseif isPointInsidePart(pos, part) then
				return true
			end
		end
		return false
	end

	local function isLocalInSafeZone(char, forceRefresh)
		if not CFG.DisableAimInSafeZone then return false end
		local now = os.clock()
		if not forceRefresh and (now - lastSafeZoneCheckClock) < 0.25 then
			return lastSafeZoneCache
		end
		lastSafeZoneCheckClock = now
		lastSafeZoneCache = isCharacterInSafeZone(char)
		return lastSafeZoneCache
	end

	local playerGui = player:WaitForChild("PlayerGui", 10) or player:FindFirstChildOfClass("PlayerGui")
	local hudGui = Instance.new("ScreenGui")
	hudGui.Name = "AriHubV15BetaGui"
	hudGui.ResetOnSpawn = false
	hudGui.IgnoreGuiInset = true
	hudGui.Parent = playerGui

	local whiteScreenOverlay = Instance.new("Frame")
	whiteScreenOverlay.Name = "AriWhiteScreenSaver"
	whiteScreenOverlay.Size = UDim2.fromScale(1, 1)
	whiteScreenOverlay.BackgroundColor3 = Color3.fromRGB(255, 240, 248)
	whiteScreenOverlay.BorderSizePixel = 0
	whiteScreenOverlay.Visible = false
	whiteScreenOverlay.ZIndex = 1
	whiteScreenOverlay.Parent = hudGui

	local whiteScreenInfo = Instance.new("TextLabel")
	whiteScreenInfo.Size = UDim2.new(1, -40, 0, 64)
	whiteScreenInfo.Position = UDim2.new(0, 20, 0.5, -32)
	whiteScreenInfo.BackgroundTransparency = 1
	whiteScreenInfo.TextColor3 = THEME.PanelBg
	whiteScreenInfo.Font = Enum.Font.GothamBold
	whiteScreenInfo.TextSize = 15
	whiteScreenInfo.Text = "ARI Hub v1.5 · Chế độ tiết kiệm GPU (White Screen)\nMở menu ARI để tắt bất kỳ lúc nào."
	whiteScreenInfo.Parent = whiteScreenOverlay

	local tracerLine = Instance.new("Frame")
	tracerLine.Name = "LockedTargetTracer2D"
	tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	tracerLine.BorderSizePixel = 0
	tracerLine.BackgroundColor3 = THEME.AccentPink
	tracerLine.BackgroundTransparency = 0.18
	tracerLine.Visible = false
	tracerLine.ZIndex = 2
	tracerLine.Parent = hudGui
	Instance.new("UICorner", tracerLine).CornerRadius = UDim.new(1, 0)

	local fovCircle = Instance.new("Frame")
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.BackgroundTransparency = 1
	fovCircle.Visible = false
	fovCircle.ZIndex = 2
	fovCircle.Parent = hudGui
	Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
	local fovStroke = Instance.new("UIStroke", fovCircle)
	fovStroke.Color = THEME.AccentPink
	fovStroke.Thickness = 1.8
	fovStroke.Transparency = 0.22

	local function isTeammate(otherPlayer)
		if not CFG.IgnoreTeamMates or not otherPlayer then return false end
		if player.Team and otherPlayer.Team and player.Team == otherPlayer.Team then
			return true
		end
		if player.TeamColor and otherPlayer.TeamColor and player.TeamColor == otherPlayer.TeamColor and not player.Neutral and not otherPlayer.Neutral then
			return true
		end
		return false
	end

	local function getRig()
		if isUnloaded then return nil, nil, nil end
		local char = player.Character
		if not char then return nil, nil, nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
		return char, hum, root
	end

	local function isCharacterAlive(char)
		if not char or not char.Parent then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.Health > 0
	end

	local function isPlayerTargetModel(char)
		return char ~= nil and Players:GetPlayerFromCharacter(char) ~= nil
	end

	local function getAimPart(char)
		if not isCharacterAlive(char) then return nil end
		if CFG.AimPartMode == "HEAD" then
			return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		elseif CFG.AimPartMode == "TORSO" then
			return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
		end
		return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
	end

	local function clearSafeFarmAnchor()
		if safeFarmPosObj then
			pcall(function() safeFarmPosObj:Destroy() end)
			safeFarmPosObj = nil
		end
	end

	local function clearWaterPlatform()
		if waterPlatform then
			pcall(function() waterPlatform:Destroy() end)
			waterPlatform = nil
		end
	end

	local function getPlayerLevel()
		local ok, lv = pcall(function()
			local data = player:FindFirstChild("Data")
			local levelVal = data and data:FindFirstChild("Level")
			return levelVal and tonumber(levelVal.Value)
		end)
		return (ok and lv and lv > 0) and lv or 1
	end

	local function getPlayerRaceName()
		local ok, rc = pcall(function()
			local data = player:FindFirstChild("Data")
			local raceVal = data and data:FindFirstChild("Race")
			return raceVal and tostring(raceVal.Value)
		end)
		return (ok and rc and rc ~= "") and string.upper(rc) or "UNKNOWN"
	end

	local function getCurrentQuestTier()
		local lv = getPlayerLevel()
		local chosen = BF_QUEST_TIERS[1]
		for _, t in ipairs(BF_QUEST_TIERS) do
			if lv >= t.minLv then
				chosen = t
			else
				break
			end
		end
		return chosen
	end

	local function isActiveFarmOrSeaEnabled()
		return ((CFG.AutoFarmStart or CFG.AutoMasteryEnabled) and CFG.BfMode == "FARM")
			or ((CFG.AutoSeaEventFarm or CFG.AutoFruitRaidEvent) and CFG.BfMode == "SEA_EVENT")
			or ((CFG.AutoNextRaidIsland or CFG.AutoStartRaid) and CFG.BfMode == "RAID")
	end

	local function invokeCommF(...)
		local args = { ... }
		local ok, res = pcall(function()
			local rem = ReplicatedStorage:FindFirstChild("Remotes")
			local commF = rem and rem:FindFirstChild("CommF_")
			if commF then
				return commF:InvokeServer(table.unpack(args))
			end
			return nil
		end)
		return ok and res or nil
	end

	local function teleportToCFrame(cf)
		local _, hum, root = getRig()
		if not root or not cf then return end
		pcall(function()
			hum.PlatformStand = false
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = cf
		end)
	end

	local function hopServer(preferLowPlayer)
		if isUnloaded or serverHopBusy then return end
		serverHopBusy = true
		visitedServerIds[tostring(game.JobId)] = true
		task.spawn(function()
			pcall(function()
				local placeId = game.PlaceId
				local currentJobId = tostring(game.JobId)
				local sortOrder = preferLowPlayer and "Asc" or "Desc"
				local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", placeId, sortOrder)
				local raw = game:HttpGet(url)
				local decoded = HttpService:JSONDecode(raw)
				local candidates = {}
				if decoded and decoded.data then
					for _, srv in ipairs(decoded.data) do
						local sid = tostring(srv.id or "")
						local playing = tonumber(srv.playing or 0)
						local maxP = tonumber(srv.maxPlayers or 12)
						if sid ~= "" and sid ~= currentJobId and not visitedServerIds[sid] and playing > 0 and playing < maxP then
							table.insert(candidates, sid)
						end
					end
				end
				if #candidates > 0 then
					local pick = candidates[rng:NextInteger(1, #candidates)]
					visitedServerIds[pick] = true
					TeleportService:TeleportToPlaceInstance(placeId, pick, player)
				else
					TeleportService:Teleport(placeId, player)
				end
			end)
			task.wait(4)
			serverHopBusy = false
		end)
	end

	local function applyWhiteScreen(enable)
		if whiteScreenOverlay then
			whiteScreenOverlay.Visible = enable
		end
		pcall(function()
			RunService:Set3dRenderingEnabled(not enable)
		end)
	end

	local function classifyTool(tool)
		if not tool or not tool:IsA("Tool") then return "OTHER" end
		local n = string.lower(tool.Name)
		local tt = string.lower(tostring(tool.ToolTip or ""))
		if string.find(tt, "fruit", 1, true) or string.find(n, "fruit", 1, true) or string.find(n, "nomi", 1, true) then
			return "FRUIT"
		elseif string.find(tt, "sword", 1, true) or string.find(n, "sword", 1, true) or string.find(n, "katana", 1, true) or string.find(n, "cutlass", 1, true) or string.find(n, "blade", 1, true) then
			return "SWORD"
		elseif string.find(tt, "gun", 1, true) or string.find(n, "gun", 1, true) or string.find(n, "pistol", 1, true) or string.find(n, "rifle", 1, true) or string.find(n, "bow", 1, true) then
			return "GUN"
		elseif string.find(tt, "melee", 1, true) or string.find(tt, "fighting", 1, true) or string.find(n, "combat", 1, true) or string.find(n, "claw", 1, true) or string.find(n, "step", 1, true) or string.find(n, "karate", 1, true) or string.find(n, "dragon", 1, true) or string.find(n, "sanguine", 1, true) or string.find(n, "godhuman", 1, true) then
			return "MELEE"
		end
		return "OTHER"
	end

	local function getDesiredWeaponKind()
		if CFG.AutoMasteryEnabled and lockedCharacter and isCharacterAlive(lockedCharacter) then
			local hum = lockedCharacter:FindFirstChildOfClass("Humanoid")
			if hum and hum.MaxHealth > 0 then
				local hpRatio = (hum.Health / hum.MaxHealth) * 100
				if hpRatio <= CFG.MasteryHpPercent then
					return CFG.MasteryWeaponMode
				end
			end
		end
		return CFG.WeaponTypeMode
	end

	local function updateAutoEquipWeapon(char, hum)
		if isUnloaded or not CFG.AutoEquipWeapon or not char or not hum then return end
		if not (isActiveFarmOrSeaEnabled() or CFG.AutoRaceUpgrade or isRunningCombo or isExecutingSkill) then return end
		local now = os.clock()
		if (now - CFG.LastEquipClock) < CFG.EquipInterval then return end

		local desiredKind = getDesiredWeaponKind()
		local equipped = char:FindFirstChildOfClass("Tool")
		if equipped and classifyTool(equipped) == desiredKind then
			return
		end

		local bp = player:FindFirstChildOfClass("Backpack")
		if not bp then return end

		local fallbackTool = nil
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") then
				local kind = classifyTool(item)
				if kind == desiredKind then
					CFG.LastEquipClock = now
					pcall(function() hum:EquipTool(item) end)
					return
				elseif not fallbackTool and kind ~= "OTHER" then
					fallbackTool = item
				end
			end
		end

		if not equipped and fallbackTool then
			CFG.LastEquipClock = now
			pcall(function() hum:EquipTool(fallbackTool) end)
		end
	end

	local function updateAutoStats()
		if isUnloaded or not CFG.AutoStatsEnabled then return end
		local now = os.clock()
		if (now - CFG.LastStatsClock) < CFG.StatsInterval then return end
		CFG.LastStatsClock = now

		local ok, points = pcall(function()
			local data = player:FindFirstChild("Data")
			local pts = data and data:FindFirstChild("Points")
			return pts and tonumber(pts.Value) or 0
		end)
		if not ok or not points or points <= 0 then return end

		local primaryStat = "Melee"
		if CFG.StatBuildMode == "SWORD_DEF" then
			primaryStat = "Sword"
		elseif CFG.StatBuildMode == "FRUIT_DEF" then
			primaryStat = "Demon Fruit"
		elseif CFG.StatBuildMode == "GUN_DEF" then
			primaryStat = "Gun"
		elseif CFG.StatBuildMode == "HYBRID_3" then
			if CFG.WeaponTypeMode == "SWORD" then
				primaryStat = "Sword"
			elseif CFG.WeaponTypeMode == "FRUIT" then
				primaryStat = "Demon Fruit"
			elseif CFG.WeaponTypeMode == "GUN" then
				primaryStat = "Gun"
			else
				primaryStat = "Melee"
			end
		end

		local chosenStat = primaryStat
		if CFG.StatBuildMode == "HYBRID_3" then
			local order = { "Melee", "Defense", primaryStat }
			chosenStat = order[statHybridStep] or "Melee"
			statHybridStep = (statHybridStep % 3) + 1
		else
			chosenStat = (points % 2 == 0) and primaryStat or "Defense"
		end

		local addCount = math.min(points, 10)
		invokeCommF("AddPoint", chosenStat, addCount)
	end

	local function updateFruitAndRaid(char, root)
		if isUnloaded or not char or not root then return end
		local now = os.clock()

		if (now - CFG.LastFruitClock) >= CFG.FruitInterval then
			CFG.LastFruitClock = now

			if CFG.AutoRandomFruit then
				invokeCommF("Cousin", "Buy")
			end

			if CFG.AutoStoreFruit then
				local bp = player:FindFirstChildOfClass("Backpack")
				local containers = { bp, char }
				for _, container in ipairs(containers) do
					if container then
						for _, tool in ipairs(container:GetChildren()) do
							if tool:IsA("Tool") and string.find(string.lower(tool.Name), "fruit", 1, true) then
								local rawFruit = string.gsub(tool.Name, "%s*[Ff]ruit%s*", "")
								invokeCommF("StoreFruit", rawFruit .. "-" .. rawFruit, tool)
							end
						end
					end
				end
			end

			if CFG.AutoHopFruit then
				local foundFruit = false
				for _, obj in ipairs(workspace:GetChildren()) do
					if obj:IsA("Tool") or string.find(string.lower(obj.Name), "fruit", 1, true) then
						foundFruit = true
						break
					end
				end
				if not foundFruit then
					hopServer(true)
				end
			end
		end

		if (now - CFG.LastRaidClock) >= CFG.RaidInterval then
			CFG.LastRaidClock = now

			if CFG.AutoBuyRaidChip then
				lastRaidStatusText = "Mua Chip: " .. CFG.RaidChipMode
				invokeCommF("RaidsNpc", "Select", CFG.RaidChipMode)
			end

			if CFG.AutoStartRaid then
				lastRaidStatusText = "Bắt đầu Raid: " .. CFG.RaidChipMode
				for _, desc in ipairs(workspace:GetDescendants()) do
					if desc:IsA("ClickDetector") and desc.Parent and string.find(string.lower(desc.Parent.Name), "button", 1, true) then
						local pPos = getWorldPosition(desc.Parent)
						if pPos and (pPos - root.Position).Magnitude <= 120 then
							pcall(function() fireclickdetector(desc) end)
						end
					end
				end
			end

			if CFG.AutoNextRaidIsland then
				local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
				if locations then
					for idx = 5, 1, -1 do
						local isl = locations:FindFirstChild("Island " .. tostring(idx))
						if isl then
							local pos = getWorldPosition(isl)
							if pos and (pos - root.Position).Magnitude > 90 then
								lastRaidStatusText = "Đang qua Island " .. tostring(idx)
								teleportToCFrame(CFrame.new(pos + Vector3.new(0, 65, 0)))
								break
							end
						end
					end
				end
			end

			if CFG.AutoAwakenFruit then
				invokeCommF("Awakener", "Check")
				invokeCommF("Awakener", "Awaken")
			end
		end
	end

	local function updateSeaProgression()
		if isUnloaded or not CFG.AutoSecondThirdSea then return end
		local now = os.clock()
		if (now - CFG.LastSeaProgressClock) < CFG.SeaProgressInterval then return end
		CFG.LastSeaProgressClock = now

		local lv = getPlayerLevel()
		if lv >= 700 and lv < 1500 then
			invokeCommF("DressrosaQuestProgress", "Detective")
			invokeCommF("TravelDressrosa")
		elseif lv >= 1500 then
			invokeCommF("ZouQuestProgress", "Check")
			invokeCommF("TravelZou")
		end
	end

	local function updateKitsuneAndMirage(char, root)
		if isUnloaded or not CFG.AutoKitsuneMirageCollect or not char or not root then return end
		local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
		if locations then
			for _, islName in ipairs({ "Kitsune Island", "Mirage Island", "Prehistoric Island" }) do
				local isl = locations:FindFirstChild(islName)
				if isl then
					local pos = getWorldPosition(isl)
					if pos and (pos - root.Position).Magnitude > 140 then
						teleportToCFrame(CFrame.new(pos + Vector3.new(0, 85, 0)))
						return
					end
				end
			end
		end

		for _, desc in ipairs(workspace:GetDescendants()) do
			local ln = string.lower(desc.Name)
			if string.find(ln, "azure", 1, true) or string.find(ln, "ember", 1, true) or string.find(ln, "gear", 1, true) then
				local pos = getWorldPosition(desc)
				if pos and (pos - root.Position).Magnitude <= 900 then
					teleportToCFrame(CFrame.new(pos + Vector3.new(0, 3, 0)))
					break
				end
			end
		end
	end

	local function updateRaceUpgradeAndV4(char, root)
		if isUnloaded or not char or not root then return end
		local now = os.clock()

		if CFG.AutoAwakenV4Skill and (CFG.AutoRaceUpgrade or isActiveFarmOrSeaEnabled() or CFG.AimEnabled) then
			if (now - CFG.LastRaceClockStep) >= CFG.RaceStepInterval then
				CFG.LastRaceClockStep = now
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
					task.delay(0.05, function()
						pcall(function()
							VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
						end)
					end)
				end)
			end
		end

		if CFG.AutoPullMirageLever then
			for _, desc in ipairs(workspace:GetDescendants()) do
				local ln = string.lower(desc.Name)
				if string.find(ln, "lever", 1, true) or string.find(ln, "miragegear", 1, true) then
					local pos = getWorldPosition(desc)
					if pos and (pos - root.Position).Magnitude <= 1200 then
						lastRaceStatusText = "Đang kéo cần Mirage / Gear"
						teleportToCFrame(CFrame.new(pos + Vector3.new(0, 3, 0)))
						local cd = desc:FindFirstChildOfClass("ClickDetector") or (desc.Parent and desc.Parent:FindFirstChildOfClass("ClickDetector"))
						if cd then
							pcall(function() fireclickdetector(cd) end)
						end
						break
					end
				end
			end
		end

		if CFG.AutoTrialV4 then
			for _, desc in ipairs(workspace:GetDescendants()) do
				local ln = string.lower(desc.Name)
				if string.find(ln, "finish", 1, true) and string.find(ln, "trial", 1, true) then
					local pos = getWorldPosition(desc)
					if pos and (pos - root.Position).Magnitude <= 2500 then
						lastRaceStatusText = "Đang hoàn thành Trial V4"
						teleportToCFrame(CFrame.new(pos + Vector3.new(0, 4, 0)))
						break
					end
				end
			end
		end

		if not CFG.AutoRaceUpgrade then return end
		if (now - CFG.LastRaceClockStep) < CFG.RaceStepInterval then return end
		CFG.LastRaceClockStep = now

		local targetRace = CFG.RaceTargetMode
		local stage = CFG.RaceStageMode
		lastRaceStatusText = string.format("%s | %s", RACE_TARGET_LABELS[targetRace] or targetRace, RACE_STAGE_LABELS[stage] or stage)

		if stage == "V1_TO_V2" then
			invokeCommF("Alchemist", "1")
			invokeCommF("Alchemist", "2")
		elseif stage == "V2_TO_V3" then
			invokeCommF("Wenlocktoad", "1")
			invokeCommF("Wenlocktoad", "2")
		elseif stage == "MIRAGE_LEVER" then
			CFG.AutoPullMirageLever = true
		elseif stage == "V3_TO_V4_TRIAL" or stage == "FULL_V4_GEAR" then
			invokeCommF("UpgradeRace", "Buy")
			if targetRace == "GHOUL" then
				invokeCommF("Ectoplasm", "Change", 4)
			elseif targetRace == "CYBORG" then
				invokeCommF("CyborgTrainer", "Buy")
			elseif targetRace == "DRACO" then
				invokeCommF("DragonDojo", "Upgrade")
			end
		end
	end

	local function updateAutoQuest(char, root)
		activeQuestTargetMob = nil
		if isUnloaded or not (CFG.AutoQuestEnabled or CFG.AutoQuestKatakuriBone) or CFG.BfMode ~= "FARM" or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end

		local questGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
		local isQuestActive = (questGui and questGui.Visible) == true

		if CFG.AutoQuestKatakuriBone then
			if not isQuestActive then
				local now = os.clock()
				if (now - CFG.LastQuestClock) >= CFG.QuestInterval then
					CFG.LastQuestClock = now
					invokeCommF("CakeQuest2", 2)
				end
			end
			return
		end

		local tier = getCurrentQuestTier()
		if not tier then return end

		if isQuestActive and questGui then
			local container = questGui:FindFirstChild("Container")
			local qTitle = container and container:FindFirstChild("QuestTitle") and container.QuestTitle:FindFirstChild("Title")
			if qTitle and qTitle:IsA("TextLabel") and qTitle.Text ~= "" then
				local lowerQ = string.lower(qTitle.Text)
				local expectedMobLower = string.lower(tier.mob)
				if not string.find(lowerQ, expectedMobLower, 1, true) then
					invokeCommF("AbandonQuest")
					isQuestActive = false
				end
			end
		end

		if not isQuestActive then
			activeQuestTargetMob = tier.mob
			local now = os.clock()
			if (now - CFG.LastQuestClock) >= CFG.QuestInterval then
				CFG.LastQuestClock = now
				invokeCommF("StartQuest", tier.questName, tier.questNum)
			end
		end
	end

	local function getFarmSpotPosition(char, root, targetPart, targetRoot)
		local origin = targetPart and targetPart.Position or targetRoot.Position
		if CFG.FarmPosMode == "ABOVE" then
			local heightOffset = math.max(6.5, CFG.SafeFarmBackOffset)
			return Vector3.new(origin.X, origin.Y + heightOffset, origin.Z)
		end
		local now = os.clock()
		if now >= nextSafeSideClock then
			safeFarmSideSign = -safeFarmSideSign
			nextSafeSideClock = now + 0.85
		end
		local horizLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
		if horizLook.Magnitude < 0.01 then
			local toPlayer = Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
			horizLook = toPlayer.Magnitude > 0.01 and toPlayer.Unit or Vector3.new(0, 0, -1)
		else
			horizLook = horizLook.Unit
		end
		local backVec = -horizLook * CFG.SafeFarmBackOffset
		local rightVec = Vector3.new(-horizLook.Z, 0, horizLook.X) * (CFG.SafeFarmSideOffset * safeFarmSideSign)
		local anchorOrigin = Vector3.new(origin.X, root.Position.Y, origin.Z)
		local desiredPos = anchorOrigin + backVec + rightVec

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = { char, lockedCharacter }
		local offsetDelta = desiredPos - anchorOrigin
		if offsetDelta.Magnitude > 0.1 then
			local wallHit = workspace:Raycast(anchorOrigin, offsetDelta, rayParams)
			if wallHit then
				desiredPos = wallHit.Position - (offsetDelta.Unit * 2.5)
			end
		end
		return desiredPos
	end

	local function updateFarmMovement(char, hum, root, dt)
		if isUnloaded or not isActiveFarmOrSeaEnabled() or not char or not hum or not root then
			clearSafeFarmAnchor()
			return
		end
		if isLocalInSafeZone(char, false) then
			clearSafeFarmAnchor()
			return
		end
		if not lockedCharacter or isPlayerTargetModel(lockedCharacter) or not isCharacterAlive(lockedCharacter) then
			clearSafeFarmAnchor()
			return
		end
		local targetPart = getAimPart(lockedCharacter)
		local targetRoot = lockedCharacter:FindFirstChild("HumanoidRootPart") or targetPart
		if not targetPart or not targetRoot then
			clearSafeFarmAnchor()
			return
		end
		local dist = (targetRoot.Position - root.Position).Magnitude
		if dist > math.max(CFG.FarmRadius, 1800) then
			clearSafeFarmAnchor()
			return
		end

		local desiredPos = getFarmSpotPosition(char, root, targetPart, targetRoot)
		local delta = desiredPos - root.Position
		local stepDist = math.min(delta.Magnitude, CFG.FarmMoveSpeed * math.min(dt, 0.05))
		if delta.Magnitude > 0.4 then
			pcall(function()
				hum.PlatformStand = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				local nextPos = root.Position + (delta.Unit * stepDist)
				root.CFrame = CFrame.lookAt(nextPos, Vector3.new(targetPart.Position.X, nextPos.Y, targetPart.Position.Z))
			end)
		end

		if CFG.SafeFarmEnabled then
			if not safeFarmPosObj or safeFarmPosObj.Parent ~= root then
				clearSafeFarmAnchor()
				local bp = Instance.new("BodyPosition")
				bp.Name = "AriSafeFarmPos"
				bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				bp.P = 2200
				bp.D = 240
				bp.Position = desiredPos
				bp.Parent = root
				safeFarmPosObj = bp
			else
				safeFarmPosObj.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				safeFarmPosObj.Position = desiredPos
			end
		else
			clearSafeFarmAnchor()
		end
	end

	local function updateBringMobs(char, root)
		if isUnloaded or not CFG.BringMobEnabled or CFG.BfMode == "PVP" or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end
		local now = os.clock()
		if (now - CFG.LastBringClock) < CFG.BringInterval then return end
		CFG.LastBringClock = now

		local lockRoot = (lockedCharacter and not isPlayerTargetModel(lockedCharacter)) and lockedCharacter:FindFirstChild("HumanoidRootPart") or nil
		local centerPos = lockRoot and lockRoot.Position or root.Position
		local gatherTarget = centerPos + Vector3.new(0, 1.5, 0)

		local folders = { workspace:FindFirstChild(CFG.EnemiesFolderName), workspace:FindFirstChild("SeaBeasts") }
		local seen = {}
		for _, folder in ipairs(folders) do
			if folder then
				for _, mob in ipairs(folder:GetChildren()) do
					if not seen[mob] then
						seen[mob] = true
						local allowed = not (CFG.IgnoreKatakuri and isKatakuriModel(mob))
						if allowed and mob:IsA("Model") and mob ~= char and mob ~= lockedCharacter and isCharacterAlive(mob) then
							local mRoot = mob:FindFirstChild("HumanoidRootPart")
							local mHum = mob:FindFirstChildOfClass("Humanoid")
							if mRoot and mHum and not mRoot.Anchored and mHum.MaxHealth < 50000 then
								local d = (mRoot.Position - centerPos).Magnitude
								if d > 2.0 and d <= CFG.BringMobRadius then
									pcall(function()
										mRoot.CanCollide = false
										mRoot.AssemblyLinearVelocity = Vector3.zero
										mRoot.CFrame = CFrame.new(gatherTarget + Vector3.new(rng:NextNumber(-2.0, 2.0), 0, rng:NextNumber(-2.0, 2.0)))
									end)
								end
							end
						end
					end
				end
			end
		end
	end

	local function updateAutoHaki(char)
		if isUnloaded or not CFG.AutoHakiEnabled or not char then return end
		if isLocalInSafeZone(char, false) then return end
		local activeCombat = CFG.AimEnabled or isActiveFarmOrSeaEnabled() or CFG.AutoRaceUpgrade or isRunningCombo or isExecutingSkill or isSkyEvading
		if not activeCombat then return end
		local now = os.clock()
		if (now - CFG.LastHakiClock) < CFG.HakiInterval then return end
		CFG.LastHakiClock = now

		if not char:FindFirstChild("HasBuso") then
			invokeCommF("Buso")
		end
	end

	local function updateAutoKen(char)
		if isUnloaded or not CFG.AutoKenEnabled or not char then return end
		if isLocalInSafeZone(char, false) then return end
		local now = os.clock()
		if (now - CFG.LastKenClock) < CFG.KenInterval then return end
		CFG.LastKenClock = now

		pcall(function()
			local rem = ReplicatedStorage:FindFirstChild("Remotes")
			if rem and rem:FindFirstChild("CommE") then
				rem.CommE:FireServer("Ken", true)
			end
		end)
	end

	local function updateAutoRaceSkill(char)
		if isUnloaded or not CFG.AutoRaceSkillEnabled or not char then return end
		if isLocalInSafeZone(char, false) then return end
		local activeCombat = CFG.AimEnabled or isActiveFarmOrSeaEnabled() or isRunningCombo or isExecutingSkill
		if not activeCombat then return end
		local now = os.clock()
		if (now - CFG.LastRaceClock) < CFG.RaceInterval then return end
		CFG.LastRaceClock = now

		pcall(function()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
			task.delay(0.05, function()
				pcall(function()
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
				end)
			end)
		end)
	end

	local function updateAutoSkillSpam(char, root)
		local shouldSpam = CFG.AutoSkillSpamEnabled or (CFG.AutoMasteryEnabled and getDesiredWeaponKind() == CFG.MasteryWeaponMode)
		if isUnloaded or not shouldSpam or isRunningCombo or isExecutingSkill or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end
		if not lockedCharacter or not isCharacterAlive(lockedCharacter) then return end
		if CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter) then return end
		local now = os.clock()
		if (now - CFG.LastSkillClock) < CFG.SkillInterval then return end
		CFG.LastSkillClock = now

		local skills = {}
		if CFG.AutoSkillZ then table.insert(skills, Enum.KeyCode.Z) end
		if CFG.AutoSkillX then table.insert(skills, Enum.KeyCode.X) end
		if CFG.AutoSkillC then table.insert(skills, Enum.KeyCode.C) end
		if CFG.AutoSkillV then table.insert(skills, Enum.KeyCode.V) end
		if #skills == 0 then return end

		local chosenKey = skills[rng:NextInteger(1, #skills)]
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, chosenKey, false, game)
			task.delay(0.05, function()
				pcall(function()
					VirtualInputManager:SendKeyEvent(false, chosenKey, false, game)
				end)
			end)
		end)
	end

	local function updateAutoCollectLoot(char, root)
		if isUnloaded or not CFG.AutoCollectLootEnabled or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end
		local now = os.clock()
		if (now - CFG.LastLootClock) < CFG.LootInterval then return end
		CFG.LastLootClock = now

		for _, obj in ipairs(workspace:GetChildren()) do
			local lowerName = string.lower(obj.Name)
			local isFruitOrChest = obj:IsA("Tool")
				or string.find(lowerName, "chest", 1, true) ~= nil
				or string.find(lowerName, "fruit", 1, true) ~= nil
			if isFruitOrChest then
				local pos = getWorldPosition(obj)
				if pos and (pos - root.Position).Magnitude <= 220 then
					pcall(function()
						if obj:IsA("Tool") then
							local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
							if handle then handle.CFrame = root.CFrame end
						elseif obj:IsA("BasePart") then
							obj.CFrame = root.CFrame
						elseif obj:IsA("Model") then
							obj:PivotTo(root.CFrame)
						end
					end)
				end
			end
		end
	end

	local function applyFpsBoost(enable)
		if enable then
			if not savedLightingState then
				savedLightingState = {
					GlobalShadows = Lighting.GlobalShadows,
					Brightness = Lighting.Brightness,
					FogEnd = Lighting.FogEnd,
				}
			end
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 1e6
			end)
			for _, desc in ipairs(workspace:GetDescendants()) do
				if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") then
					pcall(function() desc.Enabled = false end)
				elseif desc:IsA("BasePart") then
					pcall(function() desc.Material = Enum.Material.SmoothPlastic end)
				end
			end
		else
			if savedLightingState then
				pcall(function()
					Lighting.GlobalShadows = savedLightingState.GlobalShadows
					Lighting.Brightness = savedLightingState.Brightness
					Lighting.FogEnd = savedLightingState.FogEnd
				end)
			end
		end
	end

	local function countSkipped()
		local count = 0
		for char, flag in pairs(skippedTargets) do
			if flag and char and char.Parent then
				count = count + 1
			else
				skippedTargets[char] = nil
			end
		end
		return count
	end

	local function updateTracer2D()
		if isUnloaded or not hudGui or not tracerLine or not CFG.ShowTracerLine or not lockedCharacter then
			if tracerLine then tracerLine.Visible = false end
			return
		end
		local activeVisual = CFG.AimEnabled or isActiveFarmOrSeaEnabled() or CFG.AutoRaceUpgrade or isRunningCombo or isExecutingSkill
		if not activeVisual then
			tracerLine.Visible = false
			return
		end
		local localChar = player.Character
		if isLocalInSafeZone(localChar, false) or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter)) then
			tracerLine.Visible = false
			return
		end
		local cam = getCamera()
		if not cam then
			tracerLine.Visible = false
			return
		end
		local tPal = TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.HOT_PINK
		tracerLine.BackgroundColor3 = tPal.Line
		local part = getAimPart(lockedCharacter)
		local worldAnchor = smoothedAimPos or (part and part.Position)
		if not worldAnchor then
			tracerLine.Visible = false
			return
		end
		local sPos, onScr = cam:WorldToViewportPoint(worldAnchor)
		if not onScr or sPos.Z <= 0 then
			tracerLine.Visible = false
			return
		end
		local vp = cam.ViewportSize
		local startPt = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local endPt = Vector2.new(sPos.X, sPos.Y)
		local delta = endPt - startPt
		local dist = delta.Magnitude
		if dist < 4 then
			tracerLine.Visible = false
			return
		end
		local midPt = (startPt + endPt) * 0.5
		local angleDeg = math.deg(math.atan2(delta.Y, delta.X))
		tracerLine.Size = UDim2.fromOffset(dist, 2)
		tracerLine.Position = UDim2.fromOffset(midPt.X, midPt.Y)
		tracerLine.Rotation = angleDeg
		tracerLine.Visible = true
	end

	local function ensureLockMarker()
		if isUnloaded or not playerGui then return end
		if not lockMarkerGui then
			lockMarkerGui = Instance.new("BillboardGui")
			lockMarkerGui.Name = "LockedTargetIndicator"
			lockMarkerGui.Size = UDim2.fromOffset(148, 30)
			lockMarkerGui.StudsOffset = Vector3.new(0, 4.2, 0)
			lockMarkerGui.AlwaysOnTop = true
			lockMarkerGui.Enabled = false
			lockMarkerGui.Parent = playerGui

			lockMarkerLabel = Instance.new("TextLabel")
			lockMarkerLabel.Size = UDim2.fromScale(1, 1)
			lockMarkerLabel.BackgroundColor3 = THEME.PanelBg
			lockMarkerLabel.BackgroundTransparency = 0.14
			lockMarkerLabel.TextColor3 = THEME.SoftPink
			lockMarkerLabel.Font = Enum.Font.GothamBold
			lockMarkerLabel.TextSize = 10.5
			lockMarkerLabel.TextWrapped = true
			styleLabelSharp(lockMarkerLabel)
			lockMarkerLabel.Parent = lockMarkerGui

			Instance.new("UICorner", lockMarkerLabel).CornerRadius = UDim.new(0, 8)
			local mkStroke = Instance.new("UIStroke", lockMarkerLabel)
			mkStroke.Color = THEME.AccentPink
			mkStroke.Thickness = 1.5
			mkStroke.Transparency = 0.12
		end
	end

	local function updateLockIndicator()
		if isUnloaded then
			if lockMarkerGui then lockMarkerGui.Enabled = false end
			updateTracer2D()
			return
		end
		ensureLockMarker()
		local localChar, _, localRoot = getRig()
		local targetPart = getAimPart(lockedCharacter)
		local activeMarker = CFG.AimEnabled or isActiveFarmOrSeaEnabled() or CFG.AutoRaceUpgrade or isRunningCombo or isExecutingSkill
		if not activeMarker or not lockedCharacter or not targetPart or not localRoot
			or isLocalInSafeZone(localChar, false)
			or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter))
		then
			if lockMarkerGui then
				lockMarkerGui.Adornee = nil
				lockMarkerGui.Enabled = false
			end
			updateTracer2D()
			return
		end

		local targetHum = lockedCharacter:FindFirstChildOfClass("Humanoid")
		local dist = (targetPart.Position - localRoot.Position).Magnitude
		local hpText = targetHum and string.format("%s HP", formatHpCompact(targetHum.Health)) or "MỤC TIÊU"
		local displayName = shortNameCompact(lockedCharacter.Name, 11)
		local modeTag = isPlayerTargetModel(lockedCharacter) and "PVP" or (BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode)

		lockMarkerGui.Adornee = targetPart
		lockMarkerGui.Enabled = true
		lockMarkerLabel.Text = string.format("[%s] %s\n%s | %.0fm", modeTag, displayName, hpText, dist)
		updateTracer2D()
	end

	local function setTarget(char)
		lockedCharacter = char
		if lockedTargetValue and lockedTargetValue.Parent then
			lockedTargetValue.Value = char
		end
		if char then
			targetGraceClock = os.clock() + 0.22
			local part = getAimPart(char)
			if part then
				lastValidAimPos = part.Position
				smoothedAimPos = part.Position
			end
		else
			targetGraceClock = 0
			lastValidAimPos = nil
			smoothedAimPos = nil
			clearSafeFarmAnchor()
		end
		updateLockIndicator()
	end

	local function isClearPath(originPos, part, char)
		if not CFG.CheckLineOfSight then return true end
		local delta = part.Position - originPos
		if delta.Magnitude < 0.01 then return true end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character, char }
		return workspace:Raycast(originPos, delta, params) == nil
	end

	local function isTargetStillValid(char, root, cam)
		if not char or not isCharacterAlive(char) or not root or not cam then
			return false, nil
		end
		local isPlr = isPlayerTargetModel(char)
		if isPlr and CFG.BfMode ~= "PVP" and isActiveFarmOrSeaEnabled() then
			return false, nil
		end
		if not isPlr and CFG.BfMode == "PVP" and not CFG.AimNPCs then
			return false, nil
		end
		if not isPlr and CFG.IgnoreKatakuri and isKatakuriModel(char) then
			return false, nil
		end
		local part = getAimPart(char)
		if not part then
			return false, nil
		end
		local now = os.clock()
		local maxHoldDist = (not isPlr and CFG.BfMode ~= "PVP" and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance) * 1.35
		local wDist = (part.Position - root.Position).Magnitude
		if wDist > maxHoldDist then
			return false, nil
		end
		local clearPath = isClearPath(cam.CFrame.Position, part, char)
		local sPos, onScr = cam:WorldToViewportPoint(part.Position)
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local inScreenFov = onScr and sPos.Z > 0 and ((Vector2.new(sPos.X, sPos.Y) - center).Magnitude <= (CFG.FOVRadius * 1.45))

		if (not isPlr and CFG.BfMode ~= "PVP") or (clearPath and inScreenFov) then
			targetGraceClock = now + 0.22
			lastValidAimPos = part.Position
			return true, part
		end

		if now <= targetGraceClock then
			return true, part
		end
		return false, nil
	end

	local function matchesFarmTargetFilter(model)
		if CFG.IgnoreKatakuri and isKatakuriModel(model) then
			return false
		end
		local mode = CFG.FarmTargetMode
		if mode == "SEA_BEAST" then
			return isSeaBeastModel(model)
		elseif mode == "TERRORSHARK" then
			return isTerrorSharkModel(model)
		elseif mode == "LEVIATHAN" then
			return isLeviathanModel(model)
		elseif mode == "KITSUNE_MIRAGE" or mode == "PIRATE_RAID" or mode == "FRUIT_RAID" then
			return isPirateRaidOrFruitEventModel(model) or isBossModel(model)
		elseif mode == "SHIP_RAID" then
			return isShipRaidModel(model)
		end
		if CFG.BfMode == "SEA_EVENT" then
			return isSeaBeastModel(model) or isLeviathanModel(model) or isTerrorSharkModel(model) or isShipRaidModel(model) or isPirateRaidOrFruitEventModel(model) or isBossModel(model)
		end
		if activeQuestTargetMob and activeQuestTargetMob ~= "" then
			if string.find(string.lower(model.Name), string.lower(activeQuestTargetMob), 1, true) then
				return true
			end
		end
		if mode == "BOSS" then
			return isBossModel(model)
		elseif mode == "MOB" or mode == "MASTERY" then
			return not isBossModel(model)
		end
		return true
	end

	local function findTarget(useSkip, ignoreFov)
		local localChar, _, root = getRig()
		if isLocalInSafeZone(localChar, false) then return nil end
		local cam = getCamera()
		if not root or not cam then return nil end
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local best, bestScore = nil, math.huge

		local wantPlayers = (CFG.BfMode == "PVP" and CFG.AimPlayers) or (CFG.BfMode ~= "PVP" and CFG.AimPlayers and not isActiveFarmOrSeaEnabled())
		local wantNPCs = (CFG.BfMode ~= "PVP" and CFG.AimNPCs) or (CFG.BfMode == "PVP" and CFG.AimNPCs)

		local function considerCandidate(char, isNpc)
			if not char or char == localChar or not isCharacterAlive(char) or (useSkip and skippedTargets[char]) then return end
			if CFG.DisableAimInSafeZone and isCharacterInSafeZone(char) then return end
			if isNpc and not matchesFarmTargetFilter(char) then return end
			local part = getAimPart(char)
			if not part then return end
			local wDist = (part.Position - root.Position).Magnitude
			local effectiveMaxDist = (isNpc and CFG.BfMode ~= "PVP") and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance
			if wDist > effectiveMaxDist then return end
			local sPos, onScr = cam:WorldToViewportPoint(part.Position)
			if not ignoreFov and not (isNpc and CFG.BfMode ~= "PVP") then
				if not onScr or sPos.Z <= 0 then return end
				local sDist = (Vector2.new(sPos.X, sPos.Y) - center).Magnitude
				if sDist > CFG.FOVRadius then return end
			end
			if not isClearPath(cam.CFrame.Position, part, char) then return end
			local sDist = (onScr and sPos.Z > 0) and (Vector2.new(sPos.X, sPos.Y) - center).Magnitude or (wDist * 2)
			local score
			if isNpc and CFG.BfMode ~= "PVP" then
				local questBonus = (activeQuestTargetMob and string.find(string.lower(char.Name), string.lower(activeQuestTargetMob), 1, true)) and -120 or 0
				score = wDist + questBonus
			elseif CFG.AimPriorityMode == "FOV" then
				score = sDist
			elseif CFG.AimPriorityMode == "DISTANCE" then
				score = wDist
			else
				score = sDist * 0.75 + wDist * 0.25
			end
			if score < bestScore then bestScore, best = score, char end
		end

		if wantPlayers then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and not isTeammate(p) then
					considerCandidate(p.Character, false)
				end
			end
		end

		if wantNPCs then
			local seenModels = {}
			local function scanFolder(folder)
				if not folder then return end
				for _, m in ipairs(folder:GetChildren()) do
					if m:IsA("Model") and not seenModels[m] then
						seenModels[m] = true
						considerCandidate(m, true)
					end
				end
			end
			scanFolder(workspace:FindFirstChild(CFG.EnemiesFolderName))
			for _, sbFolderName in ipairs({ "SeaBeasts", "Enemies", "NPCs" }) do
				scanFolder(workspace:FindFirstChild(sbFolderName))
			end
			if CFG.BfMode == "SEA_EVENT" or CFG.AutoSeaEventFarm or CFG.AutoFruitRaidEvent then
				for _, m in ipairs(workspace:GetChildren()) do
					if m:IsA("Model") and not seenModels[m] and (isSeaBeastModel(m) or isLeviathanModel(m) or isTerrorSharkModel(m) or isShipRaidModel(m) or isPirateRaidOrFruitEventModel(m)) then
						seenModels[m] = true
						considerCandidate(m, true)
					end
				end
			end
		end

		return best
	end

	local function findNearbyAttacker(root, hpDroppedRecently)
		if not root then return nil end
		local closestChar, closestDist = nil, CFG.AutoPvpDetectRange
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and not isTeammate(p) then
				local oChar = p.Character
				if isCharacterAlive(oChar) and not (CFG.DisableAimInSafeZone and (isLocalInSafeZone(player.Character, false) or isCharacterInSafeZone(oChar))) then
					local oRoot = oChar:FindFirstChild("HumanoidRootPart")
					if oRoot then
						local dist = (oRoot.Position - root.Position).Magnitude
						if dist <= CFG.AutoPvpDetectRange then
							local hasEquippedTool = (oChar:FindFirstChildOfClass("Tool") ~= nil)
							local toMe = (root.Position - oRoot.Position)
							local horizToMe = Vector3.new(toMe.X, 0, toMe.Z)
							local horizLook = Vector3.new(oRoot.CFrame.LookVector.X, 0, oRoot.CFrame.LookVector.Z)
							local facingMe = false
							if horizToMe.Magnitude > 0.05 and horizLook.Magnitude > 0.05 then
								facingMe = horizToMe.Unit:Dot(horizLook.Unit) >= 0.45
							end

							local isThreatening = (hasEquippedTool and facingMe) or (hpDroppedRecently and dist <= CFG.AutoPvpDetectRange)
							if isThreatening and dist < closestDist then
								closestDist = dist
								closestChar = oChar
							end
						end
					end
				end
			end
		end
		return closestChar
	end

	local function updateFOV()
		if isUnloaded or not hudGui or not fovCircle then return end
		local cam = getCamera()
		if not cam then
			fovCircle.Visible = false
			return
		end
		if isLocalInSafeZone(player.Character, false) then
			fovCircle.Visible = false
			return
		end
		local vp = cam.ViewportSize
		local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.HOT_PINK
		fovStroke.Color = pal.Stroke
		fovCircle.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
		fovCircle.Size = UDim2.fromOffset(CFG.FOVRadius * 2, CFG.FOVRadius * 2)
		fovCircle.Visible = CFG.AimEnabled and CFG.ShowFOVCircle
	end

	local function snapAimTowardTarget(root, part, dt, extraBoost)
		if not root or not part then return end
		if isLocalInSafeZone(player.Character, false) or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter)) then
			return
		end
		local cam = getCamera()
		if not cam then return end
		local safeDt = math.min(dt, 0.05)
		local rawPartPos = part.Position or lastValidAimPos
		if not rawPartPos then return end
		lastValidAimPos = rawPartPos

		local offMult = AIM_OFFSET_MULTIPLIERS[CFG.AimOffsetMode]
		if offMult == nil then offMult = 1.0 end
		local rOff = ((isRunningCombo or isExecutingSkill) and CFG.BurstAimOffset or CFG.AimOffsetStuds) * offMult
		local now = os.clock()
		if now >= nextOffsetClock then
			if rOff > 0 then
				aimOffset = Vector3.new(rng:NextNumber(-rOff, rOff), rng:NextNumber(-rOff * 0.5, rOff * 0.5), rng:NextNumber(-rOff, rOff))
			else
				aimOffset = Vector3.zero
			end
			nextOffsetClock = now + ((isRunningCombo or isExecutingSkill) and 0.08 or 0.18)
		end

		local velAlpha = 1 - math.exp(-18 * safeDt)
		delayedVel = delayedVel:Lerp(part.AssemblyLinearVelocity, velAlpha)
		local leadMult = LEAD_MODE_MULTIPLIERS[CFG.LeadMode]
		if leadMult == nil then leadMult = 1.0 end
		local lead = math.clamp((rawPartPos - cam.CFrame.Position).Magnitude / math.max(CFG.ProjectileSpeed, 1), 0, CFG.MaxLeadClamp) * leadMult
		local rawPoint = rawPartPos + (delayedVel * lead) + aimOffset

		if not smoothedAimPos then
			smoothedAimPos = rawPoint
		else
			local posTrackAlpha = 1 - math.exp(-28 * safeDt)
			smoothedAimPos = smoothedAimPos:Lerp(rawPoint, posTrackAlpha)
		end

		local pt = smoothedAimPos
		local smoothMult = AIM_SMOOTH_MULTIPLIERS[CFG.AimSmoothMode] or 1.0
		local boost = extraBoost or 1.0
		local turnSpeed = ((isRunningCombo or isExecutingSkill) and CFG.BurstTurnSpeed or CFG.BaseTurnSpeed) * smoothMult * boost
		local alpha = 1 - math.exp(-turnSpeed * safeDt)
		if CFG.LockCharacterFacing then
			local lp = CFG.VerticalCharacterAim and pt or Vector3.new(pt.X, root.Position.Y, pt.Z)
			if (lp - root.Position).Magnitude > 0.06 then
				root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, lp), alpha)
			end
		end
		if CFG.LockCamera then
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pt), alpha * 0.95)
		end
	end

	local function ensureSkillAimTarget()
		if isLocalInSafeZone(player.Character, false) then return nil end
		if not CFG.FullSkillAimAllTools then return getAimPart(lockedCharacter) end
		if not CFG.AimEnabled and CFG.AutoEnableAimOnCombo then
			CFG.AimEnabled = true
			updateFOV()
		end
		if not lockedCharacter or not isCharacterAlive(lockedCharacter) then
			setTarget(findTarget(true) or findTarget(false) or findTarget(true, true) or findTarget(false, true))
		end
		return getAimPart(lockedCharacter)
	end

	local function tryAutoFireLocked(char, root, targetPart)
		if isUnloaded or isRunningCombo then return end
		if not (CFG.AutoFireEnabled or (isActiveFarmOrSeaEnabled() and CFG.AutoFastAttack)) then return end
		if isLocalInSafeZone(char, false) or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter)) then return end
		if not char or not root or not targetPart or not isCharacterAlive(lockedCharacter) then return end
		local isPlr = isPlayerTargetModel(lockedCharacter)
		local maxDist = (not isPlr and CFG.BfMode ~= "PVP") and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance
		local dist = (targetPart.Position - root.Position).Magnitude
		if dist > maxDist then return end
		local now = os.clock()
		local interval = (isActiveFarmOrSeaEnabled() and CFG.AutoFastAttack) and math.min(CFG.AutoFireInterval, 0.08) or CFG.AutoFireInterval
		if now - lastAutoFireClock < interval then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			lastAutoFireClock = now
			pcall(function() tool:Activate() end)
		end
	end

	local function applyAntiPhysics(char, hum, root)
		if isUnloaded or not CFG.AntiPhysicsEnabled or not char or not hum or not root then return end
		if CFG.PreventRagdollStates then
			if hum.PlatformStand then hum.PlatformStand = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
			end
		end
		if CFG.DampenExternalForces then
			for _, obj in ipairs(root:GetChildren()) do
				if obj:IsA("BodyVelocity") and not isSkyEvading then
					obj.MaxForce = Vector3.zero; obj.Velocity = Vector3.zero
				elseif obj:IsA("BodyThrust") or obj:IsA("BodyForce") or obj:IsA("VectorForce") then
					pcall(function() obj.Force = Vector3.zero end)
				elseif obj:IsA("LinearVelocity") and not isSkyEvading then
					pcall(function() obj.MaxForce = 0; obj.VectorVelocity = Vector3.zero end)
				elseif obj:IsA("BodyPosition") and obj.Name ~= "AriSafeFarmPos" then
					obj.MaxForce = Vector3.zero
				end
			end
		end
		if isSkyEvading or (CFG.SafeFarmEnabled and safeFarmPosObj and safeFarmPosObj.Parent == root) then
			lastSafeHorizontalVel = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
			return
		end
		local vel = root.AssemblyLinearVelocity
		local horiz = Vector3.new(vel.X, 0, vel.Z)
		local allowed = math.max(CFG.MaxHorizontalImpulseSpeed, (CFG.FastSpeedEnabled and CFG.FastWalkSpeed or CFG.NormalWalkSpeed) + 14)
		local nx, ny, nz, mod = vel.X, vel.Y, vel.Z, false
		if horiz.Magnitude > allowed then
			local clamped = (horiz.Unit * math.min(horiz.Magnitude, allowed)):Lerp(lastSafeHorizontalVel, 0.45)
			nx, nz, mod = clamped.X, clamped.Z, true
		else
			lastSafeHorizontalVel = horiz
		end
		if math.abs(vel.Y) > CFG.MaxVerticalImpulseSpeed then
			ny = math.clamp(vel.Y, -CFG.MaxVerticalImpulseSpeed, CFG.MaxVerticalImpulseSpeed) * 0.5
			mod = true
		end
		if mod then
			root.AssemblyLinearVelocity = Vector3.new(nx, ny, nz)
			root.AssemblyAngularVelocity = Vector3.zero
		elseif root.AssemblyAngularVelocity.Magnitude > 24 then
			root.AssemblyAngularVelocity = root.AssemblyAngularVelocity.Unit * 12
		end
	end

	local function applyStats(hum)
		if isUnloaded or not hum then return end
		pcall(function()
			if CFG.FastSpeedEnabled then
				hum.WalkSpeed = CFG.FastWalkSpeed
				lastFastSpeedApplied = true
			elseif lastFastSpeedApplied then
				hum.WalkSpeed = CFG.NormalWalkSpeed
				lastFastSpeedApplied = false
			end
			if CFG.HighJumpEnabled then
				if hum.UseJumpPower then hum.JumpPower = CFG.HighJumpPower else hum.JumpHeight = CFG.HighJumpHeight end
			end
		end)
	end

	local function updateWater()
		local _, hum, root = getRig()
		local needWater = CFG.WalkOnWaterEnabled or (CFG.AutoSeaEventFarm and CFG.BfMode == "SEA_EVENT")
		if isUnloaded or not needWater or not hum or not root then
			clearWaterPlatform()
			return
		end
		local minB = Vector3.new(math.floor((root.Position.X - 2)/4)*4, math.floor((root.Position.Y - CFG.WaterScanDepth)/4)*4, math.floor((root.Position.Z - 2)/4)*4)
		local maxB = Vector3.new(math.floor((root.Position.X + 2)/4)*4, math.floor((root.Position.Y + 2)/4)*4, math.floor((root.Position.Z + 2)/4)*4)
		local reg = Region3.new(minB, maxB):ExpandToGrid(4)
		local ok, mats = pcall(function() return workspace.Terrain:ReadVoxels(reg, 4) end)
		if not ok or not mats then return end
		local topY = nil
		for x = 1, mats.Size.X do for y = 1, mats.Size.Y do for z = 1, mats.Size.Z do
			if mats[x][y][z] == Enum.Material.Water then
				local vy = reg.CFrame.Position.Y - (reg.Size.Y * 0.5) + (y * 4)
				if not topY or vy > topY then topY = vy end
			end
		end end end
		if not topY or root.Position.Y < (topY - 6.0) then
			clearWaterPlatform()
			return
		end
		if not waterPlatform or not waterPlatform.Parent then
			waterPlatform = Instance.new("Part")
			waterPlatform.Anchored, waterPlatform.CanCollide, waterPlatform.Transparency = true, true, 1
			waterPlatform.Size = Vector3.new(CFG.WaterFloorSizeXZ, CFG.WaterFloorThickness, CFG.WaterFloorSizeXZ)
			waterPlatform.Parent = workspace
		end
		waterPlatform.CFrame = CFrame.new(root.Position.X, topY - (CFG.WaterFloorThickness * 0.5), root.Position.Z)
	end

	local function clearLootESP()
		for k, bb in pairs(lootEspEntries) do
			if bb then pcall(function() bb:Destroy() end) end
			lootEspEntries[k] = nil
		end
	end

	local function clearIslandESP()
		for k, bb in pairs(islandEspEntries) do
			if bb then pcall(function() bb:Destroy() end) end
			islandEspEntries[k] = nil
		end
	end

	local function updateIslandESP(root)
		if isUnloaded or not CFG.ESPEnabled or not CFG.ShowESPText or not CFG.IncludeIslandESP or not root or not playerGui then
			clearIslandESP()
			return
		end
		local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
		if not locations then
			clearIslandESP()
			return
		end
		local activeKeys = {}
		for _, isl in ipairs(locations:GetChildren()) do
			local anchor = isl:IsA("BasePart") and isl or (isl:IsA("Model") and (isl.PrimaryPart or isl:FindFirstChildWhichIsA("BasePart")))
			local pos = anchor and anchor.Position or getWorldPosition(isl)
			if pos and anchor then
				local d = (pos - root.Position).Magnitude
				if d <= math.max(CFG.MaxESPDistance * 3, 4500) then
					activeKeys[isl] = true
					local bb = islandEspEntries[isl]
					if not bb then
						bb = Instance.new("BillboardGui", playerGui)
						bb.Size = UDim2.fromOffset(118, 22)
						bb.StudsOffset = Vector3.new(0, 12, 0)
						bb.AlwaysOnTop = true
						local lbl = Instance.new("TextLabel", bb)
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundColor3 = THEME.PanelBg
						lbl.BackgroundTransparency = 0.22
						lbl.TextColor3 = THEME.SoftPink
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 9.5
						lbl.TextWrapped = true
						styleLabelSharp(lbl)
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
						islandEspEntries[isl] = bb
					end
					bb.Adornee = anchor
					local lbl = bb:FindFirstChildOfClass("TextLabel")
					if lbl then
						lbl.Text = string.format("[ĐẢO] %s\n%.0fm", shortNameCompact(isl.Name, 12), d)
					end
				end
			end
		end
		for isl, bb in pairs(islandEspEntries) do
			if not activeKeys[isl] or not isl.Parent then
				if bb then pcall(function() bb:Destroy() end) end
				islandEspEntries[isl] = nil
			end
		end
	end

	local function updateLootESP(root)
		if isUnloaded or not CFG.ESPEnabled or not CFG.ShowESPText or not CFG.IncludeLootESP or not root or not playerGui then
			clearLootESP()
			return
		end
		local activeKeys = {}
		for _, obj in ipairs(workspace:GetChildren()) do
			local lowerName = string.lower(obj.Name)
			local isFruit = obj:IsA("Tool") and (string.find(lowerName, "fruit", 1, true) ~= nil or obj:FindFirstChild("Handle") ~= nil)
			local isChest = string.find(lowerName, "chest", 1, true) ~= nil
			if isFruit or isChest then
				local anchor = obj:IsA("BasePart") and obj
					or (obj:IsA("Tool") and (obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")))
					or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")))
				local pos = anchor and anchor.Position or getWorldPosition(obj)
				if pos then
					local d = (pos - root.Position).Magnitude
					if d <= CFG.MaxESPDistance then
						activeKeys[obj] = true
						local bb = lootEspEntries[obj]
						if not bb then
							bb = Instance.new("BillboardGui", playerGui)
							bb.Size = UDim2.fromOffset(105, 22)
							bb.StudsOffset = Vector3.new(0, 2.2, 0)
							bb.AlwaysOnTop = true
							bb.MaxDistance = CFG.MaxESPDistance
							local lbl = Instance.new("TextLabel", bb)
							lbl.Size = UDim2.fromScale(1, 1)
							lbl.BackgroundColor3 = THEME.PanelBg
							lbl.BackgroundTransparency = 0.18
							lbl.TextColor3 = isFruit and THEME.BrightPink or THEME.SoftPink
							lbl.Font = Enum.Font.GothamBold
							lbl.TextSize = 9.5
							lbl.TextWrapped = true
							styleLabelSharp(lbl)
							Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
							lootEspEntries[obj] = bb
						end
						if anchor then
							bb.Adornee = anchor
						end
						bb.MaxDistance = CFG.MaxESPDistance
						local lbl = bb:FindFirstChildOfClass("TextLabel")
						if lbl then
							local tag = isFruit and "FRUIT" or "CHEST"
							lbl.Text = string.format("[%s] %s\n%.0fm", tag, shortNameCompact(obj.Name, 10), d)
						end
					end
				end
			end
		end
		for obj, bb in pairs(lootEspEntries) do
			if not activeKeys[obj] or not obj.Parent then
				if bb then pcall(function() bb:Destroy() end) end
				lootEspEntries[obj] = nil
			end
		end
	end

	local function updateESP()
		local localChar, _, root = getRig()
		local seen = {}
		local pal = ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.HOT_PINK
		if not isUnloaded and CFG.ESPEnabled and root and playerGui then
			local list = {}
			if CFG.IncludePlayers then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= player and not isTeammate(p) and p.Character then
						local h = p.Character:FindFirstChildOfClass("Humanoid")
						local r = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
						if h and r and h.Health > 0 then table.insert(list, { m = p.Character, h = h, r = r, n = p.DisplayName }) end
					end
				end
			end
			if CFG.IncludeNPCs then
				local seenNpc = {}
				local function addNpcFolder(folder)
					if not folder then return end
					for _, m in ipairs(folder:GetChildren()) do
						if m:IsA("Model") and m ~= localChar and not seenNpc[m] then
							seenNpc[m] = true
							local h = m:FindFirstChildOfClass("Humanoid")
							local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
							if h and r and h.Health > 0 then
								local prefix = isLeviathanModel(m) and "[LEVI] "
									or (isSeaBeastModel(m) and "[SEA] "
									or (isTerrorSharkModel(m) and "[SHARK] "
									or (isShipRaidModel(m) and "[SHIP] "
									or (isBossModel(m) and "[BOSS] " or ""))))
								table.insert(list, { m = m, h = h, r = r, n = prefix .. m.Name })
							end
						end
					end
				end
				addNpcFolder(workspace:FindFirstChild(CFG.EnemiesFolderName))
				addNpcFolder(workspace:FindFirstChild("SeaBeasts"))
			end
			for _, it in ipairs(list) do
				local d = (it.r.Position - root.Position).Magnitude
				if d <= CFG.MaxESPDistance then
					seen[it.m] = true
					local isLocked = (lockedCharacter == it.m)
					local e = espEntries[it.m]
					if not e then
						local bb = Instance.new("BillboardGui", playerGui)
						bb.Adornee = it.r
						bb.Size = UDim2.fromOffset(112, 26)
						bb.StudsOffset = Vector3.new(0, 2.7, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = CFG.MaxESPDistance
						local lbl = Instance.new("TextLabel", bb)
						lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), THEME.PanelBg, 0.18
						lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextWrapped = pal.Text, Enum.Font.GothamBold, 9.5, true
						styleLabelSharp(lbl)
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 7)
						local lStroke = Instance.new("UIStroke", lbl)
						lStroke.Thickness = 1
						lStroke.Transparency = 0.2
						local hl = Instance.new("Highlight", it.m)
						hl.Adornee, hl.FillTransparency, hl.OutlineTransparency = it.m, 0.85, 0.22
						e = {
							bb = bb, lbl = lbl, lStroke = lStroke, hl = hl,
							lastHp = -1, lastDist = -10, lastLocked = nil, lastColorMode = nil
						}
						espEntries[it.m] = e
					end
					if e.bb.Adornee ~= it.r then
						e.bb.Adornee = it.r
					end
					e.bb.MaxDistance = CFG.MaxESPDistance
					e.bb.Enabled = CFG.ShowESPText
					local hpRounded = math.floor(it.h.Health)
					local distRounded = math.floor(d)
					local stateChanged = (e.lastLocked ~= isLocked) or (e.lastColorMode ~= CFG.ESPColorMode)
					local infoChanged = stateChanged or (math.abs(hpRounded - e.lastHp) >= 1) or (math.abs(distRounded - e.lastDist) >= 2)
					if CFG.ShowESPText and infoChanged then
						local activeCol = isLocked and pal.Locked or pal.Text
						e.lbl.TextColor3 = activeCol
						if e.lStroke then e.lStroke.Color = isLocked and pal.Locked or pal.Normal end
						e.lbl.Text = string.format("%s%s\n%s HP | %.0fm", shortNameCompact(it.n, 13), isLocked and " *" or "", formatHpCompact(hpRounded), distRounded)
						e.lastHp = hpRounded
						e.lastDist = distRounded
						e.lastLocked = isLocked
						e.lastColorMode = CFG.ESPColorMode
					end
					e.hl.Enabled = CFG.ShowHighlight
					if stateChanged then
						e.hl.FillColor = isLocked and pal.Locked or pal.Normal
						e.hl.OutlineColor = isLocked and pal.Locked or pal.Normal
					end
				end
			end
			updateLootESP(root)
			updateIslandESP(root)
		else
			clearLootESP()
			clearIslandESP()
		end
		for m, e in pairs(espEntries) do
			if not seen[m] or not m.Parent or isUnloaded then
				if e.bb then pcall(function() e.bb:Destroy() end) end
				if e.hl then pcall(function() e.hl:Destroy() end) end
				espEntries[m] = nil
			end
		end
	end

	trackConn(player.Idled:Connect(function()
		if isUnloaded or not CFG.AntiAfkEnabled then return end
		pcall(function()
			local cam = getCamera()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.zero, cam and cam.CFrame or CFrame.new())
		end)
	end))

	local bubbleBtn = Instance.new("TextButton")
	bubbleBtn.Size = UDim2.fromOffset(54, 54)
	bubbleBtn.Position = savedBubblePos
	bubbleBtn.BackgroundColor3 = THEME.PanelBg
	bubbleBtn.BackgroundTransparency = 0.06
	bubbleBtn.TextColor3 = THEME.BrightPink
	bubbleBtn.Font = Enum.Font.GothamBold
	bubbleBtn.TextSize = 11.5
	bubbleBtn.Text = "ARI"
	bubbleBtn.ZIndex = 10
	styleLabelSharp(bubbleBtn)
	bubbleBtn.Parent = hudGui
	Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
	local bStroke = Instance.new("UIStroke", bubbleBtn)
	bStroke.Color = THEME.AccentPink; bStroke.Thickness = 2; bStroke.Transparency = 0.08

	local function clampBubble(pos)
		local cam = getCamera()
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return UDim2.fromOffset(
			math.clamp(pos.X.Offset + (pos.X.Scale * vp.X), 10, math.max(10, vp.X - 64)),
			math.clamp(pos.Y.Offset + (pos.Y.Scale * vp.Y), 10, math.max(10, vp.Y - 64))
		)
	end

	local function applyBubblePos()
		if isUnloaded or not bubbleBtn then return end
		savedBubblePos = clampBubble(savedBubblePos)
		bubbleBtn.Position = savedBubblePos
	end

	local hubWrapper = Instance.new("Frame")
	hubWrapper.Name = "AriBananaMaruPinkHub"
	hubWrapper.BackgroundTransparency = 1
	hubWrapper.Visible = isExpanded
	hubWrapper.ZIndex = 5
	hubWrapper.Parent = hudGui

	local floatingTitle = Instance.new("TextLabel")
	floatingTitle.Name = "FloatingTitle"
	floatingTitle.Size = UDim2.new(1, 0, 0, 24)
	floatingTitle.Position = UDim2.fromOffset(0, 0)
	floatingTitle.BackgroundTransparency = 1
	floatingTitle.Text = HUB_TITLE
	floatingTitle.TextColor3 = THEME.BrightPink
	floatingTitle.Font = Enum.Font.GothamBold
	floatingTitle.TextSize = 14
	styleLabelSharp(floatingTitle)
	floatingTitle.Parent = hubWrapper

	local closeMiniBtn = Instance.new("TextButton")
	closeMiniBtn.Name = "MinimizeTopBtn"
	closeMiniBtn.Size = UDim2.fromOffset(22, 22)
	closeMiniBtn.Position = UDim2.new(1, -24, 0, 1)
	closeMiniBtn.BackgroundColor3 = THEME.PanelBg
	closeMiniBtn.BackgroundTransparency = 0.10
	closeMiniBtn.TextColor3 = THEME.BrightPink
	closeMiniBtn.Font = Enum.Font.GothamBold
	closeMiniBtn.TextSize = 13
	closeMiniBtn.Text = "—"
	styleLabelSharp(closeMiniBtn)
	closeMiniBtn.Parent = hubWrapper
	Instance.new("UICorner", closeMiniBtn).CornerRadius = UDim.new(0, 6)
	local cStroke = Instance.new("UIStroke", closeMiniBtn)
	cStroke.Color = THEME.BorderPink; cStroke.Thickness = 1

	local leftPanel = Instance.new("Frame")
	leftPanel.Name = "LeftSidebar"
	leftPanel.BackgroundColor3 = THEME.PanelBg
	leftPanel.BackgroundTransparency = 0.08
	leftPanel.BorderSizePixel = 0
	leftPanel.Parent = hubWrapper
	Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0, 8)
	local leftStroke = Instance.new("UIStroke", leftPanel)
	leftStroke.Color = THEME.BorderPink; leftStroke.Thickness = 1.1; leftStroke.Transparency = 0.25

	local searchBox = Instance.new("TextBox")
	searchBox.Name = "SearchBox"
	searchBox.Size = UDim2.new(1, -12, 0, 28)
	searchBox.Position = UDim2.fromOffset(6, 6)
	searchBox.BackgroundColor3 = THEME.InputBg
	searchBox.BackgroundTransparency = 0.08
	searchBox.TextColor3 = THEME.TextWhite
	searchBox.PlaceholderColor3 = THEME.TextMuted
	searchBox.PlaceholderText = "🔍 Tìm chức năng..."
	searchBox.Font = Enum.Font.GothamBold
	searchBox.TextSize = 11
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.Parent = leftPanel
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
	local sPad = Instance.new("UIPadding", searchBox)
	sPad.PaddingLeft = UDim.new(0, 8); sPad.PaddingRight = UDim.new(0, 6)
	local sStroke = Instance.new("UIStroke", searchBox)
	sStroke.Color = THEME.BorderPink; sStroke.Thickness = 1; sStroke.Transparency = 0.45

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Name = "TabScroll"
	tabScroll.Position = UDim2.fromOffset(4, 38)
	tabScroll.Size = UDim2.new(1, -8, 1, -44)
	tabScroll.BackgroundTransparency = 1
	tabScroll.BorderSizePixel = 0
	tabScroll.ScrollBarThickness = 2
	tabScroll.ScrollBarImageColor3 = THEME.AccentPink
	tabScroll.CanvasSize = UDim2.fromOffset(0, 0)
	tabScroll.Parent = leftPanel

	local tabLayout = Instance.new("UIListLayout", tabScroll)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 2)

	local rightPanel = Instance.new("Frame")
	rightPanel.Name = "RightContentPanel"
	rightPanel.BackgroundColor3 = THEME.PanelBg
	rightPanel.BackgroundTransparency = 0.08
	rightPanel.BorderSizePixel = 0
	rightPanel.Parent = hubWrapper
	Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 8)
	local rightStroke = Instance.new("UIStroke", rightPanel)
	rightStroke.Color = THEME.BorderPink; rightStroke.Thickness = 1.1; rightStroke.Transparency = 0.25

	local rightHeader = Instance.new("Frame")
	rightHeader.Name = "RightHeader"
	rightHeader.Size = UDim2.new(1, 0, 0, 32)
	rightHeader.BackgroundTransparency = 1
	rightHeader.Parent = rightPanel

	local rightHeaderTitle = Instance.new("TextLabel")
	rightHeaderTitle.Size = UDim2.new(1, -40, 1, 0)
	rightHeaderTitle.Position = UDim2.fromOffset(12, 0)
	rightHeaderTitle.BackgroundTransparency = 1
	rightHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
	rightHeaderTitle.TextColor3 = THEME.SoftPink
	rightHeaderTitle.Font = Enum.Font.GothamBold
	rightHeaderTitle.TextSize = 13
	rightHeaderTitle.Text = "Cày"
	styleLabelSharp(rightHeaderTitle)
	rightHeaderTitle.Parent = rightHeader

	local rightSearchIcon = Instance.new("TextButton")
	rightSearchIcon.Size = UDim2.fromOffset(26, 26)
	rightSearchIcon.Position = UDim2.new(1, -30, 0.5, -13)
	rightSearchIcon.BackgroundTransparency = 1
	rightSearchIcon.TextColor3 = THEME.BrightPink
	rightSearchIcon.Font = Enum.Font.GothamBold
	rightSearchIcon.TextSize = 13
	rightSearchIcon.Text = "🔍"
	rightSearchIcon.Parent = rightHeader
	trackConn(rightSearchIcon.MouseButton1Click:Connect(function()
		searchBox:CaptureFocus()
	end))

	local rightDivider = Instance.new("Frame")
	rightDivider.Size = UDim2.new(1, -16, 0, 1)
	rightDivider.Position = UDim2.fromOffset(8, 32)
	rightDivider.BackgroundColor3 = THEME.BorderPink
	rightDivider.BackgroundTransparency = 0.45
	rightDivider.BorderSizePixel = 0
	rightDivider.Parent = rightPanel

	local rightScroll = Instance.new("ScrollingFrame")
	rightScroll.Name = "RightScroll"
	rightScroll.Position = UDim2.fromOffset(0, 35)
	rightScroll.Size = UDim2.new(1, 0, 1, -39)
	rightScroll.BackgroundTransparency = 1
	rightScroll.BorderSizePixel = 0
	rightScroll.ScrollBarThickness = 3
	rightScroll.ScrollBarImageColor3 = THEME.AccentPink
	rightScroll.CanvasSize = UDim2.fromOffset(0, 0)
	rightScroll.Parent = rightPanel

	local rightLayout = Instance.new("UIListLayout", rightScroll)
	rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rightLayout.Padding = UDim.new(0, 6)

	local rightPad = Instance.new("UIPadding", rightScroll)
	rightPad.PaddingTop = UDim.new(0, 4)
	rightPad.PaddingBottom = UDim.new(0, 10)
	rightPad.PaddingLeft = UDim.new(0, 10)
	rightPad.PaddingRight = UDim.new(0, 10)

	local TABS = {
		{ id = "STATUS", title = "Trạng thái và máy chủ" },
		{ id = "PLAYER", title = "Nhân vật & Haki" },
		{ id = "FARM_CFG", title = "Cài đặt cày" },
		{ id = "SKILLS", title = "Chọn và giữ kỹ năng" },
		{ id = "FARM", title = "Cày & Mastery" },
		{ id = "COMBO_SEA", title = "Sea Event / Levi / Kitsune" },
		{ id = "OTHER_FARM", title = "Vũ khí & Chuyển Sea" },
		{ id = "FRUIT_RAID", title = "Trái Ác Quỷ & Auto Raid" },
		{ id = "RACE_V4", title = "Tộc V1→V4 & Stats" },
		{ id = "TP_SHOP", title = "Dịch chuyển & Shop nhanh" },
		{ id = "ESP_PVP", title = "ESP & PVP Aim" },
		{ id = "SYS", title = "Hệ thống & Màu hồng" },
	}

	local tabButtons = {}
	local rightRowOrder = 1

	local function clearRightContent()
		for _, child in ipairs(rightScroll:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
		rightRowOrder = 1
	end

	local function addCenteredSectionHeader(text)
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
		lbl.Size = UDim2.new(1, 0, 0, 22)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = THEME.BrightPink
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.Text = text
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		styleLabelSharp(lbl)
		lbl.Parent = rightScroll
	end

	local function addInfoRow(labelText, valueText, valueColor)
		local row = Instance.new("Frame")
		row.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = THEME.RowBg
		row.BackgroundTransparency = 0.1
		row.BorderSizePixel = 0
		row.Parent = rightScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.55, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.TextWhite
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0.42, -12, 1, 0)
		val.Position = UDim2.new(0.58, 0, 0, 0)
		val.BackgroundTransparency = 1
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.TextColor3 = valueColor or THEME.BrightPink
		val.Font = Enum.Font.GothamBold
		val.TextSize = 11.5
		val.Text = tostring(valueText)
		styleLabelSharp(val)
		val.Parent = row
	end

	local function addNumberRow(labelText, valueText, onStep)
		local row = Instance.new("Frame")
		row.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundColor3 = THEME.RowBg
		row.BackgroundTransparency = 0.1
		row.BorderSizePixel = 0
		row.Parent = rightScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -138, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.TextWhite
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local boxBtn = Instance.new("TextButton")
		boxBtn.Size = UDim2.fromOffset(118, 24)
		boxBtn.Position = UDim2.new(1, -126, 0.5, -12)
		boxBtn.BackgroundColor3 = THEME.InputBg
		boxBtn.BackgroundTransparency = 0.05
		boxBtn.TextColor3 = THEME.SoftPink
		boxBtn.Font = Enum.Font.GothamBold
		boxBtn.TextSize = 11.5
		boxBtn.Text = tostring(valueText)
		styleLabelSharp(boxBtn)
		boxBtn.Parent = row
		Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 6)
		local bSt = Instance.new("UIStroke", boxBtn)
		bSt.Color = THEME.BorderPink; bSt.Thickness = 1; bSt.Transparency = 0.45
		trackConn(boxBtn.MouseButton1Click:Connect(onStep))
	end

	local function addCycleRow(labelText, currentValText, onCycle)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundColor3 = THEME.RowBg
		row.BackgroundTransparency = 0.1
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = rightScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -136, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.TextWhite
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.fromOffset(110, 22)
		valLbl.Position = UDim2.new(1, -134, 0.5, -11)
		valLbl.BackgroundTransparency = 1
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = THEME.BrightPink
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 10.5
		valLbl.Text = tostring(currentValText)
		styleLabelSharp(valLbl)
		valLbl.Parent = row

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Size = UDim2.fromOffset(18, 22)
		arrowLbl.Position = UDim2.new(1, -22, 0.5, -11)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.TextColor3 = THEME.SoftPink
		arrowLbl.Font = Enum.Font.GothamBold
		arrowLbl.TextSize = 14
		arrowLbl.Text = ">"
		styleLabelSharp(arrowLbl)
		arrowLbl.Parent = row

		trackConn(row.MouseButton1Click:Connect(onCycle))
	end

	local function addCheckRow(labelText, isChecked, onToggle)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundColor3 = isChecked and THEME.RowHoverBg or THEME.RowBg
		row.BackgroundTransparency = 0.1
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = rightScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -46, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.TextWhite
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(19, 19)
		box.Position = UDim2.new(1, -30, 0.5, -9)
		box.BackgroundColor3 = isChecked and THEME.AccentPink or THEME.InputBg
		box.BackgroundTransparency = isChecked and 0.05 or 0.15
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		local boxSt = Instance.new("UIStroke", box)
		boxSt.Color = THEME.BrightPink
		boxSt.Thickness = 1.4
		boxSt.Transparency = 0.1

		local tick = Instance.new("TextLabel")
		tick.Size = UDim2.fromScale(1, 1)
		tick.BackgroundTransparency = 1
		tick.TextColor3 = THEME.TextWhite
		tick.Font = Enum.Font.GothamBold
		tick.TextSize = 12
		tick.Text = isChecked and "✓" or ""
		styleLabelSharp(tick)
		tick.Parent = box

		trackConn(row.MouseButton1Click:Connect(onToggle))
	end

	local refreshUI, cycleNext, toggleCombo, skyEvade, unloadHub

	local function toggleAim()
		if isUnloaded then return end
		CFG.AimEnabled = not CFG.AimEnabled
		table.clear(skippedTargets)
		if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(false) or findTarget(true, true))
		elseif not isActiveFarmOrSeaEnabled() then
			setTarget(nil)
		end
		updateFOV()
		refreshUI()
	end

	local function applyBfMode(mode, preferredTarget)
		if isUnloaded then return end
		if mode == "PVP" then
			CFG.BfMode = "PVP"
		elseif mode == "SEA_EVENT" then
			CFG.BfMode = "SEA_EVENT"
		elseif mode == "RAID" then
			CFG.BfMode = "RAID"
		else
			CFG.BfMode = "FARM"
		end
		table.clear(skippedTargets)
		if CFG.BfMode == "FARM" or CFG.BfMode == "SEA_EVENT" or CFG.BfMode == "RAID" then
			CFG.AimNPCs = true
			CFG.IncludeNPCs = true
			if CFG.BfMode == "SEA_EVENT" and CFG.FarmTargetMode == "NEAREST" then
				CFG.FarmTargetMode = "SEA_BEAST"
			end
			CFG.AimPriorityMode = "DISTANCE"
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, CFG.FarmRadius)
			CFG.FOVRadius = math.clamp(math.max(CFG.FOVRadius, 320), CFG.MinFOVRadius, CFG.MaxFOVRadius)
		else
			CFG.AutoFarmStart = false
			CFG.AutoMasteryEnabled = false
			CFG.AutoSeaEventFarm = false
			CFG.AutoFruitRaidEvent = false
			CFG.AutoNextRaidIsland = false
			CFG.AimPlayers = true
			CFG.IncludePlayers = true
			clearSafeFarmAnchor()
			CFG.AimPriorityMode = "FOV"
			local p = PRESETS[CFG.ActivePreset] or PRESETS.CLOSE
			CFG.MaxAimDistance = p.MaxAimDistance
			CFG.FOVRadius = p.FOVRadius
		end
		if isLocalInSafeZone(player.Character, true) then
			setTarget(nil)
		elseif preferredTarget and isCharacterAlive(preferredTarget) and not (CFG.DisableAimInSafeZone and isCharacterInSafeZone(preferredTarget)) then
			CFG.AimEnabled = true
			setTarget(preferredTarget)
		elseif CFG.AimEnabled or isActiveFarmOrSeaEnabled() or (isExecutingSkill and CFG.FullSkillAimAllTools) then
			setTarget(findTarget(false) or findTarget(true, true))
		else
			setTarget(nil)
		end
		updateFOV()
		updateESP()
		refreshUI()
	end

	local function cycleBfMode()
		local idx = 1
		for i, mode in ipairs(BF_MODE_ORDER) do
			if mode == CFG.BfMode then
				idx = i
				break
			end
		end
		applyBfMode(BF_MODE_ORDER[(idx % #BF_MODE_ORDER) + 1])
	end

	local function cycleWeaponType()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(WEAPON_TYPE_ORDER) do
			if mode == CFG.WeaponTypeMode then
				idx = i
				break
			end
		end
		CFG.WeaponTypeMode = WEAPON_TYPE_ORDER[(idx % #WEAPON_TYPE_ORDER) + 1]
		CFG.LastEquipClock = 0
		refreshUI()
	end

	local function cycleMasteryWeapon()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(WEAPON_TYPE_ORDER) do
			if mode == CFG.MasteryWeaponMode then
				idx = i
				break
			end
		end
		CFG.MasteryWeaponMode = WEAPON_TYPE_ORDER[(idx % #WEAPON_TYPE_ORDER) + 1]
		CFG.LastEquipClock = 0
		refreshUI()
	end

	local function cycleMasteryHp()
		if isUnloaded then return end
		local idx = 1
		for i, hp in ipairs(MASTERY_HP_PRESETS) do
			if hp == CFG.MasteryHpPercent then
				idx = i
				break
			end
		end
		CFG.MasteryHpPercent = MASTERY_HP_PRESETS[(idx % #MASTERY_HP_PRESETS) + 1]
		refreshUI()
	end

	local function cycleRaidChip()
		if isUnloaded then return end
		local idx = 1
		for i, chip in ipairs(RAID_CHIP_ORDER) do
			if chip == CFG.RaidChipMode then
				idx = i
				break
			end
		end
		CFG.RaidChipMode = RAID_CHIP_ORDER[(idx % #RAID_CHIP_ORDER) + 1]
		refreshUI()
	end

	local function cycleRaceTarget()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(RACE_TARGET_ORDER) do
			if mode == CFG.RaceTargetMode then
				idx = i
				break
			end
		end
		CFG.RaceTargetMode = RACE_TARGET_ORDER[(idx % #RACE_TARGET_ORDER) + 1]
		refreshUI()
	end

	local function cycleRaceStage()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(RACE_STAGE_ORDER) do
			if mode == CFG.RaceStageMode then
				idx = i
				break
			end
		end
		CFG.RaceStageMode = RACE_STAGE_ORDER[(idx % #RACE_STAGE_ORDER) + 1]
		refreshUI()
	end

	local function cycleStatBuild()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(STAT_BUILD_ORDER) do
			if mode == CFG.StatBuildMode then
				idx = i
				break
			end
		end
		CFG.StatBuildMode = STAT_BUILD_ORDER[(idx % #STAT_BUILD_ORDER) + 1]
		refreshUI()
	end

	local function cycleFarmTargetMode()
		if isUnloaded then return end
		local idx = 1
		for i, m in ipairs(FARM_TARGET_ORDER) do
			if m == CFG.FarmTargetMode then
				idx = i
				break
			end
		end
		CFG.FarmTargetMode = FARM_TARGET_ORDER[(idx % #FARM_TARGET_ORDER) + 1]
		if CFG.BfMode ~= "PVP" and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(true) or findTarget(false))
		end
		refreshUI()
	end

	local function cycleFarmPosMode()
		if isUnloaded then return end
		local idx = 1
		for i, m in ipairs(FARM_POS_ORDER) do
			if m == CFG.FarmPosMode then
				idx = i
				break
			end
		end
		CFG.FarmPosMode = FARM_POS_ORDER[(idx % #FARM_POS_ORDER) + 1]
		refreshUI()
	end

	local function cycleFarmRadius()
		if isUnloaded then return end
		local idx = 1
		for i, r in ipairs(FARM_RADIUS_PRESETS) do
			if r == CFG.FarmRadius then
				idx = i
				break
			end
		end
		CFG.FarmRadius = FARM_RADIUS_PRESETS[(idx % #FARM_RADIUS_PRESETS) + 1]
		if CFG.BfMode ~= "PVP" then
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, CFG.FarmRadius)
		end
		refreshUI()
	end

	local function cycleSafeFarmDist()
		if isUnloaded then return end
		local idx = 1
		for i, dist in ipairs(SAFE_FARM_DIST_PRESETS) do
			if dist == CFG.SafeFarmBackOffset then
				idx = i
				break
			end
		end
		CFG.SafeFarmBackOffset = SAFE_FARM_DIST_PRESETS[(idx % #SAFE_FARM_DIST_PRESETS) + 1]
		refreshUI()
	end

	local function cycleBringRadius()
		if isUnloaded then return end
		local idx = 1
		for i, rad in ipairs(BRING_RADIUS_PRESETS) do
			if rad == CFG.BringMobRadius then
				idx = i
				break
			end
		end
		CFG.BringMobRadius = BRING_RADIUS_PRESETS[(idx % #BRING_RADIUS_PRESETS) + 1]
		refreshUI()
	end

	local function unlockTarget()
		if isUnloaded then return end
		if lockedCharacter then
			skippedTargets[lockedCharacter] = true
		end
		setTarget(nil)
		delayedVel = Vector3.zero
		aimOffset = Vector3.zero
		refreshUI()
	end

	local function clearSkippedTargets()
		if isUnloaded then return end
		table.clear(skippedTargets)
		if (CFG.AimEnabled or isActiveFarmOrSeaEnabled()) and not isLocalInSafeZone(player.Character, true) and (not lockedCharacter or not lockedCharacter.Parent) then
			setTarget(findTarget(false) or findTarget(false, true))
		end
		refreshUI()
	end

	local function applyPreset(name)
		local p = PRESETS[name]
		if not p then return end
		CFG.ActivePreset = name
		for k, v in pairs(p) do if CFG[k] ~= nil then CFG[k] = v end end
		if CFG.BfMode ~= "PVP" then
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, CFG.FarmRadius)
			CFG.FOVRadius = math.clamp(math.max(CFG.FOVRadius, 320), CFG.MinFOVRadius, CFG.MaxFOVRadius)
		end
		updateFOV(); refreshUI()
	end

	local function cyclePreset()
		local idx = 1
		for i, name in ipairs(PRESET_ORDER) do
			if name == CFG.ActivePreset then
				idx = i
				break
			end
		end
		applyPreset(PRESET_ORDER[(idx % #PRESET_ORDER) + 1])
	end

	local function cycleEnemiesFolder()
		if isUnloaded then return end
		local idx = 1
		for i, name in ipairs(ENEMY_FOLDER_CANDIDATES) do
			if name == CFG.EnemiesFolderName then
				idx = i
				break
			end
		end
		CFG.EnemiesFolderName = ENEMY_FOLDER_CANDIDATES[(idx % #ENEMY_FOLDER_CANDIDATES) + 1]
		if (CFG.AimEnabled or isActiveFarmOrSeaEnabled()) and CFG.AimNPCs and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(true) or findTarget(false))
		end
		updateESP()
		refreshUI()
	end

	local function cycleAimPriority()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(AIM_PRIORITY_ORDER) do
			if mode == CFG.AimPriorityMode then
				idx = i
				break
			end
		end
		CFG.AimPriorityMode = AIM_PRIORITY_ORDER[(idx % #AIM_PRIORITY_ORDER) + 1]
		if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(true) or findTarget(false))
		end
		refreshUI()
	end

	local function cycleAimPart()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(AIM_PART_ORDER) do
			if mode == CFG.AimPartMode then
				idx = i
				break
			end
		end
		CFG.AimPartMode = AIM_PART_ORDER[(idx % #AIM_PART_ORDER) + 1]
		if (CFG.AimEnabled or isActiveFarmOrSeaEnabled()) and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(true) or findTarget(false))
		end
		updateLockIndicator()
		refreshUI()
	end

	local function cycleAimSmooth()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(AIM_SMOOTH_ORDER) do
			if mode == CFG.AimSmoothMode then
				idx = i
				break
			end
		end
		CFG.AimSmoothMode = AIM_SMOOTH_ORDER[(idx % #AIM_SMOOTH_ORDER) + 1]
		refreshUI()
	end

	local function cycleLeadMode()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(LEAD_MODE_ORDER) do
			if mode == CFG.LeadMode then
				idx = i
				break
			end
		end
		CFG.LeadMode = LEAD_MODE_ORDER[(idx % #LEAD_MODE_ORDER) + 1]
		refreshUI()
	end

	local function cycleAimOffset()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(AIM_OFFSET_ORDER) do
			if mode == CFG.AimOffsetMode then
				idx = i
				break
			end
		end
		CFG.AimOffsetMode = AIM_OFFSET_ORDER[(idx % #AIM_OFFSET_ORDER) + 1]
		if CFG.AimOffsetMode == "OFF" then
			aimOffset = Vector3.zero
		end
		refreshUI()
	end

	local function cycleEspRange()
		if isUnloaded then return end
		local idx = 1
		for i, dist in ipairs(ESP_RANGE_PRESETS) do
			if dist == CFG.MaxESPDistance then
				idx = i
				break
			end
		end
		CFG.MaxESPDistance = ESP_RANGE_PRESETS[(idx % #ESP_RANGE_PRESETS) + 1]
		updateESP()
		refreshUI()
	end

	local function cycleEspColor()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(ESP_COLOR_ORDER) do
			if mode == CFG.ESPColorMode then
				idx = i
				break
			end
		end
		CFG.ESPColorMode = ESP_COLOR_ORDER[(idx % #ESP_COLOR_ORDER) + 1]
		updateESP()
		refreshUI()
	end

	local function cycleFovColor()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(FOV_COLOR_ORDER) do
			if mode == CFG.FOVColorMode then
				idx = i
				break
			end
		end
		CFG.FOVColorMode = FOV_COLOR_ORDER[(idx % #FOV_COLOR_ORDER) + 1]
		updateFOV()
		refreshUI()
	end

	local function cycleTracerColor()
		if isUnloaded then return end
		local idx = 1
		for i, mode in ipairs(TRACER_COLOR_ORDER) do
			if mode == CFG.TracerColorMode then
				idx = i
				break
			end
		end
		CFG.TracerColorMode = TRACER_COLOR_ORDER[(idx % #TRACER_COLOR_ORDER) + 1]
		updateTracer2D()
		refreshUI()
	end

	local function applyHubLayout()
		if isUnloaded or not hubWrapper then return end
		local cam = getCamera()
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local totalW = math.clamp(vp.X - 44, 340, 560)
		local totalH = math.clamp(vp.Y - 82, 235, 380)
		local leftW = math.clamp(math.floor(totalW * 0.34), 125, 185)

		hubWrapper.Size = UDim2.fromOffset(totalW, totalH)
		hubWrapper.Position = UDim2.fromOffset(
			math.floor((vp.X - totalW) * 0.5),
			math.floor((vp.Y - totalH) * 0.5)
		)

		leftPanel.Position = UDim2.fromOffset(0, 26)
		leftPanel.Size = UDim2.new(0, leftW, 1, -26)

		rightPanel.Position = UDim2.fromOffset(leftW + 6, 26)
		rightPanel.Size = UDim2.new(1, -(leftW + 6), 1, -26)

		tabScroll.CanvasSize = UDim2.fromOffset(0, (#TABS * 32) + 8)
	end

	local function getTabTitleById(id)
		for _, t in ipairs(TABS) do
			if t.id == id then return t.title end
		end
		return "Cày"
	end

	local function rebuildRightItems()
		if isUnloaded then return end
		clearRightContent()
		local q = string.lower(string.gsub(searchQuery or "", "^%s*(.-)%s*$", "%1"))
		local searching = (#q > 0)
		rightHeaderTitle.Text = searching and "Kết quả tìm kiếm" or getTabTitleById(activeTab)

		local inSafe = CFG.DisableAimInSafeZone and isLocalInSafeZone(player.Character, false)
		local lvNow = getPlayerLevel()
		local tierNow = getCurrentQuestTier()
		local raceNow = getPlayerRaceName()
		local tpSel = TELEPORT_LOCATIONS[CFG.SelectedTeleportIdx] or TELEPORT_LOCATIONS[1]
		local shopSel = SHOP_ITEMS[CFG.SelectedShopIdx] or SHOP_ITEMS[1]

		local items = {
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Trạng thái script", val = "ĐÃ KÍCH HOẠT v1.5", col = THEME.BrightPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Chế độ hoạt động", val = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode, col = THEME.BrightPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Tộc hiện tại & Cấp độ",
				val = string.format("%s | Lv.%d", raceNow, lvNow),
				col = THEME.SoftPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Quest & Raid",
				val = string.format("%s | %s", tierNow and tierNow.mob or "N/A", CFG.RaidChipMode),
				col = THEME.BrightPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Vùng an toàn",
				val = inSafe and "TRONG SAFE-ZONE" or "NGOÀI SAFE-ZONE",
				col = inSafe and THEME.BrightPink or THEME.AccentPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Mục tiêu đang khóa",
				val = lockedCharacter and shortNameCompact(lockedCharacter.Name, 14) or "Không có",
				col = THEME.TextWhite
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Người chơi trong server",
				val = tostring(#Players:GetPlayers()),
				col = THEME.BrightPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "cycle",
				label = "Đổi máy chủ thường (Server Hop)", val = serverHopBusy and "ĐANG ĐỔI" or "ĐỔI SERVER",
				cb = function() hopServer(false) end
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "cycle",
				label = "Đổi máy chủ ít người (Low Server)", val = serverHopBusy and "ĐANG ĐỔI" or "LOW SERVER",
				cb = function() hopServer(true) end
			},

			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "cycle",
				label = "Chọn kiểu cày:", val = FARM_TARGET_LABELS[CFG.FarmTargetMode] or CFG.FarmTargetMode,
				cb = cycleFarmTargetMode
			},
			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "num",
				label = "Bán kính cày quanh nhân vật", val = CFG.FarmRadius, cb = cycleFarmRadius
			},
			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "check",
				label = "Bỏ qua Katakuri", val = CFG.IgnoreKatakuri,
				cb = function() CFG.IgnoreKatakuri = not CFG.IgnoreKatakuri; refreshUI() end
			},
			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "check",
				label = "Tự nhận nhiệm vụ Katakuri / Xương", val = CFG.AutoQuestKatakuriBone,
				cb = function() CFG.AutoQuestKatakuriBone = not CFG.AutoQuestKatakuriBone; refreshUI() end
			},
			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "check",
				label = "Tự nhận nhiệm vụ theo cấp (Auto Quest)", val = CFG.AutoQuestEnabled,
				cb = function() CFG.AutoQuestEnabled = not CFG.AutoQuestEnabled; refreshUI() end
			},
			{
				tab = "FARM", section = "Cày cấp & Boss (Banana)", kind = "check",
				label = "Bắt đầu cày (Auto Farm)", val = CFG.AutoFarmStart,
				cb = function()
					CFG.AutoFarmStart = not CFG.AutoFarmStart
					if CFG.AutoFarmStart then
						applyBfMode("FARM")
						if not isLocalInSafeZone(player.Character, true) then
							setTarget(findTarget(false) or findTarget(true, true))
						end
					else
						clearSafeFarmAnchor()
						if not CFG.AimEnabled and not CFG.AutoSeaEventFarm and not CFG.AutoFruitRaidEvent and not CFG.AutoMasteryEnabled then
							setTarget(nil)
						end
					end
					updateFOV()
					refreshUI()
				end
			},
			{
				tab = "FARM", section = "Auto Mastery (Cày thông thạo)", kind = "cycle",
				label = "Vũ khí kết liễu cày Mastery:", val = WEAPON_TYPE_LABELS[CFG.MasteryWeaponMode] or CFG.MasteryWeaponMode,
				cb = cycleMasteryWeapon
			},
			{
				tab = "FARM", section = "Auto Mastery (Cày thông thạo)", kind = "num",
				label = "Đổi sang vũ khí Mastery khi quái dưới % HP", val = tostring(CFG.MasteryHpPercent) .. "%",
				cb = cycleMasteryHp
			},
			{
				tab = "FARM", section = "Auto Mastery (Cày thông thạo)", kind = "check",
				label = "Bật Auto Farm Mastery", val = CFG.AutoMasteryEnabled,
				cb = function()
					CFG.AutoMasteryEnabled = not CFG.AutoMasteryEnabled
					if CFG.AutoMasteryEnabled then
						CFG.FarmTargetMode = "MASTERY"
						applyBfMode("FARM")
						if not isLocalInSafeZone(player.Character, true) then
							setTarget(findTarget(false) or findTarget(true, true))
						end
					end
					refreshUI()
				end
			},

			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "cycle",
				label = "Vị trí đứng đánh quái", val = FARM_POS_LABELS[CFG.FarmPosMode] or CFG.FarmPosMode,
				cb = cycleFarmPosMode
			},
			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "num",
				label = "Khoảng cách trên đầu / sau (studs)", val = CFG.SafeFarmBackOffset, cb = cycleSafeFarmDist
			},
			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "check",
				label = "Giữ neo vị trí khi Farm / Sea / Raid", val = CFG.SafeFarmEnabled,
				cb = function()
					CFG.SafeFarmEnabled = not CFG.SafeFarmEnabled
					if not CFG.SafeFarmEnabled then clearSafeFarmAnchor() end
					refreshUI()
				end
			},
			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "check",
				label = "Gom quái quanh mục tiêu (Bring Mob)", val = CFG.BringMobEnabled,
				cb = function() CFG.BringMobEnabled = not CFG.BringMobEnabled; refreshUI() end
			},
			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "num",
				label = "Bán kính gom quái (m)", val = CFG.BringMobRadius, cb = cycleBringRadius
			},
			{
				tab = "FARM_CFG", section = "Cài đặt vị trí & Gom quái", kind = "cycle",
				label = "Thư mục NPC / Quái", val = CFG.EnemiesFolderName, cb = cycleEnemiesFolder
			},

			{
				tab = "COMBO_SEA", section = "Sea Event · Leviathan · Kitsune · Mirage", kind = "cycle",
				label = "Mục tiêu Sea / Event:", val = FARM_TARGET_LABELS[CFG.FarmTargetMode] or CFG.FarmTargetMode,
				cb = cycleFarmTargetMode
			},
			{
				tab = "COMBO_SEA", section = "Sea Event · Leviathan · Kitsune · Mirage", kind = "check",
				label = "Bắt đầu Farm Sea Event (SB / Shark / Leviathan)", val = CFG.AutoSeaEventFarm,
				cb = function()
					CFG.AutoSeaEventFarm = not CFG.AutoSeaEventFarm
					if CFG.AutoSeaEventFarm then
						CFG.WalkOnWaterEnabled = true
						applyBfMode("SEA_EVENT")
						if not isLocalInSafeZone(player.Character, true) then
							setTarget(findTarget(false) or findTarget(true, true))
						end
					else
						clearSafeFarmAnchor()
						if not CFG.AimEnabled and not CFG.AutoFarmStart and not CFG.AutoFruitRaidEvent then
							setTarget(nil)
						end
					end
					updateWater()
					updateFOV()
					refreshUI()
				end
			},
			{
				tab = "COMBO_SEA", section = "Sea Event · Leviathan · Kitsune · Mirage", kind = "check",
				label = "Tự tìm Kitsune / Mirage / Prehistoric & nhặt Ember", val = CFG.AutoKitsuneMirageCollect,
				cb = function() CFG.AutoKitsuneMirageCollect = not CFG.AutoKitsuneMirageCollect; refreshUI() end
			},
			{
				tab = "COMBO_SEA", section = "Sea Event · Leviathan · Kitsune · Mirage", kind = "check",
				label = "Đi trên mặt nước khi cày Sea", val = CFG.WalkOnWaterEnabled,
				cb = function() CFG.WalkOnWaterEnabled = not CFG.WalkOnWaterEnabled; updateWater(); refreshUI() end
			},
			{
				tab = "COMBO_SEA", section = "Cày kết hợp Combo", kind = "cycle",
				label = "Chạy / Dừng chuỗi Combo kết hợp", val = isRunningCombo and "ĐANG CHẠY" or "CHẠY",
				cb = toggleCombo
			},
			{
				tab = "COMBO_SEA", section = "Cày kết hợp Combo", kind = "check",
				label = "Xoay vòng các Tool trong Combo", val = CFG.CycleToolsInCombo,
				cb = function() CFG.CycleToolsInCombo = not CFG.CycleToolsInCombo; refreshUI() end
			},
			{
				tab = "COMBO_SEA", section = "Cày kết hợp Combo", kind = "check",
				label = "Trả về Tool đầu sau Combo", val = CFG.ReturnToFirstTool,
				cb = function() CFG.ReturnToFirstTool = not CFG.ReturnToFirstTool; refreshUI() end
			},

			{
				tab = "OTHER_FARM", section = "Vũ khí & Đánh nhanh (Maru)", kind = "cycle",
				label = "Loại vũ khí ưu tiên trang bị", val = WEAPON_TYPE_LABELS[CFG.WeaponTypeMode] or CFG.WeaponTypeMode,
				cb = cycleWeaponType
			},
			{
				tab = "OTHER_FARM", section = "Vũ khí & Đánh nhanh (Maru)", kind = "check",
				label = "Tự trang bị vũ khí khi Farm/Combo", val = CFG.AutoEquipWeapon,
				cb = function() CFG.AutoEquipWeapon = not CFG.AutoEquipWeapon; refreshUI() end
			},
			{
				tab = "OTHER_FARM", section = "Vũ khí & Đánh nhanh (Maru)", kind = "check",
				label = "Đánh thường nhanh (Fast Attack)", val = CFG.AutoFastAttack,
				cb = function() CFG.AutoFastAttack = not CFG.AutoFastAttack; refreshUI() end
			},
			{
				tab = "OTHER_FARM", section = "Chuyển Sea & Treo máy", kind = "check",
				label = "Tự động mở & chuyển Sea 2 / Sea 3 theo cấp", val = CFG.AutoSecondThirdSea,
				cb = function() CFG.AutoSecondThirdSea = not CFG.AutoSecondThirdSea; refreshUI() end
			},
			{
				tab = "OTHER_FARM", section = "Chuyển Sea & Treo máy", kind = "check",
				label = "Tự hút Fruit & Rương gần", val = CFG.AutoCollectLootEnabled,
				cb = function() CFG.AutoCollectLootEnabled = not CFG.AutoCollectLootEnabled; refreshUI() end
			},
			{
				tab = "OTHER_FARM", section = "Chuyển Sea & Treo máy", kind = "check",
				label = "Chống treo máy (Anti-AFK)", val = CFG.AntiAfkEnabled,
				cb = function() CFG.AntiAfkEnabled = not CFG.AntiAfkEnabled; refreshUI() end
			},

			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "cycle",
				label = "Chọn Chip Raid:", val = CFG.RaidChipMode,
				cb = cycleRaidChip
			},
			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "check",
				label = "Tự mua Chip Raid", val = CFG.AutoBuyRaidChip,
				cb = function() CFG.AutoBuyRaidChip = not CFG.AutoBuyRaidChip; refreshUI() end
			},
			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "check",
				label = "Tự vào phòng & bấm bắt đầu Raid", val = CFG.AutoStartRaid,
				cb = function()
					CFG.AutoStartRaid = not CFG.AutoStartRaid
					if CFG.AutoStartRaid then applyBfMode("RAID") end
					refreshUI()
				end
			},
			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "check",
				label = "Tự bay qua đảo tiếp theo trong Raid", val = CFG.AutoNextRaidIsland,
				cb = function()
					CFG.AutoNextRaidIsland = not CFG.AutoNextRaidIsland
					if CFG.AutoNextRaidIsland then applyBfMode("RAID") end
					refreshUI()
				end
			},
			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "check",
				label = "Tự thức tỉnh chiêu Trái Ác Quỷ (Awaken)", val = CFG.AutoAwakenFruit,
				cb = function() CFG.AutoAwakenFruit = not CFG.AutoAwakenFruit; refreshUI() end
			},
			{
				tab = "FRUIT_RAID", section = "Auto Raid & Thức tỉnh (Banana)", kind = "info",
				label = "Trạng thái Raid", val = lastRaidStatusText, col = THEME.BrightPink
			},
			{
				tab = "FRUIT_RAID", section = "Trái Ác Quỷ (Gacha / Store / Hop)", kind = "check",
				label = "Tự quay Trái Ác Quỷ (Random Fruit)", val = CFG.AutoRandomFruit,
				cb = function() CFG.AutoRandomFruit = not CFG.AutoRandomFruit; refreshUI() end
			},
			{
				tab = "FRUIT_RAID", section = "Trái Ác Quỷ (Gacha / Store / Hop)", kind = "check",
				label = "Tự cất Trái Ác Quỷ vào kho (Store Fruit)", val = CFG.AutoStoreFruit,
				cb = function() CFG.AutoStoreFruit = not CFG.AutoStoreFruit; refreshUI() end
			},
			{
				tab = "FRUIT_RAID", section = "Trái Ác Quỷ (Gacha / Store / Hop)", kind = "check",
				label = "Tự nhặt Trái / Rương & cày Sự kiện", val = CFG.AutoFruitRaidEvent,
				cb = function()
					CFG.AutoFruitRaidEvent = not CFG.AutoFruitRaidEvent
					if CFG.AutoFruitRaidEvent then
						CFG.AutoCollectLootEnabled = true
						applyBfMode("SEA_EVENT")
						if not isLocalInSafeZone(player.Character, true) then
							setTarget(findTarget(false) or findTarget(true, true))
						end
					end
					refreshUI()
				end
			},
			{
				tab = "FRUIT_RAID", section = "Trái Ác Quỷ (Gacha / Store / Hop)", kind = "check",
				label = "Tự Hop Server nếu không có Trái rơi", val = CFG.AutoHopFruit,
				cb = function() CFG.AutoHopFruit = not CFG.AutoHopFruit; refreshUI() end
			},

			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "cycle",
				label = "Tộc mục tiêu:", val = RACE_TARGET_LABELS[CFG.RaceTargetMode] or CFG.RaceTargetMode,
				cb = cycleRaceTarget
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "cycle",
				label = "Giai đoạn nâng cấp:", val = RACE_STAGE_LABELS[CFG.RaceStageMode] or CFG.RaceStageMode,
				cb = cycleRaceStage
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "check",
				label = "Tự động hỗ trợ nâng tộc V1 -> V4", val = CFG.AutoRaceUpgrade,
				cb = function()
					CFG.AutoRaceUpgrade = not CFG.AutoRaceUpgrade
					if CFG.AutoRaceUpgrade then
						CFG.AutoHakiEnabled = true
						CFG.AutoEvadeEnabled = true
					end
					refreshUI()
				end
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "check",
				label = "Tự tìm & gạt cần Mirage / Gear", val = CFG.AutoPullMirageLever,
				cb = function() CFG.AutoPullMirageLever = not CFG.AutoPullMirageLever; refreshUI() end
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "check",
				label = "Tự chạy về đích Trial Tộc V4", val = CFG.AutoTrialV4,
				cb = function() CFG.AutoTrialV4 = not CFG.AutoTrialV4; refreshUI() end
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "check",
				label = "Tự kích hoạt đánh thức V4 (Phím Y)", val = CFG.AutoAwakenV4Skill,
				cb = function() CFG.AutoAwakenV4Skill = not CFG.AutoAwakenV4Skill; refreshUI() end
			},
			{
				tab = "RACE_V4", section = "Tự cộng chỉ số Stats (Maru)", kind = "cycle",
				label = "Kiểu cộng chỉ số (Stats):", val = STAT_BUILD_LABELS[CFG.StatBuildMode] or CFG.StatBuildMode,
				cb = cycleStatBuild
			},
			{
				tab = "RACE_V4", section = "Tự cộng chỉ số Stats (Maru)", kind = "check",
				label = "Tự cộng điểm Stats (Auto Stats)", val = CFG.AutoStatsEnabled,
				cb = function() CFG.AutoStatsEnabled = not CFG.AutoStatsEnabled; refreshUI() end
			},
			{
				tab = "RACE_V4", section = "Nâng tộc V1 -> V2 -> V3 -> V4", kind = "info",
				label = "Tiến độ hiện tại", val = lastRaceStatusText, col = THEME.BrightPink
			},

			{
				tab = "TP_SHOP", section = "Dịch chuyển nhanh Sea 1 - 2 - 3", kind = "cycle",
				label = "Chọn đảo / địa điểm:", val = tpSel.name,
				cb = function()
					CFG.SelectedTeleportIdx = (CFG.SelectedTeleportIdx % #TELEPORT_LOCATIONS) + 1
					refreshUI()
				end
			},
			{
				tab = "TP_SHOP", section = "Dịch chuyển nhanh Sea 1 - 2 - 3", kind = "cycle",
				label = "Dịch chuyển tới địa điểm đã chọn", val = "DỊCH CHUYỂN",
				cb = function()
					local target = TELEPORT_LOCATIONS[CFG.SelectedTeleportIdx]
					if target then
						teleportToCFrame(CFrame.new(target.pos))
					end
				end
			},
			{
				tab = "TP_SHOP", section = "Shop nhanh (Võ thuật / Tộc / Stats)", kind = "cycle",
				label = "Chọn vật phẩm / dịch vụ:", val = shopSel.label,
				cb = function()
					CFG.SelectedShopIdx = (CFG.SelectedShopIdx % #SHOP_ITEMS) + 1
					refreshUI()
				end
			},
			{
				tab = "TP_SHOP", section = "Shop nhanh (Võ thuật / Tộc / Stats)", kind = "cycle",
				label = "Mua / Thực hiện ngay", val = "MUA NGAY",
				cb = function()
					local item = SHOP_ITEMS[CFG.SelectedShopIdx]
					if item and item.args then
						invokeCommF(table.unpack(item.args))
					end
				end
			},

			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Tự bật Haki Vũ Trang (Buso)", val = CFG.AutoHakiEnabled,
				cb = function() CFG.AutoHakiEnabled = not CFG.AutoHakiEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Tự bật Haki Quan Sát (Ken)", val = CFG.AutoKenEnabled,
				cb = function() CFG.AutoKenEnabled = not CFG.AutoKenEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Tự kích hoạt Tộc V3/V4 (Phím T)", val = CFG.AutoRaceSkillEnabled,
				cb = function() CFG.AutoRaceSkillEnabled = not CFG.AutoRaceSkillEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Đi trên mặt nước", val = CFG.WalkOnWaterEnabled,
				cb = function() CFG.WalkOnWaterEnabled = not CFG.WalkOnWaterEnabled; updateWater(); refreshUI() end
			},
			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Tăng tốc chạy (WalkSpeed)", val = CFG.FastSpeedEnabled,
				cb = function()
					CFG.FastSpeedEnabled = not CFG.FastSpeedEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},
			{
				tab = "PLAYER", section = "Nhân vật & Haki", kind = "check",
				label = "Tăng chiều cao nhảy (Jump)", val = CFG.HighJumpEnabled,
				cb = function()
					CFG.HighJumpEnabled = not CFG.HighJumpEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},

			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Tự tung chiêu khi khóa mục tiêu", val = CFG.AutoSkillSpamEnabled,
				cb = function() CFG.AutoSkillSpamEnabled = not CFG.AutoSkillSpamEnabled; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Dùng kỹ năng Z", val = CFG.AutoSkillZ,
				cb = function() CFG.AutoSkillZ = not CFG.AutoSkillZ; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Dùng kỹ năng X", val = CFG.AutoSkillX,
				cb = function() CFG.AutoSkillX = not CFG.AutoSkillX; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Dùng kỹ năng C", val = CFG.AutoSkillC,
				cb = function() CFG.AutoSkillC = not CFG.AutoSkillC; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Dùng kỹ năng V", val = CFG.AutoSkillV,
				cb = function() CFG.AutoSkillV = not CFG.AutoSkillV; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "check",
				label = "Nhắm bám xuyên suốt khi dùng chiêu", val = CFG.FullSkillAimAllTools,
				cb = function() CFG.FullSkillAimAllTools = not CFG.FullSkillAimAllTools; refreshUI() end
			},
			{
				tab = "SKILLS", section = "Chọn và giữ kỹ năng", kind = "cycle",
				label = "Chuyển nhanh chế độ (Phím G)", val = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode,
				cb = cycleBfMode
			},

			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Bật khóa & nhắm mục tiêu (Phím F)", val = CFG.AimEnabled, cb = toggleAim
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Tự chuyển PVP khi bị đánh", val = CFG.AutoPvpOnAttackEnabled,
				cb = function() CFG.AutoPvpOnAttackEnabled = not CFG.AutoPvpOnAttackEnabled; refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Tự ngắt aim ở vùng an toàn", val = CFG.DisableAimInSafeZone,
				cb = function()
					CFG.DisableAimInSafeZone = not CFG.DisableAimInSafeZone
					lastSafeZoneCheckClock = 0
					if CFG.DisableAimInSafeZone and (isLocalInSafeZone(player.Character, true) or (lockedCharacter and isCharacterInSafeZone(lockedCharacter))) then
						setTarget(nil)
					end
					updateFOV()
					refreshUI()
				end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Cấu hình tầm & tốc đạn", val = PRESET_LABELS[CFG.ActivePreset] or CFG.ActivePreset,
				cb = cyclePreset
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "num",
				label = "Bán kính vòng FOV (px)", val = CFG.FOVRadius,
				cb = function()
					local nxt = CFG.FOVRadius + CFG.FOVStep
					if nxt > CFG.MaxFOVRadius then nxt = CFG.MinFOVRadius end
					CFG.FOVRadius = nxt
					updateFOV()
					refreshUI()
				end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Ưu tiên chọn mục tiêu", val = AIM_PRIORITY_LABELS[CFG.AimPriorityMode] or CFG.AimPriorityMode,
				cb = cycleAimPriority
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Điểm khóa trên mục tiêu", val = AIM_PART_LABELS[CFG.AimPartMode] or CFG.AimPartMode,
				cb = cycleAimPart
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Độ mượt bám mục tiêu", val = AIM_SMOOTH_LABELS[CFG.AimSmoothMode] or CFG.AimSmoothMode,
				cb = cycleAimSmooth
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Đón đầu đường đạn (Lead)", val = LEAD_MODE_LABELS[CFG.LeadMode] or CFG.LeadMode,
				cb = cycleLeadMode
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Độ lệch tâm tự nhiên", val = AIM_OFFSET_LABELS[CFG.AimOffsetMode] or CFG.AimOffsetMode,
				cb = cycleAimOffset
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Nhắm người chơi", val = CFG.AimPlayers,
				cb = function()
					CFG.AimPlayers = not CFG.AimPlayers
					if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then setTarget(findTarget(true) or findTarget(false)) end
					refreshUI()
				end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Nhắm NPC / Quái / Boss / Sea", val = CFG.AimNPCs,
				cb = function()
					CFG.AimNPCs = not CFG.AimNPCs
					if (CFG.AimEnabled or isActiveFarmOrSeaEnabled()) and not isLocalInSafeZone(player.Character, true) then setTarget(findTarget(true) or findTarget(false)) end
					refreshUI()
				end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Khóa camera theo mục tiêu", val = CFG.LockCamera,
				cb = function() CFG.LockCamera = not CFG.LockCamera; refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Xoay nhân vật theo mục tiêu", val = CFG.LockCharacterFacing,
				cb = function() CFG.LockCharacterFacing = not CFG.LockCharacterFacing; refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Tự kích hoạt vũ khí (Auto Fire)", val = CFG.AutoFireEnabled,
				cb = function() CFG.AutoFireEnabled = not CFG.AutoFireEnabled; refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Đổi mục tiêu kế tiếp (Tab)",
				val = lockedCharacter and shortNameCompact(lockedCharacter.Name, 9) or "TỰ ĐỘNG",
				cb = cycleNext
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "cycle",
				label = "Mở khóa & bỏ qua mục tiêu",
				val = lockedCharacter and "ĐANG KHÓA" or "TRỐNG",
				cb = unlockTarget
			},
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "num",
				label = "Xóa danh sách tạm bỏ qua", val = countSkipped(), cb = clearSkippedTargets
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Bật ESP tổng thể", val = CFG.ESPEnabled,
				cb = function() CFG.ESPEnabled = not CFG.ESPEnabled; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị chữ tên / HP / khoảng cách", val = CFG.ShowESPText,
				cb = function() CFG.ShowESPText = not CFG.ShowESPText; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị viền sáng Highlight", val = CFG.ShowHighlight,
				cb = function() CFG.ShowHighlight = not CFG.ShowHighlight; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "ESP người chơi", val = CFG.IncludePlayers,
				cb = function() CFG.IncludePlayers = not CFG.IncludePlayers; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "ESP NPC / Quái / Boss / Sea", val = CFG.IncludeNPCs,
				cb = function() CFG.IncludeNPCs = not CFG.IncludeNPCs; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "ESP Đảo / Sự kiện (Island ESP)", val = CFG.IncludeIslandESP,
				cb = function() CFG.IncludeIslandESP = not CFG.IncludeIslandESP; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "num",
				label = "Tầm quét ESP tối đa (m)", val = CFG.MaxESPDistance, cb = cycleEspRange
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị vòng FOV", val = CFG.ShowFOVCircle,
				cb = function() CFG.ShowFOVCircle = not CFG.ShowFOVCircle; updateFOV(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị tia nối mục tiêu", val = CFG.ShowTracerLine,
				cb = function() CFG.ShowTracerLine = not CFG.ShowTracerLine; updateTracer2D(); refreshUI() end
			},

			{
				tab = "SYS", section = "Tông màu hồng", kind = "cycle",
				label = "Màu sắc ESP", val = ESP_COLOR_LABELS[CFG.ESPColorMode] or CFG.ESPColorMode,
				cb = cycleEspColor
			},
			{
				tab = "SYS", section = "Tông màu hồng", kind = "cycle",
				label = "Màu sắc vòng FOV", val = FOV_COLOR_LABELS[CFG.FOVColorMode] or CFG.FOVColorMode,
				cb = cycleFovColor
			},
			{
				tab = "SYS", section = "Tông màu hồng", kind = "cycle",
				label = "Màu sắc tia mục tiêu", val = TRACER_COLOR_LABELS[CFG.TracerColorMode] or CFG.TracerColorMode,
				cb = cycleTracerColor
			},
			{
				tab = "SYS", section = "Chống đẩy văng & Né đòn", kind = "check",
				label = "Chống đẩy văng / ragdoll vật lý", val = CFG.AntiPhysicsEnabled,
				cb = function() CFG.AntiPhysicsEnabled = not CFG.AntiPhysicsEnabled; refreshUI() end
			},
			{
				tab = "SYS", section = "Chống đẩy văng & Né đòn", kind = "check",
				label = "Tự bay né khi tụt máu nhanh", val = CFG.AutoEvadeEnabled,
				cb = function() CFG.AutoEvadeEnabled = not CFG.AutoEvadeEnabled; lastKnownHealth = nil; refreshUI() end
			},
			{
				tab = "SYS", section = "Chống đẩy văng & Né đòn", kind = "cycle",
				label = "Kích hoạt né lên không ngay", val = isSkyEvading and "ĐANG BAY" or "BẬT NÉ",
				cb = skyEvade
			},
			{
				tab = "SYS", section = "Hệ thống ARI Hub", kind = "check",
				label = "Chế độ màn hình trắng tiết kiệm GPU (White Screen)", val = CFG.WhiteScreenEnabled,
				cb = function()
					CFG.WhiteScreenEnabled = not CFG.WhiteScreenEnabled
					applyWhiteScreen(CFG.WhiteScreenEnabled)
					refreshUI()
				end
			},
			{
				tab = "SYS", section = "Hệ thống ARI Hub", kind = "check",
				label = "Tối ưu FPS (Giảm bóng / hạt)", val = CFG.FpsBoostEnabled,
				cb = function()
					CFG.FpsBoostEnabled = not CFG.FpsBoostEnabled
					applyFpsBoost(CFG.FpsBoostEnabled)
					refreshUI()
				end
			},
			{
				tab = "SYS", section = "Hệ thống ARI Hub", kind = "cycle",
				label = "Đặt lại toàn bộ cài đặt", val = "RESET CFG",
				cb = function()
					if isUnloaded then return end
					if isRunningCombo or isExecutingSkill then
						cancelCombo = true
						isRunningCombo = false
						isExecutingSkill = false
					end
					activeQuestTargetMob = nil
					lastRaceStatusText = "Sẵn sàng"
					lastRaidStatusText = "Chưa bật Raid"
					clearSafeFarmAnchor()
					clearWaterPlatform()
					clearLootESP()
					clearIslandESP()
					for k, v in pairs(DEFAULT_TOGGLES) do
						CFG[k] = v
					end
					applyWhiteScreen(false)
					applyFpsBoost(false)
					table.clear(skippedTargets)
					setTarget(nil)
					delayedVel = Vector3.zero
					aimOffset = Vector3.zero
					lastKnownHealth = nil
					lastSafeZoneCheckClock = 0
					applyPreset("CLOSE")
					applyHubLayout()
					local _, h = getRig()
					if h then applyStats(h) end
					updateWater()
					updateESP()
					updateFOV()
					updateTracer2D()
					refreshUI()
				end
			},
			{
				tab = "SYS", section = "Hệ thống ARI Hub", kind = "cycle",
				label = "Đặt lại vị trí bong bóng", val = "RESET POS",
				cb = function() savedBubblePos = DEFAULT_BUBBLE_POS; applyBubblePos(); refreshUI() end
			},
			{
				tab = "SYS", section = "Hệ thống ARI Hub", kind = "cycle",
				label = "Gỡ script & dọn giao diện", val = "GỠ",
				cb = unloadHub
			},
		}

		local currentSec = nil
		local matchedCount = 0

		for _, it in ipairs(items) do
			local match = searching
				and string.find(string.lower(it.label), q, 1, true) ~= nil
				or (not searching and it.tab == activeTab)

			if match then
				matchedCount = matchedCount + 1
				if it.section ~= currentSec then
					currentSec = it.section
					addCenteredSectionHeader(it.section)
				end
				if it.kind == "check" then
					addCheckRow(it.label, it.val, it.cb)
				elseif it.kind == "num" then
					addNumberRow(it.label, it.val, it.cb)
				elseif it.kind == "cycle" then
					addCycleRow(it.label, it.val, it.cb)
				elseif it.kind == "info" then
					addInfoRow(it.label, it.val, it.col)
				end
			end
		end

		if matchedCount == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.LayoutOrder = rightRowOrder; rightRowOrder = rightRowOrder + 1
			emptyLbl.Size = UDim2.new(1, 0, 0, 36)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.TextColor3 = THEME.TextMuted
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 11.5
			emptyLbl.Text = "Không tìm thấy chức năng phù hợp."
			styleLabelSharp(emptyLbl)
			emptyLbl.Parent = rightScroll
		end

		local totalH = 16
		for _, child in ipairs(rightScroll:GetChildren()) do
			if child:IsA("GuiObject") then
				totalH = totalH + child.Size.Y.Offset + 6
			end
		end
		rightScroll.CanvasSize = UDim2.fromOffset(0, totalH)
	end

	for idx, t in ipairs(TABS) do
		local btn = Instance.new("TextButton")
		btn.Name = "Tab_" .. t.id
		btn.LayoutOrder = idx
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = THEME.SidebarItem
		btn.BackgroundTransparency = 1
		btn.TextColor3 = THEME.TextMuted
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11.5
		btn.Text = t.title
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		styleLabelSharp(btn)
		btn.Parent = tabScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

		local p = Instance.new("UIPadding", btn)
		p.PaddingLeft = UDim.new(0, 12)
		p.PaddingRight = UDim.new(0, 4)

		local indicatorBar = Instance.new("Frame")
		indicatorBar.Name = "ActiveBar"
		indicatorBar.Size = UDim2.new(0, 3, 0, 16)
		indicatorBar.Position = UDim2.new(0, -9, 0.5, -8)
		indicatorBar.BackgroundColor3 = THEME.AccentPink
		indicatorBar.BorderSizePixel = 0
		indicatorBar.Visible = false
		indicatorBar.Parent = btn
		Instance.new("UICorner", indicatorBar).CornerRadius = UDim.new(1, 0)

		trackConn(btn.MouseButton1Click:Connect(function()
			activeTab = t.id
			if searchBox.Text ~= "" then
				searchBox.Text = ""
				searchQuery = ""
			end
			refreshUI()
		end))
		tabButtons[t.id] = { btn = btn, bar = indicatorBar }
	end

	trackConn(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		searchQuery = searchBox.Text or ""
		rebuildRightItems()
	end))

	trackConn(closeMiniBtn.MouseButton1Click:Connect(function()
		isExpanded = false
		hubWrapper.Visible = false
		refreshUI()
	end))

	refreshUI = function()
		if isUnloaded then return end
		hubWrapper.Visible = isExpanded
		bubbleBtn.Text = isExpanded and "ẨN" or "ARI"

		for id, tb in pairs(tabButtons) do
			local isAct = (id == activeTab) and (#(searchQuery or "") == 0)
			tb.btn.BackgroundTransparency = isAct and 0.14 or 1
			tb.btn.TextColor3 = isAct and THEME.TextWhite or THEME.TextMuted
			tb.bar.Visible = isAct
		end

		rebuildRightItems()
	end

	local dragging, moved, dragStart, bubbleStart = false, false, Vector2.zero, UDim2.new()
	trackConn(bubbleBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging, moved = true, false
			dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
			bubbleStart = bubbleBtn.Position
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if not dragging then return end
		local cam = getCamera()
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
			if delta.Magnitude > 8 then
				moved = true
				local pos = clampBubble(UDim2.fromOffset(bubbleStart.X.Offset + (bubbleStart.X.Scale * vp.X) + delta.X, bubbleStart.Y.Offset + (bubbleStart.Y.Scale * vp.Y) + delta.Y))
				savedBubblePos, bubbleBtn.Position = pos, pos
			end
		end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			if dragging then
				dragging = false
				if moved then
					applyBubblePos()
				else
					isExpanded = not isExpanded
					hubWrapper.Visible = isExpanded
					applyHubLayout()
					updateESP()
					refreshUI()
				end
			end
		end
	end))

	local function hookCameraViewport(cam)
		if not cam then return end
		trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyBubblePos(); applyHubLayout(); updateFOV(); updateTracer2D()
		end))
	end
	hookCameraViewport(getCamera())
	trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		hookCameraViewport(getCamera())
		applyBubblePos(); applyHubLayout(); updateFOV(); updateTracer2D()
	end))

	cycleNext = function()
		if isLocalInSafeZone(player.Character, true) then
			setTarget(nil)
			return
		end
		if not CFG.AimEnabled then CFG.AimEnabled = true end
		if lockedCharacter then skippedTargets[lockedCharacter] = true end
		local nxt = findTarget(true) or findTarget(true, true)
		if not nxt then table.clear(skippedTargets); nxt = findTarget(false) or findTarget(false, true) end
		setTarget(nxt); refreshUI()
	end

	trackConn(UserInputService.InputBegan:Connect(function(inp, gameProcessed)
		if isUnloaded or gameProcessed then return end
		if inp.UserInputType == Enum.UserInputType.Keyboard then
			if inp.KeyCode == Enum.KeyCode.F then
				toggleAim()
			elseif inp.KeyCode == Enum.KeyCode.G then
				cycleBfMode()
			elseif inp.KeyCode == Enum.KeyCode.Tab then
				cycleNext()
			end
		end
	end))

	local function waitAndTrackSkill(duration, boost)
		local el = 0
		while el < duration do
			local c, ah, ar = getRig()
			if isUnloaded or cancelCombo or not c or not ah or not ar then break end
			if isLocalInSafeZone(c, false) then break end
			local tp = ensureSkillAimTarget()
			if tp and CFG.FullSkillAimAllTools then
				snapAimTowardTarget(ar, tp, CFG.HoldCheckInterval, boost)
			end
			el = el + task.wait(CFG.HoldCheckInterval)
		end
	end

	toggleCombo = function()
		if isRunningCombo then
			cancelCombo = true
			isRunningCombo = false
			isExecutingSkill = false
			refreshUI()
			return
		end
		local char, hum, root = getRig()
		if not char or not hum or not root then return end
		if isLocalInSafeZone(char, true) then return end
		if CFG.AutoEnableAimOnCombo and not CFG.AimEnabled then
			CFG.AimEnabled = true
			setTarget(findTarget(true) or findTarget(false))
			updateFOV()
		end
		isRunningCombo, cancelCombo, isExecutingSkill = true, false, true
		local tpInit = ensureSkillAimTarget()
		if tpInit and CFG.FullSkillAimAllTools then
			snapAimTowardTarget(root, tpInit, 0.03, CFG.SkillTurnBoost)
		end
		refreshUI()
		task.spawn(function()
			local okRun, errRun = pcall(function()
				local list, seen = {}, {}
				local eq = char:FindFirstChildOfClass("Tool")
				if eq then table.insert(list, eq); seen[eq] = true end
				local bp = player:FindFirstChildOfClass("Backpack")
				if bp then
					for _, item in ipairs(bp:GetChildren()) do
						if item:IsA("Tool") and not seen[item] then
							table.insert(list, item); seen[item] = true
							if #list >= CFG.MaxToolsInCycle then break end
						end
					end
				end
				local first = list[1]
				if CFG.CycleToolsInCombo and #list > 0 then
					for _, tool in ipairs(list) do
						local c, h, r = getRig()
						if isUnloaded or cancelCombo or not c or not h or not r or isLocalInSafeZone(c, false) then break end
						local tp = ensureSkillAimTarget()
						if tp and (CFG.LockCharacterFacing or CFG.FullSkillAimAllTools) then
							snapAimTowardTarget(r, tp, 0.03, CFG.SkillTurnBoost)
						end
						if tool.Parent == player:FindFirstChildOfClass("Backpack") then
							pcall(function() h:EquipTool(tool) end)
							waitAndTrackSkill(CFG.EquipDelay, CFG.SkillTurnBoost)
						end
						local act = c:FindFirstChildOfClass("Tool") or tool
						if act and act.Parent == c then
							local tpAct = ensureSkillAimTarget()
							local _, _, rAct = getRig()
							if tpAct and rAct and CFG.FullSkillAimAllTools then
								snapAimTowardTarget(rAct, tpAct, 0.02, CFG.SkillTurnBoost)
							end
							pcall(function() act:Activate() end)
						end
						waitAndTrackSkill(CFG.StepDelay, CFG.SkillTurnBoost)
					end
					if not isUnloaded and not cancelCombo and CFG.ReturnToFirstTool and first and first.Parent then
						local c, h = getRig()
						if c and h and first.Parent == player:FindFirstChildOfClass("Backpack") then
							pcall(function() h:EquipTool(first) end)
						end
					end
				elseif CFG.FullSkillAimAllTools and not isLocalInSafeZone(char, false) then
					local act = char:FindFirstChildOfClass("Tool")
					if act then pcall(function() act:Activate() end) end
					waitAndTrackSkill(CFG.StepDelay * 2, CFG.SkillTurnBoost)
				end
			end)
			if not okRun then
				warn("[" .. HUB_TITLE .. "] Combo error: " .. tostring(errRun))
			end
			isRunningCombo, cancelCombo, isExecutingSkill = false, false, false
			refreshUI()
		end)
	end

	skyEvade = function()
		if isUnloaded then return end
		local now = os.clock()
		if isSkyEvading or (now - lastSkyEvadeClock < CFG.SkyEvadeCooldown) then return end
		local char, _, root = getRig()
		local cam = getCamera()
		if not root or not cam then return end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, CFG.MaxCeilingCheck, 0), params)
		if hit and (hit.Position.Y - root.Position.Y) < 16 then return end
		isSkyEvading, lastSkyEvadeClock = true, now
		local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		local dir = look.Magnitude > 0.01 and look.Unit or root.CFrame.LookVector
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e5, math.huge, 1e5)
		bv.Velocity = Vector3.new(dir.X * CFG.GlideForwardSpeed, CFG.UpwardLiftSpeed, dir.Z * CFG.GlideForwardSpeed)
		bv.Parent = root
		task.delay(CFG.AscendDuration, function()
			if isUnloaded or not bv or not bv.Parent then
				if bv then pcall(function() bv:Destroy() end) end
				isSkyEvading = false
				return
			end
			bv.Velocity = Vector3.new(dir.X * 6, 0, dir.Z * 6)
			task.delay(CFG.HoverDuration, function()
				if bv and bv.Parent then pcall(function() bv:Destroy() end) end
				isSkyEvading = false
			end)
		end)
	end

	local aimStepName = "AriHubV15BetaAim"

	unloadHub = function()
		if isUnloaded then return end
		isUnloaded = true
		cancelCombo = true
		isRunningCombo = false
		isExecutingSkill = false
		activeQuestTargetMob = nil
		CFG.AimEnabled = false
		CFG.AutoFarmStart = false
		CFG.AutoMasteryEnabled = false
		CFG.AutoSeaEventFarm = false
		CFG.AutoKitsuneMirageCollect = false
		CFG.AutoFruitRaidEvent = false
		CFG.AutoBuyRaidChip = false
		CFG.AutoStartRaid = false
		CFG.AutoNextRaidIsland = false
		CFG.AutoAwakenFruit = false
		CFG.AutoRandomFruit = false
		CFG.AutoStoreFruit = false
		CFG.AutoHopFruit = false
		CFG.AutoSecondThirdSea = false
		CFG.AutoRaceUpgrade = false
		CFG.AutoPullMirageLever = false
		CFG.AutoTrialV4 = false
		CFG.AutoStatsEnabled = false
		CFG.AutoFireEnabled = false
		CFG.SafeFarmEnabled = false
		CFG.BringMobEnabled = false
		CFG.AutoCollectLootEnabled = false
		CFG.AutoQuestEnabled = false
		CFG.AutoQuestKatakuriBone = false
		CFG.AutoHakiEnabled = false
		CFG.AutoKenEnabled = false
		CFG.AutoRaceSkillEnabled = false
		CFG.AutoSkillSpamEnabled = false
		CFG.ShowFOVCircle = false
		CFG.ShowTracerLine = false
		CFG.ESPEnabled = false
		CFG.ShowESPText = false
		CFG.ShowHighlight = false
		CFG.WalkOnWaterEnabled = false
		CFG.AutoEvadeEnabled = false
		CFG.AntiPhysicsEnabled = false
		applyWhiteScreen(false)
		applyFpsBoost(false)
		clearSafeFarmAnchor()
		clearWaterPlatform()
		clearLootESP()
		clearIslandESP()
		setTarget(nil)

		pcall(function() RunService:UnbindFromRenderStep(aimStepName) end)
		for _, conn in ipairs(connections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(connections)
		table.clear(safeZonePartsCache)

		for m, e in pairs(espEntries) do
			if e.bb then pcall(function() e.bb:Destroy() end) end
			if e.hl then pcall(function() e.hl:Destroy() end) end
			espEntries[m] = nil
		end

		if tracerLine then pcall(function() tracerLine:Destroy() end); tracerLine = nil end
		if fovCircle then pcall(function() fovCircle:Destroy() end); fovCircle = nil end
		if lockMarkerGui then pcall(function() lockMarkerGui:Destroy() end); lockMarkerGui = nil; lockMarkerLabel = nil end
		if lockedTargetValue then pcall(function() lockedTargetValue:Destroy() end); lockedTargetValue = nil end
		if hudGui then pcall(function() hudGui:Destroy() end); hudGui = nil end

		for _, key in ipairs({
			"AriHubV15BetaCleanup",
			"AriHubV14BetaCleanup",
			"AriHubV13BetaCleanup",
			"AriHubV12BetaCleanup",
			"AriHubV11BetaCleanup",
			"AnokaV11BetaCleanup",
			"PvpproV1BetaCleanup",
		}) do
			_G[key] = nil
		end
		print("[" .. HUB_TITLE .. "]: Đã gỡ script và dọn dẹp giao diện + vòng lặp.")
	end

	_G.AriHubV15BetaCleanup = unloadHub
	_G.AriHubV14BetaCleanup = unloadHub
	_G.AriHubV13BetaCleanup = unloadHub
	_G.AriHubV12BetaCleanup = unloadHub
	_G.AriHubV11BetaCleanup = unloadHub
	_G.AnokaV11BetaCleanup = unloadHub
	_G.PvpproV1BetaCleanup = unloadHub

	applyPreset(CFG.ActivePreset); applyBubblePos(); applyHubLayout(); refreshUI()

	trackConn(player.CharacterAdded:Connect(function(char)
		if isUnloaded then return end
		isSkyEvading, lastKnownHealth, lastSafeHorizontalVel = false, nil, Vector3.zero
		isRunningCombo, cancelCombo, isExecutingSkill = false, false, false
		activeQuestTargetMob = nil
		lastSafeZoneCheckClock = 0
		lastFastSpeedApplied = false
		clearSafeFarmAnchor()
		clearWaterPlatform()
		setTarget(nil); table.clear(skippedTargets); applyBubblePos(); applyHubLayout()
		local h = char:WaitForChild("Humanoid", 5)
		if h and not isUnloaded then task.wait(0.1); applyStats(h) end
		refreshUI()
	end))
	local _, initH = getRig()
	if initH then applyStats(initH) end

	RunService:BindToRenderStep(aimStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if isUnloaded then return end
		local char, hum, root = getRig()
		local inSafe = isLocalInSafeZone(char, false)
		updateFOV()
		local activeAim = (not inSafe) and (CFG.AimEnabled or isActiveFarmOrSeaEnabled() or (isExecutingSkill and CFG.FullSkillAimAllTools))
		if not activeAim then
			if lockedCharacter then setTarget(nil) end
			clearSafeFarmAnchor()
			updateLockIndicator()
			return
		end
		local cam = getCamera()
		if not root or not cam then
			if lockedCharacter then setTarget(nil) end
			clearSafeFarmAnchor()
			updateLockIndicator()
			return
		end
		local validCurrent, part = isTargetStillValid(lockedCharacter, root, cam)
		local targetDown = (lockedCharacter ~= nil and not isCharacterAlive(lockedCharacter))
		if not lockedCharacter or (targetDown and CFG.AutoSwitchOnKill) or (not validCurrent and not targetDown) then
			local nextChar = findTarget(true) or findTarget(false) or findTarget(true, true) or findTarget(false, true)
			if nextChar ~= lockedCharacter then
				setTarget(nextChar)
			end
			part = getAimPart(lockedCharacter)
		end
		updateLockIndicator()
		if not part then
			clearSafeFarmAnchor()
			return
		end
		updateAutoEquipWeapon(char, hum)
		updateFarmMovement(char, hum, root, dt)
		snapAimTowardTarget(root, part, dt, isExecutingSkill and CFG.SkillTurnBoost or 1.0)
		tryAutoFireLocked(char, root, part)
	end)

	trackConn(RunService.Heartbeat:Connect(function()
		if isUnloaded then return end
		local now = os.clock()
		local char, hum, root = getRig()
		local inSafe = isLocalInSafeZone(char, false)
		local hpDroppedRecently = false
		if hum then
			if lastKnownHealth == nil then
				lastKnownHealth, lastHealthSampleClock = hum.Health, now
			else
				local lost = lastKnownHealth - hum.Health
				if lost >= CFG.AutoPvpHpDropThreshold then
					hpDroppedRecently = true
				end
				if CFG.AutoEvadeEnabled and (lost >= CFG.HpDropThreshold or (hum.Health / math.max(hum.MaxHealth, 1)) <= CFG.LowHpRatioTrigger) and not isSkyEvading then
					lastKnownHealth, lastHealthSampleClock = hum.Health, now
					skyEvade()
				elseif now - lastHealthSampleClock >= 0.35 then
					lastKnownHealth, lastHealthSampleClock = hum.Health, now
				end
			end
		end
		if (not inSafe) and CFG.AutoPvpOnAttackEnabled and not isActiveFarmOrSeaEnabled() and CFG.BfMode ~= "PVP" and char and hum and root and (now - lastAutoPvpClock >= CFG.AutoPvpCooldown) then
			local attacker = findNearbyAttacker(root, hpDroppedRecently)
			if attacker then
				lastAutoPvpClock = now
				applyBfMode("PVP", attacker)
			end
		end
		updateAutoStats()
		updateSeaProgression()
		if char and hum and root then
			updateFruitAndRaid(char, root)
			updateKitsuneAndMirage(char, root)
			updateRaceUpgradeAndV4(char, root)
			if inSafe then
				activeQuestTargetMob = nil
				clearSafeFarmAnchor()
			else
				updateAutoQuest(char, root)
				updateBringMobs(char, root)
				updateAutoHaki(char)
				updateAutoKen(char)
				updateAutoRaceSkill(char)
				updateAutoSkillSpam(char, root)
				updateAutoCollectLoot(char, root)
			end
			applyAntiPhysics(char, hum, root)
			applyStats(hum)
		else
			activeQuestTargetMob = nil
			clearSafeFarmAnchor()
			clearWaterPlatform()
		end
		if now - lastWaterCheckClock >= 0.04 then lastWaterCheckClock = now; updateWater() end
		if now - lastESPClock >= CFG.ESPUpdateInterval then lastESPClock = now; updateESP() end
	end))

	print("[" .. HUB_TITLE .. "] Đã kích hoạt thành công toàn bộ chức năng.")
end)()
