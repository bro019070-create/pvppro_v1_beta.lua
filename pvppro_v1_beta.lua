-- ARI BANANA HUB V6.2 (FIXED ACTIVATION & EXECUTOR COMPATIBILITY)
return (function()
	local function safeSrv(n)
		local ok, s = pcall(function() return game:GetService(n) end)
		return ok and s or nil
	end

	local Players = safeSrv("Players")
	local RunService = safeSrv("RunService")
	local UserInputService = safeSrv("UserInputService")
	local ReplicatedStorage = safeSrv("ReplicatedStorage")
	local HttpService = safeSrv("HttpService")
	local VirtualInputManager = safeSrv("VirtualInputManager")
	local VirtualUser = safeSrv("VirtualUser")
	local Lighting = safeSrv("Lighting")
	local TeleportService = safeSrv("TeleportService")
	local GuiService = safeSrv("GuiService")
	local CoreGui = safeSrv("CoreGui")
	local TweenService = safeSrv("TweenService")
	local ContentProvider = safeSrv("ContentProvider")

	if not Players then return end
	local player = Players.LocalPlayer
	if not player then
		local ok, p = pcall(function() return Players.PlayerAdded:Wait() end)
		player = ok and p or Players:FindFirstChildOfClass("Player")
	end
	if not player then return end

	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		pcall(function() playerGui = player:WaitForChild("PlayerGui", 8) end)
	end
	if not playerGui then return end

	for _, k in ipairs({
		"AriBananaHubV62Cleanup", "AriBananaHubV61Cleanup", "AriBananaHubV60Cleanup",
		"AriBananaHubV59Cleanup", "AriBananaHubV58Cleanup", "AriAnimeHubV57Cleanup",
		"AriAnimeHubV56Cleanup", "AriAnimeHubV55Cleanup", "AriAnimeHubV54Cleanup",
		"AriAnimeHubV53Cleanup", "AriAnimeHubV52Cleanup", "AriAnimeHubV51Cleanup",
		"AriAnimeHubV3Cleanup"
	}) do
		if type(_G[k]) == "function" then pcall(_G[k]) end
	end

	local isUnloaded = false
	local startClock = os.clock()
	local conns = {}
	local function onConn(c)
		if c then table.insert(conns, c) end
		return c
	end

	local CONFIG_FILE = "AriBananaHub_V62_BF_" .. tostring(player.UserId) .. ".json"

	local THEMES = {
		{ name = "Banana Gold", accent = Color3.fromRGB(250, 204, 21), accentDark = Color3.fromRGB(161, 120, 12), inkOnAccent = Color3.fromRGB(20, 16, 4) },
		{ name = "Maru Crimson", accent = Color3.fromRGB(255, 34, 62), accentDark = Color3.fromRGB(145, 14, 28), inkOnAccent = Color3.fromRGB(255, 250, 252) },
		{ name = "Cyan", accent = Color3.fromRGB(82, 224, 245), accentDark = Color3.fromRGB(32, 138, 165), inkOnAccent = Color3.fromRGB(10, 24, 30) },
		{ name = "Emerald", accent = Color3.fromRGB(78, 232, 152), accentDark = Color3.fromRGB(28, 138, 86), inkOnAccent = Color3.fromRGB(10, 26, 18) },
	}

	local SPEED_PRESETS = { 32, 55, 85, 120, 160 }
	local WEAPON_CHOICES = { "Melee", "Sword", "Fruit", "Gun" }
	local FARM_POS_CHOICES = { "Above", "Behind", "Below" }
	local MASTERY_METHOD_CHOICES = { "Level Farm", "Mob Farm", "Boss Farm" }
	local MATERIAL_CHOICES = { "All Materials", "Ectoplasm", "Mystic Droplet", "Magma Ore", "Demonic Wisp", "Vampire Fang", "Dragon Scale", "Gunpowder", "Fish Tail", "Leather", "Scrap Metal" }
	local AURA_DIST_CHOICES = { 2500, 5000, 8000, 15000 }
	local TWEEN_SPEED_CHOICES = { 320, 400, 420, 560 }
	local SKILL_LIST_CHOICES = { "Z, X, C, V, F", "Z, X, C, V", "Z, X, C", "Z, X" }
	local RAID_CHOICES = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Dough" }
	local RARITY_CHOICES = { "Mythical & Legendary", "Mythical Only", "All Fruits" }
	local ISLAND_TP_CHOICES = { "Mirage Island", "Prehistoric Island", "Kitsune Island", "Temple of Time", "Tiki Outpost", "Hydra Island", "Mansion", "Castle on the Sea", "Port Town", "Marine Fortress" }
	local TEAM_CHOICES = { "Pirates", "Marines" }
	local GEAR_CHOICES = { "Gear 1", "Gear 2", "Gear 3", "Awaken" }
	local AURA_COLOR_CHOICES = { "Pure Red", "Winter Sky", "Snow White", "All Rare Colors" }

	local MATERIAL_MOB_MAP = {
		["Ectoplasm"] = { "Ship Steward", "Ship Officer", "Ship Deckhand", "Engineer" },
		["Magma Ore"] = { "Military Soldier", "Military Spy", "Magma Ninja" },
		["Mystic Droplet"] = { "Water Fighter", "Sea Soldier" },
		["Demonic Wisp"] = { "Demonic Soul" },
		["Vampire Fang"] = { "Vampire" },
		["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
		["Gunpowder"] = { "Pistol Billionaire" },
		["Fish Tail"] = { "Fishman Warrior", "Fishman Commando" },
		["Leather"] = { "Brute", "Pirate", "Forest Pirate" },
		["Scrap Metal"] = { "Pirate Millionaire", "Jungle Pirate", "Factory Staff" },
	}

	local FULL_MOON_TEXTURES = {
		["rbxassetid://9709149431"] = true,
		["rbxassetid://9709143733"] = true,
	}

	local FRAMEWORK_CONFIG = {
		TargetName = "Dough King",
		HoverHeight = 15,
		AttackRange = 20,
		AttackCooldown = 0.5,
		TeleportSpeed = 0.12,
		AutoTarget = true,
		EnableFly = true,
		RemoteEvents = {
			["Fire"] = "Fire",
			["UseFruit"] = "UseFruit",
			["BuyFruit"] = "BuyFruit",
			["Spin"] = "Spin",
			["Teleport"] = "Teleport",
			["AcceptQuest"] = "AcceptQuest",
			["AutoEat"] = "AutoEat",
			["MoveTo"] = "MoveTo",
		},
		AutoFarm = {
			Enabled = false,
			TargetFruit = "Magma",
			MinLevel = 700,
			FarmLocation = Vector3.new(0, 0, 0),
			AutoTeleport = false,
		},
		AutoSpin = {
			Enabled = false,
			TargetFruit = "Spirit",
			MaxSpins = 9999,
			WaitTime = 0.5,
		},
		Speedhack = {
			Enabled = false,
			SpeedMultiplier = 2.0,
		},
	}

	local DEFAULT_CFG = {
		ThemeName = "Banana Gold",

		SelectedTeam = "Pirates",
		SelectedIslandTP = "Mirage Island",
		WalkSpeedVal = 85,
		JumpPowerVal = 65,
		ChangeWalkSpeed = false,
		ChangeJumpPower = false,
		InfiniteJump = false,
		NoFogFullBright = false,
		WalkOnWater = true,

		SelectWeapon = "Melee",
		FastAttackSafe = true,
		UseSkillsPlusM1 = true,
		AutoClick = false,
		AutoBuso = true,
		AutoKen = true,
		AutoDodgeLowHp = false,
		DodgeHpThreshold = 30,
		AutoV3 = false,
		AutoV4 = false,
		BringMobCount = 4,
		BringMob = true,
		FastTweenSpeed = 400,

		SelectSkillsMelee = "Z, X, C, V, F",
		SelectSkillsSword = "Z, X, C, V, F",
		SelectSkillsGun = "Z, X, C, V, F",
		SelectSkillsFruit = "Z, X, C, V, F",
		UseSkillFastNotHold = true,
		DelayMelee = 0.25,
		DelaySword = 0.25,
		DelayGun = 0.25,
		DelayFruit = 0.25,
		AutoUseSkills = true,

		SelectMethodFarm = "Above",
		DistanceFarmAura = 5000,
		IgnoreAttackKatakuri = false,
		HopFindKatakuri = false,
		AutoQuest = true,
		StartFarm = false,
		AutoSecretQuest = false,
		FarmBones = false,
		SelectMethodMastery = "Level Farm",
		HealthMasteryPct = 40,
		FarmMastery = false,
		SelectMaterial = "Ectoplasm",
		FarmMaterial = false,

		SelectedAuraColor = "All Rare Colors",
		HopFindAuraColor = false,

		AutoNewWorld = false,
		AutoThirdWorld = false,
		TeleportToFruit = false,
		AutoCollectChests = false,
		AutoFactory = false,
		AutoEliteHunter = false,
		HopEliteHunter = false,
		AutoSummonRipIndra = false,
		AttackRipIndra = false,
		AutoSummonSoulReaper = false,
		AttackSoulReaper = false,
		AutoSummonDoughKing = false,
		AttackDoughKing = false,
		HopDoughKing = false,

		SelectedMobName = "Nearest Mob",
		KillMob = false,
		KillBoss = false,
		KillAllBoss = false,
		AutoCollectBerry = false,
		HopFindBerry = false,

		RandomDevilFruit = false,
		AutoStoreFruit = false,
		SelectRaid = "Ice",
		AutoRaid = false,
		AutoAwakeFruit = false,
		AutoJoinDungeon = false,
		AutoKillDungeon = false,

		AutoSeaAttack = false,
		AutoSailSpawnEvent = false,
		AutoFindMirage = false,
		AutoFindKitsune = false,
		AutoFindLeviathan = false,
		AutoRepairShip = false,
		BoatSpeedVal = 300,
		ChangeBoatSpeed = false,

		AutoUpgradeRaceV2 = false,
		AutoUpgradeRaceV3 = false,
		AutoTrial = false,
		SelectGear = "Gear 1",
		AutoBuyGear = false,

		AutoGetCDK = false,
		AutoGetSoulGuitar = false,
		AutoGetYama = false,
		AutoGetTushita = false,
		AutoGetItems = false,
		AutoUpgradeSwordInv = false,
		AutoUpgradeGunInv = false,

		AutoFindPrehistoric = false,
		AutoCollectBone = false,
		AutoCollectEgg = false,

		ESPBerry = false,
		ESPIsland = true,
		ESPFruit = true,
		ESPPlayer = true,
		PlayerSpyInspect = false,

		SelectedPlayerPVP = "Nearest",
		TeleportPlayer = false,
		AimbotPlayer = false,

		WebhookUrl = "",
		DiscordPingId = "",
		PingEveryoneOrId = false,
		NotiProfile = false,
		SelectRarityFruit = "Mythical & Legendary",
		WebhookStoreFruit = false,
		WebhookPrehistoric = false,
		WebhookLeviathan = false,
		WebhookMirage = false,

		WhiteScreen = false,
		BlackScreen = false,
		AutoRejoinDisconnect = false,
		BoostFps = false,
		AntiAFK = true,
	}

	local CFG = {}
	for k, v in pairs(DEFAULT_CFG) do CFG[k] = v end
	CFG.BringMobCount = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8)
	CFG.AutoClick = false

	local function safeEncode(tbl)
		if not HttpService then return nil end
		local ok, res = pcall(function() return HttpService:JSONEncode(tbl) end)
		return ok and type(res) == "string" and res or nil
	end

	local function safeDecode(raw)
		if not HttpService or type(raw) ~= "string" or #raw == 0 then return nil end
		local ok, res = pcall(function() return HttpService:JSONDecode(raw) end)
		return ok and type(res) == "table" and res or nil
	end

	local function saveConfig()
		CFG.BringMobCount = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8)
		CFG.AutoClick = false
		local enc = safeEncode(CFG)
		if not enc then return end
		pcall(function()
			_G[CONFIG_FILE] = enc
			if type(writefile) == "function" then pcall(writefile, CONFIG_FILE, enc) end
		end)
	end

	local function loadConfig()
		pcall(function()
			local raw = nil
			if type(isfile) == "function" and type(readfile) == "function" then
				local okIs, exists = pcall(isfile, CONFIG_FILE)
				if okIs and exists then
					local okRd, content = pcall(readfile, CONFIG_FILE)
					if okRd and type(content) == "string" then raw = content end
				end
			end
			if not raw and type(_G[CONFIG_FILE]) == "string" then raw = _G[CONFIG_FILE] end
			local dec = safeDecode(raw)
			if dec then
				for k, v in pairs(dec) do
					if CFG[k] ~= nil then CFG[k] = v end
				end
			end
		end)
		if not CFG.SelectMethodFarm or CFG.SelectMethodFarm == "" then
			CFG.SelectMethodFarm = "Above"
		end
		CFG.BringMobCount = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8)
		CFG.AutoClick = false
	end

	loadConfig()

	local function GetRemote(name)
		if not name or name == "" then return nil end
		local mappedName = FRAMEWORK_CONFIG.RemoteEvents[name] or name
		local roots = { ReplicatedStorage, player }
		for _, rootObj in ipairs(roots) do
			if rootObj then
				local direct = rootObj:FindFirstChild(mappedName) or rootObj:FindFirstChild(name)
				if direct and (direct:IsA("RemoteEvent") or direct:IsA("RemoteFunction")) then
					return direct
				end
				for _, d in ipairs(rootObj:GetDescendants()) do
					if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and (d.Name == mappedName or d.Name == name) then
						return d
					end
				end
			end
		end
		return nil
	end

	local function FireRemote(name, ...)
		local remote = GetRemote(name)
		if not remote then return false end
		local args = { ... }
		local ok = pcall(function()
			if remote:IsA("RemoteEvent") then
				remote:FireServer(table.unpack(args))
			elseif remote:IsA("RemoteFunction") then
				remote:InvokeServer(table.unpack(args))
			end
		end)
		return ok
	end

	local origLightingState = nil
	local function captureLightingOnce()
		if origLightingState or not Lighting then return end
		pcall(function()
			origLightingState = {
				FogEnd = Lighting.FogEnd,
				FogStart = Lighting.FogStart,
				Brightness = Lighting.Brightness,
				GlobalShadows = Lighting.GlobalShadows,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
			}
		end)
	end

	local function applyEnvironmentLighting()
		if not Lighting then return end
		captureLightingOnce()
		pcall(function()
			if CFG.NoFogFullBright then
				Lighting.FogStart = 0
				Lighting.FogEnd = 100000
				Lighting.Brightness = 2.2
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(190, 190, 195)
				Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 205)
				for _, eff in ipairs(Lighting:GetChildren()) do
					if eff:IsA("Atmosphere") then
						eff.Density = 0
						eff.Haze = 0
					end
				end
			elseif origLightingState then
				Lighting.FogEnd = origLightingState.FogEnd
				Lighting.FogStart = origLightingState.FogStart
				Lighting.Brightness = origLightingState.Brightness
				Lighting.GlobalShadows = origLightingState.GlobalShadows
				Lighting.Ambient = origLightingState.Ambient
				Lighting.OutdoorAmbient = origLightingState.OutdoorAmbient
			end
		end)
	end

	local playerList = { "Nearest" }
	local function refreshPlayers()
		playerList = { "Nearest" }
		if not Players then return end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then table.insert(playerList, p.Name) end
		end
		if not table.find(playerList, CFG.SelectedPlayerPVP) then
			CFG.SelectedPlayerPVP = "Nearest"
		end
	end
	refreshPlayers()

	local mobList = { "Nearest Mob" }
	local function cleanMobName(n)
		local s = tostring(n or "")
		s = string.gsub(s, "%s*%[.-%]", "")
		s = string.gsub(s, "^%s*(.-)%s*$", "%1")
		return string.lower(s)
	end

	local function refreshMobs()
		mobList = { "Nearest Mob" }
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end
		local seen = {}
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") then
				local rawN = tostring(m.Name or "")
				local cN = cleanMobName(rawN)
				if #cN > 0 and not seen[cN] then
					seen[cN] = true
					table.insert(mobList, rawN)
				end
			end
		end
		if not table.find(mobList, CFG.SelectedMobName) then
			CFG.SelectedMobName = "Nearest Mob"
		end
	end

	local lastAttackClock = 0
	local lastHitPacketClock = 0
	local lastSkillClock = 0
	local skillCycleIdx = 1
	local lastBringClock = 0
	local lastRejoinClock = 0
	local lastHopClock = 0
	local lastFruitRollClock = 0
	local lastQuestScanClock = 0
	local lastV3Clock = 0
	local lastV4Clock = 0
	local lastRaidClock = 0
	local lastAwakeClock = 0
	local lastWaterClock = 0
	local lastAuraCheckClock = 0
	local lastQuestChainClock = 0
	local lastSpyPrintClock = 0
	local lastSecretClock = 0
	local lastFrameworkSpinClock = 0
	local isRollingFruit = false
	local isHopping = false
	local cachedCollectPart = nil
	local cachedCollectModel = nil
	local lastCollectScanClock = 0
	local waterPart = nil
	local hoverBodyVel = nil
	local hoverBodyGyro = nil
	local isHoverActive = false
	local isNoClipActive = false
	local espStore = {}
	local sentEventHooks = {}
	local visitedServerIds = {}
	local originalMobSizes = setmetatable({}, { __mode = "k" })

	local stepMachine = {
		item = "Idle",
		step = 0,
		total = 0,
		status = "Ready",
		completedSteps = {},
	}

	local function setStepState(itemName, stepIdx, totalSteps, statusText)
		stepMachine.item = tostring(itemName or "Idle")
		stepMachine.step = tonumber(stepIdx) or 0
		stepMachine.total = tonumber(totalSteps) or 0
		stepMachine.status = tostring(statusText or "Running")
		if stepIdx and stepIdx > 1 then
			for s = 1, (stepIdx - 1) do
				stepMachine.completedSteps[itemName .. "_" .. tostring(s)] = true
			end
		end
	end

	local function getTheme()
		for _, th in ipairs(THEMES) do
			if th.name == CFG.ThemeName then return th end
		end
		return THEMES[1]
	end

	local function getRig()
		if isUnloaded or not player then return nil, nil, nil end
		local c = player.Character
		if not c then return nil, nil, nil end
		local h = c:FindFirstChildOfClass("Humanoid")
		local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")
		if not h or not r or h.Health <= 0 then return nil, nil, nil end
		return c, h, r
	end

	local function clearHover(h)
		if hoverBodyVel then
			pcall(function() hoverBodyVel:Destroy() end)
			hoverBodyVel = nil
		end
		if hoverBodyGyro then
			pcall(function() hoverBodyGyro:Destroy() end)
			hoverBodyGyro = nil
		end
		if h then
			pcall(function() h.PlatformStand = false end)
		end
		isHoverActive = false
	end

	local function applyNoClip(c, enabled)
		if not c then return end
		if not enabled and not isNoClipActive then return end
		isNoClipActive = enabled
		pcall(function()
			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = not enabled
				end
			end
		end)
	end

	local function setUprightHover(h, r, lookAtPos, active)
		if not h or not r then return end
		pcall(function()
			if active then
				if not isHoverActive then
					h:ChangeState(Enum.HumanoidStateType.Jumping)
				end
				isHoverActive = true
				h.PlatformStand = false
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero

				if not hoverBodyVel or not hoverBodyVel.Parent then
					hoverBodyVel = Instance.new("BodyVelocity")
					hoverBodyVel.Name = "AriBananaHoverVel"
					hoverBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
					hoverBodyVel.P = 2400
					hoverBodyVel.Velocity = Vector3.zero
					hoverBodyVel.Parent = r
				else
					hoverBodyVel.Velocity = Vector3.zero
				end

				if lookAtPos then
					if not hoverBodyGyro or not hoverBodyGyro.Parent then
						hoverBodyGyro = Instance.new("BodyGyro")
						hoverBodyGyro.Name = "AriBananaHoverGyro"
						hoverBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
						hoverBodyGyro.P = 24000
						hoverBodyGyro.D = 800
						hoverBodyGyro.Parent = r
					end
					if (lookAtPos - r.Position).Magnitude > 0.05 then
						hoverBodyGyro.CFrame = CFrame.lookAt(r.Position, lookAtPos)
					end
				elseif hoverBodyGyro then
					hoverBodyGyro:Destroy()
					hoverBodyGyro = nil
				end
			else
				clearHover(h)
			end
		end)
	end

	local function flyOrHoverTo(c, h, r, desiredPos, lookAtPos, dt)
		if not r or not desiredPos then return end
		applyNoClip(c, true)
		setUprightHover(h, r, lookAtPos, true)

		local safeDt = math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)
		local delta = desiredPos - r.Position
		local dist = delta.Magnitude
		local speed = math.clamp(tonumber(CFG.FastTweenSpeed) or 400, 180, 750)
		local lerpAlpha = math.clamp(tonumber(FRAMEWORK_CONFIG.TeleportSpeed) or 0.12, 0.05, 0.85)

		pcall(function()
			if dist > 300 then
				r.CFrame = CFrame.new(desiredPos)
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
			elseif dist > 1.2 then
				local step = math.min(dist, speed * safeDt)
				local linearPos = r.Position + (delta.Unit * step)
				local lerpedCf = r.CFrame:Lerp(CFrame.new(linearPos), math.clamp(lerpAlpha * 4, 0.25, 1))
				r.CFrame = CFrame.new(lerpedCf.Position)
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
			else
				r.CFrame = CFrame.new(desiredPos)
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
			end
		end)
	end

	local function stopFlyMechanism()
		FRAMEWORK_CONFIG.EnableFly = false
		local c, h, r = getRig()
		clearHover(h)
		applyNoClip(c, false)
		if h and r then
			pcall(function()
				h.PlatformStand = false
				h:ChangeState(Enum.HumanoidStateType.GettingUp)
				r.AssemblyLinearVelocity = Vector3.zero
			end)
		end
	end

	local function applyMovementStats(h)
		if not h then return end
		pcall(function()
			if CFG.ChangeWalkSpeed then
				local baseSpd = tonumber(CFG.WalkSpeedVal) or 85
				if FRAMEWORK_CONFIG.Speedhack.Enabled then
					baseSpd = baseSpd * (tonumber(FRAMEWORK_CONFIG.Speedhack.SpeedMultiplier) or 2.0)
				end
				h.WalkSpeed = math.clamp(baseSpd, 8, 350)
			elseif FRAMEWORK_CONFIG.Speedhack.Enabled then
				h.WalkSpeed = math.clamp(16 * (tonumber(FRAMEWORK_CONFIG.Speedhack.SpeedMultiplier) or 2.0), 16, 350)
			end
			if CFG.ChangeJumpPower then
				h.JumpPower = tonumber(CFG.JumpPowerVal) or 65
			end
		end)
	end

	if UserInputService then
		onConn(UserInputService.JumpRequest:Connect(function()
			if isUnloaded or not CFG.InfiniteJump then return end
			local _, h, r = getRig()
			if h and r then
				pcall(function()
					h:ChangeState(Enum.HumanoidStateType.Jumping)
					r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, math.max(tonumber(CFG.JumpPowerVal) or 50, 48), r.AssemblyLinearVelocity.Z)
				end)
			end
		end))
	end

	onConn(player.CharacterAdded:Connect(function(newChar)
		clearHover(nil)
		isNoClipActive = false
		task.delay(0.25, function()
			if isUnloaded then return end
			local nh = newChar and newChar:FindFirstChildOfClass("Humanoid")
			applyMovementStats(nh)
			applyEnvironmentLighting()
		end)
	end))

	local function isAlive(m)
		if not m or not m.Parent then return false end
		local h = m:FindFirstChildOfClass("Humanoid")
		return h ~= nil and h.Health > 0
	end

	local function commF(...)
		local args = { ... }
		local ok, res = pcall(function()
			local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
			local cf = rem and rem:FindFirstChild("CommF_")
			if cf then return cf:InvokeServer(table.unpack(args)) end
		end)
		return ok and res or nil
	end

	local function sendKeyTap(kc, holdSec)
		if not VirtualInputManager or not kc then return end
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, kc, false, game)
			task.delay(holdSec or 0.03, function()
				pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end)
			end)
		end)
	end

	local function triggerRejoin()
		local now = os.clock()
		if (now - lastRejoinClock) < 4 or not TeleportService then return end
		lastRejoinClock = now
		pcall(function()
			if game.JobId and #game.JobId > 0 then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			else
				TeleportService:Teleport(game.PlaceId, player)
			end
		end)
	end

	local function isFullMoonNow()
		local ok, res = pcall(function()
			if not Lighting then return false end
			local clockTime = tonumber(Lighting.ClockTime) or 12
			local isNightWindow = (clockTime >= 17.5 or clockTime <= 5.5)
			local sky = Lighting:FindFirstChildOfClass("Sky")
			local tex = sky and tostring(sky.MoonTextureId or "") or ""
			return isNightWindow and (FULL_MOON_TEXTURES[tex] == true)
		end)
		return ok and res == true
	end

	local function hopServer(preferFullMoon)
		local now = os.clock()
		if isHopping or (now - lastHopClock) < 5 or not TeleportService then return end
		lastHopClock = now
		isHopping = true
		if game.JobId and #game.JobId > 0 then
			visitedServerIds[tostring(game.JobId)] = true
		end

		task.spawn(function()
			local hopped = false
			pcall(function()
				if HttpService and type(game.HttpGet) == "function" then
					local cursor = ""
					for _ = 1, 4 do
						local url = string.format(
							"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
							game.PlaceId,
							cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
						)
						local raw = game:HttpGet(url)
						local data = safeDecode(raw)
						if data and type(data.data) == "table" then
							for _, srv in ipairs(data.data) do
								local id = tostring(srv.id or "")
								local playing = tonumber(srv.playing) or 0
								local maxP = tonumber(srv.maxPlayers) or 0
								if #id > 0 and not visitedServerIds[id] and maxP > 0 and playing < maxP then
									if not preferFullMoon or playing >= 2 then
										visitedServerIds[id] = true
										hopped = true
										TeleportService:TeleportToPlaceInstance(game.PlaceId, id, player)
										return
									end
								end
							end
							if data.nextPageCursor and type(data.nextPageCursor) == "string" and #data.nextPageCursor > 0 then
								cursor = data.nextPageCursor
							else
								break
							end
						else
							break
						end
					end
				end
			end)
			if not hopped then
				pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			end
			task.delay(4, function() isHopping = false end)
		end)
	end

	local function sendWebhook(titleTxt, descTxt)
		if CFG.WebhookUrl == "" or not HttpService then return end
		local req = (syn and syn.request) or (http and http.request) or request
		if type(req) ~= "function" then return end
		local bodyStr = safeEncode({
			content = (CFG.PingEveryoneOrId and ((CFG.DiscordPingId ~= "" and ("<@" .. CFG.DiscordPingId .. "> ") or "@everyone ")) or "") .. "**" .. tostring(titleTxt) .. "**",
			embeds = {{ description = tostring(descTxt), color = 16434197 }}
		})
		if not bodyStr then return end
		pcall(function()
			req({
				Url = CFG.WebhookUrl,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = bodyStr
			})
		end)
	end

	local function findAuraDealerNpc()
		local npcs = workspace:FindFirstChild("NPCs")
		if not npcs then return nil end
		for _, npc in ipairs(npcs:GetChildren()) do
			local low = string.lower(tostring(npc.Name or ""))
			if string.find(low, "aura", 1, true) or string.find(low, "color", 1, true) then
				return npc
			end
		end
		return nil
	end

	local function checkAndBuyAuraColors(autoHopWhenMissing)
		local npc = findAuraDealerNpc()
		local c, h, r = getRig()
		if npc and c and h and r then
			local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
			if p then
				pcall(function()
					applyNoClip(c, true)
					setUprightHover(h, r, p.Position, true)
					r.CFrame = p.CFrame * CFrame.new(0, 0, -4)
					r.AssemblyLinearVelocity = Vector3.zero
				end)
			end
			local info = nil
			pcall(function() info = commF("ColorsDealer", "1") end)
			pcall(function() commF("ColorsDealer", "2") end)
			if type(info) == "string" and #info > 0 and CFG.WebhookUrl ~= "" then
				sendWebhook("Aura Dealer Check", "Server: " .. tostring(game.JobId) .. " | Info: " .. info)
			end
			return true
		elseif autoHopWhenMissing then
			hopServer(false)
		end
		return false
	end

	local function runSecretQuestAutomation(c, h, r, nowClock)
		if not CFG.AutoSecretQuest or not r or (nowClock - lastSecretClock) < 1.8 then return end
		lastSecretClock = nowClock
		setStepState("Sea1 Secrets (Lv3000)", 1, 40, "Scanning Rumors & Stars")
		pcall(function()
			commF("Rumor", "Check")
			commF("SecretQuest", "Check")
		end)
		local npcs = workspace:FindFirstChild("NPCs")
		if npcs then
			for _, npc in ipairs(npcs:GetChildren()) do
				local low = string.lower(tostring(npc.Name or ""))
				if string.find(low, "secret", 1, true) or string.find(low, "rumor", 1, true) then
					local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
					if p then
						pcall(function()
							applyNoClip(c, true)
							setUprightHover(h, r, p.Position, true)
							r.CFrame = p.CFrame * CFrame.new(0, 0, -4)
							r.AssemblyLinearVelocity = Vector3.zero
							for _, pr in ipairs(npc:GetDescendants()) do
								if pr:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
									pcall(fireproximityprompt, pr)
								end
							end
						end)
						setStepState("Sea1 Secrets (Lv3000)", 40, 40, "Interacted Secret NPC")
						break
					end
				end
			end
		end
	end

	if GuiService then
		onConn(GuiService.ErrorMessageChanged:Connect(function()
			if not isUnloaded and CFG.AutoRejoinDisconnect then
				triggerRejoin()
			end
		end))
	end

	local function getPlayerLevel()
		local lv = 0
		pcall(function()
			local ls = player and player:FindFirstChild("leaderstats")
			local lStat = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv."))
			if lStat then lv = tonumber(lStat.Value) or 0 end
		end)
		return lv
	end

	local function getSpySummary()
		if not Players then return "Spy: No Players" end
		local targetP = nil
		if CFG.SelectedPlayerPVP ~= "Nearest" then
			targetP = Players:FindFirstChild(CFG.SelectedPlayerPVP)
		else
			local _, _, r = getRig()
			local bestD = 99999
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isAlive(p.Character) then
					local pr = p.Character:FindFirstChild("HumanoidRootPart")
					if pr and r then
						local d = (pr.Position - r.Position).Magnitude
						if d < bestD then bestD, targetP = d, p end
					elseif not targetP then
						targetP = p
					end
				end
			end
		end
		if not targetP then return "Spy: None nearby" end
		local hp, maxHp = 0, 100
		local toolName = "None"
		pcall(function()
			local ch = targetP.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum then hp = math.floor(hum.Health); maxHp = math.max(1, math.floor(hum.MaxHealth)) end
			local tl = ch and ch:FindFirstChildOfClass("Tool")
			if tl then toolName = tl.Name end
		end)
		local bounty = "?"
		pcall(function()
			local ls = targetP:FindFirstChild("leaderstats")
			local b = ls and (ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty"))
			if b then bounty = tostring(b.Value) end
		end)
		return string.format("Spy %s | HP:%d/%d | B:%s | %s", targetP.Name, hp, maxHp, bounty, toolName)
	end

	local function redeemAllGiftCodes()
		local codes = {
			"SUB2OFFICIALNOOBIE", "BIGNEWS", "THEGREATACE", "FUDD10", "FUDD10_V2",
			"ADMINHACKED", "SUB2CAPTAINMAUI", "DEVSCOOKING", "KITT_RESET", "SUB2FER999",
			"ENYU_IS_PRO", "MAGICBUS", "JCWK", "STARCODEHEO", "BLUXXY", "CHANDLER", "NEWTROLL"
		}
		for _, cd in ipairs(codes) do
			pcall(function()
				local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
				if rem and rem:FindFirstChild("Redeem") then
					rem.Redeem:InvokeServer(cd)
				else
					commF("Redeem", cd)
				end
			end)
		end
	end

	local function runStepStateMachine(c, h, r, dt)
		local activeQuestItem = nil
		if CFG.AutoGetCDK then activeQuestItem = "CDK"
		elseif CFG.AutoGetSoulGuitar then activeQuestItem = "Soul Guitar"
		elseif CFG.AutoGetYama then activeQuestItem = "Yama"
		elseif CFG.AutoGetTushita then activeQuestItem = "Tushita"
		end
		if not activeQuestItem then return false end

		local lv = getPlayerLevel()
		if activeQuestItem == "CDK" then
			if lv < 2200 then
				setStepState("CDK", 1, 4, "Prereq Lv<2200 (Lv " .. tostring(lv) .. ")")
				return false
			end
			setStepState("CDK", 2, 4, "Checkpoint: Altar / Scroll Check")
			pcall(function() commF("CDKQuest", "Progress") end)
			return false
		elseif activeQuestItem == "Soul Guitar" then
			if not isFullMoonNow() then
				setStepState("Soul Guitar", 2, 4, "Waiting Full Moon (Hopping)")
				hopServer(true)
				return true
			end
			setStepState("Soul Guitar", 3, 4, "Checkpoint: Tombstone / Trophy")
			pcall(function() commF("GuitarPuzzleProgress", "Check") end)
			return false
		elseif activeQuestItem == "Yama" then
			setStepState("Yama", 1, 2, "Checkpoint: Waterfall / Hell Dimension")
			return false
		elseif activeQuestItem == "Tushita" then
			setStepState("Tushita", 1, 2, "Checkpoint: Torch / Longma")
			return false
		end
		return false
	end

	local FIGHT_STYLE_PAYLOADS = {
		BuyGodhuman = { { "BuyGodhuman" }, { "Godhuman", "Buy" }, { "Godhuman" } },
		BuySanguineArt = { { "BuySanguineArt" }, { "SanguineArt", "Buy" }, { "Sanguine Art", "Buy" } },
		BuyDragonTalon = { { "BuyDragonTalon" }, { "DragonTalon", "Buy" }, { "Dragon Talon", "Buy" } },
		BuyElectricClaw = { { "BuyElectricClaw" }, { "ElectricClaw", "Buy" }, { "Electric Claw", "Buy" } },
	}

	local function buyFightingStyleAtNpc(remoteCmd, keywords, fallbackLocName)
		local _, h, root = getRig()
		if not h or not root then return end
		local moved = false
		local npcs = workspace:FindFirstChild("NPCs")
		if npcs then
			for _, npc in ipairs(npcs:GetChildren()) do
				local low = string.lower(tostring(npc.Name or ""))
				for _, kw in ipairs(keywords) do
					if string.find(low, string.lower(kw), 1, true) then
						local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
						if p then
							pcall(function()
								root.AssemblyLinearVelocity = Vector3.zero
								root.CFrame = p.CFrame * CFrame.new(0, 0, -4)
							end)
							moved = true
							pcall(function()
								for _, pr in ipairs(npc:GetDescendants()) do
									if pr:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
										pcall(fireproximityprompt, pr)
									end
								end
							end)
						end
						break
					end
				end
				if moved then break end
			end
		end
		if not moved and fallbackLocName then
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, item in ipairs(loc:GetChildren()) do
					if string.find(string.lower(item.Name), string.lower(fallbackLocName), 1, true) then
						local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
						if p then
							pcall(function()
								root.AssemblyLinearVelocity = Vector3.zero
								root.CFrame = p.CFrame + Vector3.new(0, 10, 0)
							end)
							break
						end
					end
				end
			end
		end
		local list = FIGHT_STYLE_PAYLOADS[remoteCmd] or { { remoteCmd } }
		for _, args in ipairs(list) do
			pcall(function() commF(table.unpack(args)) end)
		end
	end

	local FRUIT_ROLL_PAYLOADS = {
		{ "Cousin", "Buy" }, { "Cousin", "BuyFruit" }, { "Cousin", "Roll" },
		{ "Cousin", "BuyRandomFruit" }, { "Cousin", "1" }, { "Cousin", "2" },
	}

	local function tryRemoteFruitRoll()
		if FireRemote("Spin") then return true end
		for _, args in ipairs(FRUIT_ROLL_PAYLOADS) do
			local ok, res = pcall(function()
				local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
				local cf = rem and rem:FindFirstChild("CommF_")
				if cf then return cf:InvokeServer(table.unpack(args)) end
				return nil
			end)
			if ok and res ~= nil and res ~= false then return true end
		end
		return false
	end

	local function findCousinNpcPart()
		local npcs = workspace:FindFirstChild("NPCs")
		if not npcs then return nil, nil end
		for _, npc in ipairs(npcs:GetChildren()) do
			local low = string.lower(tostring(npc.Name or ""))
			if string.find(low, "cousin", 1, true) or string.find(low, "gacha", 1, true) or string.find(low, "fruit", 1, true) then
				local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
				if p then return p, npc end
			end
		end
		return nil, nil
	end

	local function rollRandomDevilFruitAnywhere(allowNpcHop)
		if isRollingFruit then return false end
		isRollingFruit = true
		local success = false
		pcall(function()
			if tryRemoteFruitRoll() then success = true; return end
			if allowNpcHop then
				local c, h, r = getRig()
				local cousinPart, cousinObj = findCousinNpcPart()
				if c and h and r and cousinPart then
					local origCf = r.CFrame
					applyNoClip(c, true)
					setUprightHover(h, r, cousinPart.Position, true)
					r.CFrame = cousinPart.CFrame * CFrame.new(0, 0, -4)
					r.AssemblyLinearVelocity = Vector3.zero
					if cousinObj then
						for _, pr in ipairs(cousinObj:GetDescendants()) do
							if pr:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
								pcall(fireproximityprompt, pr)
							end
						end
					end
					task.wait(0.15)
					if tryRemoteFruitRoll() then success = true end
					r.CFrame = origCf
					r.AssemblyLinearVelocity = Vector3.zero
				end
			end
		end)
		isRollingFruit = false
		return success
	end

	local function normalizeFruitStoreId(toolName)
		local raw = tostring(toolName or "")
		raw = string.gsub(raw, "%s*Fruit%s*$", "")
		raw = string.gsub(raw, "%s*fruit%s*$", "")
		raw = string.gsub(raw, "^%s*(.-)%s*$", "%1")
		if raw == "" then return nil end
		if string.find(raw, "-", 1, true) then return raw end
		return raw .. "-" .. raw
	end

	local function tryStoreFruitTool(t)
		if not t or not t:IsA("Tool") then return false end
		if not string.find(string.lower(t.Name), "fruit", 1, true) then return false end
		local id = normalizeFruitStoreId(t.Name)
		if not id then return false end
		return pcall(function() commF("StoreFruit", id, t) end)
	end

	local function isMatchingCollectible(obj)
		if not obj or not obj:IsA("BasePart") or not obj.Parent then return false end
		local nl = string.lower((obj.Parent and obj.Parent.Name or "") .. " " .. obj.Name)
		if CFG.AutoCollectBone and string.find(nl, "bone", 1, true) then return true end
		if CFG.AutoCollectEgg and string.find(nl, "egg", 1, true) then return true end
		if CFG.AutoCollectBerry and string.find(nl, "berry", 1, true) then return true end
		if CFG.AutoGetItems then
			for _, kw in ipairs({ "bone", "key", "chalice", "fist", "egg", "berry", "relic", "mirror", "drop" }) do
				if string.find(nl, kw, 1, true) then return true end
			end
		end
		return false
	end

	local function scanCollectibleTarget(rootPos)
		if not rootPos then return nil, nil end
		local bestPart, bestModel, bestDist = nil, nil, 25000
		for _, container in ipairs({ workspace:FindFirstChild("Map"), workspace:FindFirstChild("_WorldOrigin"), workspace }) do
			if container then
				local iterList = (container == workspace) and container:GetChildren() or container:GetDescendants()
				for _, obj in ipairs(iterList) do
					if isMatchingCollectible(obj) then
						local d = (obj.Position - rootPos).Magnitude
						if d < bestDist then
							bestDist = d
							bestPart = obj
							bestModel = (obj.Parent and obj.Parent:IsA("Model")) and obj.Parent or nil
						end
					end
				end
			end
		end
		return bestPart, bestModel
	end

	local function getCollectibleTarget(rootPos, nowClock)
		if cachedCollectPart and cachedCollectPart.Parent and isMatchingCollectible(cachedCollectPart) then
			return cachedCollectPart, cachedCollectModel
		end
		if (nowClock - lastCollectScanClock) >= 0.45 then
			lastCollectScanClock = nowClock
			cachedCollectPart, cachedCollectModel = scanCollectibleTarget(rootPos)
		end
		return cachedCollectPart, cachedCollectModel
	end

	local function findNearestFruitHandle(rootPos, maxRange)
		if not rootPos then return nil, nil end
		local limit = tonumber(maxRange) or 25000
		local bestHdl, bestObj, bestD = nil, nil, limit
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit", 1, true) then
				local hdl = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
				if hdl then
					local d = (hdl.Position - rootPos).Magnitude
					if d < bestD then bestD, bestHdl, bestObj = d, hdl, obj end
				end
			end
		end
		if not bestHdl then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Model") and string.find(string.lower(obj.Name), "fruit", 1, true) then
					local okPivot, cf = pcall(function() return obj:GetPivot() end)
					if okPivot and typeof(cf) == "CFrame" then
						local d = (cf.Position - rootPos).Magnitude
						if d < bestD then
							local part = obj:FindFirstChildWhichIsA("BasePart", true)
							if part then bestD, bestHdl, bestObj = d, part, obj end
						end
					end
				end
			end
		end
		return bestHdl, bestObj
	end

	local function findNearestChestPart(rootPos)
		if not rootPos then return nil, nil end
		local bestPart, bestParent, bestD = nil, nil, 25000
		local function checkCandidate(obj)
			if not obj or not obj.Parent then return end
			if string.find(string.lower(obj.Name), "chest", 1, true) then
				local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
				if p and p.Parent then
					local d = (p.Position - rootPos).Magnitude
					if d < bestD then bestD, bestPart, bestParent = d, p, obj end
				end
			end
		end
		for _, obj in ipairs(workspace:GetChildren()) do checkCandidate(obj) end
		local mapObj = workspace:FindFirstChild("Map")
		if mapObj then
			for _, obj in ipairs(mapObj:GetDescendants()) do checkCandidate(obj) end
		end
		return bestPart, bestParent
	end

	local function interactWithItem(itemPart, itemModel, playerRoot)
		if not itemPart or not itemPart.Parent then return end
		local scope = itemModel or itemPart.Parent or itemPart
		pcall(function()
			FireRemote("UseFruit", scope)
			if playerRoot then
				itemPart.CFrame = playerRoot.CFrame
				if type(firetouchinterest) == "function" then
					pcall(firetouchinterest, playerRoot, itemPart, 0)
					pcall(firetouchinterest, playerRoot, itemPart, 1)
				end
			end
			for _, desc in ipairs(scope:GetDescendants()) do
				if desc:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, desc)
				elseif desc:IsA("ClickDetector") and type(fireclickdetector) == "function" then
					pcall(fireclickdetector, desc)
				end
			end
		end)
	end

	local function applyAntiLag()
		pcall(function()
			if type(settings) == "function" then
				local s = settings()
				if s and s.Rendering then s.Rendering.QualityLevel = Enum.QualityLevel.Level01 end
			end
			if Lighting then
				Lighting.GlobalShadows = false
				for _, eff in ipairs(Lighting:GetChildren()) do
					if eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("BloomEffect") or eff:IsA("DepthOfFieldEffect") then
						eff.Enabled = false
					end
				end
			end
		end)
	end

	local function isKatakuriModel(n)
		local l = string.lower(tostring(n or ""))
		return string.find(l, "katakuri", 1, true)
			or string.find(l, "cake prince", 1, true)
			or string.find(l, "dough king", 1, true)
	end

	local function isBoneMob(n)
		local l = string.lower(tostring(n or ""))
		return string.find(l, "reborn skeleton", 1, true)
			or string.find(l, "living zombie", 1, true)
			or string.find(l, "demonic soul", 1, true)
			or string.find(l, "posessed mummy", 1, true)
			or string.find(l, "possessed mummy", 1, true)
	end

	local function isBossModel(n)
		local l = string.lower(tostring(n or ""))
		return string.find(l, "boss", 1, true)
			or string.find(l, "king", 1, true)
			or string.find(l, "admiral", 1, true)
			or string.find(l, "prince", 1, true)
			or string.find(l, "katakuri", 1, true)
			or string.find(l, "rip_indra", 1, true)
			or string.find(l, "dough", 1, true)
			or string.find(l, "reaper", 1, true)
			or string.find(l, "darkbeard", 1, true)
	end

	local function matchesSelectedMaterial(mobName)
		if not CFG.FarmMaterial then return false end
		local mat = tostring(CFG.SelectMaterial or "All Materials")
		if mat == "All Materials" then return true end
		local targets = MATERIAL_MOB_MAP[mat]
		if not targets then return true end
		local low = string.lower(tostring(mobName or ""))
		for _, tName in ipairs(targets) do
			if string.find(low, string.lower(tName), 1, true) then
				return true
			end
		end
		return false
	end

	local function hasActiveQuest()
		local ok, res = pcall(function()
			local qGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
			return qGui and qGui.Visible == true
		end)
		return ok and res == true
	end

	local function getQuestMob()
		local found = nil
		pcall(function()
			local qGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
			if qGui and qGui.Visible then
				for _, d in ipairs(qGui:GetDescendants()) do
					if d:IsA("TextLabel") and d.Visible and type(d.Text) == "string" and not found then
						local m = string.match(d.Text, "Defeat%s+%d*%s*(.-)%s*%(")
							or string.match(d.Text, "Defeat%s+(.-)%s*%(")
							or string.match(d.Text, "Defeat%s+(.+)$")
						if m and #m > 1 then
							found = cleanMobName(m)
						end
					end
				end
			end
		end)
		return found
	end

	local function tryAutoQuest(r, nowClock)
		if not CFG.AutoQuest or not r or CFG.FarmBones or CFG.FarmMaterial or hasActiveQuest() then return end
		if (nowClock - lastQuestScanClock) < 1.5 then return end
		lastQuestScanClock = nowClock
		pcall(function()
			FireRemote("AcceptQuest")
			local qMod = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Quests")
			if not qMod then return end

			local enemies = workspace:FindFirstChild("Enemies")
			local nearMob, nearD = nil, 4500
			if enemies then
				for _, m in ipairs(enemies:GetChildren()) do
					if m:IsA("Model") and isAlive(m) then
						local allowMob = not (CFG.IgnoreAttackKatakuri and isKatakuriModel(m.Name))
						if allowMob then
							local mr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
							if mr then
								local d = (mr.Position - r.Position).Magnitude
								if d < nearD then nearD, nearMob = d, m.Name end
							end
						end
					end
				end
			end

			local myLv = getPlayerLevel()
			local bestQuestName, bestQuestLv = nil, -1
			local startedFromMob = false

			for _, qTbl in ipairs(qMod:GetChildren()) do
				if qTbl:IsA("ModuleScript") and not startedFromMob then
					local okReq, modData = pcall(require, qTbl)
					if okReq and type(modData) == "table" then
						for _, qData in pairs(modData) do
							if type(qData) == "table" and type(qData.Task) == "table" and not startedFromMob then
								local reqLv = tonumber(qData.LevelReq or qData.Level or 0) or 0
								if nearMob then
									local cMob = cleanMobName(nearMob)
									for mobName in pairs(qData.Task) do
										local qM = string.lower(tostring(mobName))
										if string.find(cMob, qM, 1, true) or string.find(qM, cMob, 1, true) then
											commF("StartQuest", qTbl.Name, 1)
											startedFromMob = true
											break
										end
									end
								elseif myLv > 0 and reqLv <= myLv and reqLv >= bestQuestLv then
									bestQuestLv = reqLv
									bestQuestName = qTbl.Name
								end
							end
						end
					end
				end
			end

			if not startedFromMob and bestQuestName then
				commF("StartQuest", bestQuestName, 1)
			end
		end)
	end

	local function getDesiredTargetNames()
		local names = {}
		if CFG.FarmMaterial and CFG.SelectMaterial ~= "All Materials" and MATERIAL_MOB_MAP[CFG.SelectMaterial] then
			for _, n in ipairs(MATERIAL_MOB_MAP[CFG.SelectMaterial]) do
				table.insert(names, cleanMobName(n))
			end
		elseif CFG.SelectedMobName ~= "Nearest Mob" then
			table.insert(names, cleanMobName(CFG.SelectedMobName))
		elseif CFG.AutoQuest then
			local qMob = getQuestMob()
			if qMob and #qMob > 1 then
				table.insert(names, qMob)
			end
		end
		return names
	end

	local function findEnemySpawnFallback(rootPos)
		if not rootPos then return nil end
		local wantList = getDesiredTargetNames()
		local bestPos, bestD = nil, 30000
		pcall(function()
			local wo = workspace:FindFirstChild("_WorldOrigin")
			local spFolder = wo and wo:FindFirstChild("EnemySpawns")
			if spFolder then
				for _, sp in ipairs(spFolder:GetChildren()) do
					local pos = sp:IsA("BasePart") and sp.Position or (sp:IsA("Model") and sp:GetPivot().Position) or (sp:IsA("ValueBase") and typeof(sp.Value) == "Vector3" and sp.Value)
					if typeof(pos) == "Vector3" then
						local spLow = cleanMobName(sp.Name)
						local nameOk = (#wantList == 0)
						for _, w in ipairs(wantList) do
							if string.find(spLow, w, 1, true) or string.find(w, spLow, 1, true) then
								nameOk = true
								break
							end
						end
						if nameOk then
							local d = (pos - rootPos).Magnitude
							if d < bestD then
								bestD = d
								bestPos = pos
							end
						end
					end
				end
			end
		end)
		return bestPos
	end

	local function findFarmTarget(maxDist)
		local c, _, r = getRig()
		if not r then return nil end
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return nil end

		local qMob = CFG.AutoQuest and getQuestMob() or nil
		local chosenMob = (CFG.SelectedMobName ~= "Nearest Mob") and cleanMobName(CFG.SelectedMobName) or nil
		local limit = math.max(tonumber(maxDist) or 5000, 6000)
		local bestPri, bestPriD = nil, limit
		local bestAny, bestAnyD = nil, limit

		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= c and isAlive(m) then
				local allowed = not (CFG.IgnoreAttackKatakuri and isKatakuriModel(m.Name))
				if allowed then
					local mr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
					if mr then
						local d = (mr.Position - r.Position).Magnitude
						if d < bestAnyD then bestAnyD, bestAny = d, m end

						local cn = cleanMobName(m.Name)
						local match = false
						if CFG.FarmBones then
							match = isBoneMob(m.Name)
						elseif CFG.FarmMaterial then
							match = matchesSelectedMaterial(m.Name)
						elseif CFG.AttackRipIndra then
							match = string.find(cn, "rip_indra", 1, true) or string.find(cn, "rip indra", 1, true)
						elseif CFG.AttackSoulReaper then
							match = string.find(cn, "soul reaper", 1, true) or string.find(cn, "reaper", 1, true)
						elseif CFG.AttackDoughKing then
							match = string.find(cn, "dough king", 1, true) or string.find(cn, "cake prince", 1, true)
						elseif CFG.KillAllBoss or CFG.KillBoss or (CFG.FarmMastery and CFG.SelectMethodMastery == "Boss Farm") then
							match = isBossModel(m.Name)
						elseif CFG.AutoEliteHunter then
							match = string.find(cn, "diablo", 1, true) or string.find(cn, "deandre", 1, true) or string.find(cn, "urban", 1, true)
						elseif chosenMob and #chosenMob > 1 then
							match = string.find(cn, chosenMob, 1, true) or string.find(chosenMob, cn, 1, true)
						elseif qMob and #qMob > 1 then
							match = string.find(cn, qMob, 1, true) or string.find(qMob, cn, 1, true)
						end
						if match and d < bestPriD then
							bestPriD, bestPri = d, m
						end
					end
				end
			end
		end

		local strictMode = CFG.FarmBones or CFG.FarmMaterial or CFG.AttackRipIndra or CFG.AttackSoulReaper or CFG.AttackDoughKing or CFG.KillAllBoss or CFG.KillBoss or CFG.AutoEliteHunter or (chosenMob ~= nil)
		if strictMode then
			return bestPri
		end
		return bestPri or bestAny
	end

	local function getToolMeta(t)
		if not t or not t:IsA("Tool") then return "", "" end
		return string.lower(tostring(t.Name or "")), string.lower(tostring(t.ToolTip or ""))
	end

	local function isMeleeTool(t)
		if not t or not t:IsA("Tool") then return false end
		local n, tip = getToolMeta(t)
		if string.find(tip, "melee", 1, true) or string.find(tip, "fighting", 1, true) then return true end
		return string.find(n, "combat", 1, true) or string.find(n, "leg", 1, true) or string.find(n, "electro", 1, true)
			or string.find(n, "karate", 1, true) or string.find(n, "claw", 1, true) or string.find(n, "superhuman", 1, true)
			or string.find(n, "step", 1, true) or string.find(n, "talon", 1, true) or string.find(n, "godhuman", 1, true)
			or string.find(n, "sanguine", 1, true) or string.find(n, "kung fu", 1, true) or string.find(n, "breath", 1, true)
	end

	local function isSwordTool(t)
		if not t or not t:IsA("Tool") then return false end
		local n, tip = getToolMeta(t)
		return string.find(tip, "sword", 1, true) or string.find(n, "sword", 1, true) or string.find(n, "katana", 1, true)
			or string.find(n, "cutlass", 1, true) or string.find(n, "blade", 1, true) or string.find(n, "saber", 1, true)
			or string.find(n, "dual", 1, true) or string.find(n, "scythe", 1, true) or string.find(n, "trident", 1, true)
			or string.find(n, "anchor", 1, true) or string.find(n, "yama", 1, true) or string.find(n, "tushita", 1, true)
			or string.find(n, "rengoku", 1, true) or string.find(n, "buddy", 1, true) or string.find(n, "pole", 1, true)
	end

	local function isGunTool(t)
		if not t or not t:IsA("Tool") then return false end
		local n, tip = getToolMeta(t)
		return string.find(tip, "gun", 1, true) or string.find(n, "gun", 1, true) or string.find(n, "pistol", 1, true)
			or string.find(n, "rifle", 1, true) or string.find(n, "bow", 1, true) or string.find(n, "guitar", 1, true)
			or string.find(n, "kabucha", 1, true) or string.find(n, "bazaar", 1, true) or string.find(n, "flintlock", 1, true)
			or string.find(n, "cannon", 1, true)
	end

	local function isFruitTool(t)
		if not t or not t:IsA("Tool") then return false end
		local n, tip = getToolMeta(t)
		return string.find(tip, "fruit", 1, true) or string.find(tip, "blox fruit", 1, true) or string.find(n, "fruit", 1, true)
	end

	local function matchesWeaponCategory(t, want)
		if not t or not t:IsA("Tool") then return false end
		if want == "melee" then return isMeleeTool(t) end
		if want == "sword" then return isSwordTool(t) end
		if want == "gun" then return isGunTool(t) end
		if want == "fruit" then return isFruitTool(t) end
		local n, tip = getToolMeta(t)
		return string.find(n .. " " .. tip, want, 1, true) ~= nil
	end

	local HITBOX_SIZE = Vector3.new(12, 12, 12)

	local function expandMobHitbox(m, mr)
		if not m or not mr or not mr:IsA("BasePart") then return end
		pcall(function()
			if originalMobSizes[mr] == nil then
				originalMobSizes[mr] = mr.Size
			end
			if mr.Size ~= HITBOX_SIZE then
				mr.Size = HITBOX_SIZE
			end
			mr.Transparency = 1
			mr.CanCollide = false
		end)
	end

	local function restoreMobHitboxes()
		for part, origSize in pairs(originalMobSizes) do
			if typeof(part) == "Instance" and part:IsA("BasePart") and part.Parent and typeof(origSize) == "Vector3" then
				pcall(function() part.Size = origSize end)
			end
			originalMobSizes[part] = nil
		end
	end

	local function bringMobs(centerPos, mainEnemy, nowClock)
		if not CFG.BringMob or not centerPos or (nowClock - lastBringClock) < 0.08 then return end
		lastBringClock = nowClock
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end

		if mainEnemy then
			expandMobHitbox(mainEnemy, mainEnemy:FindFirstChild("HumanoidRootPart") or mainEnemy:FindFirstChildWhichIsA("BasePart"))
		end

		local mainClean = mainEnemy and cleanMobName(mainEnemy.Name) or nil
		local maxCount = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8)
		local pulledCount = 0

		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= mainEnemy and isAlive(m) and pulledCount < maxCount then
				local allowed = not (CFG.IgnoreAttackKatakuri and isKatakuriModel(m.Name))
				if allowed then
					local mr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
					local mh = m:FindFirstChildOfClass("Humanoid")
					if mr and mh and (mr.Position - centerPos).Magnitude <= 350 then
						local same = (mainClean and cleanMobName(m.Name) == mainClean)
							or (CFG.FarmBones and isBoneMob(m.Name))
							or (CFG.FarmMaterial and matchesSelectedMaterial(m.Name))
							or (not mainClean)
						if same then
							pulledCount = pulledCount + 1
							expandMobHitbox(m, mr)
							local ang = (pulledCount / maxCount) * math.pi * 2
							pcall(function()
								mh.WalkSpeed = 0
								mh.JumpPower = 0
								mh.PlatformStand = false
								mr.Anchored = false
								mr.AssemblyLinearVelocity = Vector3.zero
								mr.AssemblyAngularVelocity = Vector3.zero
								for _, part in ipairs(m:GetDescendants()) do
									if part:IsA("BasePart") then
										part.CanCollide = false
										part.AssemblyLinearVelocity = Vector3.zero
									end
								end
								mr.CFrame = CFrame.new(centerPos + Vector3.new(math.cos(ang) * 0.5, 0, math.sin(ang) * 0.5))
							end)
						end
					end
				end
			end
		end
	end

	local function equipWeapon(c, h, forceCategory)
		if not c or not h then return end
		local curTool = c:FindFirstChildOfClass("Tool")
		local want = string.lower(forceCategory or CFG.SelectWeapon or "Melee")
		if curTool and matchesWeaponCategory(curTool, want) then
			return
		end
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			for _, it in ipairs(bp:GetChildren()) do
				if matchesWeaponCategory(it, want) then
					pcall(function() h:EquipTool(it) end)
					return
				end
			end
			if not forceCategory and not curTool then
				local firstTool = bp:FindFirstChildOfClass("Tool")
				if firstTool then
					pcall(function() h:EquipTool(firstTool) end)
				end
			end
		end
	end

	local function getSafeAttackInterval(tool)
		if not CFG.FastAttackSafe then return 0.09 end
		if tool and tool:IsA("Tool") then
			if isMeleeTool(tool) then return 0.065
			elseif isSwordTool(tool) then return 0.075
			elseif isFruitTool(tool) then return 0.08
			end
		end
		return 0.07
	end

	local function tapMobileAttackArea()
		local firedUi = false
		if playerGui then
			pcall(function()
				for _, sg in ipairs(playerGui:GetChildren()) do
					if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "AriBananaHubV62Gui" and sg.Name ~= "AriV62ScreenGui" then
						for _, desc in ipairs(sg:GetDescendants()) do
							if (desc:IsA("ImageButton") or desc:IsA("TextButton")) and desc.Visible and desc.AbsoluteSize.X >= 34 and desc.AbsoluteSize.Y >= 34 then
								local n = string.lower(desc.Name .. " " .. tostring(desc.Parent and desc.Parent.Name or ""))
								if string.find(n, "attack", 1, true) or string.find(n, "m1", 1, true) or string.find(n, "punch", 1, true) or string.find(n, "combat", 1, true) then
									if type(firesignal) == "function" then
										pcall(firesignal, desc.MouseButton1Down)
										pcall(firesignal, desc.MouseButton1Click)
										firedUi = true
									end
								end
							end
						end
					end
				end
			end)
		end
		if not firedUi and VirtualInputManager then
			pcall(function()
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(854, 480)
				local bx, by = vp.X * 0.85, vp.Y * 0.72
				VirtualInputManager:SendMouseButtonEvent(bx, by, 0, true, game, 0)
				task.delay(0.015, function()
					pcall(function() VirtualInputManager:SendMouseButtonEvent(bx, by, 0, false, game, 0) end)
				end)
			end)
		end
	end

	local function sendMultiTargetHitSignals(c, rootPos, nowClock)
		if not c or not rootPos or (nowClock - lastHitPacketClock) < 0.07 then return end
		lastHitPacketClock = nowClock
		pcall(function()
			FireRemote("Fire")
			local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
			if not rem then return end
			local hitTargets = {}
			local enemies = workspace:FindFirstChild("Enemies")
			if enemies then
				for _, m in ipairs(enemies:GetChildren()) do
					if m:IsA("Model") and m ~= c and isAlive(m) then
						local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
						if part and (part.Position - rootPos).Magnitude <= 50 then
							table.insert(hitTargets, part)
							if #hitTargets >= 8 then break end
						end
					end
				end
			end
			if #hitTargets > 0 then
				for _, child in ipairs(rem:GetChildren()) do
					if child:IsA("RemoteEvent") then
						local nl = string.lower(child.Name)
						if string.find(nl, "hit", 1, true) or string.find(nl, "combat", 1, true) or string.find(nl, "attack", 1, true) then
							pcall(function() child:FireServer(hitTargets[1], hitTargets) end)
						end
					end
				end
			end
		end)
	end

	local function autoAttackTool(c, r, nowClock)
		local tool = c and c:FindFirstChildOfClass("Tool")
		if not tool then return end
		local interval = getSafeAttackInterval(tool)
		if (nowClock - lastAttackClock) >= interval then
			lastAttackClock = nowClock
			pcall(function()
				tool:Activate()
				tapMobileAttackArea()
			end)
		end
		if r then
			sendMultiTargetHitSignals(c, r.Position, nowClock)
		end
	end

	local function getSkillConfig()
		local raw = CFG.SelectSkillsMelee
		local dly = tonumber(CFG.DelayMelee) or 0.25
		if CFG.SelectWeapon == "Sword" then
			raw = CFG.SelectSkillsSword
			dly = tonumber(CFG.DelaySword) or 0.25
		elseif CFG.SelectWeapon == "Gun" then
			raw = CFG.SelectSkillsGun
			dly = tonumber(CFG.DelayGun) or 0.25
		elseif CFG.SelectWeapon == "Fruit" then
			raw = CFG.SelectSkillsFruit
			dly = tonumber(CFG.DelayFruit) or 0.25
		end
		local keys = {}
		for token in string.gmatch(tostring(raw or "Z, X, C, V, F"), "[^,%s]+") do
			local kc = Enum.KeyCode[string.upper(token)]
			if kc then table.insert(keys, kc) end
		end
		if #keys == 0 then
			keys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }
		end
		return keys, math.max(0.15, dly)
	end

	local function rotateSkill(nowClock)
		if not CFG.AutoUseSkills and not CFG.UseSkillsPlusM1 then return end
		local keys, stepDelay = getSkillConfig()
		if (nowClock - lastSkillClock) < stepDelay then return end
		lastSkillClock = nowClock
		local kc = keys[((skillCycleIdx - 1) % #keys) + 1]
		skillCycleIdx = skillCycleIdx + 1
		local holdTime = CFG.UseSkillFastNotHold and 0.02 or 0.25
		sendKeyTap(kc, holdTime)
	end

	local function teleportToIslandName(nameStr)
		local c, h, r = getRig()
		if not r or not nameStr then return end
		local targetLow = string.lower(nameStr)
		pcall(function()
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, item in ipairs(loc:GetChildren()) do
					if string.find(string.lower(item.Name), targetLow, 1, true) then
						local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
						if p then
							applyNoClip(c, true)
							setUprightHover(h, r, p.Position, true)
							r.CFrame = p.CFrame + Vector3.new(0, 14, 0)
							r.AssemblyLinearVelocity = Vector3.zero
							return
						end
					end
				end
			end
			local map = workspace:FindFirstChild("Map")
			if map then
				for _, item in ipairs(map:GetChildren()) do
					if string.find(string.lower(item.Name), targetLow, 1, true) then
						local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
						if p then
							applyNoClip(c, true)
							setUprightHover(h, r, p.Position, true)
							r.CFrame = p.CFrame + Vector3.new(0, 14, 0)
							r.AssemblyLinearVelocity = Vector3.zero
							return
						end
					end
				end
			end
		end)
	end

	local function hasIsland(nameStr)
		local found = false
		local targetLow = string.lower(nameStr or "")
		pcall(function()
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, item in ipairs(loc:GetChildren()) do
					if string.find(string.lower(item.Name), targetLow, 1, true) then found = true; return end
				end
			end
		end)
		return found
	end

	local function getEspGuiParent()
		if CoreGui then
			local ok, cg = pcall(function()
				local f = CoreGui:FindFirstChild("AriEspGuiFolder")
				if not f then
					f = Instance.new("Folder")
					f.Name = "AriEspGuiFolder"
					f.Parent = CoreGui
				end
				return f
			end)
			if ok and cg then return cg end
		end
		local pgf = playerGui:FindFirstChild("AriEspGuiFolder")
		if not pgf then
			pgf = Instance.new("Folder")
			pgf.Name = "AriEspGuiFolder"
			pgf.Parent = playerGui
		end
		return pgf
	end

	local function clearEsp()
		for k, entry in pairs(espStore) do
			if entry then
				if entry.bb then pcall(function() entry.bb:Destroy() end) end
				if entry.hl then pcall(function() entry.hl:Destroy() end) end
			end
			espStore[k] = nil
		end
	end

	local function ensureEsp(key, adornee, hlTarget, prefix, col, yOff, maxD, useHl)
		if not adornee or not adornee.Parent then return end
		local parentObj = getEspGuiParent()

		local entry = espStore[key]
		if not entry or not entry.bb or not entry.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Name = "AriBB_" .. tostring(key)
			bb.Size = UDim2.fromOffset(190, 28)
			bb.StudsOffset = Vector3.new(0, yOff or 3.0, 0)
			bb.MaxDistance = maxD or 6000
			bb.AlwaysOnTop = true
			bb.Adornee = adornee
			bb.Parent = parentObj

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 12.5
			lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			lbl.TextStrokeTransparency = 0
			lbl.TextColor3 = col
			lbl.TextWrapped = true
			lbl.Parent = bb

			entry = { bb = bb, lbl = lbl, part = adornee, prefix = prefix, hl = nil }
			espStore[key] = entry
		else
			entry.prefix = prefix
			entry.part = adornee
			if entry.lbl then entry.lbl.TextColor3 = col end
		end

		if useHl and hlTarget and hlTarget.Parent then
			if not entry.hl or not entry.hl.Parent then
				local hl = Instance.new("Highlight")
				hl.FillColor = col
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.65
				hl.OutlineTransparency = 0.15
				hl.Adornee = hlTarget
				hl.Parent = hlTarget
				entry.hl = hl
			else
				entry.hl.FillColor = col
				entry.hl.Adornee = hlTarget
			end
		elseif entry.hl then
			pcall(function() entry.hl:Destroy() end)
			entry.hl = nil
		end
	end

	local function scanEsp(rootPos)
		local anyOn = CFG.ESPPlayer or CFG.ESPFruit or CFG.ESPIsland or CFG.ESPBerry
		if not anyOn then clearEsp(); return end
		local active = {}
		if CFG.ESPPlayer and Players then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isAlive(p.Character) then
					local pr = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
					if pr then
						local k = "P_" .. p.Name
						active[k] = true
						local disp = (p.DisplayName and p.DisplayName ~= "" and p.DisplayName ~= p.Name) and (p.DisplayName .. "\n" .. p.Name) or p.Name
						ensureEsp(k, pr, p.Character, disp, Color3.fromRGB(255, 72, 102), 3.4, 6000, true)
					end
				end
			end
		end
		if CFG.ESPFruit then
			for _, obj in ipairs(workspace:GetChildren()) do
				if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit", 1, true) then
					local hdl = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
					if hdl then
						local k = "F_" .. tostring(obj)
						active[k] = true
						ensureEsp(k, hdl, obj, "[Fruit] " .. obj.Name, Color3.fromRGB(250, 204, 21), 2.8, 6000, true)
					end
				end
			end
		end
		if CFG.ESPIsland and rootPos then
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, isl in ipairs(loc:GetChildren()) do
					if isl:IsA("BasePart") and (isl.Position - rootPos).Magnitude <= 6000 then
						local k = "I_" .. isl.Name
						active[k] = true
						ensureEsp(k, isl, nil, "[" .. isl.Name .. "]", Color3.fromRGB(110, 230, 255), 10, 6000, false)
					end
				end
			end
		end
		if CFG.ESPBerry and rootPos then
			local mapObj = workspace:FindFirstChild("Map")
			local berrySearch = mapObj and mapObj:GetDescendants() or workspace:GetChildren()
			for _, obj in ipairs(berrySearch) do
				if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "berry", 1, true) and (obj.Position - rootPos).Magnitude <= 6000 then
					local k = "B_" .. tostring(obj)
					active[k] = true
					ensureEsp(k, obj, nil, "[Berry]", Color3.fromRGB(130, 255, 170), 2.0, 6000, false)
				end
			end
		end
		for k, entry in pairs(espStore) do
			if not active[k] then
				if entry then
					if entry.bb then pcall(function() entry.bb:Destroy() end) end
					if entry.hl then pcall(function() entry.hl:Destroy() end) end
				end
				espStore[k] = nil
			end
		end
	end

	local function updateEspDist(rootPos)
		if not rootPos then return end
		for k, entry in pairs(espStore) do
			if entry and entry.part and entry.part.Parent and entry.lbl then
				entry.lbl.Text = string.format("%s %dm", entry.prefix, math.floor((entry.part.Position - rootPos).Magnitude))
			elseif entry then
				if entry.bb then pcall(function() entry.bb:Destroy() end) end
				if entry.hl then pcall(function() entry.hl:Destroy() end) end
				espStore[k] = nil
			end
		end
	end

	local screenModeGui = Instance.new("ScreenGui")
	screenModeGui.Name = "AriV62ScreenGui"
	screenModeGui.ResetOnSpawn = false
	screenModeGui.IgnoreGuiInset = true
	pcall(function() screenModeGui.DisplayOrder = 1000000 end)
	screenModeGui.Parent = playerGui

	local screenOverlay = Instance.new("TextButton")
	screenOverlay.Size = UDim2.fromScale(1, 1)
	screenOverlay.BorderSizePixel = 0
	screenOverlay.Text = "Tap to exit Screen Mode"
	screenOverlay.Font = Enum.Font.GothamBold
	screenOverlay.TextSize = 14
	screenOverlay.ZIndex = 100
	screenOverlay.Visible = false
	screenOverlay.Parent = screenModeGui

	local function syncScreenMode()
		if CFG.WhiteScreen then
			screenOverlay.BackgroundColor3 = Color3.fromRGB(248, 248, 250)
			screenOverlay.TextColor3 = Color3.fromRGB(25, 25, 30)
			screenOverlay.Visible = true
		elseif CFG.BlackScreen then
			screenOverlay.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
			screenOverlay.TextColor3 = Color3.fromRGB(210, 210, 220)
			screenOverlay.Visible = true
		else
			screenOverlay.Visible = false
		end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "AriBananaHubV62Gui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	pcall(function() gui.DisplayOrder = 2147483647 end)
	gui.Parent = playerGui

	local PAL = {
		Bg = Color3.fromRGB(14, 14, 18),
		Panel = Color3.fromRGB(22, 22, 28),
		Row = Color3.fromRGB(32, 32, 40),
		RowAlt = Color3.fromRGB(46, 46, 58),
		Text = Color3.fromRGB(252, 252, 255),
		Sub = Color3.fromRGB(205, 205, 218),
	}

	local renderPage, applyTheme

	local menuBtn = Instance.new("TextButton")
	menuBtn.Name = "MenuToggleBtn"
	menuBtn.Size = UDim2.fromOffset(76, 34)
	menuBtn.Position = UDim2.fromOffset(14, 118)
	menuBtn.Font = Enum.Font.GothamBold
	menuBtn.TextSize = 11.5
	menuBtn.Text = "ARI V6.2"
	menuBtn.ZIndex = 80
	menuBtn.Parent = gui
	Instance.new("UICorner", menuBtn).CornerRadius = UDim.new(0, 8)
	local mBtnStroke = Instance.new("UIStroke", menuBtn)
	mBtnStroke.Thickness = 1.5

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainHubFrame"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Position = UDim2.fromScale(0.5, 0.52)
	mainFrame.Size = UDim2.fromOffset(560, 320)
	mainFrame.BackgroundColor3 = PAL.Bg
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Visible = false
	mainFrame.ZIndex = 50
	mainFrame.Parent = gui
	Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
	local mainStroke = Instance.new("UIStroke", mainFrame)
	mainStroke.Thickness = 1.6

	local dragHandle = Instance.new("TextButton")
	dragHandle.Size = UDim2.new(1, -68, 0, 26)
	dragHandle.Position = UDim2.fromOffset(12, 2)
	dragHandle.BackgroundTransparency = 1
	dragHandle.Text = ""
	dragHandle.AutoButtonColor = false
	dragHandle.ZIndex = 55
	dragHandle.Parent = mainFrame

	local topTitle = Instance.new("TextLabel")
	topTitle.Size = UDim2.fromScale(1, 1)
	topTitle.BackgroundTransparency = 1
	topTitle.TextXAlignment = Enum.TextXAlignment.Left
	topTitle.Font = Enum.Font.GothamBold
	topTitle.TextSize = 13
	topTitle.Text = "ARI Banana Hub V6.2"
	topTitle.ZIndex = 56
	topTitle.Parent = dragHandle

	local hideBtn = Instance.new("TextButton")
	hideBtn.Position = UDim2.new(1, -32, 0, 4)
	hideBtn.Size = UDim2.fromOffset(24, 22)
	hideBtn.BackgroundColor3 = PAL.Row
	hideBtn.Font = Enum.Font.GothamBold
	hideBtn.TextSize = 13
	hideBtn.Text = "-"
	hideBtn.ZIndex = 56
	hideBtn.Parent = mainFrame
	Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 5)

	local leftSide = Instance.new("Frame")
	leftSide.Position = UDim2.fromOffset(8, 30)
	leftSide.Size = UDim2.new(0, 174, 1, -38)
	leftSide.BackgroundColor3 = PAL.Panel
	leftSide.BorderSizePixel = 0
	leftSide.ClipsDescendants = true
	leftSide.ZIndex = 52
	leftSide.Parent = mainFrame
	Instance.new("UICorner", leftSide).CornerRadius = UDim.new(0, 6)

	local searchBox = Instance.new("TextBox")
	searchBox.Position = UDim2.fromOffset(6, 6)
	searchBox.Size = UDim2.new(1, -12, 0, 25)
	searchBox.BackgroundColor3 = PAL.Row
	searchBox.TextColor3 = PAL.Text
	searchBox.PlaceholderColor3 = PAL.Sub
	searchBox.PlaceholderText = "Search section or Function"
	searchBox.Font = Enum.Font.GothamBold
	searchBox.TextSize = 10
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.ZIndex = 54
	searchBox.Parent = leftSide
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 5)
	Instance.new("UIPadding", searchBox).PaddingLeft = UDim.new(0, 6)

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Position = UDim2.fromOffset(4, 35)
	tabScroll.Size = UDim2.new(1, -8, 1, -39)
	tabScroll.BackgroundTransparency = 1
	tabScroll.BorderSizePixel = 0
	tabScroll.ScrollBarThickness = 2
	tabScroll.ZIndex = 53
	tabScroll.Parent = leftSide
	local tabLayout = Instance.new("UIListLayout", tabScroll)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 2)

	local rightSide = Instance.new("Frame")
	rightSide.Position = UDim2.fromOffset(188, 30)
	rightSide.Size = UDim2.new(1, -196, 1, -38)
	rightSide.BackgroundColor3 = PAL.Panel
	rightSide.BorderSizePixel = 0
	rightSide.ClipsDescendants = true
	rightSide.ZIndex = 52
	rightSide.Parent = mainFrame
	Instance.new("UICorner", rightSide).CornerRadius = UDim.new(0, 6)

	local rightTitle = Instance.new("TextLabel")
	rightTitle.Position = UDim2.fromOffset(10, 4)
	rightTitle.Size = UDim2.new(1, -20, 0, 22)
	rightTitle.BackgroundTransparency = 1
	rightTitle.TextXAlignment = Enum.TextXAlignment.Left
	rightTitle.TextColor3 = PAL.Text
	rightTitle.Font = Enum.Font.GothamBold
	rightTitle.TextSize = 13
	rightTitle.Text = "Main Farm"
	rightTitle.ZIndex = 54
	rightSide.Parent = mainFrame

	local rule = Instance.new("Frame")
	rule.Position = UDim2.fromOffset(8, 28)
	rule.Size = UDim2.new(1, -16, 0, 1.5)
	rule.BorderSizePixel = 0
	rule.ZIndex = 54
	rule.Parent = rightSide

	local contentScroll = Instance.new("ScrollingFrame")
	contentScroll.Position = UDim2.fromOffset(8, 33)
	contentScroll.Size = UDim2.new(1, -16, 1, -39)
	contentScroll.BackgroundTransparency = 1
	contentScroll.BorderSizePixel = 0
	contentScroll.ScrollBarThickness = 3
	contentScroll.ZIndex = 53
	contentScroll.Parent = rightSide
	local cLayout = Instance.new("UIListLayout", contentScroll)
	cLayout.SortOrder = Enum.SortOrder.LayoutOrder
	cLayout.Padding = UDim.new(0, 5)

	local TABS = {
		{ id = "FARMING", title = "Main / Auto Farm" },
		{ id = "SETTING_FARM", title = "Setting Farm" },
		{ id = "HOLD_SKILL", title = "Auto Skill" },
		{ id = "STACK_FARMING", title = "Stack Farm / Boss" },
		{ id = "FARMING_OTHER", title = "Mob / Boss / Berry" },
		{ id = "FRUIT_RAID", title = "Fruit / Raid / Dungeon" },
		{ id = "SEA_EVENT", title = "Sea Event / Boat" },
		{ id = "UPGRADE_RACE", title = "Race V2-V4 / Trial" },
		{ id = "GET_ITEMS", title = "Items / CDK / Guitar" },
		{ id = "VOLCANO", title = "Volcano / Prehistoric" },
		{ id = "TELEPORT_SHOP", title = "Teleport / Shop" },
		{ id = "ESP", title = "ESP" },
		{ id = "PVP", title = "PvP" },
		{ id = "WEBHOOK", title = "Webhook" },
		{ id = "STATUS_SERVER", title = "Status / Server" },
		{ id = "LOCAL_PLAYER", title = "LocalPlayer" },
		{ id = "SETTING", title = "Setting / Misc" },
	}

	local activeTab = "FARMING"
	local tabButtons = {}

	applyTheme = function()
		local th = getTheme()
		menuBtn.BackgroundColor3 = PAL.Bg
		menuBtn.TextColor3 = th.accent
		mBtnStroke.Color = th.accent
		mainStroke.Color = th.accent
		topTitle.TextColor3 = th.accent
		hideBtn.TextColor3 = th.accent
		rule.BackgroundColor3 = th.accent
		tabScroll.ScrollBarImageColor3 = th.accent
		contentScroll.ScrollBarImageColor3 = th.accent
		syncScreenMode()
	end

	local function clearContent()
		for _, ch in ipairs(contentScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function addSection(titleTxt, orderIdx)
		local th = getTheme()
		local f = Instance.new("Frame")
		f.LayoutOrder = orderIdx
		f.Size = UDim2.new(1, 0, 0, 22)
		f.BackgroundTransparency = 1
		f.ZIndex = 54
		f.Parent = contentScroll
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.TextColor3 = th.accent
		l.Font = Enum.Font.GothamBold
		l.TextSize = 11.5
		l.Text = titleTxt
		l.ZIndex = 55
		l.Parent = f
	end

	local function addInfo(txt, orderIdx)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 28)
		row.BackgroundColor3 = PAL.Row
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(10, 0)
		l.Size = UDim2.new(1, -16, 1, 0)
		l.BackgroundTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = PAL.Text
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10
		l.Text = txt
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row
	end

	local function addToggle(labelTxt, isOn, orderIdx, onClick)
		local th = getTheme()
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(10, 0)
		l.Size = UDim2.new(1, -56, 1, 0)
		l.BackgroundTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = PAL.Text
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10.5
		l.Text = labelTxt
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row

		local sq = Instance.new("Frame")
		sq.Position = UDim2.new(1, -42, 0.5, -9)
		sq.Size = UDim2.fromOffset(32, 18)
		sq.BackgroundColor3 = isOn and th.accent or PAL.RowAlt
		sq.ZIndex = 55
		sq.Parent = row
		Instance.new("UICorner", sq).CornerRadius = UDim.new(1, 0)

		local tk = Instance.new("TextLabel")
		tk.Size = UDim2.fromScale(1, 1)
		tk.BackgroundTransparency = 1
		tk.TextColor3 = isOn and th.inkOnAccent or PAL.Sub
		tk.Font = Enum.Font.GothamBold
		tk.TextSize = 9.5
		tk.Text = isOn and "ON" or "OFF"
		tk.ZIndex = 56
		tk.Parent = sq

		onConn(row.MouseButton1Click:Connect(onClick))
	end

	local function addSelector(labelTxt, valTxt, orderIdx, onClick)
		local th = getTheme()
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(10, 0)
		l.Size = UDim2.new(0.56, -10, 1, 0)
		l.BackgroundTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = PAL.Text
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10.5
		l.Text = labelTxt
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row

		local v = Instance.new("TextLabel")
		v.Position = UDim2.new(0.54, 0, 0, 0)
		v.Size = UDim2.new(0.46, -14, 1, 0)
		v.BackgroundTransparency = 1
		v.TextXAlignment = Enum.TextXAlignment.Right
		v.TextColor3 = th.accent
		v.Font = Enum.Font.GothamBold
		v.TextSize = 10
		v.Text = tostring(valTxt) .. " >"
		v.TextTruncate = Enum.TextTruncate.AtEnd
		v.ZIndex = 55
		v.Parent = row

		onConn(row.MouseButton1Click:Connect(onClick))
	end

	local function addBtn(labelTxt, btnTxt, orderIdx, onClick)
		local th = getTheme()
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 33)
		row.BackgroundColor3 = PAL.Row
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(10, 0)
		l.Size = UDim2.new(1, -104, 1, 0)
		l.BackgroundTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = PAL.Text
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10.5
		l.Text = labelTxt
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row

		local b = Instance.new("TextButton")
		b.Position = UDim2.new(1, -88, 0.5, -10.5)
		b.Size = UDim2.fromOffset(80, 21)
		b.BackgroundColor3 = th.accent
		b.TextColor3 = th.inkOnAccent
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Text = btnTxt
		b.ZIndex = 55
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		onConn(b.MouseButton1Click:Connect(onClick))
	end

	local function addInput(titleTxt, phTxt, curVal, orderIdx, onDone)
		local card = Instance.new("Frame")
		card.LayoutOrder = orderIdx
		card.Size = UDim2.new(1, 0, 0, 50)
		card.BackgroundColor3 = PAL.Row
		card.ZIndex = 54
		card.Parent = contentScroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(10, 4)
		l.Size = UDim2.new(1, -20, 0, 15)
		l.BackgroundTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = PAL.Text
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10
		l.Text = titleTxt
		l.ZIndex = 55
		l.Parent = card

		local tb = Instance.new("TextBox")
		tb.Position = UDim2.fromOffset(10, 22)
		tb.Size = UDim2.new(1, -20, 0, 22)
		tb.BackgroundColor3 = PAL.RowAlt
		tb.TextColor3 = PAL.Text
		tb.PlaceholderColor3 = PAL.Sub
		tb.PlaceholderText = phTxt or "Type here"
		tb.Text = tostring(curVal or "")
		tb.ClearTextOnFocus = false
		tb.Font = Enum.Font.Gotham
		tb.TextSize = 10
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.ZIndex = 55
		tb.Parent = card
		Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
		Instance.new("UIPadding", tb).PaddingLeft = UDim.new(0, 6)
		onConn(tb.FocusLost:Connect(function()
			if onDone then pcall(onDone, tb.Text) end
			saveConfig()
		end))
	end

	local function buildItems()
		local elapsed = math.max(0, math.floor(os.clock() - startClock))
		local tStr = string.format("%dh %dm %ds", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60)

		return {
			{ tab = "FARMING", kind = "sec", title = "Main Farm" },
			{ tab = "FARMING", kind = "tog", label = "Auto Farm Level", val = CFG.StartFarm, fn = function()
				CFG.StartFarm = not CFG.StartFarm; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Quest [Nearest/Quest]", val = CFG.AutoQuest, fn = function()
				CFG.AutoQuest = not CFG.AutoQuest; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Farm Position:", val = CFG.SelectMethodFarm, fn = function()
				local i = table.find(FARM_POS_CHOICES, CFG.SelectMethodFarm) or 1
				CFG.SelectMethodFarm = FARM_POS_CHOICES[(i % #FARM_POS_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Distance Farm Aura:", val = CFG.DistanceFarmAura, fn = function()
				local i = table.find(AURA_DIST_CHOICES, CFG.DistanceFarmAura) or 1
				CFG.DistanceFarmAura = AURA_DIST_CHOICES[(i % #AURA_DIST_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Farm Bones", val = CFG.FarmBones, fn = function()
				CFG.FarmBones = not CFG.FarmBones; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Secret Quest (Sea1 Lv3000)", val = CFG.AutoSecretQuest, fn = function()
				CFG.AutoSecretQuest = not CFG.AutoSecretQuest
				if CFG.AutoSecretQuest then setStepState("Sea1 Secrets (Lv3000)", 1, 40, "Starting Secret Quest") else setStepState("Idle", 0, 0, "Ready") end
				saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Ignore Attack Katakuri", val = CFG.IgnoreAttackKatakuri, fn = function()
				CFG.IgnoreAttackKatakuri = not CFG.IgnoreAttackKatakuri; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Hop Find Katakuri", val = CFG.HopFindKatakuri, fn = function()
				CFG.HopFindKatakuri = not CFG.HopFindKatakuri; if CFG.HopFindKatakuri then hopServer(false) end; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sec", title = "Mastery & Material Farm" },
			{ tab = "FARMING", kind = "sel", label = "Mastery Method:", val = CFG.SelectMethodMastery, fn = function()
				local i = table.find(MASTERY_METHOD_CHOICES, CFG.SelectMethodMastery) or 1
				CFG.SelectMethodMastery = MASTERY_METHOD_CHOICES[(i % #MASTERY_METHOD_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "input", title = "Mastery Health %", ph = "40", val = CFG.HealthMasteryPct, fn = function(v)
				local n = tonumber(v)
				if n then CFG.HealthMasteryPct = math.clamp(n, 5, 95) end
			end },
			{ tab = "FARMING", kind = "tog", label = "Farm Mastery", val = CFG.FarmMastery, fn = function()
				CFG.FarmMastery = not CFG.FarmMastery; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Select Material:", val = CFG.SelectMaterial, fn = function()
				local i = table.find(MATERIAL_CHOICES, CFG.SelectMaterial) or 1
				CFG.SelectMaterial = MATERIAL_CHOICES[(i % #MATERIAL_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Farm Material", val = CFG.FarmMaterial, fn = function()
				CFG.FarmMaterial = not CFG.FarmMaterial; saveConfig(); renderPage(true)
			end },

			{ tab = "SETTING_FARM", kind = "sec", title = "Weapon & Movement" },
			{ tab = "SETTING_FARM", kind = "sel", label = "Select Weapon:", val = CFG.SelectWeapon, fn = function()
				local i = table.find(WEAPON_CHOICES, CFG.SelectWeapon) or 1
				CFG.SelectWeapon = WEAPON_CHOICES[(i % #WEAPON_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "sel", label = "FastTween Speed:", val = CFG.FastTweenSpeed, fn = function()
				local i = table.find(TWEEN_SPEED_CHOICES, CFG.FastTweenSpeed) or 2
				CFG.FastTweenSpeed = TWEEN_SPEED_CHOICES[(i % #TWEEN_SPEED_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "input", title = "HoverHeight (Studs)", ph = "15", val = FRAMEWORK_CONFIG.HoverHeight, fn = function(v)
				local n = tonumber(v)
				if n then FRAMEWORK_CONFIG.HoverHeight = math.clamp(n, 2, 40) end
			end },
			{ tab = "SETTING_FARM", kind = "input", title = "TeleportSpeed Lerp (0.05 - 0.85)", ph = "0.12", val = FRAMEWORK_CONFIG.TeleportSpeed, fn = function(v)
				local n = tonumber(v)
				if n then FRAMEWORK_CONFIG.TeleportSpeed = math.clamp(n, 0.05, 0.85) end
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Speedhack Multiplier", val = FRAMEWORK_CONFIG.Speedhack.Enabled, fn = function()
				FRAMEWORK_CONFIG.Speedhack.Enabled = not FRAMEWORK_CONFIG.Speedhack.Enabled
				local _, h = getRig(); applyMovementStats(h); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "input", title = "Speed Multiplier (e.g. 2.0)", ph = "2.0", val = FRAMEWORK_CONFIG.Speedhack.SpeedMultiplier, fn = function(v)
				local n = tonumber(v)
				if n then FRAMEWORK_CONFIG.Speedhack.SpeedMultiplier = math.clamp(n, 1.0, 6.0) end
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Fast Attack (Lag-Proof)", val = CFG.FastAttackSafe, fn = function()
				CFG.FastAttackSafe = not CFG.FastAttackSafe; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Use Skills + Auto Attack", val = CFG.UseSkillsPlusM1, fn = function()
				CFG.UseSkillsPlusM1 = not CFG.UseSkillsPlusM1; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Bring Mob (Gom Quái)", val = CFG.BringMob, fn = function()
				CFG.BringMob = not CFG.BringMob; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "sel", label = "Bring Mob Count:", val = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8), fn = function()
				local cur = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 8)
				CFG.BringMobCount = (cur % 8) + 1; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "sec", title = "Haki, Dodge & Race Buff" },
			{ tab = "SETTING_FARM", kind = "tog", label = "Auto Buso Haki", val = CFG.AutoBuso, fn = function()
				CFG.AutoBuso = not CFG.AutoBuso; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Auto Turn On Observation", val = CFG.AutoKen, fn = function()
				CFG.AutoKen = not CFG.AutoKen; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Auto Dodge / Lift When Low HP", val = CFG.AutoDodgeLowHp, fn = function()
				CFG.AutoDodgeLowHp = not CFG.AutoDodgeLowHp; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "input", title = "Low HP Dodge Threshold (%)", ph = "30", val = CFG.DodgeHpThreshold, fn = function(v)
				local n = tonumber(v)
				if n then CFG.DodgeHpThreshold = math.clamp(n, 5, 85) end
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Auto Turn On V3", val = CFG.AutoV3, fn = function()
				CFG.AutoV3 = not CFG.AutoV3; if CFG.AutoV3 then sendKeyTap(Enum.KeyCode.T, 0.04) end; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING_FARM", kind = "tog", label = "Auto Turn On V4", val = CFG.AutoV4, fn = function()
				CFG.AutoV4 = not CFG.AutoV4; if CFG.AutoV4 then sendKeyTap(Enum.KeyCode.Y, 0.04) end; saveConfig(); renderPage(true)
			end },

			{ tab = "HOLD_SKILL", kind = "sec", title = "Select Skills" },
			{ tab = "HOLD_SKILL", kind = "sel", label = "Select Skills Melee:", val = CFG.SelectSkillsMelee, fn = function()
				local i = table.find(SKILL_LIST_CHOICES, CFG.SelectSkillsMelee) or 1
				CFG.SelectSkillsMelee = SKILL_LIST_CHOICES[(i % #SKILL_LIST_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "sel", label = "Select Skills Sword:", val = CFG.SelectSkillsSword, fn = function()
				local i = table.find(SKILL_LIST_CHOICES, CFG.SelectSkillsSword) or 1
				CFG.SelectSkillsSword = SKILL_LIST_CHOICES[(i % #SKILL_LIST_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "sel", label = "Select Skills Gun:", val = CFG.SelectSkillsGun, fn = function()
				local i = table.find(SKILL_LIST_CHOICES, CFG.SelectSkillsGun) or 1
				CFG.SelectSkillsGun = SKILL_LIST_CHOICES[(i % #SKILL_LIST_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "sel", label = "Select Skills Blox Fruit:", val = CFG.SelectSkillsFruit, fn = function()
				local i = table.find(SKILL_LIST_CHOICES, CFG.SelectSkillsFruit) or 1
				CFG.SelectSkillsFruit = SKILL_LIST_CHOICES[(i % #SKILL_LIST_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "sec", title = "Skill Timing" },
			{ tab = "HOLD_SKILL", kind = "tog", label = "Use skill fast not hold", val = CFG.UseSkillFastNotHold, fn = function()
				CFG.UseSkillFastNotHold = not CFG.UseSkillFastNotHold; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "tog", label = "Auto Use Skills", val = CFG.AutoUseSkills, fn = function()
				CFG.AutoUseSkills = not CFG.AutoUseSkills; saveConfig(); renderPage(true)
			end },
			{ tab = "HOLD_SKILL", kind = "input", title = "Set Delay Melee (sec)", ph = "0.25", val = CFG.DelayMelee, fn = function(v)
				local n = tonumber(v)
				if n then CFG.DelayMelee = math.clamp(n, 0.1, 5) end
			end },
			{ tab = "HOLD_SKILL", kind = "input", title = "Set Delay Sword (sec)", ph = "0.25", val = CFG.DelaySword, fn = function(v)
				local n = tonumber(v)
				if n then CFG.DelaySword = math.clamp(n, 0.1, 5) end
			end },

			{ tab = "STACK_FARMING", kind = "sec", title = "World, Fruit & Chest" },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto New World", val = CFG.AutoNewWorld, fn = function()
				CFG.AutoNewWorld = not CFG.AutoNewWorld; if CFG.AutoNewWorld then pcall(function() commF("TravelDressrosa") end) end; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Third World", val = CFG.AutoThirdWorld, fn = function()
				CFG.AutoThirdWorld = not CFG.AutoThirdWorld; if CFG.AutoThirdWorld then pcall(function() commF("TravelZou") end) end; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Teleport To Fruit (Auto Grab)", val = CFG.TeleportToFruit, fn = function()
				CFG.TeleportToFruit = not CFG.TeleportToFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Collect Chest", val = CFG.AutoCollectChests, fn = function()
				CFG.AutoCollectChests = not CFG.AutoCollectChests; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "sec", title = "Event & Boss" },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Factory", val = CFG.AutoFactory, fn = function()
				CFG.AutoFactory = not CFG.AutoFactory; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Elite Hunter", val = CFG.AutoEliteHunter, fn = function()
				CFG.AutoEliteHunter = not CFG.AutoEliteHunter; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Hop Server Elite Hunter", val = CFG.HopEliteHunter, fn = function()
				CFG.HopEliteHunter = not CFG.HopEliteHunter; if CFG.HopEliteHunter then hopServer(false) end; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Summon Rip Indra", val = CFG.AutoSummonRipIndra, fn = function()
				CFG.AutoSummonRipIndra = not CFG.AutoSummonRipIndra
				if CFG.AutoSummonRipIndra then pcall(function() commF("rip_indra_quest", "Activate") end) end
				saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Attack Rip Indra", val = CFG.AttackRipIndra, fn = function()
				CFG.AttackRipIndra = not CFG.AttackRipIndra; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Summon Soul Reaper", val = CFG.AutoSummonSoulReaper, fn = function()
				CFG.AutoSummonSoulReaper = not CFG.AutoSummonSoulReaper; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Attack Soul Reaper", val = CFG.AttackSoulReaper, fn = function()
				CFG.AttackSoulReaper = not CFG.AttackSoulReaper; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Auto Summon Dough King", val = CFG.AutoSummonDoughKing, fn = function()
				CFG.AutoSummonDoughKing = not CFG.AutoSummonDoughKing; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Attack Dough King", val = CFG.AttackDoughKing, fn = function()
				CFG.AttackDoughKing = not CFG.AttackDoughKing; saveConfig(); renderPage(true)
			end },
			{ tab = "STACK_FARMING", kind = "tog", label = "Hop Find Dough King", val = CFG.HopDoughKing, fn = function()
				CFG.HopDoughKing = not CFG.HopDoughKing; if CFG.HopDoughKing then hopServer(false) end; saveConfig(); renderPage(true)
			end },

			{ tab = "FARMING_OTHER", kind = "sec", title = "Mob & Boss Farm" },
			{ tab = "FARMING_OTHER", kind = "sel", label = "Select Mob:", val = CFG.SelectedMobName, fn = function()
				refreshMobs()
				local i = table.find(mobList, CFG.SelectedMobName) or 1
				CFG.SelectedMobName = mobList[(i % #mobList) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "btn", label = "Refresh Mob", btn = "Click", fn = function()
				refreshMobs(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "tog", label = "Kill Mob", val = CFG.KillMob, fn = function()
				CFG.KillMob = not CFG.KillMob; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "tog", label = "Kill Boss", val = CFG.KillBoss, fn = function()
				CFG.KillBoss = not CFG.KillBoss; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "tog", label = "Kill All Boss", val = CFG.KillAllBoss, fn = function()
				CFG.KillAllBoss = not CFG.KillAllBoss; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "sec", title = "Berry" },
			{ tab = "FARMING_OTHER", kind = "tog", label = "Auto Collect Berry", val = CFG.AutoCollectBerry, fn = function()
				CFG.AutoCollectBerry = not CFG.AutoCollectBerry; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING_OTHER", kind = "tog", label = "Hop Find Berry", val = CFG.HopFindBerry, fn = function()
				CFG.HopFindBerry = not CFG.HopFindBerry; if CFG.HopFindBerry then hopServer(false) end; saveConfig(); renderPage(true)
			end },

			{ tab = "FRUIT_RAID", kind = "sec", title = "Devil Fruit (Anywhere)" },
			{ tab = "FRUIT_RAID", kind = "btn", label = "Random Trái Ngay (Mọi Nơi)", btn = "Roll Now", fn = function()
				task.spawn(function() rollRandomDevilFruitAnywhere(true) end)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Random Fruit Anywhere", val = CFG.RandomDevilFruit, fn = function()
				CFG.RandomDevilFruit = not CFG.RandomDevilFruit
				if CFG.RandomDevilFruit then
					lastFruitRollClock = os.clock()
					task.spawn(function() rollRandomDevilFruitAnywhere(true) end)
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Spin (Framework)", val = FRAMEWORK_CONFIG.AutoSpin.Enabled, fn = function()
				FRAMEWORK_CONFIG.AutoSpin.Enabled = not FRAMEWORK_CONFIG.AutoSpin.Enabled; renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Store Fruit", val = CFG.AutoStoreFruit, fn = function()
				CFG.AutoStoreFruit = not CFG.AutoStoreFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "sec", title = "Raids & Awakening" },
			{ tab = "FRUIT_RAID", kind = "sel", label = "Select Raid:", val = CFG.SelectRaid, fn = function()
				local i = table.find(RAID_CHOICES, CFG.SelectRaid) or 2
				CFG.SelectRaid = RAID_CHOICES[(i % #RAID_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Raid", val = CFG.AutoRaid, fn = function()
				CFG.AutoRaid = not CFG.AutoRaid; saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Awake Fruit", val = CFG.AutoAwakeFruit, fn = function()
				CFG.AutoAwakeFruit = not CFG.AutoAwakeFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "sec", title = "Dungeon" },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Join Dungeon", val = CFG.AutoJoinDungeon, fn = function()
				CFG.AutoJoinDungeon = not CFG.AutoJoinDungeon; saveConfig(); renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Kill Dungeon", val = CFG.AutoKillDungeon, fn = function()
				CFG.AutoKillDungeon = not CFG.AutoKillDungeon; saveConfig(); renderPage(true)
			end },

			{ tab = "SEA_EVENT", kind = "sec", title = "Sea Event & Special Islands" },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Attack Sea Beast", val = CFG.AutoSeaAttack, fn = function()
				CFG.AutoSeaAttack = not CFG.AutoSeaAttack; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Sail / Cruise Spawn Event", val = CFG.AutoSailSpawnEvent, fn = function()
				CFG.AutoSailSpawnEvent = not CFG.AutoSailSpawnEvent; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Find Mirage", val = CFG.AutoFindMirage, fn = function()
				CFG.AutoFindMirage = not CFG.AutoFindMirage
				if CFG.AutoFindMirage then
					if hasIsland("Mirage") then teleportToIslandName("Mirage") else hopServer(true) end
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Find Kitsune Island", val = CFG.AutoFindKitsune, fn = function()
				CFG.AutoFindKitsune = not CFG.AutoFindKitsune; if CFG.AutoFindKitsune then teleportToIslandName("Kitsune") end; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Find Leviathan", val = CFG.AutoFindLeviathan, fn = function()
				CFG.AutoFindLeviathan = not CFG.AutoFindLeviathan; if CFG.AutoFindLeviathan then teleportToIslandName("Leviathan") end; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "sec", title = "Boat Setting" },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Repair Ship", val = CFG.AutoRepairShip, fn = function()
				CFG.AutoRepairShip = not CFG.AutoRepairShip; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Change Speed Boat", val = CFG.ChangeBoatSpeed, fn = function()
				CFG.ChangeBoatSpeed = not CFG.ChangeBoatSpeed; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "input", title = "Value Speed Boat", ph = "300", val = CFG.BoatSpeedVal, fn = function(v)
				local n = tonumber(v)
				if n then CFG.BoatSpeedVal = math.clamp(n, 50, 800) end
			end },

			{ tab = "UPGRADE_RACE", kind = "sec", title = "Race V2 / V3" },
			{ tab = "UPGRADE_RACE", kind = "tog", label = "Auto Upgrade Race V2", val = CFG.AutoUpgradeRaceV2, fn = function()
				CFG.AutoUpgradeRaceV2 = not CFG.AutoUpgradeRaceV2; saveConfig(); renderPage(true)
			end },
			{ tab = "UPGRADE_RACE", kind = "tog", label = "Auto Upgrade Race V3", val = CFG.AutoUpgradeRaceV3, fn = function()
				CFG.AutoUpgradeRaceV3 = not CFG.AutoUpgradeRaceV3; saveConfig(); renderPage(true)
			end },
			{ tab = "UPGRADE_RACE", kind = "sec", title = "Race V4 / Trial" },
			{ tab = "UPGRADE_RACE", kind = "tog", label = "Auto Trial", val = CFG.AutoTrial, fn = function()
				CFG.AutoTrial = not CFG.AutoTrial; saveConfig(); renderPage(true)
			end },
			{ tab = "UPGRADE_RACE", kind = "sel", label = "Select Gear:", val = CFG.SelectGear, fn = function()
				local i = table.find(GEAR_CHOICES, CFG.SelectGear) or 1
				CFG.SelectGear = GEAR_CHOICES[(i % #GEAR_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "UPGRADE_RACE", kind = "tog", label = "Auto Buy Gear", val = CFG.AutoBuyGear, fn = function()
				CFG.AutoBuyGear = not CFG.AutoBuyGear; saveConfig(); renderPage(true)
			end },

			{ tab = "GET_ITEMS", kind = "sec", title = "Step State Machine & Rare Items" },
			{ tab = "GET_ITEMS", kind = "info", text = string.format("State [%s]: Step %d/%d (%s)", stepMachine.item, stepMachine.step, stepMachine.total, stepMachine.status) },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Collect Items (Remote)", val = CFG.AutoGetItems, fn = function()
				CFG.AutoGetItems = not CFG.AutoGetItems; saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto CDK (Step Machine)", val = CFG.AutoGetCDK, fn = function()
				CFG.AutoGetCDK = not CFG.AutoGetCDK
				if CFG.AutoGetCDK then setStepState("CDK", 1, 4, "Checking Prereq") else setStepState("Idle", 0, 0, "Ready") end
				saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Soul Guitar (Step Machine)", val = CFG.AutoGetSoulGuitar, fn = function()
				CFG.AutoGetSoulGuitar = not CFG.AutoGetSoulGuitar
				if CFG.AutoGetSoulGuitar then setStepState("Soul Guitar", 1, 4, "Checking Moon/Step") else setStepState("Idle", 0, 0, "Ready") end
				saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Yama (Step Machine)", val = CFG.AutoGetYama, fn = function()
				CFG.AutoGetYama = not CFG.AutoGetYama
				if CFG.AutoGetYama then setStepState("Yama", 1, 2, "Step 1 Active") else setStepState("Idle", 0, 0, "Ready") end
				saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Tushita (Step Machine)", val = CFG.AutoGetTushita, fn = function()
				CFG.AutoGetTushita = not CFG.AutoGetTushita
				if CFG.AutoGetTushita then setStepState("Tushita", 1, 2, "Step 1 Active") else setStepState("Idle", 0, 0, "Ready") end
				saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "sec", title = "Upgrade Weapons" },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Upgrade Sword Inventory", val = CFG.AutoUpgradeSwordInv, fn = function()
				CFG.AutoUpgradeSwordInv = not CFG.AutoUpgradeSwordInv; saveConfig(); renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Upgrade Gun Inventory", val = CFG.AutoUpgradeGunInv, fn = function()
				CFG.AutoUpgradeGunInv = not CFG.AutoUpgradeGunInv; saveConfig(); renderPage(true)
			end },

			{ tab = "VOLCANO", kind = "sec", title = "Farming Volcano" },
			{ tab = "VOLCANO", kind = "tog", label = "Auto Find Prehistoric Island", val = CFG.AutoFindPrehistoric, fn = function()
				CFG.AutoFindPrehistoric = not CFG.AutoFindPrehistoric; if CFG.AutoFindPrehistoric then teleportToIslandName("Prehistoric") end; saveConfig(); renderPage(true)
			end },
			{ tab = "VOLCANO", kind = "tog", label = "Auto Collect Bone", val = CFG.AutoCollectBone, fn = function()
				CFG.AutoCollectBone = not CFG.AutoCollectBone; saveConfig(); renderPage(true)
			end },
			{ tab = "VOLCANO", kind = "tog", label = "Auto Collect Egg", val = CFG.AutoCollectEgg, fn = function()
				CFG.AutoCollectEgg = not CFG.AutoCollectEgg; saveConfig(); renderPage(true)
			end },

			{ tab = "TELEPORT_SHOP", kind = "sec", title = "Teleport Islands & Seas" },
			{ tab = "TELEPORT_SHOP", kind = "sel", label = "Select Island:", val = CFG.SelectedIslandTP, fn = function()
				local i = table.find(ISLAND_TP_CHOICES, CFG.SelectedIslandTP) or 1
				CFG.SelectedIslandTP = ISLAND_TP_CHOICES[(i % #ISLAND_TP_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Teleport Island", btn = "TP", fn = function()
				teleportToIslandName(CFG.SelectedIslandTP)
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Teleport Old World", btn = "Click", fn = function() pcall(function() commF("TravelMain") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Teleport New World", btn = "Click", fn = function() pcall(function() commF("TravelDressrosa") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Teleport Third Sea", btn = "Click", fn = function() pcall(function() commF("TravelZou") end) end },
			{ tab = "TELEPORT_SHOP", kind = "sec", title = "Fighting Shop (Move To NPC)" },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Godhuman", btn = "Move+Buy", fn = function()
				buyFightingStyleAtNpc("BuyGodhuman", { "godhuman", "martial" }, "Tiki")
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Sanguine Art", btn = "Move+Buy", fn = function()
				buyFightingStyleAtNpc("BuySanguineArt", { "sanguine", "shafi" }, "Tiki")
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Dragon Talon", btn = "Move+Buy", fn = function()
				buyFightingStyleAtNpc("BuyDragonTalon", { "dragon", "uzoth" }, "Castle")
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Electric Claw", btn = "Move+Buy", fn = function()
				buyFightingStyleAtNpc("BuyElectricClaw", { "electric", "previous" }, "Mansion")
			end },
			{ tab = "TELEPORT_SHOP", kind = "sec", title = "Haki Colors & Server Hop" },
			{ tab = "TELEPORT_SHOP", kind = "sel", label = "Target Aura Color:", val = CFG.SelectedAuraColor, fn = function()
				local i = table.find(AURA_COLOR_CHOICES, CFG.SelectedAuraColor) or 1
				CFG.SelectedAuraColor = AURA_COLOR_CHOICES[(i % #AURA_COLOR_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Check / Buy Aura Colors", btn = "Aura", fn = function()
				checkAndBuyAuraColors(false)
			end },
			{ tab = "TELEPORT_SHOP", kind = "tog", label = "Hop Find Aura Dealer / Color", val = CFG.HopFindAuraColor, fn = function()
				CFG.HopFindAuraColor = not CFG.HopFindAuraColor
				if CFG.HopFindAuraColor then checkAndBuyAuraColors(true) end
				saveConfig(); renderPage(true)
			end },
			{ tab = "TELEPORT_SHOP", kind = "sec", title = "Abilities & Misc Shop" },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Redeem All Codes", btn = "Redeem", fn = function()
				task.spawn(redeemAllGiftCodes)
			end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Reroll Race", btn = "Click", fn = function() pcall(function() commF("BlackbeardReward", "Reroll", "1") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Buso Haki", btn = "Click", fn = function() pcall(function() commF("Buso") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Observation Haki", btn = "Click", fn = function() pcall(function() commF("Ken") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Geppo / Sky Jump", btn = "Click", fn = function() pcall(function() commF("BuyHaki", "Geppo") end) end },
			{ tab = "TELEPORT_SHOP", kind = "btn", label = "Buy Soru / Flash Step", btn = "Click", fn = function() pcall(function() commF("BuyHaki", "Soru") end) end },

			{ tab = "ESP", kind = "sec", title = "ESP & Player Spy" },
			{ tab = "ESP", kind = "info", text = getSpySummary() },
			{ tab = "ESP", kind = "tog", label = "Player Spy / Inspect Log", val = CFG.PlayerSpyInspect, fn = function()
				CFG.PlayerSpyInspect = not CFG.PlayerSpyInspect; saveConfig(); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Berry", val = CFG.ESPBerry, fn = function()
				CFG.ESPBerry = not CFG.ESPBerry; saveConfig(); local _, _, r = getRig(); scanEsp(r and r.Position); updateEspDist(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Island", val = CFG.ESPIsland, fn = function()
				CFG.ESPIsland = not CFG.ESPIsland; saveConfig(); local _, _, r = getRig(); scanEsp(r and r.Position); updateEspDist(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Fruit", val = CFG.ESPFruit, fn = function()
				CFG.ESPFruit = not CFG.ESPFruit; saveConfig(); local _, _, r = getRig(); scanEsp(r and r.Position); updateEspDist(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Player", val = CFG.ESPPlayer, fn = function()
				CFG.ESPPlayer = not CFG.ESPPlayer; saveConfig(); local _, _, r = getRig(); scanEsp(r and r.Position); updateEspDist(r and r.Position); renderPage(true)
			end },

			{ tab = "PVP", kind = "sec", title = "PVP" },
			{ tab = "PVP", kind = "sel", label = "Select Player:", val = CFG.SelectedPlayerPVP, fn = function()
				refreshPlayers()
				local i = table.find(playerList, CFG.SelectedPlayerPVP) or 1
				CFG.SelectedPlayerPVP = playerList[(i % #playerList) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "btn", label = "Refresh Player", btn = "Click", fn = function()
				refreshPlayers(); renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Teleport Player", val = CFG.TeleportPlayer, fn = function()
				CFG.TeleportPlayer = not CFG.TeleportPlayer; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Aimbot Player", val = CFG.AimbotPlayer, fn = function()
				CFG.AimbotPlayer = not CFG.AimbotPlayer; saveConfig(); renderPage(true)
			end },

			{ tab = "WEBHOOK", kind = "sec", title = "Webhook" },
			{ tab = "WEBHOOK", kind = "input", title = "Input Url Webhook", ph = "Type here", val = CFG.WebhookUrl, fn = function(v)
				CFG.WebhookUrl = string.gsub(v or "", "^%s*(.-)%s*$", "%1")
			end },
			{ tab = "WEBHOOK", kind = "input", title = "Input Discord Ping (Everyone/ID)", ph = "Type here", val = CFG.DiscordPingId, fn = function(v)
				CFG.DiscordPingId = string.gsub(v or "", "^%s*(.-)%s*$", "%1")
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Ping Everyone/Id Discord", val = CFG.PingEveryoneOrId, fn = function()
				CFG.PingEveryoneOrId = not CFG.PingEveryoneOrId; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Noti Profile", val = CFG.NotiProfile, fn = function()
				CFG.NotiProfile = not CFG.NotiProfile
				if CFG.NotiProfile then sendWebhook("ARI Banana Hub V6.2 Profile", "Player: " .. player.Name) end
				saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "sel", label = "Select Rarity Fruit:", val = CFG.SelectRarityFruit, fn = function()
				local i = table.find(RARITY_CHOICES, CFG.SelectRarityFruit) or 1
				CFG.SelectRarityFruit = RARITY_CHOICES[(i % #RARITY_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Store Fruit", val = CFG.WebhookStoreFruit, fn = function()
				CFG.WebhookStoreFruit = not CFG.WebhookStoreFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Find Prehistoric Island", val = CFG.WebhookPrehistoric, fn = function()
				CFG.WebhookPrehistoric = not CFG.WebhookPrehistoric; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Find Leviathan", val = CFG.WebhookLeviathan, fn = function()
				CFG.WebhookLeviathan = not CFG.WebhookLeviathan; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Find Mirage", val = CFG.WebhookMirage, fn = function()
				CFG.WebhookMirage = not CFG.WebhookMirage; saveConfig(); renderPage(true)
			end },

			{ tab = "STATUS_SERVER", kind = "sec", title = "Status And Server" },
			{ tab = "STATUS_SERVER", kind = "info", text = "Timer: " .. tStr },
			{ tab = "STATUS_SERVER", kind = "info", text = "Players in Server: " .. tostring(Players and #Players:GetPlayers() or 1) },
			{ tab = "STATUS_SERVER", kind = "info", text = "Full Moon: " .. (isFullMoonNow() and "Active" or "No") },
			{ tab = "STATUS_SERVER", kind = "info", text = "Aura Dealer NPC: " .. (findAuraDealerNpc() and "Present" or "Not Here") },
			{ tab = "STATUS_SERVER", kind = "info", text = "Mirage Island: " .. (hasIsland("Mirage") and "Spawned" or "None") },
			{ tab = "STATUS_SERVER", kind = "info", text = "Prehistoric Island: " .. (hasIsland("Prehistoric") and "Spawned" or "None") },
			{ tab = "STATUS_SERVER", kind = "info", text = "Kitsune Island: " .. (hasIsland("Kitsune") and "Spawned" or "None") },
			{ tab = "STATUS_SERVER", kind = "btn", label = "Hop Server", btn = "Hop", fn = function()
				hopServer(false)
			end },
			{ tab = "STATUS_SERVER", kind = "btn", label = "Rejoin Server", btn = "Rejoin", fn = function()
				triggerRejoin()
			end },

			{ tab = "LOCAL_PLAYER", kind = "sec", title = "Speed, Jump & Environment" },
			{ tab = "LOCAL_PLAYER", kind = "tog", label = "Chạy Nhanh (Speed Boost)", val = CFG.ChangeWalkSpeed, fn = function()
				CFG.ChangeWalkSpeed = not CFG.ChangeWalkSpeed
				local _, h = getRig()
				if h then
					h.WalkSpeed = CFG.ChangeWalkSpeed and (tonumber(CFG.WalkSpeedVal) or 85) or 16
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "sel", label = "Mức Tốc Độ Chạy:", val = tostring(CFG.WalkSpeedVal), fn = function()
				local i = table.find(SPEED_PRESETS, tonumber(CFG.WalkSpeedVal)) or 3
				CFG.WalkSpeedVal = SPEED_PRESETS[(i % #SPEED_PRESETS) + 1]
				if CFG.ChangeWalkSpeed then
					local _, h = getRig()
					if h then h.WalkSpeed = CFG.WalkSpeedVal end
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "input", title = "Nhập Tốc Độ Chạy Tùy Ý", ph = "16 - 250", val = CFG.WalkSpeedVal, fn = function(v)
				local n = tonumber(v)
				if n then
					CFG.WalkSpeedVal = math.clamp(n, 8, 250)
					if CFG.ChangeWalkSpeed then
						local _, h = getRig()
						if h then h.WalkSpeed = CFG.WalkSpeedVal end
					end
				end
			end },
			{ tab = "LOCAL_PLAYER", kind = "tog", label = "Nhảy Cao (Change JumpPower)", val = CFG.ChangeJumpPower, fn = function()
				CFG.ChangeJumpPower = not CFG.ChangeJumpPower; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "tog", label = "Infinite Jump (Nhảy Vô Hạn)", val = CFG.InfiniteJump, fn = function()
				CFG.InfiniteJump = not CFG.InfiniteJump; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "tog", label = "No Fog & Full Bright", val = CFG.NoFogFullBright, fn = function()
				CFG.NoFogFullBright = not CFG.NoFogFullBright
				applyEnvironmentLighting()
				saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "input", title = "Nhập Lực Nhảy", ph = "50 - 250", val = CFG.JumpPowerVal, fn = function(v)
				local n = tonumber(v)
				if n then CFG.JumpPowerVal = math.clamp(n, 20, 250) end
			end },
			{ tab = "LOCAL_PLAYER", kind = "tog", label = "Walk On Water", val = CFG.WalkOnWater, fn = function()
				CFG.WalkOnWater = not CFG.WalkOnWater; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "btn", label = "Stop Tween / StopFly", btn = "Click", fn = function()
				stopFlyMechanism()
				restoreMobHitboxes()
			end },
			{ tab = "LOCAL_PLAYER", kind = "sel", label = "Select Team:", val = CFG.SelectedTeam, fn = function()
				local i = table.find(TEAM_CHOICES, CFG.SelectedTeam) or 1
				CFG.SelectedTeam = TEAM_CHOICES[(i % #TEAM_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL_PLAYER", kind = "btn", label = "Join Selected Team", btn = "Join", fn = function()
				pcall(function() commF("SetTeam", CFG.SelectedTeam) end)
			end },

			{ tab = "SETTING", kind = "sec", title = "UI & Performance" },
			{ tab = "SETTING", kind = "sel", label = "UI Theme:", val = CFG.ThemeName, fn = function()
				local idx = 1
				for i, th in ipairs(THEMES) do if th.name == CFG.ThemeName then idx = i break end end
				CFG.ThemeName = THEMES[(idx % #THEMES) + 1].name
				saveConfig(); applyTheme(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "White Screen", val = CFG.WhiteScreen, fn = function()
				CFG.WhiteScreen = not CFG.WhiteScreen; if CFG.WhiteScreen then CFG.BlackScreen = false end
				saveConfig(); applyTheme(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Black Screen", val = CFG.BlackScreen, fn = function()
				CFG.BlackScreen = not CFG.BlackScreen; if CFG.BlackScreen then CFG.WhiteScreen = false end
				saveConfig(); applyTheme(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Boost Fps", val = CFG.BoostFps, fn = function()
				CFG.BoostFps = not CFG.BoostFps; if CFG.BoostFps then applyAntiLag() end; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Anti AFK", val = CFG.AntiAFK, fn = function()
				CFG.AntiAFK = not CFG.AntiAFK; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Auto Rejoin Disconnect", val = CFG.AutoRejoinDisconnect, fn = function()
				CFG.AutoRejoinDisconnect = not CFG.AutoRejoinDisconnect; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Copy Config", btn = "Click", fn = function()
				local enc = safeEncode(CFG)
				if enc and type(setclipboard) == "function" then pcall(setclipboard, enc) end
			end },
		}
	end

	local function fitScreen()
		local cam = workspace and workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = math.clamp(vp.X - 44, 360, 580)
		local h = math.clamp(vp.Y - 72, 230, 330)
		mainFrame.Size = UDim2.fromOffset(w, h)
		leftSide.Size = UDim2.new(0, math.clamp(math.floor(w * 0.32), 140, 180), 1, -38)
		rightSide.Position = UDim2.fromOffset(leftSide.Size.X.Offset + 14, 30)
		rightSide.Size = UDim2.new(1, -(leftSide.Size.X.Offset + 22), 1, -38)
	end

	renderPage = function(preserveScroll)
		if isUnloaded then return end
		pcall(function()
			fitScreen()
			local th = getTheme()
			local prevY = preserveScroll and contentScroll.CanvasPosition.Y or 0
			local q = string.lower(string.gsub(searchBox.Text or "", "^%s*(.-)%s*$", "%1"))
			local searching = #q > 0

			for id, tb in pairs(tabButtons) do
				local act = (id == activeTab) and not searching
				tb.BackgroundTransparency = act and 0 or 1
				tb.BackgroundColor3 = PAL.RowAlt
				tb.TextColor3 = act and th.accent or PAL.Text
			end

			local curObj
			for _, t in ipairs(TABS) do if t.id == activeTab then curObj = t break end end
			rightTitle.Text = searching and ("Search: " .. q) or (curObj and curObj.title or activeTab)

			clearContent()
			local idx = 1
			for _, item in ipairs(buildItems()) do
				local okMatch = searching
					and (string.find(string.lower(item.label or item.title or item.text or ""), q, 1, true) ~= nil)
					or (item.tab == activeTab)
				if okMatch then
					if item.kind == "sec" then addSection(item.title, idx); idx = idx + 1
					elseif item.kind == "info" then addInfo(item.text, idx); idx = idx + 1
					elseif item.kind == "tog" then addToggle(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "sel" then addSelector(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "btn" then addBtn(item.label, item.btn, idx, item.fn); idx = idx + 1
					elseif item.kind == "input" then addInput(item.title, item.ph, item.val, idx, item.fn); idx = idx + 1
					end
				end
			end

			local totalH = 12
			for _, ch in ipairs(contentScroll:GetChildren()) do
				if ch:IsA("GuiObject") then totalH = totalH + ch.Size.Y.Offset + 5 end
			end
			contentScroll.CanvasSize = UDim2.fromOffset(0, totalH)
			if preserveScroll then
				local maxY = math.max(0, totalH - contentScroll.AbsoluteWindowSize.Y)
				contentScroll.CanvasPosition = Vector2.new(0, math.clamp(prevY, 0, maxY))
			else
				contentScroll.CanvasPosition = Vector2.zero
			end
		end)
	end

	for i, t in ipairs(TABS) do
		local b = Instance.new("TextButton")
		b.LayoutOrder = i
		b.Size = UDim2.new(1, 0, 0, 27)
		b.BackgroundTransparency = 1
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = PAL.Text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Text = t.title
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 54
		b.Parent = tabScroll
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		Instance.new("UIPadding", b).PaddingLeft = UDim.new(0, 10)
		onConn(b.MouseButton1Click:Connect(function()
			activeTab = t.id
			if searchBox.Text ~= "" then searchBox.Text = "" end
			renderPage(false)
		end))
		tabButtons[t.id] = b
	end
	tabScroll.CanvasSize = UDim2.fromOffset(0, (#TABS * 29) + 8)

	onConn(screenOverlay.MouseButton1Click:Connect(function()
		CFG.WhiteScreen = false
		CFG.BlackScreen = false
		saveConfig(); applyTheme(); renderPage(true)
	end))
	onConn(menuBtn.MouseButton1Click:Connect(function()
		mainFrame.Visible = not mainFrame.Visible
		if mainFrame.Visible then renderPage(true) end
	end))
	onConn(hideBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end))
	onConn(searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderPage(false) end))

	local mDragging, mStart, mPosStart = false, Vector2.zero, UDim2.new()
	onConn(dragHandle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			mDragging = true
			mStart = Vector2.new(inp.Position.X, inp.Position.Y)
			mPosStart = mainFrame.Position
		end
	end))
	if UserInputService then
		onConn(UserInputService.InputChanged:Connect(function(inp)
			if mDragging and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - mStart
				mainFrame.AnchorPoint = Vector2.new(0, 0)
				local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
				local ax = (mPosStart.X.Scale * vp.X) + mPosStart.X.Offset + d.X
				local ay = (mPosStart.Y.Scale * vp.Y) + mPosStart.Y.Offset + d.Y
				mainFrame.Position = UDim2.fromOffset(math.clamp(ax, 8, math.max(8, vp.X - mainFrame.AbsoluteSize.X - 8)), math.clamp(ay, 8, math.max(8, vp.Y - mainFrame.AbsoluteSize.Y - 8)))
			end
		end))
		onConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				mDragging = false
			end
		end))
	end

	if VirtualUser then
		onConn(player.Idled:Connect(function()
			if not isUnloaded and CFG.AntiAFK then
				pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
			end
		end))
	end

	local loadBlur = nil
	local function playLoadingTransition()
		local th = getTheme()
		if Lighting then
			pcall(function()
				loadBlur = Instance.new("BlurEffect")
				loadBlur.Name = "AriV62LoadBlur"
				loadBlur.Size = 14
				loadBlur.Parent = Lighting
			end)
		end

		local loadFrame = Instance.new("Frame")
		loadFrame.Name = "LoadingOverlay"
		loadFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		loadFrame.Position = UDim2.fromScale(0.5, 0.5)
		loadFrame.Size = UDim2.fromOffset(290, 110)
		loadFrame.BackgroundColor3 = PAL.Bg
		loadFrame.BorderSizePixel = 0
		loadFrame.ZIndex = 120
		loadFrame.Parent = gui
		Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 10)
		local lStroke = Instance.new("UIStroke", loadFrame)
		lStroke.Color = th.accent
		lStroke.Thickness = 1.6

		local lTitle = Instance.new("TextLabel")
		lTitle.Position = UDim2.fromOffset(14, 12)
		lTitle.Size = UDim2.new(1, -28, 0, 20)
		lTitle.BackgroundTransparency = 1
		lTitle.TextXAlignment = Enum.TextXAlignment.Left
		lTitle.TextColor3 = th.accent
		lTitle.Font = Enum.Font.GothamBold
		lTitle.TextSize = 13
		lTitle.Text = "ARI BANANA HUB V6.2"
		lTitle.ZIndex = 121
		lTitle.Parent = loadFrame

		local lStatus = Instance.new("TextLabel")
		lStatus.Position = UDim2.fromOffset(14, 34)
		lStatus.Size = UDim2.new(1, -28, 0, 16)
		lStatus.BackgroundTransparency = 1
		lStatus.TextXAlignment = Enum.TextXAlignment.Left
		lStatus.TextColor3 = PAL.Sub
		lStatus.Font = Enum.Font.Gotham
		lStatus.TextSize = 10
		lStatus.Text = "Preloading V6.2 all-in-one modules..."
		lStatus.ZIndex = 121
		lStatus.Parent = loadFrame

		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.fromOffset(14, 62)
		barBg.Size = UDim2.new(1, -28, 0, 12)
		barBg.BackgroundColor3 = PAL.RowAlt
		barBg.BorderSizePixel = 0
		barBg.ClipsDescendants = true
		barBg.ZIndex = 121
		barBg.Parent = loadFrame
		Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.new(0.05, 0, 1, 0)
		barFill.BackgroundColor3 = th.accent
		barFill.BorderSizePixel = 0
		barFill.ZIndex = 122
		barFill.Parent = barBg
		Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

		if ContentProvider then
			pcall(function() ContentProvider:PreloadAsync({ gui }) end)
		end

		if TweenService then
			lStatus.Text = "Syncing farm, mastery, material & hub UI..."
			local tw1 = TweenService:Create(barFill, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 1, 0) })
			tw1:Play()
			tw1.Completed:Wait()
			lStatus.Text = "Ready! Opening Hub..."
			task.wait(0.12)

			local fadeFrame = TweenService:Create(loadFrame, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(230, 82)
			})
			local fadeTitle = TweenService:Create(lTitle, TweenInfo.new(0.28), { TextTransparency = 1 })
			local fadeStatus = TweenService:Create(lStatus, TweenInfo.new(0.28), { TextTransparency = 1 })
			local fadeBarBg = TweenService:Create(barBg, TweenInfo.new(0.28), { BackgroundTransparency = 1 })
			local fadeBarFill = TweenService:Create(barFill, TweenInfo.new(0.28), { BackgroundTransparency = 1 })
			fadeFrame:Play(); fadeTitle:Play(); fadeStatus:Play(); fadeBarBg:Play(); fadeBarFill:Play()
			fadeFrame.Completed:Wait()
		end

		if loadBlur then
			pcall(function() loadBlur:Destroy() end)
			loadBlur = nil
		end
		pcall(function() loadFrame:Destroy() end)

		if not isUnloaded then
			mainFrame.Size = UDim2.fromOffset(420, 220)
			mainFrame.Visible = true
			renderPage(false)
			if TweenService then
				local popIn = TweenService:Create(mainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(560, 320)
				})
				popIn:Play()
				popIn.Completed:Wait()
				renderPage(true)
			end
		end
	end

	task.spawn(function()
		while not isUnloaded do
			pcall(function()
				local nowTick = os.clock()
				local c, h, r = getRig()
				if c and h and r then
					if CFG.AntiAFK and VirtualUser then
						pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
					end

					if CFG.NoFogFullBright then
						applyEnvironmentLighting()
					end

					if CFG.AutoSecretQuest then
						runSecretQuestAutomation(c, h, r, nowTick)
					end

					if CFG.HopFindAuraColor and (nowTick - lastAuraCheckClock) >= 5.0 then
						lastAuraCheckClock = nowTick
						checkAndBuyAuraColors(true)
					end

					if CFG.AutoBuso and not c:FindFirstChild("HasBuso") then
						pcall(function() commF("Buso") end)
					end
					if CFG.AutoKen then
						pcall(function() commF("Ken") end)
					end
					if CFG.AutoV3 and (nowTick - lastV3Clock) >= 6.0 then
						lastV3Clock = nowTick
						sendKeyTap(Enum.KeyCode.T, 0.04)
					end
					if CFG.AutoV4 and (nowTick - lastV4Clock) >= 6.0 then
						lastV4Clock = nowTick
						sendKeyTap(Enum.KeyCode.Y, 0.04)
					end

					local farmingNow = CFG.StartFarm or CFG.FarmBones or CFG.KillMob or CFG.KillBoss or CFG.KillAllBoss or CFG.AutoEliteHunter or CFG.AutoFactory or CFG.FarmMastery or CFG.FarmMaterial or CFG.AttackRipIndra or CFG.AttackSoulReaper or CFG.AttackDoughKing or CFG.AutoRaid or CFG.AutoKillDungeon
					if farmingNow and CFG.AutoQuest then
						tryAutoQuest(r, nowTick)
					end

					if FRAMEWORK_CONFIG.AutoSpin.Enabled and (nowTick - lastFrameworkSpinClock) >= math.max(0.25, tonumber(FRAMEWORK_CONFIG.AutoSpin.WaitTime) or 0.5) then
						lastFrameworkSpinClock = nowTick
						local bfTool = c:FindFirstChild("Blox Fruit")
						local curLv = (bfTool and tonumber(bfTool:GetAttribute("CurrentLevel"))) or 0
						if curLv < (tonumber(FRAMEWORK_CONFIG.AutoSpin.MaxSpins) or 9999) then
							FireRemote("Spin", FRAMEWORK_CONFIG.AutoSpin.TargetFruit)
						end
					end

					if CFG.AutoRaid and (nowTick - lastRaidClock) >= 4.0 then
						lastRaidClock = nowTick
						pcall(function() commF("Raids", "Select", CFG.SelectRaid); commF("Raids", "Start") end)
					end
					if CFG.AutoAwakeFruit and (nowTick - lastAwakeClock) >= 4.0 then
						lastAwakeClock = nowTick
						pcall(function() commF("Awakening", "Check"); commF("Awakening", "Buy") end)
					end

					if (nowTick - lastQuestChainClock) >= 5.0 then
						lastQuestChainClock = nowTick
						if CFG.AutoUpgradeRaceV2 then
							pcall(function() commF("Alchemist", "1"); commF("Alchemist", "2"); commF("Alchemist", "3") end)
						end
						if CFG.AutoUpgradeRaceV3 then
							pcall(function() commF("Wenlocktoad", "1"); commF("Wenlocktoad", "2"); commF("Wenlocktoad", "3") end)
						end
						if CFG.AutoBuyGear then
							pcall(function() commF("RaceV4", "BuyGear"); commF("RaceV4", "UpgradeGear") end)
						end
						if CFG.AutoUpgradeSwordInv then
							pcall(function() commF("UpgradeWeapon", "Sword") end)
						end
						if CFG.AutoUpgradeGunInv then
							pcall(function() commF("UpgradeWeapon", "Gun") end)
						end
					end

					if CFG.PlayerSpyInspect and (nowTick - lastSpyPrintClock) >= 5.0 then
						lastSpyPrintClock = nowTick
						print("[ARI V6.2 Spy] " .. getSpySummary())
					end

					if not CFG.HopFindAuraColor and (nowTick - lastAuraCheckClock) >= 8.0 then
						lastAuraCheckClock = nowTick
						if findAuraDealerNpc() then
							pcall(function() commF("ColorsDealer", "1"); commF("ColorsDealer", "2") end)
						end
					end

					if CFG.RandomDevilFruit and not isRollingFruit and (nowTick - lastFruitRollClock) >= 3.0 then
						lastFruitRollClock = nowTick
						task.spawn(function() rollRandomDevilFruitAnywhere(false) end)
					end
					if CFG.AutoStoreFruit then
						local bp = player:FindFirstChildOfClass("Backpack")
						for _, bag in ipairs({ bp, c }) do
							if bag then
								for _, t in ipairs(bag:GetChildren()) do
									if tryStoreFruitTool(t) and CFG.WebhookStoreFruit then
										sendWebhook("Stored Fruit", "Stored **" .. t.Name .. "** (" .. player.Name .. ")")
									end
								end
							end
						end
					end

					if CFG.WebhookUrl ~= "" then
						if CFG.WebhookPrehistoric and hasIsland("Prehistoric") and not sentEventHooks["Prehistoric"] then
							sentEventHooks["Prehistoric"] = true
							sendWebhook("Prehistoric Island Spawned", "Player: " .. player.Name)
						end
						if CFG.WebhookMirage and hasIsland("Mirage") and not sentEventHooks["Mirage"] then
							sentEventHooks["Mirage"] = true
							sendWebhook("Mirage Island Spawned", "Player: " .. player.Name)
						end
						if CFG.WebhookLeviathan and hasIsland("Leviathan") and not sentEventHooks["Leviathan"] then
							sentEventHooks["Leviathan"] = true
							sendWebhook("Leviathan Spawned", "Player: " .. player.Name)
						end
					end

					scanEsp(r.Position)
					updateEspDist(r.Position)
				end
			end)
			task.wait(1.0)
		end
	end)

	if RunService then
		onConn(RunService.Heartbeat:Connect(function(dt)
			if isUnloaded then return end
			pcall(function()
				local now = os.clock()
				local c, h, r = getRig()
				if not (c and h and r) then
					clearHover(nil)
					isNoClipActive = false
					return
				end

				applyMovementStats(h)
				updateEspDist(r.Position)

				if not FRAMEWORK_CONFIG.EnableFly then
					return
				end

				if CFG.AutoDodgeLowHp and h.MaxHealth > 0 and ((h.Health / h.MaxHealth) * 100) <= (tonumber(CFG.DodgeHpThreshold) or 30) then
					pcall(function() commF("Ken") end)
					flyOrHoverTo(c, h, r, r.Position + Vector3.new(0, 26, 0), nil, dt)
					return
				end

				if runStepStateMachine(c, h, r, dt) then
					return
				end

				if (CFG.AutoRepairShip or CFG.ChangeBoatSpeed or CFG.AutoSailSpawnEvent) and h.SeatPart then
					local seat = h.SeatPart
					local boatModel = seat:FindFirstAncestorOfClass("Model")
					if boatModel then
						if CFG.AutoRepairShip then
							pcall(function() commF("RepairBoat", boatModel); commF("RepairBoat") end)
						end
						local prim = boatModel.PrimaryPart or seat
						if CFG.AutoSailSpawnEvent and prim then
							local ang = now * 0.45
							local sailDir = Vector3.new(math.cos(ang), 0, math.sin(ang)).Unit
							prim.AssemblyLinearVelocity = sailDir * math.max(tonumber(CFG.BoatSpeedVal) or 300, 220)
						elseif CFG.ChangeBoatSpeed and prim and seat.Throttle ~= 0 then
							local spd = tonumber(CFG.BoatSpeedVal) or 300
							local dir = seat.CFrame.LookVector * seat.Throttle
							prim.AssemblyLinearVelocity = Vector3.new(dir.X * spd, prim.AssemblyLinearVelocity.Y, dir.Z * spd)
						end
					end
				end

				local farmingNow = CFG.StartFarm or CFG.FarmBones or CFG.KillMob or CFG.KillBoss or CFG.KillAllBoss or CFG.AutoEliteHunter or CFG.AutoFactory or CFG.FarmMastery or CFG.FarmMaterial or CFG.AttackRipIndra or CFG.AttackSoulReaper or CFG.AttackDoughKing or CFG.AutoRaid or CFG.AutoKillDungeon or FRAMEWORK_CONFIG.AutoFarm.Enabled
				local seaAttackNow = CFG.AutoSeaAttack and not farmingNow

				if farmingNow then
					local nearFruitHdl, nearFruitObj = findNearestFruitHandle(r.Position, tonumber(FRAMEWORK_CONFIG.AttackRange) or 20)
					if nearFruitHdl and nearFruitHdl.Parent then
						flyOrHoverTo(c, h, r, nearFruitHdl.Position + Vector3.new(0, 1.5, 0), nearFruitHdl.Position, dt)
						interactWithItem(nearFruitHdl, nearFruitObj, r)
						return
					end

					local target = findFarmTarget(CFG.DistanceFarmAura)
					local wantedCategory = nil
					if target and CFG.FarmMastery and (CFG.SelectWeapon == "Gun" or CFG.SelectWeapon == "Fruit" or CFG.SelectWeapon == "Sword") then
						local th = target:FindFirstChildOfClass("Humanoid")
						local hpPct = (th and th.MaxHealth > 0) and ((th.Health / th.MaxHealth) * 100) or 100
						local threshold = tonumber(CFG.HealthMasteryPct) or 40
						if hpPct <= threshold then
							wantedCategory = CFG.SelectWeapon
						else
							wantedCategory = "Melee"
						end
					end
					equipWeapon(c, h, wantedCategory)

					if target then
						local tr = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChildWhichIsA("BasePart")
						if tr then
							expandMobHitbox(target, tr)
							local clusterCenter = tr.Position
							local hoverH = math.max(11, tonumber(FRAMEWORK_CONFIG.HoverHeight) or 15)
							local off = Vector3.new(0, hoverH, 0)
							if CFG.SelectMethodFarm == "Behind" then
								off = -tr.CFrame.LookVector * 5 + Vector3.new(0, 2, 0)
							elseif CFG.SelectMethodFarm == "Below" then
								off = Vector3.new(0, -6, 0)
							end
							flyOrHoverTo(c, h, r, clusterCenter + off, clusterCenter, dt)
							bringMobs(clusterCenter, target, now)
							local distToMob = (clusterCenter - r.Position).Magnitude
							if distToMob <= math.max(tonumber(FRAMEWORK_CONFIG.AttackRange) or 20, 60) then
								autoAttackTool(c, r, now)
								rotateSkill(now)
							end
						end
					else
						local spPos = findEnemySpawnFallback(r.Position)
						if not spPos and FRAMEWORK_CONFIG.AutoFarm.AutoTeleport and typeof(FRAMEWORK_CONFIG.AutoFarm.FarmLocation) == "Vector3" and FRAMEWORK_CONFIG.AutoFarm.FarmLocation.Magnitude > 5 then
							spPos = FRAMEWORK_CONFIG.AutoFarm.FarmLocation
						end
						if spPos and (spPos - r.Position).Magnitude > 6 then
							flyOrHoverTo(c, h, r, spPos + Vector3.new(0, tonumber(FRAMEWORK_CONFIG.HoverHeight) or 16, 0), spPos, dt)
						else
							applyNoClip(c, true)
							setUprightHover(h, r, nil, true)
						end
					end
				elseif seaAttackNow then
					local sb = workspace:FindFirstChild("SeaBeasts")
					if sb then
						for _, m in ipairs(sb:GetChildren()) do
							local p = m:FindFirstChildWhichIsA("BasePart")
							if p and (p.Position - r.Position).Magnitude <= 1500 then
								equipWeapon(c, h)
								flyOrHoverTo(c, h, r, p.Position + Vector3.new(0, 16, 0), p.Position, dt)
								autoAttackTool(c, r, now)
								rotateSkill(now)
								break
							end
						end
					end
				elseif (CFG.AutoGetItems or CFG.AutoCollectBone or CFG.AutoCollectEgg or CFG.AutoCollectBerry) then
					local itemPart, itemModel = getCollectibleTarget(r.Position, now)
					if itemPart and itemPart.Parent then
						flyOrHoverTo(c, h, r, itemPart.CFrame.Position + Vector3.new(0, 1.5, 0), itemPart.Position, dt)
						interactWithItem(itemPart, itemModel, r)
					else
						cachedCollectPart, cachedCollectModel = nil, nil
					end
				elseif CFG.TeleportPlayer and CFG.SelectedPlayerPVP ~= "Nearest" and Players then
					local tp = Players:FindFirstChild(CFG.SelectedPlayerPVP)
					local tr = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
					if tr then
						flyOrHoverTo(c, h, r, tr.CFrame.Position + Vector3.new(0, 4.5, 0), tr.Position, dt)
						if CFG.AimbotPlayer and workspace.CurrentCamera then
							workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, tr.Position)
						end
					end
				elseif CFG.AimbotPlayer and Players and workspace.CurrentCamera then
					local nearP, nearTr, nearD = nil, nil, 650
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= player and isAlive(p.Character) then
							local pr = p.Character:FindFirstChild("HumanoidRootPart")
							if pr then
								local d = (pr.Position - r.Position).Magnitude
								if d < nearD then nearD, nearP, nearTr = d, p, pr end
							end
						end
					end
					if nearTr then
						workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, nearTr.Position)
					end
				elseif CFG.TeleportToFruit then
					local hdl, fruitObj = findNearestFruitHandle(r.Position, 25000)
					if hdl and hdl.Parent then
						flyOrHoverTo(c, h, r, hdl.CFrame.Position + Vector3.new(0, 1.5, 0), hdl.Position, dt)
						interactWithItem(hdl, fruitObj, r)
					end
				elseif CFG.AutoCollectChests then
					local chestPart, chestObj = findNearestChestPart(r.Position)
					if chestPart and chestPart.Parent then
						flyOrHoverTo(c, h, r, chestPart.CFrame.Position + Vector3.new(0, 1.5, 0), chestPart.Position, dt)
						interactWithItem(chestPart, chestObj, r)
					end
				elseif not CFG.AutoSecretQuest and not CFG.HopFindAuraColor then
					applyNoClip(c, false)
					if isHoverActive then clearHover(h) end
				end

				if CFG.WalkOnWater and (now - lastWaterClock) >= 0.08 then
					lastWaterClock = now
					local minB = Vector3.new(math.floor((r.Position.X - 2)/4)*4, math.floor((r.Position.Y - 12)/4)*4, math.floor((r.Position.Z - 2)/4)*4)
					local maxB = Vector3.new(math.floor((r.Position.X + 2)/4)*4, math.floor((r.Position.Y + 1)/4)*4, math.floor((r.Position.Z + 2)/4)*4)
					local reg = Region3.new(minB, maxB):ExpandToGrid(4)
					local mats = workspace.Terrain:ReadVoxels(reg, 4)
					local topY
					for x = 1, mats.Size.X do for y = 1, mats.Size.Y do for z = 1, mats.Size.Z do
						if mats[x][y][z] == Enum.Material.Water then
							local vy = reg.CFrame.Position.Y - (reg.Size.Y * 0.5) + (y * 4)
							if not topY or vy > topY then topY = vy end
						end
					end end end
					if topY and r.Position.Y >= (topY - 5) then
						if not waterPart or not waterPart.Parent then
							waterPart = Instance.new("Part")
							waterPart.Anchored, waterPart.CanCollide, waterPart.Transparency = true, true, 1
							waterPart.Size = Vector3.new(20, 1, 20)
							waterPart.Parent = workspace
						end
						waterPart.CFrame = CFrame.new(r.Position.X, topY - 0.5, r.Position.Z)
					elseif waterPart then
						waterPart:Destroy(); waterPart = nil
					end
				elseif not CFG.WalkOnWater and waterPart then
					waterPart:Destroy(); waterPart = nil
				end
			end)
		end))
	end

	_G.AriBananaHubV62Cleanup = function()
		if isUnloaded then return end
		isUnloaded = true
		FRAMEWORK_CONFIG.EnableFly = false
		CFG.NoFogFullBright = false
		applyEnvironmentLighting()
		if loadBlur then pcall(function() loadBlur:Destroy() end) end
		saveConfig()
		local c = player and player.Character
		applyNoClip(c, false)
		clearHover(nil)
		restoreMobHitboxes()
		for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
		table.clear(conns)
		clearEsp()
		if waterPart then pcall(function() waterPart:Destroy() end) end
		if screenModeGui then pcall(function() screenModeGui:Destroy() end) end
		if gui then pcall(function() gui:Destroy() end) end
	end

	_G.AriBananaHubV61Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriBananaHubV60Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriBananaHubV59Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriBananaHubV58Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV57Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV56Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV55Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV54Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV53Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV52Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV51Cleanup = _G.AriBananaHubV62Cleanup
	_G.AriAnimeHubV3Cleanup = _G.AriBananaHubV62Cleanup

	applyTheme()
	applyEnvironmentLighting()
	local _, _, initRoot = getRig()
	if initRoot then
		scanEsp(initRoot.Position)
		updateEspDist(initRoot.Position)
	end
	mainFrame.Visible = true
	renderPage(false)
	task.spawn(playLoadingTransition)
	print("[ARI Banana Hub V6.2 - Fixed & Ready]")
end)()
