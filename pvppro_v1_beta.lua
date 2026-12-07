-- ARI Hub v1.1 Beta | Giao diện Banana Cat Hub tông hồng + Full tính năng Farm / Quest / PVP / ESP / Safe-Zone
return (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Lighting = game:GetService("Lighting")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local VirtualInputManager = game:GetService("VirtualInputManager")

	for _, key in ipairs({ "AriHubV11BetaCleanup", "AnokaV11BetaCleanup", "PvpproV1BetaCleanup" }) do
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
	local rng = Random.new()

	local function getCamera()
		return workspace.CurrentCamera
	end

	local HUB_TITLE = "ARI Hub v1.1 Beta"
	local DEFAULT_BUBBLE_POS = UDim2.fromOffset(18, 68)
	local savedBubblePos = DEFAULT_BUBBLE_POS

	local BF_MODE_ORDER = { "PVP", "FARM" }
	local BF_MODE_LABELS = {
		PVP = "PVP",
		FARM = "FARM",
	}

	local FARM_TARGET_ORDER = { "NEAREST", "BOSS", "MOB" }
	local FARM_TARGET_LABELS = {
		NEAREST = "GẦN NHẤT",
		BOSS = "CHỈ BOSS",
		MOB = "QUÁI THƯỜNG",
	}

	local FARM_RADIUS_PRESETS = { 150, 300, 450, 600 }
	local SAFE_FARM_DIST_PRESETS = { 10, 13, 18, 24 }
	local BRING_RADIUS_PRESETS = { 25, 40, 60, 85 }

	local PRESET_ORDER = { "CLOSE", "MID", "FAR" }
	local PRESET_LABELS = {
		CLOSE = "GẦN",
		MID = "VỪA",
		FAR = "XA",
	}
	local PRESETS = {
		CLOSE = {
			FOVRadius = 260, MaxAimDistance = 120, ProjectileSpeed = 280,
			MaxLeadClamp = 0.22, BaseTurnSpeed = 28, AimOffsetStuds = 0.22,
			EquipDelay = 0.05, StepDelay = 0.085,
		},
		MID = {
			FOVRadius = 215, MaxAimDistance = 225, ProjectileSpeed = 215,
			MaxLeadClamp = 0.36, BaseTurnSpeed = 22, AimOffsetStuds = 0.30,
			EquipDelay = 0.07, StepDelay = 0.12,
		},
		FAR = {
			FOVRadius = 170, MaxAimDistance = 350, ProjectileSpeed = 165,
			MaxLeadClamp = 0.48, BaseTurnSpeed = 18, AimOffsetStuds = 0.38,
			EquipDelay = 0.09, StepDelay = 0.16,
		},
	}

	local ENEMY_FOLDER_CANDIDATES = { "Enemies", "NPCs", "Mobs", "Monsters", "Bots" }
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
	local ESP_RANGE_PRESETS = { 250, 450, 750, 1200, 2000 }
	local ESP_COLOR_ORDER = { "PINK", "ROSE", "AMBER", "CYAN" }
	local ESP_COLOR_LABELS = {
		PINK = "HỒNG SEN",
		ROSE = "HỒNG ĐẬM",
		AMBER = "HỔ PHÁCH",
		CYAN = "XANH LƠ",
	}
	local ESP_COLOR_PALETTES = {
		PINK = {
			Normal = Color3.fromRGB(236, 72, 153),
			Locked = Color3.fromRGB(244, 114, 182),
			Text = Color3.fromRGB(253, 242, 248),
		},
		ROSE = {
			Normal = Color3.fromRGB(219, 39, 119),
			Locked = Color3.fromRGB(251, 113, 133),
			Text = Color3.fromRGB(255, 241, 242),
		},
		AMBER = {
			Normal = Color3.fromRGB(217, 119, 6),
			Locked = Color3.fromRGB(253, 224, 71),
			Text = Color3.fromRGB(255, 251, 235),
		},
		CYAN = {
			Normal = Color3.fromRGB(8, 145, 178),
			Locked = Color3.fromRGB(34, 211, 238),
			Text = Color3.fromRGB(236, 254, 255),
		},
	}

	local FOV_COLOR_ORDER = { "PINK", "ROSE", "CYAN", "AMBER" }
	local FOV_COLOR_LABELS = {
		PINK = "HỒNG SEN",
		ROSE = "HỒNG ĐẬM",
		CYAN = "XANH LƠ",
		AMBER = "HỔ PHÁCH",
	}
	local FOV_COLOR_PALETTES = {
		PINK = {
			Stroke = Color3.fromRGB(244, 114, 182),
			Btn = Color3.fromRGB(219, 39, 119),
		},
		ROSE = {
			Stroke = Color3.fromRGB(251, 113, 133),
			Btn = Color3.fromRGB(190, 24, 93),
		},
		CYAN = {
			Stroke = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		AMBER = {
			Stroke = Color3.fromRGB(251, 191, 36),
			Btn = Color3.fromRGB(217, 119, 6),
		},
	}

	local TRACER_COLOR_ORDER = { "PINK", "ROSE", "CYAN", "AMBER" }
	local TRACER_COLOR_LABELS = {
		PINK = "HỒNG SEN",
		ROSE = "HỒNG ĐẬM",
		CYAN = "XANH LƠ",
		AMBER = "HỔ PHÁCH",
	}
	local TRACER_COLOR_PALETTES = {
		PINK = {
			Line = Color3.fromRGB(244, 114, 182),
			Btn = Color3.fromRGB(219, 39, 119),
		},
		ROSE = {
			Line = Color3.fromRGB(251, 113, 133),
			Btn = Color3.fromRGB(190, 24, 93),
		},
		CYAN = {
			Line = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		AMBER = {
			Line = Color3.fromRGB(251, 191, 36),
			Btn = Color3.fromRGB(217, 119, 6),
		},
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
	}

	local DEFAULT_TOGGLES = {
		BfMode = "PVP",
		FarmTargetMode = "NEAREST",
		FarmRadius = 300,
		AutoFarmStart = false,
		IgnoreKatakuri = false,
		AutoQuestKatakuriBone = false,
		AutoQuestEnabled = false,
		BringMobEnabled = true,
		BringMobRadius = 40,
		AutoHakiEnabled = true,
		AutoKenEnabled = false,
		AutoRaceSkillEnabled = false,
		AutoSkillZ = true,
		AutoSkillX = true,
		AutoSkillC = true,
		AutoSkillV = false,
		AutoSkillSpamEnabled = false,
		AutoCollectLootEnabled = false,
		AutoPvpOnAttackEnabled = true,
		SafeFarmEnabled = false,
		SafeFarmBackOffset = 13,
		ShowFOVCircle = true,
		FOVColorMode = "PINK",
		ShowTracerLine = true,
		TracerColorMode = "PINK",
		AimEnabled = false,
		DisableAimInSafeZone = true,
		AimPriorityMode = "BALANCED",
		AimPartMode = "ROOT",
		AimSmoothMode = "SMOOTH",
		LeadMode = "NORMAL",
		AimOffsetMode = "NORMAL",
		AimPlayers = true,
		AimNPCs = false,
		AutoEnableAimOnCombo = true,
		FullSkillAimAllTools = true,
		AutoFireEnabled = false,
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
		IncludeNPCs = false,
		IncludeLootESP = true,
		EnemiesFolderName = "Enemies",
		MaxESPDistance = 450,
		ESPColorMode = "PINK",
		AutoEvadeEnabled = true,
		AntiPhysicsEnabled = true,
		WalkOnWaterEnabled = true,
		FastSpeedEnabled = false,
		HighJumpEnabled = false,
		FpsBoostEnabled = false,
	}

	local CFG = {
		StartExpanded = true, BfMode = "PVP", FarmTargetMode = "NEAREST", ActivePreset = "CLOSE",
		FarmRadius = 300, AutoFarmStart = false, IgnoreKatakuri = false, AutoQuestKatakuriBone = false,
		AutoQuestEnabled = false, LastQuestClock = 0, QuestInterval = 1.6,
		BringMobEnabled = true, BringMobRadius = 40, LastBringClock = 0, BringInterval = 0.35,
		AutoHakiEnabled = true, LastHakiClock = 0, HakiInterval = 3.0,
		AutoKenEnabled = false, LastKenClock = 0, KenInterval = 6.0,
		AutoRaceSkillEnabled = false, LastRaceClock = 0, RaceInterval = 8.0,
		AutoSkillZ = true, AutoSkillX = true, AutoSkillC = true, AutoSkillV = false,
		AutoSkillSpamEnabled = false, LastSkillClock = 0, SkillInterval = 0.55,
		AutoCollectLootEnabled = false, LastLootClock = 0, LootInterval = 0.65,
		AutoPvpOnAttackEnabled = true, AutoPvpDetectRange = 85, AutoPvpHpDropThreshold = 8, AutoPvpCooldown = 1.5,
		SafeFarmEnabled = false, SafeFarmBackOffset = 13, SafeFarmSideOffset = 6, SafeFarmMaxEngageDist = 140,
		ShowFOVCircle = true, FOVColorMode = "PINK", ShowTracerLine = true, TracerColorMode = "PINK",
		FOVRadius = 260, MinFOVRadius = 50, MaxFOVRadius = 600, FOVStep = 30,
		AimEnabled = false, DisableAimInSafeZone = true,
		AimPriorityMode = "BALANCED", AimPartMode = "ROOT", AimSmoothMode = "SMOOTH", LeadMode = "NORMAL", AimOffsetMode = "NORMAL",
		AimPlayers = true, AimNPCs = false, AutoEnableAimOnCombo = true, FullSkillAimAllTools = true, SkillTurnBoost = 1.35,
		AutoFireEnabled = false, AutoFireInterval = 0.13, AutoSwitchOnKill = true, MaxAimDistance = 120,
		ProjectileSpeed = 280, MaxLeadClamp = 0.22, BaseTurnSpeed = 28, BurstTurnSpeed = 35,
		AimOffsetStuds = 0.22, BurstAimOffset = 0.10,
		LockCamera = true, LockCharacterFacing = true, VerticalCharacterAim = true,
		CheckLineOfSight = false, IgnoreTeamMates = true,
		CycleToolsInCombo = true, MaxToolsInCycle = 6, EquipDelay = 0.05, StepDelay = 0.085,
		HoldCheckInterval = 0.01, ReturnToFirstTool = true,
		ESPEnabled = true, ShowESPText = true, ShowHighlight = true,
		MaxESPDistance = 450, ESPColorMode = "PINK", ESPUpdateInterval = 0.12,
		IncludePlayers = true, IncludeNPCs = false, IncludeLootESP = true, EnemiesFolderName = "Enemies",
		AutoEvadeEnabled = true, HpDropThreshold = 20, LowHpRatioTrigger = 0.28,
		UpwardLiftSpeed = 72, GlideForwardSpeed = 30, AscendDuration = 0.42, HoverDuration = 0.35,
		SkyEvadeCooldown = 3.2, MaxCeilingCheck = 75,
		AntiPhysicsEnabled = true, MaxHorizontalImpulseSpeed = 65, MaxVerticalImpulseSpeed = 95,
		DampenExternalForces = true, PreventRagdollStates = true,
		WalkOnWaterEnabled = true, WaterScanDepth = 16, WaterFloorThickness = 1.2, WaterFloorSizeXZ = 18,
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
	local espEntries, lootEspEntries, lastESPClock = {}, {}, 0
	local delayedVel, aimOffset, nextOffsetClock = Vector3.zero, Vector3.zero, 0
	local lastSkyEvadeClock, isSkyEvading = 0, false
	local lastKnownHealth, lastHealthSampleClock = nil, 0
	local lastAutoPvpClock = 0
	local waterPlatform, lastWaterCheckClock = nil, 0
	local safeFarmPosObj, safeFarmSideSign, nextSafeSideClock = nil, 1, 0
	local lastSafeHorizontalVel = Vector3.zero
	local savedLightingState = nil
	local activeQuestTargetMob = nil

	local lockedTargetValue = Instance.new("ObjectValue")
	lockedTargetValue.Name = "CurrentLockedTarget"
	lockedTargetValue.Parent = player

	local lockMarkerGui, lockMarkerLabel = nil, nil

	-- Bảng màu Banana Cat Hub chuyển sang tông Hồng
	local THEME = {
		PanelBg = Color3.fromRGB(34, 14, 26),       -- Nền khung chính tối ánh hồng
		RowBg = Color3.fromRGB(54, 22, 40),         -- Nền từng hàng chức năng
		RowHoverBg = Color3.fromRGB(76, 30, 56),    -- Hàng khi đang bật
		InputBg = Color3.fromRGB(44, 18, 34),       -- Ô nhập/số tối bên phải
		SidebarItem = Color3.fromRGB(46, 18, 35),   -- Tab bên trái
		AccentPink = Color3.fromRGB(255, 105, 180), -- Hồng chủ đạo (thay vàng Banana)
		BrightPink = Color3.fromRGB(255, 145, 202), -- Hồng sáng tiêu đề
		BorderPink = Color3.fromRGB(219, 39, 119),  -- Viền hồng đậm
		TextWhite = Color3.fromRGB(255, 245, 250),
		TextMuted = Color3.fromRGB(235, 182, 210),
		Danger = Color3.fromRGB(190, 24, 93),
	}

	local function styleLabelSharp(lbl)
		if not lbl then return end
		lbl.TextStrokeColor3 = Color3.fromRGB(22, 6, 16)
		lbl.TextStrokeTransparency = 0.35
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

	local playerGui = player:WaitForChild("PlayerGui")
	local hudGui = Instance.new("ScreenGui")
	hudGui.Name = "AriHubV11BetaGui"
	hudGui.ResetOnSpawn = false
	hudGui.IgnoreGuiInset = true
	hudGui.Parent = playerGui

	local tracerLine = Instance.new("Frame")
	tracerLine.Name = "LockedTargetTracer2D"
	tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	tracerLine.BorderSizePixel = 0
	tracerLine.BackgroundColor3 = THEME.AccentPink
	tracerLine.BackgroundTransparency = 0.20
	tracerLine.Visible = false
	tracerLine.ZIndex = 2
	tracerLine.Parent = hudGui
	Instance.new("UICorner", tracerLine).CornerRadius = UDim.new(1, 0)

	local fovCircle = Instance.new("Frame")
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.BackgroundTransparency = 1
	fovCircle.Visible = false
	fovCircle.Parent = hudGui
	Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
	local fovStroke = Instance.new("UIStroke", fovCircle)
	fovStroke.Color = THEME.AccentPink
	fovStroke.Thickness = 1.7
	fovStroke.Transparency = 0.30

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

	local function getPlayerLevel()
		local ok, lv = pcall(function()
			local data = player:FindFirstChild("Data")
			local levelVal = data and data:FindFirstChild("Level")
			return levelVal and tonumber(levelVal.Value)
		end)
		return (ok and lv and lv > 0) and lv or 1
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

	local function updateAutoQuest(char, root)
		activeQuestTargetMob = nil
		if isUnloaded or not (CFG.AutoQuestEnabled or CFG.AutoQuestKatakuriBone) or CFG.BfMode ~= "FARM" or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end

		local questGui = playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
		local isQuestActive = (questGui and questGui.Visible) == true

		if CFG.AutoQuestKatakuriBone then
			if not isQuestActive then
				local now = os.clock()
				if (now - CFG.LastQuestClock) >= CFG.QuestInterval then
					CFG.LastQuestClock = now
					local rem = ReplicatedStorage:FindFirstChild("Remotes")
					if rem and rem:FindFirstChild("CommF_") then
						pcall(function()
							rem.CommF_:InvokeServer("CakeQuest2", 2)
						end)
					end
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
					local rem = ReplicatedStorage:FindFirstChild("Remotes")
					if rem and rem:FindFirstChild("CommF_") then
						pcall(function() rem.CommF_:InvokeServer("AbandonQuest") end)
					end
					isQuestActive = false
				end
			end
		end

		if not isQuestActive then
			activeQuestTargetMob = tier.mob
			local now = os.clock()
			if (now - CFG.LastQuestClock) >= CFG.QuestInterval then
				CFG.LastQuestClock = now
				local rem = ReplicatedStorage:FindFirstChild("Remotes")
				if rem and rem:FindFirstChild("CommF_") then
					pcall(function()
						rem.CommF_:InvokeServer("StartQuest", tier.questName, tier.questNum)
					end)
				end
			end
		end
	end

	local function updateSafeFarmPosition(char, root)
		if isUnloaded or not CFG.SafeFarmEnabled or CFG.BfMode ~= "FARM" or not char or not root then
			clearSafeFarmAnchor()
			return
		end
		if isLocalInSafeZone(char, false) then
			clearSafeFarmAnchor()
			return
		end
		local targetPart = getAimPart(lockedCharacter)
		local targetRoot = lockedCharacter and (lockedCharacter:FindFirstChild("HumanoidRootPart") or targetPart)
		if not targetPart or not targetRoot then
			clearSafeFarmAnchor()
			return
		end
		local engageLimit = math.max(CFG.SafeFarmMaxEngageDist, CFG.SafeFarmBackOffset + 24)
		local dist = (targetRoot.Position - root.Position).Magnitude
		if dist > engageLimit then
			clearSafeFarmAnchor()
			return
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
		local anchorOrigin = Vector3.new(targetPart.Position.X, root.Position.Y, targetPart.Position.Z)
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

		if not safeFarmPosObj or safeFarmPosObj.Parent ~= root then
			clearSafeFarmAnchor()
			local bp = Instance.new("BodyPosition")
			bp.Name = "AriSafeFarmPos"
			bp.MaxForce = Vector3.new(1e5, 0, 1e5)
			bp.P = 1800
			bp.D = 220
			bp.Position = desiredPos
			bp.Parent = root
			safeFarmPosObj = bp
		else
			safeFarmPosObj.MaxForce = Vector3.new(1e5, 0, 1e5)
			safeFarmPosObj.Position = desiredPos
		end
	end

	local function updateBringMobs(char, root)
		if isUnloaded or not CFG.BringMobEnabled or CFG.BfMode ~= "FARM" or not char or not root then return end
		if isLocalInSafeZone(char, false) then return end
		local now = os.clock()
		if (now - CFG.LastBringClock) < CFG.BringInterval then return end
		CFG.LastBringClock = now

		local folder = workspace:FindFirstChild(CFG.EnemiesFolderName)
		if not folder then return end

		local lockRoot = lockedCharacter and lockedCharacter:FindFirstChild("HumanoidRootPart")
		local centerPos = lockRoot and lockRoot.Position or root.Position
		local gatherTarget = centerPos + Vector3.new(0, 1.5, 0)

		for _, mob in ipairs(folder:GetChildren()) do
			if mob:IsA("Model") and mob ~= char and mob ~= lockedCharacter and isCharacterAlive(mob) then
				if CFG.IgnoreKatakuri and isKatakuriModel(mob) then continue end
				local mRoot = mob:FindFirstChild("HumanoidRootPart")
				local mHum = mob:FindFirstChildOfClass("Humanoid")
				if mRoot and mHum and not mRoot.Anchored then
					local d = (mRoot.Position - centerPos).Magnitude
					if d > 3.5 and d <= CFG.BringMobRadius then
						pcall(function()
							mRoot.CanCollide = false
							mRoot.AssemblyLinearVelocity = Vector3.zero
							mRoot.CFrame = CFrame.new(gatherTarget + Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(-2.5, 2.5)))
						end)
					end
				end
			end
		end
	end

	local function updateAutoHaki(char)
		if isUnloaded or not CFG.AutoHakiEnabled or not char then return end
		if isLocalInSafeZone(char, false) then return end
		local activeCombat = CFG.AimEnabled or CFG.AutoFarmStart or isRunningCombo or isExecutingSkill or isSkyEvading
		if not activeCombat then return end
		local now = os.clock()
		if (now - CFG.LastHakiClock) < CFG.HakiInterval then return end
		CFG.LastHakiClock = now

		pcall(function()
			if not char:FindFirstChild("HasBuso") then
				local rem = ReplicatedStorage:FindFirstChild("Remotes")
				if rem and rem:FindFirstChild("CommF_") then
					rem.CommF_:InvokeServer("Buso")
				end
			end
		end)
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
		local activeCombat = CFG.AimEnabled or CFG.AutoFarmStart or isRunningCombo or isExecutingSkill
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
		if isUnloaded or not CFG.AutoSkillSpamEnabled or isRunningCombo or not char or not root then return end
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
			if obj:IsA("Tool") then
				local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
				if handle and (handle.Position - root.Position).Magnitude <= 140 then
					pcall(function()
						handle.CFrame = root.CFrame
					end)
				end
			elseif string.find(string.lower(obj.Name), "chest", 1, true) and obj:IsA("BasePart") then
				if (obj.Position - root.Position).Magnitude <= 90 then
					pcall(function()
						root.CFrame = obj.CFrame + Vector3.new(0, 2.5, 0)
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
			pcall(function()
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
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
				count += 1
			else
				skippedTargets[char] = nil
			end
		end
		return count
	end

	local function updateTracer2D()
		if isUnloaded or not hudGui or not tracerLine or not CFG.ShowTracerLine or not CFG.AimEnabled or not lockedCharacter then
			if tracerLine then tracerLine.Visible = false end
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
		local tPal = TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.PINK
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
			lockMarkerGui.Size = UDim2.fromOffset(146, 30)
			lockMarkerGui.StudsOffset = Vector3.new(0, 4.2, 0)
			lockMarkerGui.AlwaysOnTop = true
			lockMarkerGui.Enabled = false
			lockMarkerGui.Parent = playerGui

			lockMarkerLabel = Instance.new("TextLabel")
			lockMarkerLabel.Size = UDim2.fromScale(1, 1)
			lockMarkerLabel.BackgroundColor3 = THEME.PanelBg
			lockMarkerLabel.BackgroundTransparency = 0.15
			lockMarkerLabel.TextColor3 = THEME.TextWhite
			lockMarkerLabel.Font = Enum.Font.GothamBold
			lockMarkerLabel.TextSize = 10.5
			lockMarkerLabel.TextWrapped = true
			styleLabelSharp(lockMarkerLabel)
			lockMarkerLabel.Parent = lockMarkerGui

			Instance.new("UICorner", lockMarkerLabel).CornerRadius = UDim.new(0, 8)
			local mkStroke = Instance.new("UIStroke", lockMarkerLabel)
			mkStroke.Color = THEME.AccentPink
			mkStroke.Thickness = 1.4
			mkStroke.Transparency = 0.15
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
		if not CFG.AimEnabled or not lockedCharacter or not targetPart or not localRoot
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

		lockMarkerGui.Adornee = targetPart
		lockMarkerGui.Enabled = true
		lockMarkerLabel.Text = string.format("▼ %s ▼\n%s | %.0fm", displayName, hpText, dist)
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
		if CFG.IgnoreKatakuri and isKatakuriModel(char) then
			return false, nil
		end
		if CFG.DisableAimInSafeZone and (isLocalInSafeZone(player.Character, false) or isCharacterInSafeZone(char)) then
			return false, nil
		end
		local part = getAimPart(char)
		if not part then
			return false, nil
		end
		local now = os.clock()
		local maxHoldDist = (CFG.BfMode == "FARM" and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance) * 1.3
		local wDist = (part.Position - root.Position).Magnitude
		if wDist > maxHoldDist then
			return false, nil
		end
		local clearPath = isClearPath(cam.CFrame.Position, part, char)
		local sPos, onScr = cam:WorldToViewportPoint(part.Position)
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local inScreenFov = onScr and sPos.Z > 0 and ((Vector2.new(sPos.X, sPos.Y) - center).Magnitude <= (CFG.FOVRadius * 1.45))

		if clearPath and inScreenFov then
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
		if CFG.BfMode ~= "FARM" then return true end
		if CFG.IgnoreKatakuri and isKatakuriModel(model) then
			return false
		end
		if activeQuestTargetMob and activeQuestTargetMob ~= "" then
			if string.find(string.lower(model.Name), string.lower(activeQuestTargetMob), 1, true) then
				return true
			end
		end
		if CFG.FarmTargetMode == "BOSS" then
			return isBossModel(model)
		elseif CFG.FarmTargetMode == "MOB" then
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

		local function considerCandidate(char, isNpc)
			if not char or char == localChar or (useSkip and skippedTargets[char]) then return end
			if CFG.DisableAimInSafeZone and isCharacterInSafeZone(char) then return end
			if isNpc and not matchesFarmTargetFilter(char) then return end
			local part = getAimPart(char)
			if not part then return end
			local wDist = (part.Position - root.Position).Magnitude
			local effectiveMaxDist = (isNpc and CFG.BfMode == "FARM") and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance
			if wDist > effectiveMaxDist then return end
			local sPos, onScr = cam:WorldToViewportPoint(part.Position)
			if not ignoreFov and not (isNpc and CFG.BfMode == "FARM" and CFG.FarmTargetMode == "NEAREST") then
				if not onScr or sPos.Z <= 0 then return end
				local sDist = (Vector2.new(sPos.X, sPos.Y) - center).Magnitude
				if sDist > CFG.FOVRadius then return end
			end
			if not isClearPath(cam.CFrame.Position, part, char) then return end
			local sDist = (onScr and sPos.Z > 0) and (Vector2.new(sPos.X, sPos.Y) - center).Magnitude or (wDist * 2)
			local score
			if isNpc and CFG.BfMode == "FARM" then
				local questBonus = (activeQuestTargetMob and string.find(string.lower(char.Name), string.lower(activeQuestTargetMob), 1, true)) and -80 or 0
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

		if CFG.AimPlayers then
			for _, p in ipairs(Players:GetPlayers()) do
				if p == player or isTeammate(p) then continue end
				considerCandidate(p.Character, false)
			end
		end

		if CFG.AimNPCs then
			local f = workspace:FindFirstChild(CFG.EnemiesFolderName)
			if f then
				for _, m in ipairs(f:GetChildren()) do
					if m:IsA("Model") then
						considerCandidate(m, true)
					end
				end
			end
		end

		if not best and not ignoreFov then
			for _, p in ipairs(Players:GetPlayers()) do
				if CFG.AimPlayers and p ~= player and not isTeammate(p) then
					considerCandidate(p.Character, false)
				end
			end
			if CFG.AimNPCs then
				local f = workspace:FindFirstChild(CFG.EnemiesFolderName)
				if f then
					for _, m in ipairs(f:GetChildren()) do
						if m:IsA("Model") then
							considerCandidate(m, true)
						end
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
			if p == player or isTeammate(p) then continue end
			local oChar = p.Character
			if not isCharacterAlive(oChar) then continue end
			if CFG.DisableAimInSafeZone and (isLocalInSafeZone(player.Character, false) or isCharacterInSafeZone(oChar)) then continue end
			local oRoot = oChar:FindFirstChild("HumanoidRootPart")
			if not oRoot then continue end
			local dist = (oRoot.Position - root.Position).Magnitude
			if dist > CFG.AutoPvpDetectRange then continue end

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
		local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.PINK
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
			setTarget(findTarget(true) or findTarget(false))
		end
		return getAimPart(lockedCharacter)
	end

	local function tryAutoFireLocked(char, root, targetPart)
		if isUnloaded or not (CFG.AutoFireEnabled or CFG.AutoFarmStart) or isRunningCombo then return end
		if isLocalInSafeZone(char, false) or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter)) then return end
		if not char or not root or not targetPart then return end
		local maxDist = (CFG.BfMode == "FARM") and math.max(CFG.FarmRadius, CFG.MaxAimDistance) or CFG.MaxAimDistance
		local dist = (targetPart.Position - root.Position).Magnitude
		if dist > maxDist then return end
		local now = os.clock()
		if now - lastAutoFireClock < CFG.AutoFireInterval then return end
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
		hum.WalkSpeed = CFG.FastSpeedEnabled and CFG.FastWalkSpeed or CFG.NormalWalkSpeed
		if hum.UseJumpPower then hum.JumpPower = CFG.HighJumpEnabled and CFG.HighJumpPower or CFG.NormalJumpPower
		else hum.JumpHeight = CFG.HighJumpEnabled and CFG.HighJumpHeight or CFG.NormalJumpHeight end
	end

	local function updateWater()
		local _, hum, root = getRig()
		if isUnloaded or not CFG.WalkOnWaterEnabled or not hum or not root then
			if waterPlatform then pcall(function() waterPlatform:Destroy() end); waterPlatform = nil end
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
		if not topY or root.Position.Y < (topY - 5.5) then
			if waterPlatform then pcall(function() waterPlatform:Destroy() end); waterPlatform = nil end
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

	local function updateLootESP(root)
		if isUnloaded or not CFG.ESPEnabled or not CFG.ShowESPText or not CFG.IncludeLootESP or not root then
			clearLootESP()
			return
		end
		local activeKeys = {}
		for _, obj in ipairs(workspace:GetChildren()) do
			local isFruit = obj:IsA("Tool") and (string.find(string.lower(obj.Name), "fruit", 1, true) ~= nil or obj:FindFirstChild("Handle") ~= nil)
			local isChest = (string.find(string.lower(obj.Name), "chest", 1, true) ~= nil) and obj:IsA("BasePart")
			if isFruit or isChest then
				local anchor = isFruit and (obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")) or obj
				if anchor then
					local d = (anchor.Position - root.Position).Magnitude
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
							lbl.BackgroundTransparency = 0.2
							lbl.TextColor3 = isFruit and Color3.fromRGB(253, 224, 71) or THEME.AccentPink
							lbl.Font = Enum.Font.GothamBold
							lbl.TextSize = 9.5
							lbl.TextWrapped = true
							styleLabelSharp(lbl)
							Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
							lootEspEntries[obj] = bb
						end
						bb.Adornee = anchor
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
		local pal = ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.PINK
		if not isUnloaded and CFG.ESPEnabled and root then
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
				local f = workspace:FindFirstChild(CFG.EnemiesFolderName)
				if f then
					for _, m in ipairs(f:GetChildren()) do
						if m:IsA("Model") and m ~= localChar then
							local h = m:FindFirstChildOfClass("Humanoid")
							local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
							if h and r and h.Health > 0 then
								local prefix = isBossModel(m) and "[BOSS] " or ""
								table.insert(list, { m = m, h = h, r = r, n = prefix .. m.Name })
							end
						end
					end
				end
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
						lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), THEME.PanelBg, 0.2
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
		else
			clearLootESP()
		end
		for m, e in pairs(espEntries) do
			if not seen[m] or not m.Parent or isUnloaded then
				if e.bb then pcall(function() e.bb:Destroy() end) end
				if e.hl then pcall(function() e.hl:Destroy() end) end
				espEntries[m] = nil
			end
		end
	end

	-- Bong bóng mở/thu gọn màu hồng
	local bubbleBtn = Instance.new("TextButton")
	bubbleBtn.Size = UDim2.fromOffset(54, 54)
	bubbleBtn.Position = savedBubblePos
	bubbleBtn.BackgroundColor3 = THEME.PanelBg
	bubbleBtn.BackgroundTransparency = 0.08
	bubbleBtn.TextColor3 = THEME.AccentPink
	bubbleBtn.Font = Enum.Font.GothamBold
	bubbleBtn.TextSize = 11.5
	bubbleBtn.Text = "ARI"
	styleLabelSharp(bubbleBtn)
	bubbleBtn.Parent = hudGui
	Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
	local bStroke = Instance.new("UIStroke", bubbleBtn)
	bStroke.Color = THEME.AccentPink; bStroke.Thickness = 2; bStroke.Transparency = 0.1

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

	-- Container tổng (giống bố cục Banana Cat Hub trong ảnh: Tiêu đề nổi phía trên + 2 khung tách biệt bên dưới)
	local hubWrapper = Instance.new("Frame")
	hubWrapper.Name = "AriBananaStyleHub"
	hubWrapper.BackgroundTransparency = 1
	hubWrapper.Visible = isExpanded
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
	closeMiniBtn.BackgroundTransparency = 0.12
	closeMiniBtn.TextColor3 = THEME.AccentPink
	closeMiniBtn.Font = Enum.Font.GothamBold
	closeMiniBtn.TextSize = 13
	closeMiniBtn.Text = "—"
	styleLabelSharp(closeMiniBtn)
	closeMiniBtn.Parent = hubWrapper
	Instance.new("UICorner", closeMiniBtn).CornerRadius = UDim.new(0, 6)
	local cStroke = Instance.new("UIStroke", closeMiniBtn)
	cStroke.Color = THEME.BorderPink; cStroke.Thickness = 1

	-- Khung trái: Search + Danh sách Tab có vạch hồng bên trái
	local leftPanel = Instance.new("Frame")
	leftPanel.Name = "LeftSidebar"
	leftPanel.BackgroundColor3 = THEME.PanelBg
	leftPanel.BackgroundTransparency = 0.08
	leftPanel.BorderSizePixel = 0
	leftPanel.Parent = hubWrapper
	Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0, 8)
	local leftStroke = Instance.new("UIStroke", leftPanel)
	leftStroke.Color = THEME.BorderPink; leftStroke.Thickness = 1; leftStroke.Transparency = 0.35

	local searchBox = Instance.new("TextBox")
	searchBox.Name = "SearchBox"
	searchBox.Size = UDim2.new(1, -12, 0, 28)
	searchBox.Position = UDim2.fromOffset(6, 6)
	searchBox.BackgroundColor3 = THEME.InputBg
	searchBox.BackgroundTransparency = 0.08
	searchBox.TextColor3 = THEME.TextWhite
	searchBox.PlaceholderColor3 = THEME.TextMuted
	searchBox.PlaceholderText = "🔍 Search section or Func"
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
	sStroke.Color = THEME.BorderPink; sStroke.Thickness = 1; sStroke.Transparency = 0.55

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

	-- Khung phải: Header tên tab + kính lúp bên phải + danh sách chức năng
	local rightPanel = Instance.new("Frame")
	rightPanel.Name = "RightContentPanel"
	rightPanel.BackgroundColor3 = THEME.PanelBg
	rightPanel.BackgroundTransparency = 0.08
	rightPanel.BorderSizePixel = 0
	rightPanel.Parent = hubWrapper
	Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 8)
	local rightStroke = Instance.new("UIStroke", rightPanel)
	rightStroke.Color = THEME.BorderPink; rightStroke.Thickness = 1; rightStroke.Transparency = 0.35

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
	rightHeaderTitle.TextColor3 = THEME.TextWhite
	rightHeaderTitle.Font = Enum.Font.GothamBold
	rightHeaderTitle.TextSize = 13
	rightHeaderTitle.Text = "Cày"
	styleLabelSharp(rightHeaderTitle)
	rightHeaderTitle.Parent = rightHeader

	local rightSearchIcon = Instance.new("TextButton")
	rightSearchIcon.Size = UDim2.fromOffset(26, 26)
	rightSearchIcon.Position = UDim2.new(1, -30, 0.5, -13)
	rightSearchIcon.BackgroundTransparency = 1
	rightSearchIcon.TextColor3 = THEME.TextWhite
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
	rightDivider.BackgroundTransparency = 0.55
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

	-- Danh sách Tab theo đúng phong cách Banana Cat Hub trong ảnh
	local TABS = {
		{ id = "STATUS", title = "Trạng thái và máy chủ" },
		{ id = "PLAYER", title = "Nhân vật" },
		{ id = "FARM_CFG", title = "Cài đặt cày" },
		{ id = "SKILLS", title = "Chọn và giữ kỹ năng" },
		{ id = "FARM", title = "Cày" },
		{ id = "COMBO_FARM", title = "Cày kết hợp" },
		{ id = "ESP_PVP", title = "ESP & PVP Aim" },
		{ id = "SYS", title = "Di chuyển & Hệ thống" },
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

	-- Tiêu đề nhóm căn giữa giống "Cài đặt cày" trong ảnh
	local function addCenteredSectionHeader(text)
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = rightRowOrder; rightRowOrder += 1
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

	-- Hàng hiển thị thông tin trạng thái
	local function addInfoRow(labelText, valueText, valueColor)
		local row = Instance.new("Frame")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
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
		val.TextColor3 = valueColor or THEME.AccentPink
		val.Font = Enum.Font.GothamBold
		val.TextSize = 11.5
		val.Text = tostring(valueText)
		styleLabelSharp(val)
		val.Parent = row
	end

	-- Hàng số giống "Bán kính cày quanh nhân vật [ 300 ]" trong ảnh
	local function addNumberRow(labelText, valueText, onStep)
		local row = Instance.new("Frame")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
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
		boxBtn.TextColor3 = THEME.TextWhite
		boxBtn.Font = Enum.Font.GothamBold
		boxBtn.TextSize = 11.5
		boxBtn.Text = tostring(valueText)
		styleLabelSharp(boxBtn)
		boxBtn.Parent = row
		Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 6)
		local bSt = Instance.new("UIStroke", boxBtn)
		bSt.Color = THEME.BorderPink; bSt.Thickness = 1; bSt.Transparency = 0.55
		trackConn(boxBtn.MouseButton1Click:Connect(onStep))
	end

	-- Hàng chọn kiểu có mũi tên > giống "Chọn kiểu cày: >" trong ảnh
	local function addCycleRow(labelText, currentValText, onCycle)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundColor3 = THEME.RowBg
		row.BackgroundTransparency = 0.1
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = rightScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -120, 1, 0)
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
		valLbl.Size = UDim2.fromOffset(88, 22)
		valLbl.Position = UDim2.new(1, -112, 0.5, -11)
		valLbl.BackgroundTransparency = 1
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = THEME.AccentPink
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 11
		valLbl.Text = tostring(currentValText)
		styleLabelSharp(valLbl)
		valLbl.Parent = row

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Size = UDim2.fromOffset(18, 22)
		arrowLbl.Position = UDim2.new(1, -22, 0.5, -11)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.TextColor3 = THEME.TextWhite
		arrowLbl.Font = Enum.Font.GothamBold
		arrowLbl.TextSize = 14
		arrowLbl.Text = ">"
		styleLabelSharp(arrowLbl)
		arrowLbl.Parent = row

		trackConn(row.MouseButton1Click:Connect(onCycle))
	end

	-- Hàng checkbox ô vuông bên phải giống ảnh
	local function addCheckRow(labelText, isChecked, onToggle)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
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
		boxSt.Color = THEME.AccentPink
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
		else
			setTarget(nil)
		end
		updateFOV()
		refreshUI()
	end

	local function applyBfMode(mode, preferredTarget)
		if isUnloaded then return end
		CFG.BfMode = (mode == "FARM") and "FARM" or "PVP"
		table.clear(skippedTargets)
		if CFG.BfMode == "FARM" then
			CFG.AimPlayers = false
			CFG.AimNPCs = true
			CFG.IncludePlayers = false
			CFG.IncludeNPCs = true
			CFG.SafeFarmEnabled = true
			CFG.AimPriorityMode = "DISTANCE"
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, CFG.FarmRadius)
			CFG.FOVRadius = math.clamp(math.max(CFG.FOVRadius, 320), CFG.MinFOVRadius, CFG.MaxFOVRadius)
		else
			CFG.AimPlayers = true
			CFG.AimNPCs = false
			CFG.IncludePlayers = true
			CFG.IncludeNPCs = false
			CFG.SafeFarmEnabled = false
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
		elseif CFG.AimEnabled or CFG.AutoFarmStart or (isExecutingSkill and CFG.FullSkillAimAllTools) then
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
		if CFG.BfMode == "FARM" and not isLocalInSafeZone(player.Character, true) then
			setTarget(findTarget(true) or findTarget(false))
		end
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
		if CFG.BfMode == "FARM" then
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
		CFG.SafeFarmMaxEngageDist = math.max(CFG.SafeFarmMaxEngageDist, CFG.SafeFarmBackOffset + 24)
		local char, _, root = getRig()
		if char and root then
			updateSafeFarmPosition(char, root)
		end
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
		if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) and (not lockedCharacter or not lockedCharacter.Parent) then
			setTarget(findTarget(false) or findTarget(false, true))
		end
		refreshUI()
	end

	local function applyPreset(name)
		local p = PRESETS[name]
		if not p then return end
		CFG.ActivePreset = name
		for k, v in pairs(p) do if CFG[k] ~= nil then CFG[k] = v end end
		if CFG.BfMode == "FARM" then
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
		if CFG.AimEnabled and CFG.AimNPCs and not isLocalInSafeZone(player.Character, true) then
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
		if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then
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

		local items = {
			-- Tab: Trạng thái và máy chủ
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Chế độ hoạt động", val = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode, col = THEME.AccentPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Trạng thái vùng an toàn",
				val = inSafe and "TRONG VÙNG AN TOÀN" or "NGOÀI VÙNG AN TOÀN",
				col = inSafe and Color3.fromRGB(253, 224, 71) or THEME.AccentPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Cấp độ & Quái nhiệm vụ",
				val = string.format("Lv.%d | %s", lvNow, tierNow and tierNow.mob or "N/A"),
				col = THEME.BrightPink
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Mục tiêu đang khóa",
				val = lockedCharacter and shortNameCompact(lockedCharacter.Name, 14) or "Không có",
				col = THEME.TextWhite
			},
			{
				tab = "STATUS", section = "Trạng thái và máy chủ", kind = "info",
				label = "Số người chơi trong server",
				val = tostring(#Players:GetPlayers()),
				col = THEME.AccentPink
			},

			-- Tab: Nhân vật
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Tự bật Haki Vũ Trang (Buso)", val = CFG.AutoHakiEnabled,
				cb = function() CFG.AutoHakiEnabled = not CFG.AutoHakiEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Tự bật Haki Quan Sát (Ken)", val = CFG.AutoKenEnabled,
				cb = function() CFG.AutoKenEnabled = not CFG.AutoKenEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Tự kích hoạt Tộc V3/V4 (Race Skill)", val = CFG.AutoRaceSkillEnabled,
				cb = function() CFG.AutoRaceSkillEnabled = not CFG.AutoRaceSkillEnabled; refreshUI() end
			},
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Đi trên mặt nước", val = CFG.WalkOnWaterEnabled,
				cb = function() CFG.WalkOnWaterEnabled = not CFG.WalkOnWaterEnabled; updateWater(); refreshUI() end
			},
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Tăng tốc chạy (WalkSpeed)", val = CFG.FastSpeedEnabled,
				cb = function()
					CFG.FastSpeedEnabled = not CFG.FastSpeedEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},
			{
				tab = "PLAYER", section = "Haki, Tộc & Chỉ số nhân vật", kind = "check",
				label = "Tăng chiều cao nhảy (Jump)", val = CFG.HighJumpEnabled,
				cb = function()
					CFG.HighJumpEnabled = not CFG.HighJumpEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},

			-- Tab: Cài đặt cày
			{
				tab = "FARM_CFG", section = "Thiết lập gom quái & né đòn", kind = "check",
				label = "Gom quái quanh mục tiêu (Bring Mob)", val = CFG.BringMobEnabled,
				cb = function() CFG.BringMobEnabled = not CFG.BringMobEnabled; refreshUI() end
			},
			{
				tab = "FARM_CFG", section = "Thiết lập gom quái & né đòn", kind = "num",
				label = "Bán kính gom quái (m)", val = CFG.BringMobRadius, cb = cycleBringRadius
			},
			{
				tab = "FARM_CFG", section = "Thiết lập gom quái & né đòn", kind = "check",
				label = "Lùi né quanh quái khi Farm", val = CFG.SafeFarmEnabled,
				cb = function()
					CFG.SafeFarmEnabled = not CFG.SafeFarmEnabled
					if not CFG.SafeFarmEnabled then clearSafeFarmAnchor() end
					refreshUI()
				end
			},
			{
				tab = "FARM_CFG", section = "Thiết lập gom quái & né đòn", kind = "num",
				label = "Khoảng cách lùi né (m)", val = CFG.SafeFarmBackOffset, cb = cycleSafeFarmDist
			},
			{
				tab = "FARM_CFG", section = "Thiết lập gom quái & né đòn", kind = "cycle",
				label = "Thư mục NPC / Quái", val = CFG.EnemiesFolderName, cb = cycleEnemiesFolder
			},

			-- Tab: Chọn và giữ kỹ năng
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

			-- Tab: Cày (y hệt bố cục trong ảnh mẫu)
			{
				tab = "FARM", section = "Cài đặt cày", kind = "cycle",
				label = "Chọn kiểu cày:", val = FARM_TARGET_LABELS[CFG.FarmTargetMode] or CFG.FarmTargetMode,
				cb = cycleFarmTargetMode
			},
			{
				tab = "FARM", section = "Cài đặt cày", kind = "num",
				label = "Bán kính cày quanh nhân vật", val = CFG.FarmRadius, cb = cycleFarmRadius
			},
			{
				tab = "FARM", section = "Cài đặt cày", kind = "check",
				label = "Bỏ qua Katakuri", val = CFG.IgnoreKatakuri,
				cb = function() CFG.IgnoreKatakuri = not CFG.IgnoreKatakuri; refreshUI() end
			},
			{
				tab = "FARM", section = "Cài đặt cày", kind = "check",
				label = "Tự nhận nhiệm vụ theo cấp (Auto Quest)", val = CFG.AutoQuestEnabled,
				cb = function() CFG.AutoQuestEnabled = not CFG.AutoQuestEnabled; refreshUI() end
			},
			{
				tab = "FARM", section = "Cài đặt cày", kind = "check",
				label = "Tự nhận nhiệm vụ Katakuri, Xương hoặc Tyrant", val = CFG.AutoQuestKatakuriBone,
				cb = function() CFG.AutoQuestKatakuriBone = not CFG.AutoQuestKatakuriBone; refreshUI() end
			},
			{
				tab = "FARM", section = "Cài đặt cày", kind = "check",
				label = "Bắt đầu cày", val = CFG.AutoFarmStart,
				cb = function()
					CFG.AutoFarmStart = not CFG.AutoFarmStart
					if CFG.AutoFarmStart then
						applyBfMode("FARM")
						if not isLocalInSafeZone(player.Character, true) then
							CFG.AimEnabled = true
							setTarget(findTarget(false) or findTarget(true, true))
						end
					else
						CFG.AimEnabled = false
						setTarget(nil)
					end
					updateFOV()
					refreshUI()
				end
			},

			-- Tab: Cày kết hợp
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "cycle",
				label = "Chuyển nhanh PVP / FARM", val = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode,
				cb = cycleBfMode
			},
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "check",
				label = "Tự hút Fruit & Rương gần", val = CFG.AutoCollectLootEnabled,
				cb = function() CFG.AutoCollectLootEnabled = not CFG.AutoCollectLootEnabled; refreshUI() end
			},
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "check",
				label = "Tự chuyển PVP khi bị đánh", val = CFG.AutoPvpOnAttackEnabled,
				cb = function() CFG.AutoPvpOnAttackEnabled = not CFG.AutoPvpOnAttackEnabled; refreshUI() end
			},
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "cycle",
				label = "Chạy / Dừng chuỗi Combo", val = isRunningCombo and "ĐANG CHẠY" or "CHẠY",
				cb = toggleCombo
			},
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "check",
				label = "Xoay vòng các Tool trong Combo", val = CFG.CycleToolsInCombo,
				cb = function() CFG.CycleToolsInCombo = not CFG.CycleToolsInCombo; refreshUI() end
			},
			{
				tab = "COMBO_FARM", section = "Cày kết hợp & Thu thập", kind = "check",
				label = "Trả về Tool đầu sau Combo", val = CFG.ReturnToFirstTool,
				cb = function() CFG.ReturnToFirstTool = not CFG.ReturnToFirstTool; refreshUI() end
			},

			-- Tab: ESP & PVP Aim
			{
				tab = "ESP_PVP", section = "Nhắm mục tiêu & Safe-Zone", kind = "check",
				label = "Bật khóa & nhắm mục tiêu", val = CFG.AimEnabled, cb = toggleAim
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
				label = "Nhắm NPC / Quái / Boss", val = CFG.AimNPCs,
				cb = function()
					CFG.AimNPCs = not CFG.AimNPCs
					if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then setTarget(findTarget(true) or findTarget(false)) end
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
				label = "ESP NPC / Quái / Boss", val = CFG.IncludeNPCs,
				cb = function() CFG.IncludeNPCs = not CFG.IncludeNPCs; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "ESP Fruit & Rương", val = CFG.IncludeLootESP,
				cb = function() CFG.IncludeLootESP = not CFG.IncludeLootESP; updateESP(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "num",
				label = "Tầm quét ESP tối đa (m)", val = CFG.MaxESPDistance, cb = cycleEspRange
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc ESP", val = ESP_COLOR_LABELS[CFG.ESPColorMode] or CFG.ESPColorMode,
				cb = cycleEspColor
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị vòng FOV", val = CFG.ShowFOVCircle,
				cb = function() CFG.ShowFOVCircle = not CFG.ShowFOVCircle; updateFOV(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc vòng FOV", val = FOV_COLOR_LABELS[CFG.FOVColorMode] or CFG.FOVColorMode,
				cb = cycleFovColor
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị tia nối mục tiêu", val = CFG.ShowTracerLine,
				cb = function() CFG.ShowTracerLine = not CFG.ShowTracerLine; updateTracer2D(); refreshUI() end
			},
			{
				tab = "ESP_PVP", section = "Hiển thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc tia mục tiêu", val = TRACER_COLOR_LABELS[CFG.TracerColorMode] or CFG.TracerColorMode,
				cb = cycleTracerColor
			},

			-- Tab: Di chuyển & Hệ thống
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
					clearSafeFarmAnchor()
					clearLootESP()
					for k, v in pairs(DEFAULT_TOGGLES) do
						CFG[k] = v
					end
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
				matchedCount += 1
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
			emptyLbl.LayoutOrder = rightRowOrder; rightRowOrder += 1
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
				totalH += child.Size.Y.Offset + 6
			end
		end
		rightScroll.CanvasSize = UDim2.fromOffset(0, totalH)
	end

	-- Tạo các nút tab bên trái có vạch đứng màu hồng bên trái khi được chọn (y hệt Banana Cat Hub)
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
			tb.btn.BackgroundTransparency = isAct and 0.15 or 1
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
			if isUnloaded or cancelCombo or not c or not ah then break end
			if isLocalInSafeZone(c, false) then break end
			local tp = ensureSkillAimTarget()
			if tp and ar and CFG.FullSkillAimAllTools then
				snapAimTowardTarget(ar, tp, CFG.HoldCheckInterval, boost)
			end
			el += task.wait(CFG.HoldCheckInterval)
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
		if not char or not hum then return end
		if isLocalInSafeZone(char, true) then return end
		if CFG.AutoEnableAimOnCombo and not CFG.AimEnabled then
			CFG.AimEnabled = true
			setTarget(findTarget(true) or findTarget(false))
			updateFOV()
		end
		isRunningCombo, cancelCombo, isExecutingSkill = true, false, true
		local tpInit = ensureSkillAimTarget()
		if tpInit and root and CFG.FullSkillAimAllTools then
			snapAimTowardTarget(root, tpInit, 0.03, CFG.SkillTurnBoost)
		end
		refreshUI()
		task.spawn(function()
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
					if isUnloaded or cancelCombo or not c or not h or isLocalInSafeZone(c, false) then break end
					local tp = ensureSkillAimTarget()
					if tp and r and (CFG.LockCharacterFacing or CFG.FullSkillAimAllTools) then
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

	local aimStepName = "AriHubV11BetaAim"

	unloadHub = function()
		if isUnloaded then return end
		isUnloaded = true
		cancelCombo = true
		isRunningCombo = false
		isExecutingSkill = false
		activeQuestTargetMob = nil
		CFG.AimEnabled = false
		CFG.AutoFarmStart = false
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
		applyFpsBoost(false)
		clearSafeFarmAnchor()
		clearLootESP()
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
		if waterPlatform then pcall(function() waterPlatform:Destroy() end); waterPlatform = nil end
		if lockedTargetValue then pcall(function() lockedTargetValue:Destroy() end); lockedTargetValue = nil end
		if hudGui then pcall(function() hudGui:Destroy() end); hudGui = nil end

		for _, key in ipairs({ "AriHubV11BetaCleanup", "AnokaV11BetaCleanup", "PvpproV1BetaCleanup" }) do
			_G[key] = nil
		end
		print("[" .. HUB_TITLE .. "]: Đã gỡ script và dọn dẹp giao diện + vòng lặp.")
	end

	_G.AriHubV11BetaCleanup = unloadHub
	_G.AnokaV11BetaCleanup = unloadHub
	_G.PvpproV1BetaCleanup = unloadHub

	applyPreset(CFG.ActivePreset); applyBubblePos(); applyHubLayout(); refreshUI()

	trackConn(player.CharacterAdded:Connect(function(char)
		if isUnloaded then return end
		isSkyEvading, lastKnownHealth, lastSafeHorizontalVel = false, nil, Vector3.zero
		isExecutingSkill = false
		activeQuestTargetMob = nil
		lastSafeZoneCheckClock = 0
		clearSafeFarmAnchor()
		setTarget(nil); table.clear(skippedTargets); applyBubblePos(); applyHubLayout()
		local h = char:WaitForChild("Humanoid", 5)
		if h and not isUnloaded then task.wait(0.1); applyStats(h) end
		refreshUI()
	end))
	local _, initH = getRig()
	if initH then applyStats(initH) end

	RunService:BindToRenderStep(aimStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if isUnloaded then return end
		local char, _, root = getRig()
		local inSafe = isLocalInSafeZone(char, false)
		updateFOV()
		local activeAim = (not inSafe) and (CFG.AimEnabled or CFG.AutoFarmStart or (isExecutingSkill and CFG.FullSkillAimAllTools))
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
		updateSafeFarmPosition(char, root)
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
		if (not inSafe) and CFG.AutoPvpOnAttackEnabled and CFG.BfMode == "FARM" and char and hum and root and (now - lastAutoPvpClock >= CFG.AutoPvpCooldown) then
			local attacker = findNearbyAttacker(root, hpDroppedRecently)
			if attacker then
				lastAutoPvpClock = now
				applyBfMode("PVP", attacker)
			end
		end
		if char and hum and root then
			if inSafe then
				activeQuestTargetMob = nil
				clearSafeFarmAnchor()
			else
				updateAutoQuest(char, root)
				updateSafeFarmPosition(char, root)
				updateBringMobs(char, root)
				updateAutoHaki(char)
				updateAutoKen(char)
				updateAutoRaceSkill(char)
				updateAutoSkillSpam(char, root)
				updateAutoCollectLoot(char, root)
			end
			applyAntiPhysics(char, hum, root)
		else
			activeQuestTargetMob = nil
			clearSafeFarmAnchor()
		end
		if now - lastWaterCheckClock >= 0.04 then lastWaterCheckClock = now; updateWater() end
		if now - lastESPClock >= CFG.ESPUpdateInterval then lastESPClock = now; updateESP() end
		if hum then
			local goal = CFG.FastSpeedEnabled and CFG.FastWalkSpeed or CFG.NormalWalkSpeed
			if math.abs(hum.WalkSpeed - goal) > 0.2 then hum.WalkSpeed = goal end
		end
	end))
end)()
