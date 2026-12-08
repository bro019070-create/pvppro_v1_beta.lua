-- ARI Anime Hub V4.7 (Delta Checked + Hop Priority) | Fixed Black Frame + ZIndex + Reload UI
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

	for _, k in ipairs({ "AriAnimeHubV3Cleanup", "AriBananaStyleV2Cleanup", "AriHubV15BetaCleanup", "AriHubV14BetaCleanup" }) do
		if type(_G[k]) == "function" then pcall(_G[k]) end
	end

	local isUnloaded = false
	local startClock = os.clock()
	local conns = {}
	local function onConn(c)
		if c then table.insert(conns, c) end
		return c
	end

	local CONFIG_FILE = "AriAnimeHub_V4_Config_" .. tostring(player.UserId) .. ".json"

	local THEMES = {
		{ name = "Crimson", accent = Color3.fromRGB(255, 34, 62), accentDark = Color3.fromRGB(145, 14, 28), inkOnAccent = Color3.fromRGB(255, 250, 252) },
		{ name = "Gold", accent = Color3.fromRGB(245, 196, 88), accentDark = Color3.fromRGB(178, 130, 42), inkOnAccent = Color3.fromRGB(22, 16, 6) },
		{ name = "Violet", accent = Color3.fromRGB(176, 118, 255), accentDark = Color3.fromRGB(106, 58, 185), inkOnAccent = Color3.fromRGB(250, 248, 255) },
		{ name = "Cyan", accent = Color3.fromRGB(82, 224, 245), accentDark = Color3.fromRGB(32, 138, 165), inkOnAccent = Color3.fromRGB(10, 24, 30) },
		{ name = "Sakura", accent = Color3.fromRGB(255, 145, 198), accentDark = Color3.fromRGB(182, 74, 132), inkOnAccent = Color3.fromRGB(34, 12, 24) },
		{ name = "Emerald", accent = Color3.fromRGB(78, 232, 152), accentDark = Color3.fromRGB(28, 138, 86), inkOnAccent = Color3.fromRGB(10, 26, 18) },
		{ name = "Amber Flame", accent = Color3.fromRGB(255, 132, 62), accentDark = Color3.fromRGB(175, 72, 22), inkOnAccent = Color3.fromRGB(28, 12, 4) },
	}

	local FIGHTING_STYLES = {
		"Black Leg", "Electro", "Fishman Karate", "Dragon Claw", "Superhuman",
		"Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon", "Godhuman", "Sanguine Art",
	}

	local HAKI_COLORS = { "Pure Red", "Snow White", "Winter Sky", "Warmth", "Bright Yellow", "Green" }
	local FARM_TARGET_MODES = { "Mob + Boss", "Mob Only", "Boss Only" }
	local METHOD_FARM_LIST = { "Above", "Behind", "Below" }
	local SELECT_WEAPON_LIST = { "Melee", "Sword", "Fruit", "Gun" }
	local SKILL_PRESETS = { "Z, X, C, V, F", "Z, X, C, V", "Z, X, C", "Z, X" }
	local ITEM_PRIORITY_MODES = { "All Drops & Mats", "Rare Keys & Drops Only", "Materials Only" }
	local ZONE_LIST = { "Zone 1 - 6", "Danger Level 1", "Danger Level 2", "Danger Level 3", "Danger Level 4", "Danger Level 5", "Danger Level 6" }
	local AIM_LOCK_MODES = { "Camera Lock", "Cursor Lock", "Both" }
	local SKILL_AIM_STYLES = { "Auto Weapon", "High Arc", "Ground Lead" }
	local RARITY_LIST = { "Mythical & Legendary", "Mythical Only", "All Fruits" }
	local ESP_COLOR_MODES = { "Theme Sync", "Classic Role" }
	local HOP_MODE_LIST = { "Low Player", "Mid / Active", "Random Server" }
	local HOP_MIN_CHOICES = { 0, 1, 2, 4, 6, 8 }
	local HOP_MAX_CHOICES = { 3, 5, 7, 9, 11, 12 }
	local NO_FRUIT_DELAY_CHOICES = { 8, 12, 20, 30 }
	local FULL_MOON_DELAY_CHOICES = { 8, 10, 15, 25 }
	local FULL_MOON_TP_TARGETS = { "Temple of Time", "Mirage Island" }

	local DEFAULT_CFG = {
		ThemeName = "Crimson",
		ShowFloatingStopTween = false,
		WalkSpeedVal = 16,
		JumpPowerVal = 50,
		ApplyMoveStats = false,

		SelectWeapon = "Melee",
		UseSkillsPlusM1 = true,
		AutoUseAllSkills = true,
		AutoMasteryFarm = true,
		AutoKenHaki = false,
		AutoClick = false,
		AutoBuso = true,
		SkillMelee = "Z, X, C, V, F",
		SkillSword = "Z, X, C, V, F",
		SkillGun = "Z, X, C, V, F",
		SkillFruit = "Z, X, C, V, F",

		FarmTargetMode = "Mob + Boss",
		SelectMethodFarm = "Above",
		DistanceFarmAura = 650,
		BringMobRadius = 220,
		FastFarmMode = true,
		HopFindKatakuri = false,
		AutoFarmMobBoss = false,
		AutoQuest = true,
		BringMob = true,
		AFKEndurance = false,
		AntiStuckReset = true,

		HopMode = "Low Player",
		HopMinPlayers = 0,
		HopMaxPlayers = 6,
		AutoHopFullMoon = false,
		FullMoonHopDelay = 10,
		AutoTPFullMoon = false,
		FullMoonTPTarget = "Temple of Time",
		AutoLockMoonCam = false,
		AutoRaceV3OnMirageMoon = false,
		AutoHopNoFruit = false,
		NoFruitHopDelay = 12,
		SkipVisitedServers = true,
		QueueScriptOnHop = true,

		SelectedHakiColor = "Pure Red",
		AutoGetHakiColor = false,
		AutoEquipHakiColor = false,

		AutoGetItems = false,
		ItemFilterMode = "All Drops & Mats",
		AutoCollectChests = false,
		AutoNewWorld = false,
		AutoThirdWorld = false,
		TeleportToFruit = false,
		RandomDevilFruit = false,
		AutoStoreFruit = false,
		AutoCloseGachaUI = false,
		SniperFruitName = "Dough-Dough",
		AutoRaid = false,

		SelectedFightingStyle = "Godhuman",
		AutoLearnFightingStyle = false,

		AutoSeaAttack = false,
		SelectZone = "Zone 1 - 6",
		SelectBoat = "Beast Hunter",
		AutoFullRaceV1ToV4 = false,
		AutoRaceV2 = false,
		AutoRaceV3 = false,
		AutoAwakenV4Full = false,
		AutoUpgradeRaceDraco = false,
		AutoTrialDraco = false,
		AutoBuyGearDraco = false,
		AutoGetUpgradeItems = false,

		ESPColorMode = "Theme Sync",
		ESPHighlight = true,
		ESPIsland = true,
		ESPFruit = true,
		ESPPlayer = true,

		SelectedPlayerPVP = "Nearest",
		KeepTargetAim = false,
		AimLockMode = "Camera Lock",
		SkillAim = false,
		SkillAimStyle = "Auto Weapon",

		WebhookUrl = "",
		DiscordPingId = "",
		PingEveryoneOrId = false,
		NotiProfile = false,
		SelectRarityFruit = "Mythical & Legendary",
		WebhookStoreFruit = false,

		WhiteScreen = false,
		BlackScreen = false,
		RemoveNotifications = false,
		AutoRejoinDisconnect = true,
		AutoSaveConfig = true,
		AutoLoadConfig = true,
		BoostFps = true,
		AntiAFK = true,
		WalkOnWater = true,
	}

	local CFG = {}
	for k, v in pairs(DEFAULT_CFG) do CFG[k] = v end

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

	local function saveConfig(force)
		if not force and not CFG.AutoSaveConfig then return end
		local encoded = safeEncode(CFG)
		if not encoded then return end
		pcall(function()
			_G[CONFIG_FILE] = encoded
			if type(writefile) == "function" then
				writefile(CONFIG_FILE, encoded)
			end
		end)
	end

	local function loadConfig(force)
		if not force and not CFG.AutoLoadConfig then return false end
		local ok, loaded = pcall(function()
			local raw = nil
			if type(isfile) == "function" and type(readfile) == "function" then
				local okIs, exists = pcall(isfile, CONFIG_FILE)
				if okIs and exists then
					local okRd, content = pcall(readfile, CONFIG_FILE)
					if okRd and type(content) == "string" then
						raw = content
					end
				end
			end
			if not raw and type(_G[CONFIG_FILE]) == "string" then
				raw = _G[CONFIG_FILE]
			end
			local decoded = safeDecode(raw)
			if decoded then
				for k, v in pairs(decoded) do
					if CFG[k] ~= nil then
						CFG[k] = v
					end
				end
				return true
			end
			return false
		end)
		return ok and loaded == true
	end

	local function resetConfig()
		for k, v in pairs(DEFAULT_CFG) do
			CFG[k] = v
		end
		saveConfig(true)
	end

	loadConfig(true)

	local function getTheme()
		for _, th in ipairs(THEMES) do
			if th.name == CFG.ThemeName then return th end
		end
		return THEMES[1]
	end

	local function getEspColorForKind(kind)
		local th = getTheme()
		if CFG.ESPColorMode == "Theme Sync" then
			if kind == "island" then return th.accent:Lerp(Color3.fromRGB(165, 235, 255), 0.35)
			elseif kind == "fruit" then return th.accent:Lerp(Color3.fromRGB(255, 225, 130), 0.25) end
			return th.accent
		end
		if kind == "player" then return Color3.fromRGB(255, 75, 105)
		elseif kind == "island" then return Color3.fromRGB(125, 230, 255)
		elseif kind == "fruit" then return Color3.fromRGB(245, 195, 95) end
		return th.accent
	end

	local playerCandidates = { "Nearest" }
	local function refreshPlayerList()
		playerCandidates = { "Nearest" }
		if not Players then return end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then table.insert(playerCandidates, p.Name) end
		end
		if not table.find(playerCandidates, CFG.SelectedPlayerPVP) then
			CFG.SelectedPlayerPVP = "Nearest"
		end
	end
	refreshPlayerList()

	local lastFarmAttackClock = 0
	local lastClickClock = 0
	local lastSkillClock = 0
	local skillCycleIndex = 1
	local lastFruitClock = 0
	local lastWaterClock = 0
	local lastEspScanClock = 0
	local lastEspDistClock = 0
	local lastWebhookClock = 0
	local lastQuestClock = 0
	local lastBringClock = 0
	local lastCollectClock = 0
	local lastItemGetClock = 0
	local lastHakiColorClock = 0
	local lastStyleLearnClock = 0
	local lastRaceUpClock = 0
	local lastAwakenV4Clock = 0
	local lastMirageRaceV3Clock = 0
	local lastBusoClock = 0
	local lastKenClock = 0
	local lastRejoinClock = 0
	local lastHopAttemptClock = 0
	local lastKatakuriHopClock = 0
	local lastFullMoonHopClock = 0
	local lastFullMoonTpClock = 0
	local lastNoFruitCheckClock = 0
	local serverEnterClock = os.clock()
	local lastChestClock = 0
	local lastRaidClock = 0
	local lastAntiAfkPulse = 0
	local lastSkillAimBoostClock = 0
	local lastAnchorPos = nil
	local lastMoveClock = os.clock()
	local waterPart = nil
	local espStore = {}

	local visitedServers = {}
	if game.JobId and #game.JobId > 0 then
		visitedServers[game.JobId] = true
	end

	local function getRig()
		if isUnloaded or not player then return nil, nil, nil end
		local c = player.Character
		if not c then return nil, nil, nil end
		local h = c:FindFirstChildOfClass("Humanoid")
		local r = c:FindFirstChild("HumanoidRootPart")
		if not h or not r or h.Health <= 0 then return nil, nil, nil end
		return c, h, r
	end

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

	local function applyAntiLagVisuals()
		pcall(function()
			if type(settings) == "function" then
				local s = settings()
				if s and s.Rendering then
					s.Rendering.QualityLevel = Enum.QualityLevel.Level01
				end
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

	if CFG.BoostFps then applyAntiLagVisuals() end

	local function isFullMoonActive()
		local detected = false
		pcall(function()
			if Lighting then
				local sky = Lighting:FindFirstChildOfClass("Sky")
				if sky then
					local tex = string.lower(tostring(sky.MoonTextureId or ""))
					if string.find(tex, "full", 1, true) or string.find(tex, "white", 1, true) then
						detected = true
					end
					if tonumber(sky.MoonAngularSize) and sky.MoonAngularSize >= 14 then
						detected = true
					end
				end
				for _, obj in ipairs(Lighting:GetChildren()) do
					local nLow = string.lower(obj.Name)
					if string.find(nLow, "fullmoon", 1, true) or string.find(nLow, "full_moon", 1, true) then
						detected = true
					end
				end
			end
			if not detected then
				local wOrigin = workspace:FindFirstChild("_WorldOrigin")
				if wOrigin then
					for _, obj in ipairs(wOrigin:GetDescendants()) do
						local nLow = string.lower(obj.Name)
						if string.find(nLow, "fullmoon", 1, true) or string.find(nLow, "moon", 1, true) then
							if obj:IsA("BasePart") then
								local maxDim = math.max(obj.Size.X, obj.Size.Y, obj.Size.Z)
								if maxDim >= 18 then
									detected = true
									break
								end
							end
						end
					end
				end
			end
		end)
		return detected
	end

	local function getMoonWorldPosition(rootPos)
		local moonPos = nil
		pcall(function()
			local wOrigin = workspace:FindFirstChild("_WorldOrigin")
			if wOrigin then
				for _, obj in ipairs(wOrigin:GetDescendants()) do
					local nLow = string.lower(obj.Name)
					if (string.find(nLow, "moon", 1, true) or string.find(nLow, "fullmoon", 1, true)) and obj:IsA("BasePart") then
						moonPos = obj.Position
						return
					end
				end
			end
			if Lighting then
				local tod = Lighting.ClockTime or 0
				local angle = ((tod / 24) * math.pi * 2) - (math.pi * 0.5)
				local origin = rootPos or Vector3.new(0, 50, 0)
				moonPos = origin + Vector3.new(math.cos(angle) * 450, math.max(160, math.sin(angle) * 450 + 280), -math.sin(angle) * 320)
			end
		end)
		return moonPos
	end

	local function lockCameraOnMoon(rootPos)
		local cam = workspace and workspace.CurrentCamera
		if not cam then return end
		local moonPos = getMoonWorldPosition(rootPos)
		if not moonPos then return end
		pcall(function()
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, moonPos), 0.75)
		end)
	end

	local function isNearMirageIsland(rootPos)
		if not rootPos then return false end
		local near = false
		pcall(function()
			local wOrigin = workspace:FindFirstChild("_WorldOrigin")
			local loc = wOrigin and wOrigin:FindFirstChild("Locations")
			if loc then
				for _, item in ipairs(loc:GetChildren()) do
					if string.find(string.lower(item.Name), "mirage", 1, true) then
						local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
						if p and (p.Position - rootPos).Magnitude <= 1200 then
							near = true
							return
						end
					end
				end
			end
			local map = workspace:FindFirstChild("Map")
			if map then
				for _, child in ipairs(map:GetChildren()) do
					if string.find(string.lower(child.Name), "mirage", 1, true) then
						local p = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart", true)
						if p and (p.Position - rootPos).Magnitude <= 1200 then
							near = true
							return
						end
					end
				end
			end
		end)
		return near
	end

	local function tapVirtualKey(keyCode)
		if not VirtualInputManager or not keyCode then return end
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
			task.delay(0.06, function()
				pcall(function()
					VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
				end)
			end)
		end)
	end

	local function triggerRaceV3Ability()
		tapVirtualKey(Enum.KeyCode.T)
		pcall(function()
			commF("ActivateAbility")
			commF("RaceV3", "Activate")
		end)
	end

	local function isRaceV4MeterFull(c)
		local isFull = false
		pcall(function()
			if c then
				for _, attrName in ipairs({ "AwakeningProgress", "RaceV4Meter", "V4Meter", "AwakenMeter" }) do
					local av = c:GetAttribute(attrName)
					if type(av) == "number" and av >= 0.99 then
						isFull = true
						return
					end
				end
				for _, obj in ipairs(c:GetDescendants()) do
					if obj:IsA("NumberValue") or obj:IsA("IntValue") then
						local nLow = string.lower(obj.Name)
						if string.find(nLow, "awaken", 1, true) or string.find(nLow, "v4", 1, true) or string.find(nLow, "meter", 1, true) then
							if obj.Value >= 100 or obj.Value >= 0.995 then
								isFull = true
								return
							end
						end
					end
				end
			end

			if playerGui then
				for _, desc in ipairs(playerGui:GetDescendants()) do
					if desc:IsA("GuiObject") then
						local nLow = string.lower(desc.Name)
						local pLow = string.lower(desc.Parent and desc.Parent.Name or "")
						local isV4Bar = string.find(nLow, "awaken", 1, true)
							or string.find(nLow, "v4", 1, true)
							or string.find(pLow, "awaken", 1, true)
							or string.find(pLow, "v4", 1, true)
						if isV4Bar then
							if desc:IsA("Frame") and desc.Size.X.Scale >= 0.985 and desc.Visible then
								isFull = true
								return
							elseif desc:IsA("TextLabel") or desc:IsA("TextButton") then
								local tStr = tostring(desc.Text or "")
								if string.find(tStr, "100%%") or string.lower(tStr) == "ready" or string.lower(tStr) == "full" then
									isFull = true
									return
								end
							end
						end
					end
				end
			end
		end)
		return isFull
	end

	local function triggerRaceV4Awakening()
		tapVirtualKey(Enum.KeyCode.Y)
		pcall(function()
			commF("Awakening", "Awaken")
			commF("RaceV4", "Awaken")
			commF("ActivateAwakening")
		end)
	end

	local function findFullMoonDestinationCFrame(targetChoice)
		local chosen = targetChoice or CFG.FullMoonTPTarget or "Temple of Time"
		local isTemple = (chosen == "Temple of Time")
		local foundCf = nil

		pcall(function()
			local wOrigin = workspace:FindFirstChild("_WorldOrigin")
			local loc = wOrigin and wOrigin:FindFirstChild("Locations")
			if loc then
				for _, item in ipairs(loc:GetChildren()) do
					local nLow = string.lower(item.Name)
					local match = isTemple
						and (string.find(nLow, "temple", 1, true) or string.find(nLow, "time", 1, true))
						or (string.find(nLow, "mirage", 1, true))
					if match then
						local p = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
						if p then
							foundCf = p.CFrame + Vector3.new(0, isTemple and 6 or 12, 0)
							return
						end
					end
				end
			end

			local map = workspace:FindFirstChild("Map")
			if map then
				for _, child in ipairs(map:GetChildren()) do
					local nLow = string.lower(child.Name)
					local match = isTemple
						and (string.find(nLow, "temple", 1, true) or string.find(nLow, "ancient", 1, true) or string.find(nLow, "clock", 1, true))
						or (string.find(nLow, "mirage", 1, true))
					if match then
						local p = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart", true)
						if p then
							foundCf = p.CFrame + Vector3.new(0, isTemple and 6 or 14, 0)
							return
						end
					end
				end
			end

			if wOrigin then
				for _, desc in ipairs(wOrigin:GetDescendants()) do
					local nLow = string.lower(desc.Name)
					local match = isTemple
						and (string.find(nLow, "temple", 1, true) or string.find(nLow, "clock", 1, true))
						or (string.find(nLow, "mirage", 1, true))
					if match and desc:IsA("BasePart") then
						foundCf = desc.CFrame + Vector3.new(0, isTemple and 6 or 14, 0)
						return
					end
				end
			end
		end)

		return foundCf
	end

	local function teleportToFullMoonTarget(targetChoice, forceNow)
		local _, _, r = getRig()
		if not r then return false end
		local now = os.clock()
		if not forceNow and (now - lastFullMoonTpClock) < 4 then return false end

		local destCf = findFullMoonDestinationCFrame(targetChoice)
		if not destCf then return false end

		local dist = (destCf.Position - r.Position).Magnitude
		if not forceNow and dist <= 28 then return false end

		lastFullMoonTpClock = now
		pcall(function()
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			r.CFrame = destCf
		end)
		return true
	end

	local function ensureBuso(c, nowClock)
		if not CFG.AutoBuso or not c or (nowClock - lastBusoClock) < 6 then return end
		lastBusoClock = nowClock
		if not c:FindFirstChild("HasBuso") then
			pcall(function() commF("Buso") end)
		end
	end

	local function ensureKen(nowClock)
		if not CFG.AutoKenHaki or (nowClock - lastKenClock) < 8 then return end
		lastKenClock = nowClock
		pcall(function() commF("Ken") end)
	end

	local function tryUnlockOrEquipHakiColor(colorName, equipOnly)
		local targetColor = colorName or CFG.SelectedHakiColor
		pcall(function()
			if not equipOnly then
				commF("EColors", "Buy", targetColor)
				commF("BuyHakiColor", targetColor)
				commF("Cousin", "BuyColor", targetColor)
			end
			commF("EColors", "Equip", targetColor)
			commF("ActivateHakiColor", targetColor)
		end)
	end

	local function buyFightingStyle(styleName)
		local s = styleName or CFG.SelectedFightingStyle
		pcall(function()
			if s == "Black Leg" then commF("BuyBlackLeg")
			elseif s == "Electro" then commF("BuyElectro")
			elseif s == "Fishman Karate" then commF("BuyFishmanKarate")
			elseif s == "Dragon Claw" then commF("BlackbeardReward", "DragonClaw", "1"); commF("BlackbeardReward", "DragonClaw", "2")
			elseif s == "Superhuman" then commF("BuySuperhuman")
			elseif s == "Death Step" then commF("BuyDeathStep")
			elseif s == "Sharkman Karate" then commF("BuySharkmanKarate")
			elseif s == "Electric Claw" then commF("BuyElectricClaw")
			elseif s == "Dragon Talon" then commF("BuyDragonTalon")
			elseif s == "Godhuman" then commF("BuyGodhuman")
			elseif s == "Sanguine Art" then commF("BuySanguineArt")
			end
			commF("BuyItem", s)
		end)
	end

	local function buyAllFightingStyles()
		for _, stName in ipairs(FIGHTING_STYLES) do
			buyFightingStyle(stName)
			task.wait(0.08)
		end
	end

	local function isTargetItemMatch(nameStr)
		local nLow = string.lower(tostring(nameStr or ""))
		local isRare = string.find(nLow, "key", 1, true)
			or string.find(nLow, "chalice", 1, true)
			or string.find(nLow, "fist", 1, true)
			or string.find(nLow, "mirror", 1, true)
			or string.find(nLow, "gear", 1, true)
			or string.find(nLow, "core", 1, true)
		local isMat = string.find(nLow, "tooth", 1, true)
			or string.find(nLow, "scale", 1, true)
			or string.find(nLow, "bone", 1, true)
			or string.find(nLow, "drop", 1, true)
			or string.find(nLow, "material", 1, true)
			or string.find(nLow, "scroll", 1, true)
			or string.find(nLow, "fragment", 1, true)
			or string.find(nLow, "ember", 1, true)
			or string.find(nLow, "scrap", 1, true)
		if CFG.ItemFilterMode == "Rare Keys & Drops Only" then
			return isRare or string.find(nLow, "drop", 1, true)
		elseif CFG.ItemFilterMode == "Materials Only" then
			return isMat
		end
		return isRare or isMat
	end

	local function collectNearbyItems(root)
		if not root then return end
		pcall(function()
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") and (obj.Position - root.Position).Magnitude <= 1600 then
					local model = obj:FindFirstAncestorOfClass("Model")
					local fullName = ((model and model.Name or "") .. " " .. obj.Name)
					if isTargetItemMatch(fullName) then
						local hasTouch = obj:FindFirstChildWhichIsA("TouchTransmitter", true) ~= nil
						local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
						local clickD = obj:FindFirstChildWhichIsA("ClickDetector", true)
						if hasTouch or prompt or clickD or (model and model:IsA("Tool")) then
							root.CFrame = obj.CFrame + Vector3.new(0, 1.5, 0)
							if prompt and type(fireproximityprompt) == "function" then pcall(function() fireproximityprompt(prompt) end) end
							if clickD and type(fireclickdetector) == "function" then pcall(function() fireclickdetector(clickD) end) end
							break
						end
					end
				end
			end
		end)
	end

	local function findSpawnedFruitInWorld()
		local found = nil
		pcall(function()
			for _, obj in ipairs(workspace:GetChildren()) do
				if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit", 1, true) then
					local hdl = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
					if hdl then
						found = { tool = obj, part = hdl }
						return
					end
				end
			end
		end)
		return found
	end

	local function runRaceUpgradeStep(c, r)
		local wantV2 = CFG.AutoFullRaceV1ToV4 or CFG.AutoRaceV2 or CFG.AutoUpgradeRaceDraco
		local wantV3 = CFG.AutoFullRaceV1ToV4 or CFG.AutoRaceV3 or CFG.AutoUpgradeRaceDraco
		local wantV4 = CFG.AutoFullRaceV1ToV4 or CFG.AutoTrialDraco or CFG.AutoBuyGearDraco

		if wantV2 then
			pcall(function()
				commF("Alchemist", "1")
				commF("Alchemist", "2")
				commF("Alchemist", "3")
				commF("RaceV2", "Buy")
			end)
		end

		if wantV3 then
			pcall(function()
				commF("Wenlocktoad", "1")
				commF("Wenlocktoad", "2")
				commF("Wenlocktoad", "3")
				commF("RaceV3", "Buy")
			end)
		end

		if wantV4 and r then
			pcall(function()
				commF("RaceV4", "Buy")
				commF("RaceV4", "BuyGear")
				commF("RaceV4", "UpgradeGear")
				commF("UpgradeRace", "Buy")
				commF("UpgradeRace", "Draco")
			end)

			local map = workspace:FindFirstChild("Map")
			if map then
				for _, child in ipairs(map:GetChildren()) do
					local nLow = string.lower(child.Name)
					if string.find(nLow, "trial", 1, true) or string.find(nLow, "temple", 1, true) then
						local p = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart")
						if p and (p.Position - r.Position).Magnitude <= 1400 and (p.Position - r.Position).Magnitude > 22 then
							pcall(function()
								r.CFrame = r.CFrame:Lerp(CFrame.new(p.Position + Vector3.new(0, 5, 0)), 0.65)
							end)
							break
						end
					end
				end
			end
		end

		if (CFG.AutoGetUpgradeItems or CFG.AutoFullRaceV1ToV4) and r then
			collectNearbyItems(r)
		end
	end

	local function pulseAntiAfk(nowClock)
		if not (CFG.AntiAFK or CFG.AFKEndurance) then return end
		if (nowClock - lastAntiAfkPulse) < 45 then return end
		lastAntiAfkPulse = nowClock
		if VirtualUser then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.zero)
			end)
		end
	end

	local function armQueueOnTeleport()
		if not CFG.QueueScriptOnHop then return end
		local qFunc = (syn and syn.queue_on_teleport) or (queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		if type(qFunc) == "function" then
			pcall(function()
				qFunc([[
					repeat task.wait(1) until game:IsLoaded() and game:GetService("Players").LocalPlayer
					if type(_G.AriAnimeHubV3Cleanup) == "function" then pcall(_G.AriAnimeHubV3Cleanup) end
				]])
			end)
		end
	end

	local function triggerRejoin()
		if not TeleportService or isUnloaded then return end
		local now = os.clock()
		if (now - lastRejoinClock) < 6 then return end
		lastRejoinClock = now
		armQueueOnTeleport()
		pcall(function()
			if game.JobId and #game.JobId > 0 then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			else
				TeleportService:Teleport(game.PlaceId, player)
			end
		end)
	end

	local function fetchCandidateServers()
		local allServers = {}
		local rangedServers = {}
		if not HttpService or type(game.HttpGet) ~= "function" then return allServers end
		local minP = math.min(tonumber(CFG.HopMinPlayers) or 0, tonumber(CFG.HopMaxPlayers) or 12)
		local maxP = math.max(tonumber(CFG.HopMinPlayers) or 0, tonumber(CFG.HopMaxPlayers) or 12)
		local cursor = ""

		for _ = 1, 3 do
			local url = string.format(
				"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
				game.PlaceId,
				cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
			)
			local okGet, raw = pcall(function() return game:HttpGet(url) end)
			if not okGet or type(raw) ~= "string" then break end
			local data = safeDecode(raw)
			if not data or type(data.data) ~= "table" then break end

			for _, srv in ipairs(data.data) do
				local id = type(srv) == "table" and srv.id
				local playing = tonumber(srv and srv.playing) or 0
				local srvMax = tonumber(srv and srv.maxPlayers) or 12
				local alreadyVisited = id and visitedServers[id] == true
				if type(id) == "string" and #id > 0 and id ~= game.JobId and playing < srvMax and not (CFG.SkipVisitedServers and alreadyVisited) then
					local score = playing
					if CFG.HopMode == "Low Player" then
						score = playing
					elseif CFG.HopMode == "Mid / Active" then
						local ideal = math.max(2, math.floor((minP + maxP) * 0.5))
						score = math.abs(playing - ideal)
					elseif CFG.HopMode == "Random Server" then
						score = math.random(1, 1000)
					end
					local entry = { id = id, score = score, playing = playing }
					table.insert(allServers, entry)
					if playing >= minP and playing <= maxP then
						table.insert(rangedServers, entry)
					end
				end
			end

			cursor = (type(data.nextPageCursor) == "string") and data.nextPageCursor or ""
			if cursor == "" then break end
		end

		local chosenPool = (#rangedServers > 0) and rangedServers or allServers
		table.sort(chosenPool, function(a, b) return a.score < b.score end)
		return chosenPool
	end

	local function serverHopV2()
		if not TeleportService or isUnloaded then return end
		local now = os.clock()
		if (now - lastHopAttemptClock) < 4 then return end
		lastHopAttemptClock = now
		armQueueOnTeleport()

		local candidates = fetchCandidateServers()
		local tried = 0
		for _, item in ipairs(candidates) do
			tried = tried + 1
			if tried > 6 then break end
			visitedServers[item.id] = true
			local okTp = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, item.id, player)
			end)
			if okTp then
				task.wait(0.8)
			end
		end

		pcall(function()
			TeleportService:Teleport(game.PlaceId, player)
		end)
	end

	local function getConfiguredSkillKeys()
		local src = CFG.SkillMelee
		if CFG.SelectWeapon == "Sword" then src = CFG.SkillSword
		elseif CFG.SelectWeapon == "Gun" then src = CFG.SkillGun
		elseif CFG.SelectWeapon == "Fruit" then src = CFG.SkillFruit end
		local out = {}
		for part in string.gmatch(tostring(src or "Z, X, C, V, F"), "[^,%s]+") do
			local up = string.upper(part)
			if Enum.KeyCode[up] then table.insert(out, Enum.KeyCode[up]) end
		end
		if #out == 0 then
			for _, kc in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }) do
				table.insert(out, kc)
			end
		end
		return out
	end

	local function tapKey(kc)
		if not VirtualInputManager or not kc then return end
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, kc, false, game)
			task.delay(0.05, function()
				pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end)
			end)
		end)
	end

	local function stopTweenNow()
		local _, h, r = getRig()
		if not h or not r then return end
		pcall(function()
			h.PlatformStand = false
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			for _, obj in ipairs(r:GetChildren()) do
				if obj:IsA("BodyPosition") or obj:IsA("BodyVelocity") or obj:IsA("LinearVelocity") then
					obj:Destroy()
				end
			end
		end)
	end

	local function teleportSea(seaNum)
		pcall(function()
			if seaNum == 1 then commF("TravelMain")
			elseif seaNum == 2 then commF("TravelDressrosa")
			elseif seaNum == 3 then commF("TravelZou") end
		end)
	end

	local function hasActiveQuest()
		local ok, res = pcall(function()
			local qGui = playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
			return qGui and qGui.Visible == true
		end)
		return ok and res == true
	end

	local function guessQuestNameNear(pos)
		local bestQuest = "BanditQuest1"
		pcall(function()
			local qMod = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Quests")
			local enemies = workspace:FindFirstChild("Enemies")
			local nearMob = nil
			local nearMobD = 600
			if enemies then
				for _, m in ipairs(enemies:GetChildren()) do
					if m:IsA("Model") and isAlive(m) then
						local mr = m:FindFirstChild("HumanoidRootPart")
						if mr then
							local d = (mr.Position - pos).Magnitude
							if d < nearMobD then nearMobD, nearMob = d, m.Name end
						end
					end
				end
			end
			if qMod and nearMob then
				local cleanMob = string.lower(string.gsub(nearMob, "%s*%[.-%]", ""))
				for _, qTbl in ipairs(qMod:GetChildren()) do
					local okReq, modData = pcall(require, qTbl)
					if okReq and type(modData) == "table" then
						for _, qData in pairs(modData) do
							if type(qData) == "table" and type(qData.Task) == "table" then
								for mobName in pairs(qData.Task) do
									if string.find(string.lower(mobName), cleanMob, 1, true) or string.find(cleanMob, string.lower(mobName), 1, true) then
										bestQuest = qTbl.Name
										return
									end
								end
							end
						end
					end
				end
			end
		end)
		return bestQuest, 1
	end

	local function tryAutoQuest(r)
		if not CFG.AutoQuest or not r or hasActiveQuest() then return end
		pcall(function()
			local qName, qNum = guessQuestNameNear(r.Position)
			commF("StartQuest", qName, qNum)
		end)
	end

	local function isBossModel(modelName)
		local nLow = string.lower(tostring(modelName or ""))
		return string.find(nLow, "boss", 1, true)
			or string.find(nLow, "king", 1, true)
			or string.find(nLow, "admiral", 1, true)
			or string.find(nLow, "prince", 1, true)
			or string.find(nLow, "katakuri", 1, true)
			or string.find(nLow, "rip_indra", 1, true)
			or string.find(nLow, "dough", 1, true)
			or string.find(nLow, "beard", 1, true)
			or string.find(nLow, "dragon", 1, true)
	end

	local function hasKatakuriPresent()
		local found = false
		pcall(function()
			local enemies = workspace:FindFirstChild("Enemies")
			if enemies then
				for _, m in ipairs(enemies:GetChildren()) do
					if m:IsA("Model") and isAlive(m) then
						local nLow = string.lower(m.Name)
						if string.find(nLow, "katakuri", 1, true) or string.find(nLow, "dough king", 1, true) or string.find(nLow, "cake prince", 1, true) then
							found = true
							break
						end
					end
				end
			end
		end)
		return found
	end

	local function findNearestEnemy(maxDist)
		local c, _, r = getRig()
		if not r then return nil end
		local best, bestD = nil, maxDist or 650
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and m ~= c and isAlive(m) then
					local boss = isBossModel(m.Name)
					if CFG.FarmTargetMode == "Boss Only" and not boss then continue end
					if CFG.FarmTargetMode == "Mob Only" and boss then continue end
					local mr = m:FindFirstChild("HumanoidRootPart")
					if mr then
						local d = (mr.Position - r.Position).Magnitude
						if d < bestD then bestD, best = d, m end
					end
				end
			end
		end
		return best
	end

	local function bringNearbyMobsSmooth(anchorPos, mainEnemy, nowClock)
		if not CFG.BringMob or not anchorPos then return end
		local interval = CFG.FastFarmMode and 0.13 or 0.24
		if (nowClock - lastBringClock) < interval then return end
		lastBringClock = nowClock
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end
		local idx = 0
		local rad = tonumber(CFG.BringMobRadius) or 220
		local maxBring = CFG.FastFarmMode and 26 or 16
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= mainEnemy and isAlive(m) then
				local mr = m:FindFirstChild("HumanoidRootPart")
				local mh = m:FindFirstChildOfClass("Humanoid")
				if mr and mh and (mr.Position - anchorPos).Magnitude <= rad then
					idx = idx + 1
					if idx > maxBring then break end
					local angle = idx * 1.15
					local ringPos = anchorPos + Vector3.new(math.cos(angle) * 4.2, -2, math.sin(angle) * 4.2)
					pcall(function()
						mr.CanCollide = false
						mr.AssemblyLinearVelocity = Vector3.zero
						mr.CFrame = mr.CFrame:Lerp(CFrame.new(ringPos), CFG.FastFarmMode and 0.86 or 0.72)
					end)
				end
			end
		end
	end

	local function findTargetPlayer()
		local c, _, r = getRig()
		if not r or not Players then return nil end
		if CFG.SelectedPlayerPVP ~= "Nearest" then
			local p = Players:FindFirstChild(CFG.SelectedPlayerPVP)
			if p and p ~= player and isAlive(p.Character) then return p.Character end
		end
		local best, bestD = nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and isAlive(p.Character) then
				local pr = p.Character:FindFirstChild("HumanoidRootPart")
				if pr then
					local d = (pr.Position - r.Position).Magnitude
					if d < bestD then bestD, best = d, p.Character end
				end
			end
		end
		return best
	end

	local function computeSkillAimPoint(c, tpChar, tpRoot)
		local basePos = tpRoot.Position
		local vel = tpRoot.AssemblyLinearVelocity or Vector3.zero
		local style = CFG.SkillAimStyle
		if style == "Auto Weapon" then
			local tool = c and c:FindFirstChildOfClass("Tool")
			local tLow = string.lower((tool and tool.Name or "") .. " " .. tostring(tool and tool.ToolTip or ""))
			if string.find(tLow, "gun", 1, true) or string.find(tLow, "bow", 1, true) or string.find(tLow, "guitar", 1, true) then
				basePos = basePos + Vector3.new(vel.X * 0.14, 0.8, vel.Z * 0.14)
			elseif string.find(tLow, "fruit", 1, true) then
				basePos = basePos + Vector3.new(vel.X * 0.1, 1.4, vel.Z * 0.1)
			else
				basePos = basePos + Vector3.new(vel.X * 0.06, 0, vel.Z * 0.06)
			end
		elseif style == "High Arc" then
			basePos = basePos + Vector3.new(vel.X * 0.12, 3.2, vel.Z * 0.12)
		elseif style == "Ground Lead" then
			local hum = tpChar and tpChar:FindFirstChildOfClass("Humanoid")
			local floorDrop = (hum and hum.FloorMaterial == Enum.Material.Air) and -2.2 or -0.6
			basePos = basePos + Vector3.new(vel.X * 0.15, floorDrop, vel.Z * 0.15)
		end
		return basePos
	end

	local function applyTargetAndSkillAim(c, r, tpChar, tpRoot, nowClock)
		if not c or not r or not tpRoot then return end
		local aimPos = tpRoot.Position
		if CFG.SkillAim then
			aimPos = computeSkillAimPoint(c, tpChar, tpRoot)
			if (nowClock - lastSkillAimBoostClock) >= 0.08 then
				lastSkillAimBoostClock = nowClock
				pcall(function()
					r.CFrame = CFrame.lookAt(r.Position, Vector3.new(aimPos.X, r.Position.Y, aimPos.Z))
				end)
			end
		end

		if CFG.KeepTargetAim or CFG.SkillAim then
			local cam = workspace and workspace.CurrentCamera
			local lockMode = CFG.AimLockMode
			if cam and (lockMode == "Camera Lock" or lockMode == "Both") then
				pcall(function()
					cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, aimPos), 0.78)
				end)
			end
			if VirtualInputManager and (lockMode == "Cursor Lock" or lockMode == "Both") then
				pcall(function()
					local scr, onScreen = cam and cam:WorldToViewportPoint(aimPos)
					if scr and onScreen then
						VirtualInputManager:SendMouseMoveEvent(scr.X, scr.Y, game)
					end
				end)
			end
		end
	end

	local function equipPreferredWeapon(c, h)
		if not c or not h or c:FindFirstChildOfClass("Tool") then return end
		local bp = player:FindFirstChildOfClass("Backpack")
		if not bp then return end
		local want = string.lower(CFG.SelectWeapon)
		local firstTool = nil
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") then
				if not firstTool then firstTool = item end
				if string.find(string.lower(item.Name .. " " .. tostring(item.ToolTip or "")), want, 1, true) then
					pcall(function() h:EquipTool(item) end)
					return
				end
			end
		end
		if firstTool then pcall(function() h:EquipTool(firstTool) end) end
	end

	local function formatTimer(sec)
		local s = math.max(0, math.floor(tonumber(sec) or 0))
		return string.format("%dh %dm %ds", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
	end

	local function getWorldStatusText()
		local hasMirage, hasLevi, hasPrehistoric = false, false, false
		local fullMoon = false
		pcall(function() fullMoon = isFullMoonActive() end)
		pcall(function()
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				if loc:FindFirstChild("Mirage Island") then hasMirage = true end
				if loc:FindFirstChild("Prehistoric Island") then hasPrehistoric = true end
			end
			local sb = workspace:FindFirstChild("SeaBeasts")
			if sb then
				for _, m in ipairs(sb:GetChildren()) do
					if string.find(string.lower(m.Name), "leviathan", 1, true) then hasLevi = true end
				end
			end
		end)
		local dgt = 0
		pcall(function() dgt = workspace.DistributedGameTime or 0 end)
		return {
			timer = formatTimer(os.clock() - startClock),
			serverTimer = formatTimer(dgt),
			nextSpawn = formatTimer(math.max(0, 5873 - ((os.clock() - startClock) % 5873))),
			moon = fullMoon and "Full Moon [ACTIVE]" or "Not Full Moon",
			levi = hasLevi and "Spawned [OK]" or "Buy Find leviathan",
			mirage = hasMirage and "Spawned [OK]" or "Not Spawned",
			prehistoric = hasPrehistoric and "Spawned [OK]" or "Not Spawned",
		}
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

	local function ensureEspEntry(key, adornee, highlightTarget, prefix, kind, yOffset, maxDist, useHl)
		if not adornee or not adornee.Parent then return end
		local col = getEspColorForKind(kind)
		local entry = espStore[key]
		if not entry or not entry.bb or not entry.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Name = "AriEspTag"
			bb.Size = UDim2.fromOffset(160, 20)
			bb.StudsOffset = Vector3.new(0, yOffset or 2.8, 0)
			bb.MaxDistance = maxDist or 3000
			bb.AlwaysOnTop = true
			bb.Adornee = adornee
			bb.Parent = adornee

			local lbl = Instance.new("TextLabel")
			lbl.Name = "TagLbl"
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 11
			lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			lbl.TextStrokeTransparency = 0
			lbl.TextColor3 = col
			lbl.Parent = bb

			entry = { bb = bb, lbl = lbl, part = adornee, prefix = prefix, kind = kind, hl = nil }
			espStore[key] = entry
		else
			entry.prefix = prefix
			entry.part = adornee
			entry.kind = kind
			if entry.lbl then entry.lbl.TextColor3 = col end
		end

		if useHl and CFG.ESPHighlight and highlightTarget and highlightTarget.Parent then
			if not entry.hl or not entry.hl.Parent then
				local hl = Instance.new("Highlight")
				hl.Name = "AriEspHighlight"
				hl.FillColor = col
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.75
				hl.OutlineTransparency = 0.2
				hl.Adornee = highlightTarget
				hl.Parent = highlightTarget
				entry.hl = hl
			else
				entry.hl.FillColor = col
			end
		elseif entry.hl then
			pcall(function() entry.hl:Destroy() end)
			entry.hl = nil
		end
	end

	local function rebuildEspTargets(rootPos)
		local anyEsp = CFG.ESPIsland or CFG.ESPFruit or CFG.ESPPlayer
		if not anyEsp then clearEsp(); return end

		local activeKeys = {}
		if CFG.ESPPlayer and Players then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isAlive(p.Character) then
					local pr = p.Character:FindFirstChild("HumanoidRootPart")
					if pr then
						local k = "P_" .. p.Name
						activeKeys[k] = true
						ensureEspEntry(k, pr, p.Character, p.Name, "player", 3.3, 4500, true)
					end
				end
			end
		end
		if CFG.ESPFruit then
			for _, obj in ipairs(workspace:GetChildren()) do
				if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit", 1, true) then
					local hdl = obj:FindFirstChild("Handle")
					if hdl then
						local k = "F_" .. tostring(obj)
						activeKeys[k] = true
						ensureEspEntry(k, hdl, obj, "[Fruit] " .. obj.Name, "fruit", 2.5, 5000, true)
					end
				end
			end
		end
		if CFG.ESPIsland and rootPos then
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, isl in ipairs(loc:GetChildren()) do
					if isl:IsA("BasePart") and (isl.Position - rootPos).Magnitude <= 2500 then
						local k = "I_" .. isl.Name
						activeKeys[k] = true
						ensureEspEntry(k, isl, nil, "[" .. isl.Name .. "]", "island", 11, 2500, false)
					end
				end
			end
		end

		for k, entry in pairs(espStore) do
			if not activeKeys[k] then
				if entry then
					if entry.bb then pcall(function() entry.bb:Destroy() end) end
					if entry.hl then pcall(function() entry.hl:Destroy() end) end
				end
				espStore[k] = nil
			end
		end
	end

	local function tickEspDistances(rootPos)
		if not rootPos then return end
		for k, entry in pairs(espStore) do
			local part = entry and entry.part
			local lbl = entry and entry.lbl
			if part and part.Parent and lbl then
				local col = getEspColorForKind(entry.kind)
				lbl.TextColor3 = col
				if entry.hl and entry.hl.Parent then entry.hl.FillColor = col end
				local dist = math.floor((part.Position - rootPos).Magnitude)
				lbl.Text = string.format("%s %dm", entry.prefix, dist)
			elseif entry then
				if entry.bb then pcall(function() entry.bb:Destroy() end) end
				if entry.hl then pcall(function() entry.hl:Destroy() end) end
				espStore[k] = nil
			end
		end
	end

	local function sendWebhookNotice(titleTxt, descTxt)
		if CFG.WebhookUrl == "" or not HttpService then return end
		local req = (syn and syn.request) or (http and http.request) or request
		if type(req) ~= "function" then return end
		local bodyStr = safeEncode({
			content = (CFG.PingEveryoneOrId and ((CFG.DiscordPingId ~= "" and ("<@" .. CFG.DiscordPingId .. "> ") or "@everyone ")) or "") .. "**" .. titleTxt .. "**",
			embeds = {{ description = descTxt, color = 16717886 }}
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

	local screenModeGui = Instance.new("ScreenGui")
	screenModeGui.Name = "AriScreenModeGui"
	screenModeGui.ResetOnSpawn = false
	screenModeGui.IgnoreGuiInset = true
	pcall(function() screenModeGui.DisplayOrder = 1000000 end)
	screenModeGui.Parent = playerGui

	local screenOverlay = Instance.new("TextButton")
	screenOverlay.Name = "ScreenModeOverlay"
	screenOverlay.Size = UDim2.fromScale(1, 1)
	screenOverlay.Position = UDim2.fromScale(0, 0)
	screenOverlay.BorderSizePixel = 0
	screenOverlay.Text = "Tap to exit Screen Mode"
	screenOverlay.Font = Enum.Font.GothamBold
	screenOverlay.TextSize = 14
	screenOverlay.ZIndex = 100
	screenOverlay.Visible = false
	screenOverlay.Parent = screenModeGui

	local gui = Instance.new("ScreenGui")
	gui.Name = "AriAnimeHubV3Gui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	pcall(function() gui.DisplayOrder = 2147483647 end)
	gui.Parent = playerGui

	local PAL = {
		Bg = Color3.fromRGB(12, 12, 15),
		Panel = Color3.fromRGB(20, 20, 25),
		Row = Color3.fromRGB(30, 30, 38),
		RowAlt = Color3.fromRGB(44, 44, 56),
		Text = Color3.fromRGB(252, 252, 255),
		Sub = Color3.fromRGB(205, 205, 218),
	}

	local function sharp(lbl)
		if not lbl then return end
		lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		lbl.TextStrokeTransparency = 0.08
	end

	local renderPage
	local applyThemeVisuals

	local function syncScreenOverlay()
		if CFG.WhiteScreen then
			screenOverlay.BackgroundColor3 = Color3.fromRGB(248, 248, 250)
			screenOverlay.TextColor3 = Color3.fromRGB(30, 30, 35)
			screenOverlay.Visible = true
		elseif CFG.BlackScreen then
			screenOverlay.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
			screenOverlay.TextColor3 = Color3.fromRGB(200, 200, 210)
			screenOverlay.Visible = true
		else
			screenOverlay.Visible = false
		end
	end

	local function applyAfkEnduranceMode(enabled)
		CFG.AFKEndurance = enabled
		if enabled then
			CFG.AntiAFK = true
			CFG.AutoRejoinDisconnect = true
			CFG.WalkOnWater = true
			CFG.BoostFps = true
			applyAntiLagVisuals()
		end
		saveConfig()
	end

	local function applySafeFarmPreset()
		CFG.AutoFarmMobBoss = true
		CFG.AutoQuest = true
		CFG.BringMob = true
		CFG.FastFarmMode = true
		CFG.UseSkillsPlusM1 = true
		CFG.AutoUseAllSkills = true
		CFG.AutoGetItems = true
		CFG.AutoBuso = true
		CFG.WalkOnWater = true
		CFG.AntiAFK = true
		CFG.AutoRejoinDisconnect = true
		saveConfig()
	end

	onConn(screenOverlay.MouseButton1Click:Connect(function()
		CFG.WhiteScreen = false
		CFG.BlackScreen = false
		syncScreenOverlay()
		saveConfig()
		if renderPage then renderPage(true) end
	end))

	local floatingStopBtn = Instance.new("TextButton")
	floatingStopBtn.Name = "FloatingStopTweenBtn"
	floatingStopBtn.Size = UDim2.fromOffset(106, 30)
	floatingStopBtn.Position = UDim2.new(0.5, -53, 0, 44)
	floatingStopBtn.TextColor3 = PAL.Text
	floatingStopBtn.Font = Enum.Font.GothamBold
	floatingStopBtn.TextSize = 11
	floatingStopBtn.Text = "Stop Tween"
	floatingStopBtn.Visible = false
	floatingStopBtn.ZIndex = 70
	sharp(floatingStopBtn)
	floatingStopBtn.Parent = gui
	Instance.new("UICorner", floatingStopBtn).CornerRadius = UDim.new(0, 6)
	onConn(floatingStopBtn.MouseButton1Click:Connect(stopTweenNow))

	-- NÚT BẬT/TẮT CHỦ ĐẠO ĐEN & ĐỎ NGẦU
	local chibiBtn = Instance.new("TextButton")
	chibiBtn.Name = "AriCrimsonBladeToggle"
	chibiBtn.Size = UDim2.fromOffset(60, 60)
	chibiBtn.Position = UDim2.fromOffset(12, 144)
	chibiBtn.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
	chibiBtn.BackgroundTransparency = 0
	chibiBtn.Text = ""
	chibiBtn.AutoButtonColor = false
	chibiBtn.ZIndex = 80
	chibiBtn.Parent = gui
	Instance.new("UICorner", chibiBtn).CornerRadius = UDim.new(0, 14)

	local btnGrad = Instance.new("UIGradient", chibiBtn)
	btnGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 10, 14)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 12, 15)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 8, 15)),
	})
	btnGrad.Rotation = 45

	local chibiStroke = Instance.new("UIStroke", chibiBtn)
	chibiStroke.Thickness = 2
	chibiStroke.Color = Color3.fromRGB(255, 34, 62)

	local cornerAccent = Instance.new("Frame")
	cornerAccent.Size = UDim2.fromOffset(48, 48)
	cornerAccent.Position = UDim2.fromOffset(6, 5)
	cornerAccent.BackgroundColor3 = Color3.fromRGB(20, 12, 15)
	cornerAccent.BorderSizePixel = 0
	cornerAccent.ZIndex = 81
	cornerAccent.Parent = chibiBtn
	Instance.new("UICorner", cornerAccent).CornerRadius = UDim.new(0, 10)
	local innerSt = Instance.new("UIStroke", cornerAccent)
	innerSt.Thickness = 1.2
	innerSt.Color = Color3.fromRGB(165, 18, 36)

	local bladeSlash = Instance.new("Frame")
	bladeSlash.Size = UDim2.fromOffset(30, 4)
	bladeSlash.Position = UDim2.fromOffset(9, 19)
	bladeSlash.Rotation = -38
	bladeSlash.BackgroundColor3 = Color3.fromRGB(255, 42, 68)
	bladeSlash.BorderSizePixel = 0
	bladeSlash.ZIndex = 82
	bladeSlash.Parent = cornerAccent
	Instance.new("UICorner", bladeSlash).CornerRadius = UDim.new(1, 0)

	local bladeSlash2 = Instance.new("Frame")
	bladeSlash2.Size = UDim2.fromOffset(22, 3)
	bladeSlash2.Position = UDim2.fromOffset(15, 25)
	bladeSlash2.Rotation = -38
	bladeSlash2.BackgroundColor3 = Color3.fromRGB(180, 16, 34)
	bladeSlash2.BorderSizePixel = 0
	bladeSlash2.ZIndex = 82
	bladeSlash2.Parent = cornerAccent
	Instance.new("UICorner", bladeSlash2).CornerRadius = UDim.new(1, 0)

	local coreDiamond = Instance.new("Frame")
	coreDiamond.Size = UDim2.fromOffset(10, 10)
	coreDiamond.Position = UDim2.fromOffset(19, 13)
	coreDiamond.Rotation = 45
	coreDiamond.BackgroundColor3 = Color3.fromRGB(255, 28, 54)
	coreDiamond.BorderSizePixel = 0
	coreDiamond.ZIndex = 83
	coreDiamond.Parent = cornerAccent
	Instance.new("UICorner", coreDiamond).CornerRadius = UDim.new(0, 2)

	local chibiTag = Instance.new("TextLabel")
	chibiTag.Size = UDim2.fromOffset(56, 12)
	chibiTag.Position = UDim2.fromOffset(2, 45)
	chibiTag.BackgroundTransparency = 1
	chibiTag.Font = Enum.Font.GothamBlack
	chibiTag.TextSize = 8
	chibiTag.TextColor3 = Color3.fromRGB(255, 56, 82)
	chibiTag.Text = "ARI V4.7"
	chibiTag.ZIndex = 84
	sharp(chibiTag)
	chibiTag.Parent = chibiBtn

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "AriAnimeMainFrame"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Position = UDim2.fromScale(0.5, 0.52)
	mainFrame.Size = UDim2.fromOffset(540, 310)
	mainFrame.BackgroundColor3 = PAL.Bg
	mainFrame.BackgroundTransparency = 0
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Visible = true
	mainFrame.ZIndex = 50
	mainFrame.Parent = gui
	Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
	local mSt = Instance.new("UIStroke", mainFrame)
	mSt.Thickness = 1.6

	local dragHandle = Instance.new("TextButton")
	dragHandle.Size = UDim2.new(1, -96, 0, 26)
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
	topTitle.Text = "ARI Anime Hub V4.7 - Blox Fruit"
	topTitle.ZIndex = 56
	sharp(topTitle)
	topTitle.Parent = dragHandle

	local reloadBtn = Instance.new("TextButton")
	reloadBtn.Size = UDim2.fromOffset(54, 22)
	reloadBtn.Position = UDim2.new(1, -90, 0, 4)
	reloadBtn.BackgroundColor3 = PAL.Row
	reloadBtn.Font = Enum.Font.GothamBold
	reloadBtn.TextSize = 10
	reloadBtn.TextColor3 = PAL.Text
	reloadBtn.Text = "Reload UI"
	reloadBtn.ZIndex = 56
	sharp(reloadBtn)
	reloadBtn.Parent = mainFrame
	Instance.new("UICorner", reloadBtn).CornerRadius = UDim.new(0, 5)

	local hideBtn = Instance.new("TextButton")
	hideBtn.Size = UDim2.fromOffset(26, 22)
	hideBtn.Position = UDim2.new(1, -32, 0, 4)
	hideBtn.BackgroundColor3 = PAL.Row
	hideBtn.Font = Enum.Font.GothamBold
	hideBtn.TextSize = 13
	hideBtn.Text = "-"
	hideBtn.ZIndex = 56
	sharp(hideBtn)
	hideBtn.Parent = mainFrame
	Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 5)

	local leftSide = Instance.new("Frame")
	leftSide.Position = UDim2.fromOffset(8, 30)
	leftSide.Size = UDim2.new(0, 168, 1, -38)
	leftSide.BackgroundColor3 = PAL.Panel
	leftSide.BackgroundTransparency = 0
	leftSide.BorderSizePixel = 0
	leftSide.ClipsDescendants = true
	leftSide.ZIndex = 52
	leftSide.Parent = mainFrame
	Instance.new("UICorner", leftSide).CornerRadius = UDim.new(0, 6)

	local searchInput = Instance.new("TextBox")
	searchInput.Position = UDim2.fromOffset(6, 6)
	searchInput.Size = UDim2.new(1, -12, 0, 26)
	searchInput.BackgroundColor3 = PAL.Row
	searchInput.TextColor3 = PAL.Text
	searchInput.PlaceholderColor3 = PAL.Sub
	searchInput.PlaceholderText = "Search section or Func"
	searchInput.Font = Enum.Font.GothamBold
	searchInput.TextSize = 10.5
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.ClearTextOnFocus = false
	searchInput.Text = ""
	searchInput.ZIndex = 54
	searchInput.Parent = leftSide
	Instance.new("UICorner", searchInput).CornerRadius = UDim.new(0, 5)
	local sPad = Instance.new("UIPadding", searchInput)
	sPad.PaddingLeft = UDim.new(0, 7)

	local tabListScroll = Instance.new("ScrollingFrame")
	tabListScroll.Position = UDim2.fromOffset(4, 36)
	tabListScroll.Size = UDim2.new(1, -8, 1, -40)
	tabListScroll.BackgroundTransparency = 1
	tabListScroll.BorderSizePixel = 0
	tabListScroll.ScrollBarThickness = 2
	tabListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	tabListScroll.ZIndex = 53
	tabListScroll.Parent = leftSide
	local tabLayout = Instance.new("UIListLayout", tabListScroll)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 2)

	local rightSide = Instance.new("Frame")
	rightSide.Position = UDim2.fromOffset(182, 30)
	rightSide.Size = UDim2.new(1, -190, 1, -38)
	rightSide.BackgroundColor3 = PAL.Panel
	rightSide.BackgroundTransparency = 0
	rightSide.BorderSizePixel = 0
	rightSide.ClipsDescendants = true
	rightSide.ZIndex = 52
	rightSide.Parent = mainFrame
	Instance.new("UICorner", rightSide).CornerRadius = UDim.new(0, 6)

	local rightTitle = Instance.new("TextLabel")
	rightTitle.Position = UDim2.fromOffset(10, 4)
	rightTitle.Size = UDim2.new(1, -40, 0, 24)
	rightTitle.BackgroundTransparency = 1
	rightTitle.TextXAlignment = Enum.TextXAlignment.Left
	rightTitle.TextColor3 = PAL.Text
	rightTitle.Font = Enum.Font.GothamBold
	rightTitle.TextSize = 13
	rightTitle.Text = "Farming"
	rightTitle.ZIndex = 54
	sharp(rightTitle)
	rightTitle.Parent = rightSide

	local accentRule = Instance.new("Frame")
	accentRule.Position = UDim2.fromOffset(8, 29)
	accentRule.Size = UDim2.new(1, -16, 0, 1.5)
	accentRule.BorderSizePixel = 0
	accentRule.ZIndex = 54
	accentRule.Parent = rightSide

	local contentScroll = Instance.new("ScrollingFrame")
	contentScroll.Position = UDim2.fromOffset(8, 34)
	contentScroll.Size = UDim2.new(1, -16, 1, -40)
	contentScroll.BackgroundTransparency = 1
	contentScroll.BorderSizePixel = 0
	contentScroll.ScrollBarThickness = 3
	contentScroll.CanvasSize = UDim2.fromOffset(0, 0)
	contentScroll.ZIndex = 53
	contentScroll.Parent = rightSide
	local cLayout = Instance.new("UIListLayout", contentScroll)
	cLayout.SortOrder = Enum.SortOrder.LayoutOrder
	cLayout.Padding = UDim.new(0, 5)

	local TABS = {
		{ id = "FARMING", title = "Farming" },
		{ id = "SET_FARM", title = "Skills & Mastery" },
		{ id = "HAKI_STYLE", title = "Haki & Fighting Style" },
		{ id = "ITEMS_FRUIT", title = "Items & Fruit" },
		{ id = "SEA_RACE", title = "Sea & Race V1-V4" },
		{ id = "ESP", title = "ESP" },
		{ id = "PVP", title = "PVP Aim" },
		{ id = "STATUS_SHOP", title = "Status & Hop SV" },
		{ id = "LOCAL", title = "LocalPlayer" },
		{ id = "WEBHOOK", title = "Webhook" },
		{ id = "SETTING", title = "Setting" },
	}

	local activeTabId = "FARMING"
	local tabBtns = {}

	applyThemeVisuals = function()
		local th = getTheme()
		mSt.Color = th.accent
		topTitle.TextColor3 = th.accent
		hideBtn.TextColor3 = th.accent
		reloadBtn.TextColor3 = th.accent
		accentRule.BackgroundColor3 = th.accent
		tabListScroll.ScrollBarImageColor3 = th.accent
		contentScroll.ScrollBarImageColor3 = th.accent
		floatingStopBtn.BackgroundColor3 = th.accentDark
		chibiStroke.Color = Color3.fromRGB(255, 34, 62)
		chibiTag.TextColor3 = Color3.fromRGB(255, 64, 90)
		floatingStopBtn.Visible = CFG.ShowFloatingStopTween
		syncScreenOverlay()
	end

	local function clearContent()
		for _, ch in ipairs(contentScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function addSectionBar(titleTxt, orderIdx)
		local th = getTheme()
		local hdr = Instance.new("Frame")
		hdr.LayoutOrder = orderIdx
		hdr.Size = UDim2.new(1, 0, 0, 22)
		hdr.BackgroundTransparency = 1
		hdr.ZIndex = 54
		hdr.Parent = contentScroll

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.TextColor3 = th.accent
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = titleTxt
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = hdr

		local line = Instance.new("Frame")
		line.Position = UDim2.new(0, 0, 1, -1)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.BackgroundColor3 = th.accent
		line.BackgroundTransparency = 0.25
		line.BorderSizePixel = 0
		line.ZIndex = 55
		line.Parent = hdr
	end

	local function addClickBtnRow(labelTxt, btnTxt, orderIdx, onClick)
		local th = getTheme()
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = PAL.Row
		row.BorderSizePixel = 0
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -104, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = row

		local b = Instance.new("TextButton")
		b.Position = UDim2.new(1, -88, 0.5, -11)
		b.Size = UDim2.fromOffset(80, 22)
		b.BackgroundColor3 = th.accent
		b.TextColor3 = th.inkOnAccent
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10.5
		b.Text = btnTxt or "Click"
		b.ZIndex = 55
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		onConn(b.MouseButton1Click:Connect(onClick))
	end

	local function addToggleRow(labelTxt, subTxt, isOn, orderIdx, onToggle)
		local th = getTheme()
		local h = subTxt and 42 or 33
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, h)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, subTxt and 4 or 0)
		lbl.Size = UDim2.new(1, -56, 0, subTxt and 15 or h)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = row

		if subTxt then
			local sub = Instance.new("TextLabel")
			sub.Position = UDim2.fromOffset(10, 19)
			sub.Size = UDim2.new(1, -56, 0, 20)
			sub.BackgroundTransparency = 1
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.TextColor3 = PAL.Sub
			sub.Font = Enum.Font.Gotham
			sub.TextSize = 9
			sub.TextWrapped = true
			sub.Text = subTxt
			sub.ZIndex = 55
			sub.Parent = row
		end

		local sq = Instance.new("Frame")
		sq.Position = UDim2.new(1, -42, 0.5, -9)
		sq.Size = UDim2.fromOffset(32, 18)
		sq.BackgroundColor3 = isOn and th.accent or PAL.RowAlt
		sq.ZIndex = 55
		sq.Parent = row
		Instance.new("UICorner", sq).CornerRadius = UDim.new(1, 0)
		local sqSt = Instance.new("UIStroke", sq)
		sqSt.Color = th.accent; sqSt.Thickness = 1.2

		local tick = Instance.new("TextLabel")
		tick.Size = UDim2.fromScale(1, 1)
		tick.BackgroundTransparency = 1
		tick.TextColor3 = isOn and th.inkOnAccent or PAL.Sub
		tick.Font = Enum.Font.GothamBold
		tick.TextSize = 9.5
		tick.Text = isOn and "ON" or "OFF"
		tick.ZIndex = 56
		tick.Parent = sq

		onConn(row.MouseButton1Click:Connect(onToggle))
	end

	local function addSelectorRow(labelTxt, valTxt, orderIdx, onStep)
		local th = getTheme()
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 33)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(0.56, -10, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = row

		local vLbl = Instance.new("TextLabel")
		vLbl.Position = UDim2.new(0.54, 0, 0, 0)
		vLbl.Size = UDim2.new(0.46, -24, 1, 0)
		vLbl.BackgroundTransparency = 1
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.TextColor3 = th.accent
		vLbl.Font = Enum.Font.GothamBold
		vLbl.TextSize = 10.5
		vLbl.Text = tostring(valTxt)
		vLbl.TextTruncate = Enum.TextTruncate.AtEnd
		vLbl.ZIndex = 55
		sharp(vLbl)
		vLbl.Parent = row

		local arr = Instance.new("TextLabel")
		arr.Position = UDim2.new(1, -18, 0, 0)
		arr.Size = UDim2.fromOffset(14, 33)
		arr.BackgroundTransparency = 1
		arr.TextColor3 = PAL.Text
		arr.Font = Enum.Font.GothamBold
		arr.TextSize = 13
		arr.Text = ">"
		arr.ZIndex = 55
		sharp(arr)
		arr.Parent = row

		onConn(row.MouseButton1Click:Connect(onStep))
	end

	local function addValueBoxRow(labelTxt, valTxt, orderIdx, onClick)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = PAL.Row
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -128, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = row

		local box = Instance.new("TextButton")
		box.Position = UDim2.new(1, -116, 0.5, -11)
		box.Size = UDim2.fromOffset(108, 22)
		box.BackgroundColor3 = PAL.RowAlt
		box.TextColor3 = PAL.Text
		box.Font = Enum.Font.GothamBold
		box.TextSize = 10.5
		box.Text = tostring(valTxt)
		box.ZIndex = 55
		sharp(box)
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
		onConn(box.MouseButton1Click:Connect(onClick))
	end

	local function addInputCardRow(titleTxt, phTxt, curVal, orderIdx, onChanged)
		local card = Instance.new("Frame")
		card.LayoutOrder = orderIdx
		card.Size = UDim2.new(1, 0, 0, 52)
		card.BackgroundColor3 = PAL.Row
		card.ZIndex = 54
		card.Parent = contentScroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 4)
		lbl.Size = UDim2.new(1, -20, 0, 16)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10.5
		lbl.Text = titleTxt
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = card

		local tb = Instance.new("TextBox")
		tb.Position = UDim2.fromOffset(10, 23)
		tb.Size = UDim2.new(1, -20, 0, 23)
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
		local pad = Instance.new("UIPadding", tb)
		pad.PaddingLeft = UDim.new(0, 6)
		onConn(tb.FocusLost:Connect(function()
			if onChanged then onChanged(tb.Text) end
			saveConfig()
		end))
	end

	local function addStatusLineRow(txt, orderIdx)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = PAL.Row
		row.ZIndex = 54
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -16, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10.5
		lbl.Text = txt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 55
		sharp(lbl)
		lbl.Parent = row
	end

	local function nextPreset(curVal)
		local i = table.find(SKILL_PRESETS, curVal) or 1
		return SKILL_PRESETS[(i % #SKILL_PRESETS) + 1]
	end

	local function buildAllEntries()
		local st = getWorldStatusText()
		return {
			{ tab = "FARMING", kind = "sec", title = "Deep Farm & Treo Farm" },
			{ tab = "FARMING", kind = "btn", label = "Safe Farm Preset (1-Tap All)", btn = "Apply", fn = function()
				applySafeFarmPreset(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Farm (Mob / Boss)", val = CFG.AutoFarmMobBoss, fn = function()
				CFG.AutoFarmMobBoss = not CFG.AutoFarmMobBoss; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Fast Farm Mode (Optimized)", sub = "Faster ring pull & tighter attack/quest cadence", val = CFG.FastFarmMode, fn = function()
				CFG.FastFarmMode = not CFG.FastFarmMode; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Farm Target Mode:", val = CFG.FarmTargetMode, fn = function()
				local i = table.find(FARM_TARGET_MODES, CFG.FarmTargetMode) or 1
				CFG.FarmTargetMode = FARM_TARGET_MODES[(i % #FARM_TARGET_MODES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Quest (Smart)", val = CFG.AutoQuest, fn = function()
				CFG.AutoQuest = not CFG.AutoQuest; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Bring Mob (Smooth Ring)", val = CFG.BringMob, fn = function()
				CFG.BringMob = not CFG.BringMob; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "box", label = "Bring Mob Radius", val = CFG.BringMobRadius, fn = function()
				local br = { 150, 220, 300, 380 }
				local i = table.find(br, CFG.BringMobRadius) or 2
				CFG.BringMobRadius = br[(i % #br) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Farm Position:", val = CFG.SelectMethodFarm, fn = function()
				local i = table.find(METHOD_FARM_LIST, CFG.SelectMethodFarm) or 1
				CFG.SelectMethodFarm = METHOD_FARM_LIST[(i % #METHOD_FARM_LIST) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "box", label = "Scan Distance", val = CFG.DistanceFarmAura, fn = function()
				local ds = { 450, 650, 1100, 1800 }
				local i = table.find(ds, CFG.DistanceFarmAura) or 2
				CFG.DistanceFarmAura = ds[(i % #ds) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Treo Farm Chuyen Sau (AFK Endurance)", sub = "Auto Anti-AFK + Auto Rejoin + Walk On Water + Anti-Lag", val = CFG.AFKEndurance, fn = function()
				applyAfkEnduranceMode(not CFG.AFKEndurance); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Anti Stuck Reset (35s)", val = CFG.AntiStuckReset, fn = function()
				CFG.AntiStuckReset = not CFG.AntiStuckReset; saveConfig(); renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Hop Find Katakuri", sub = "Auto hops server when Katakuri/Dough King/Cake Prince is absent", val = CFG.HopFindKatakuri, fn = function()
				CFG.HopFindKatakuri = not CFG.HopFindKatakuri; saveConfig(); renderPage(true)
			end },

			{ tab = "SET_FARM", kind = "sec", title = "All Skills & Mastery Automation" },
			{ tab = "SET_FARM", kind = "btn", label = "Set All Weapons To Z, X, C, V, F", btn = "All Z-F", fn = function()
				CFG.SkillMelee = "Z, X, C, V, F"
				CFG.SkillSword = "Z, X, C, V, F"
				CFG.SkillGun = "Z, X, C, V, F"
				CFG.SkillFruit = "Z, X, C, V, F"
				CFG.AutoUseAllSkills = true
				CFG.UseSkillsPlusM1 = true
				saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "sel", label = "Select Weapon:", val = CFG.SelectWeapon, fn = function()
				local i = table.find(SELECT_WEAPON_LIST, CFG.SelectWeapon) or 1
				CFG.SelectWeapon = SELECT_WEAPON_LIST[(i % #SELECT_WEAPON_LIST) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Mastery Focus", sub = "Prioritizes equipping selected weapon & rotating all skills for mastery", val = CFG.AutoMasteryFarm, fn = function()
				CFG.AutoMasteryFarm = not CFG.AutoMasteryFarm; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Buso Haki", val = CFG.AutoBuso, fn = function()
				CFG.AutoBuso = not CFG.AutoBuso; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Ken Haki", val = CFG.AutoKenHaki, fn = function()
				CFG.AutoKenHaki = not CFG.AutoKenHaki; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Use Skills + M1", val = CFG.UseSkillsPlusM1, fn = function()
				CFG.UseSkillsPlusM1 = not CFG.UseSkillsPlusM1; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Use All Skills (Cycle)", sub = "Rotates through all configured skill keys (Z, X, C, V, F)", val = CFG.AutoUseAllSkills, fn = function()
				CFG.AutoUseAllSkills = not CFG.AutoUseAllSkills; saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "sel", label = "Skills Melee:", val = CFG.SkillMelee, fn = function()
				CFG.SkillMelee = nextPreset(CFG.SkillMelee); saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "sel", label = "Skills Sword:", val = CFG.SkillSword, fn = function()
				CFG.SkillSword = nextPreset(CFG.SkillSword); saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "sel", label = "Skills Gun:", val = CFG.SkillGun, fn = function()
				CFG.SkillGun = nextPreset(CFG.SkillGun); saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "sel", label = "Skills Blox Fruit:", val = CFG.SkillFruit, fn = function()
				CFG.SkillFruit = nextPreset(CFG.SkillFruit); saveConfig(); renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Click", val = CFG.AutoClick, fn = function()
				CFG.AutoClick = not CFG.AutoClick; saveConfig(); renderPage(true)
			end },

			{ tab = "HAKI_STYLE", kind = "sec", title = "Auto Get Haki Color" },
			{ tab = "HAKI_STYLE", kind = "sel", label = "Select Haki Color:", val = CFG.SelectedHakiColor, fn = function()
				local i = table.find(HAKI_COLORS, CFG.SelectedHakiColor) or 1
				CFG.SelectedHakiColor = HAKI_COLORS[(i % #HAKI_COLORS) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HAKI_STYLE", kind = "btn", label = "Get & Equip Selected Color", btn = "Get", fn = function()
				tryUnlockOrEquipHakiColor(CFG.SelectedHakiColor, false)
			end },
			{ tab = "HAKI_STYLE", kind = "tog", label = "Auto Get Haki Color", sub = "Auto try buy/unlock and equip selected Haki color", val = CFG.AutoGetHakiColor, fn = function()
				CFG.AutoGetHakiColor = not CFG.AutoGetHakiColor; saveConfig(); renderPage(true)
			end },
			{ tab = "HAKI_STYLE", kind = "tog", label = "Auto Equip Haki Color", val = CFG.AutoEquipHakiColor, fn = function()
				CFG.AutoEquipHakiColor = not CFG.AutoEquipHakiColor; saveConfig(); renderPage(true)
			end },

			{ tab = "HAKI_STYLE", kind = "sec", title = "Fighting Styles (Vo)" },
			{ tab = "HAKI_STYLE", kind = "sel", label = "Select Fighting Style:", val = CFG.SelectedFightingStyle, fn = function()
				local i = table.find(FIGHTING_STYLES, CFG.SelectedFightingStyle) or 1
				CFG.SelectedFightingStyle = FIGHTING_STYLES[(i % #FIGHTING_STYLES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "HAKI_STYLE", kind = "btn", label = "Buy Selected Fighting Style", btn = "Buy", fn = function()
				buyFightingStyle(CFG.SelectedFightingStyle)
			end },
			{ tab = "HAKI_STYLE", kind = "btn", label = "Buy All Fighting Styles", btn = "Buy All", fn = function()
				buyAllFightingStyles()
			end },
			{ tab = "HAKI_STYLE", kind = "tog", label = "Auto Learn Fighting Style", sub = "Periodically try buying selected fighting style", val = CFG.AutoLearnFightingStyle, fn = function()
				CFG.AutoLearnFightingStyle = not CFG.AutoLearnFightingStyle; saveConfig(); renderPage(true)
			end },

			{ tab = "ITEMS_FRUIT", kind = "sec", title = "Auto Get Items & Materials" },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Get Items (Drops / Keys / Mats)", sub = "Auto collect nearby dropped items, keys, materials, prompts & chalice/fist", val = CFG.AutoGetItems, fn = function()
				CFG.AutoGetItems = not CFG.AutoGetItems; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "sel", label = "Item Filter Mode:", val = CFG.ItemFilterMode, fn = function()
				local i = table.find(ITEM_PRIORITY_MODES, CFG.ItemFilterMode) or 1
				CFG.ItemFilterMode = ITEM_PRIORITY_MODES[(i % #ITEM_PRIORITY_MODES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "btn", label = "Collect Items Now", btn = "Collect", fn = function()
				local _, _, r = getRig()
				if r then collectNearbyItems(r) end
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Collect Chests", val = CFG.AutoCollectChests, fn = function()
				CFG.AutoCollectChests = not CFG.AutoCollectChests; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto New World", val = CFG.AutoNewWorld, fn = function()
				CFG.AutoNewWorld = not CFG.AutoNewWorld; if CFG.AutoNewWorld then teleportSea(2) end; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Third World", val = CFG.AutoThirdWorld, fn = function()
				CFG.AutoThirdWorld = not CFG.AutoThirdWorld; if CFG.AutoThirdWorld then teleportSea(3) end; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "sec", title = "Devil Fruit & Raid" },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Teleport To Fruit", val = CFG.TeleportToFruit, fn = function()
				CFG.TeleportToFruit = not CFG.TeleportToFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Random Devil Fruit", val = CFG.RandomDevilFruit, fn = function()
				CFG.RandomDevilFruit = not CFG.RandomDevilFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Store Fruit", val = CFG.AutoStoreFruit, fn = function()
				CFG.AutoStoreFruit = not CFG.AutoStoreFruit; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Close Gacha UI", val = CFG.AutoCloseGachaUI, fn = function()
				CFG.AutoCloseGachaUI = not CFG.AutoCloseGachaUI; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "tog", label = "Auto Raid", val = CFG.AutoRaid, fn = function()
				CFG.AutoRaid = not CFG.AutoRaid; saveConfig(); renderPage(true)
			end },
			{ tab = "ITEMS_FRUIT", kind = "sel", label = "Fruit Sniper:", val = CFG.SniperFruitName, fn = function()
				local fruits = { "Dough-Dough", "Leopard-Leopard", "Dragon-Dragon", "Buddha-Buddha", "Portal-Portal" }
				local i = table.find(fruits, CFG.SniperFruitName) or 1
				CFG.SniperFruitName = fruits[(i % #fruits) + 1]; saveConfig(); renderPage(true)
			end },

			{ tab = "SEA_RACE", kind = "sec", title = "Auto Race V1 -> V2 -> V3 -> V4" },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Awaken V4 When Full", sub = "Automatically presses Y & triggers awakening when V4 meter is full", val = CFG.AutoAwakenV4Full, fn = function()
				CFG.AutoAwakenV4Full = not CFG.AutoAwakenV4Full; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Full Race V1 -> V2 -> V3 -> V4", sub = "Automatically runs V2, V3, Trial/V4 & Gear upgrades + item drops", val = CFG.AutoFullRaceV1ToV4, fn = function()
				CFG.AutoFullRaceV1ToV4 = not CFG.AutoFullRaceV1ToV4; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Race V1 -> V2", val = CFG.AutoRaceV2, fn = function()
				CFG.AutoRaceV2 = not CFG.AutoRaceV2; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Race V2 -> V3", val = CFG.AutoRaceV3, fn = function()
				CFG.AutoRaceV3 = not CFG.AutoRaceV3; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Trial & Race V4", val = CFG.AutoTrialDraco, fn = function()
				CFG.AutoTrialDraco = not CFG.AutoTrialDraco; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Buy & Upgrade Gear V4", val = CFG.AutoBuyGearDraco, fn = function()
				CFG.AutoBuyGearDraco = not CFG.AutoBuyGearDraco; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Upgrade Race Draco", val = CFG.AutoUpgradeRaceDraco, fn = function()
				CFG.AutoUpgradeRaceDraco = not CFG.AutoUpgradeRaceDraco; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Get & Upgrade Items", val = CFG.AutoGetUpgradeItems, fn = function()
				CFG.AutoGetUpgradeItems = not CFG.AutoGetUpgradeItems; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "sec", title = "Sea Event" },
			{ tab = "SEA_RACE", kind = "tog", label = "Auto Attack Sea Beast / TerrorShark", val = CFG.AutoSeaAttack, fn = function()
				CFG.AutoSeaAttack = not CFG.AutoSeaAttack; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "sel", label = "Select Zone:", val = CFG.SelectZone, fn = function()
				local i = table.find(ZONE_LIST, CFG.SelectZone) or 1
				CFG.SelectZone = ZONE_LIST[(i % #ZONE_LIST) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "sel", label = "Select Boat:", val = CFG.SelectBoat, fn = function()
				CFG.SelectBoat = (CFG.SelectBoat == "Beast Hunter") and "Lantern" or "Beast Hunter"; saveConfig(); renderPage(true)
			end },
			{ tab = "SEA_RACE", kind = "btn", label = "Buy Selected Boat", btn = "Buy", fn = function()
				commF("BuyBoat", CFG.SelectBoat)
			end },

			{ tab = "ESP", kind = "sec", title = "ESP (Player + Island + Fruit)" },
			{ tab = "ESP", kind = "sel", label = "ESP Color Mode:", val = CFG.ESPColorMode, fn = function()
				local i = table.find(ESP_COLOR_MODES, CFG.ESPColorMode) or 1
				CFG.ESPColorMode = ESP_COLOR_MODES[(i % #ESP_COLOR_MODES) + 1]
				saveConfig()
				local _, _, r = getRig()
				rebuildEspTargets(r and r.Position)
				renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Player", val = CFG.ESPPlayer, fn = function()
				CFG.ESPPlayer = not CFG.ESPPlayer; saveConfig(); local _, _, r = getRig(); rebuildEspTargets(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Island (Near 2500m)", val = CFG.ESPIsland, fn = function()
				CFG.ESPIsland = not CFG.ESPIsland; saveConfig(); local _, _, r = getRig(); rebuildEspTargets(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Fruit", val = CFG.ESPFruit, fn = function()
				CFG.ESPFruit = not CFG.ESPFruit; saveConfig(); local _, _, r = getRig(); rebuildEspTargets(r and r.Position); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Highlight Outline", val = CFG.ESPHighlight, fn = function()
				CFG.ESPHighlight = not CFG.ESPHighlight; saveConfig(); local _, _, r = getRig(); rebuildEspTargets(r and r.Position); renderPage(true)
			end },

			{ tab = "PVP", kind = "sec", title = "Target Lock & Skill Aim" },
			{ tab = "PVP", kind = "sel", label = "Target Player:", val = CFG.SelectedPlayerPVP, fn = function()
				local i = table.find(playerCandidates, CFG.SelectedPlayerPVP) or 1
				CFG.SelectedPlayerPVP = playerCandidates[(i % #playerCandidates) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "btn", label = "Refresh Player List", btn = "Refresh", fn = function()
				refreshPlayerList(); renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Keep Target Aim", sub = "Hold aim lock onto selected or nearest target", val = CFG.KeepTargetAim, fn = function()
				CFG.KeepTargetAim = not CFG.KeepTargetAim; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "sel", label = "Target Lock Mode:", val = CFG.AimLockMode, fn = function()
				local i = table.find(AIM_LOCK_MODES, CFG.AimLockMode) or 1
				CFG.AimLockMode = AIM_LOCK_MODES[(i % #AIM_LOCK_MODES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Skill Aim", sub = "Aim toward target based on active skill/weapon", val = CFG.SkillAim, fn = function()
				CFG.SkillAim = not CFG.SkillAim; saveConfig(); renderPage(true)
			end },
			{ tab = "PVP", kind = "sel", label = "Skill Aim Style:", val = CFG.SkillAimStyle, fn = function()
				local i = table.find(SKILL_AIM_STYLES, CFG.SkillAimStyle) or 1
				CFG.SkillAimStyle = SKILL_AIM_STYLES[(i % #SKILL_AIM_STYLES) + 1]; saveConfig(); renderPage(true)
			end },

			{ tab = "STATUS_SHOP", kind = "sec", title = "Full Moon V4 TP, Cam & Smart Hop V2" },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Auto Lock Camera On Moon", sub = "Smoothly aims camera toward the moon during Full Moon", val = CFG.AutoLockMoonCam, fn = function()
				CFG.AutoLockMoonCam = not CFG.AutoLockMoonCam; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Auto Race V3 On Mirage Moon", sub = "Triggers Race V3 ability when on Mirage Island during Full Moon", val = CFG.AutoRaceV3OnMirageMoon, fn = function()
				CFG.AutoRaceV3OnMirageMoon = not CFG.AutoRaceV3OnMirageMoon; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "sel", label = "Full Moon TP Target:", val = CFG.FullMoonTPTarget, fn = function()
				local i = table.find(FULL_MOON_TP_TARGETS, CFG.FullMoonTPTarget) or 1
				CFG.FullMoonTPTarget = FULL_MOON_TP_TARGETS[(i % #FULL_MOON_TP_TARGETS) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Auto TP Full Moon (Temple/Mirage)", sub = "Auto teleports to selected V4 destination when Full Moon is active", val = CFG.AutoTPFullMoon, fn = function()
				CFG.AutoTPFullMoon = not CFG.AutoTPFullMoon
				if CFG.AutoTPFullMoon and isFullMoonActive() then
					teleportToFullMoonTarget(CFG.FullMoonTPTarget, true)
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "TP Full Moon Target Now", btn = "TP Now", fn = function()
				teleportToFullMoonTarget(CFG.FullMoonTPTarget, true)
			end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Hop Server (Find Full Moon)", btn = "Moon Hop", fn = serverHopV2 },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Auto Hop Find Full Moon (V4)", sub = "Auto hops server when Full Moon is not active for V4 race trials", val = CFG.AutoHopFullMoon, fn = function()
				CFG.AutoHopFullMoon = not CFG.AutoHopFullMoon
				lastFullMoonHopClock = os.clock()
				saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "box", label = "Full Moon Hop Delay (s)", val = CFG.FullMoonHopDelay, fn = function()
				local i = table.find(FULL_MOON_DELAY_CHOICES, CFG.FullMoonHopDelay) or 2
				CFG.FullMoonHopDelay = FULL_MOON_DELAY_CHOICES[(i % #FULL_MOON_DELAY_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "sel", label = "Hop Priority Mode:", val = CFG.HopMode, fn = function()
				local i = table.find(HOP_MODE_LIST, CFG.HopMode) or 1
				CFG.HopMode = HOP_MODE_LIST[(i % #HOP_MODE_LIST) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "box", label = "Hop Min Players", val = CFG.HopMinPlayers, fn = function()
				local i = table.find(HOP_MIN_CHOICES, CFG.HopMinPlayers) or 1
				CFG.HopMinPlayers = HOP_MIN_CHOICES[(i % #HOP_MIN_CHOICES) + 1]
				if CFG.HopMinPlayers > CFG.HopMaxPlayers then
					CFG.HopMaxPlayers = math.min(12, CFG.HopMinPlayers + 3)
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "box", label = "Hop Max Players", val = CFG.HopMaxPlayers, fn = function()
				local i = table.find(HOP_MAX_CHOICES, CFG.HopMaxPlayers) or 2
				CFG.HopMaxPlayers = HOP_MAX_CHOICES[(i % #HOP_MAX_CHOICES) + 1]
				if CFG.HopMaxPlayers < CFG.HopMinPlayers then
					CFG.HopMinPlayers = math.max(0, CFG.HopMaxPlayers - 2)
				end
				saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Auto Hop If No Fruit", sub = "Hops server automatically if no fruit is found after delay", val = CFG.AutoHopNoFruit, fn = function()
				CFG.AutoHopNoFruit = not CFG.AutoHopNoFruit
				lastNoFruitCheckClock = os.clock()
				saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "box", label = "No Fruit Hop Delay (s)", val = CFG.NoFruitHopDelay, fn = function()
				local i = table.find(NO_FRUIT_DELAY_CHOICES, CFG.NoFruitHopDelay) or 2
				CFG.NoFruitHopDelay = NO_FRUIT_DELAY_CHOICES[(i % #NO_FRUIT_DELAY_CHOICES) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Skip Visited Servers", sub = "Avoids hopping back into previously joined JobIds", val = CFG.SkipVisitedServers, fn = function()
				CFG.SkipVisitedServers = not CFG.SkipVisitedServers; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "tog", label = "Queue On Teleport", val = CFG.QueueScriptOnHop, fn = function()
				CFG.QueueScriptOnHop = not CFG.QueueScriptOnHop; saveConfig(); renderPage(true)
			end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Clear Visited Server Cache", btn = "Clear", fn = function()
				table.clear(visitedServers)
				if game.JobId and #game.JobId > 0 then visitedServers[game.JobId] = true end
			end },
			{ tab = "STATUS_SHOP", kind = "sec", title = "Moon, V4 & Server Status" },
			{ tab = "STATUS_SHOP", kind = "info", text = "Moon: " .. st.moon .. " | Cam Lock: " .. (CFG.AutoLockMoonCam and "ON" or "OFF") },
			{ tab = "STATUS_SHOP", kind = "info", text = "Auto TP Moon: " .. (CFG.AutoTPFullMoon and ("ON -> " .. CFG.FullMoonTPTarget) or "OFF") .. " | V3 Mirage: " .. (CFG.AutoRaceV3OnMirageMoon and "ON" or "OFF") },
			{ tab = "STATUS_SHOP", kind = "info", text = "Auto V4 Awaken: " .. (CFG.AutoAwakenV4Full and "ON (Y)" or "OFF") .. " | Range: " .. tostring(CFG.HopMinPlayers) .. "-" .. tostring(CFG.HopMaxPlayers) .. "p" },
			{ tab = "STATUS_SHOP", kind = "info", text = "Timer: " .. st.timer .. " | Server: " .. st.serverTimer },
			{ tab = "STATUS_SHOP", kind = "info", text = "Next Chalice/Fist: " .. st.nextSpawn },
			{ tab = "STATUS_SHOP", kind = "info", text = "Levi: " .. st.levi .. " | Mirage: " .. st.mirage },
			{ tab = "STATUS_SHOP", kind = "info", text = "Prehistoric: " .. st.prehistoric },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Redeem All Codes", btn = "Redeem", fn = function()
				for _, code in ipairs({ "SUB2OFFICIALNOOBIE", "BIGNEWS", "THEGREATACE", "SUB2GAMERROBOT_EXP1", "FUDD10", "FUDD10_V2" }) do
					pcall(function()
						local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
						if rem and rem:FindFirstChild("Redeem") then rem.Redeem:InvokeServer(code) end
					end)
				end
			end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Teleport Old World", btn = "Go", fn = function() teleportSea(1) end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Teleport New World", btn = "Go", fn = function() teleportSea(2) end },
			{ tab = "STATUS_SHOP", kind = "btn", label = "Teleport Third Sea", btn = "Go", fn = function() teleportSea(3) end },

			{ tab = "LOCAL", kind = "sec", title = "Local Player" },
			{ tab = "LOCAL", kind = "tog", label = "Apply Custom Speed / Jump", val = CFG.ApplyMoveStats, fn = function()
				CFG.ApplyMoveStats = not CFG.ApplyMoveStats; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL", kind = "box", label = "WalkSpeed Value", val = CFG.WalkSpeedVal, fn = function()
				local sp = { 16, 32, 50, 75, 100 }
				local i = table.find(sp, CFG.WalkSpeedVal) or 1
				CFG.WalkSpeedVal = sp[(i % #sp) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL", kind = "box", label = "JumpPower Value", val = CFG.JumpPowerVal, fn = function()
				local jp = { 50, 75, 100, 140 }
				local i = table.find(jp, CFG.JumpPowerVal) or 1
				CFG.JumpPowerVal = jp[(i % #jp) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "LOCAL", kind = "btn", label = "Reset Character", btn = "Reset", fn = function()
				local c = player.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if h then pcall(function() h.Health = 0 end) end
			end },
			{ tab = "LOCAL", kind = "btn", label = "Stop Tween", btn = "Stop", fn = stopTweenNow },
			{ tab = "LOCAL", kind = "btn", label = "Floating Stop Tween", btn = CFG.ShowFloatingStopTween and "Hide" or "Show", fn = function()
				CFG.ShowFloatingStopTween = not CFG.ShowFloatingStopTween
				floatingStopBtn.Visible = CFG.ShowFloatingStopTween
				saveConfig()
				renderPage(true)
			end },

			{ tab = "WEBHOOK", kind = "sec", title = "Discord Webhook" },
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
				if CFG.NotiProfile then sendWebhookNotice("ARI Anime Hub Profile", "Player: " .. player.Name) end
				saveConfig()
				renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "sel", label = "Select Rarity Fruit:", val = CFG.SelectRarityFruit, fn = function()
				local i = table.find(RARITY_LIST, CFG.SelectRarityFruit) or 1
				CFG.SelectRarityFruit = RARITY_LIST[(i % #RARITY_LIST) + 1]; saveConfig(); renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Store Fruit", val = CFG.WebhookStoreFruit, fn = function()
				CFG.WebhookStoreFruit = not CFG.WebhookStoreFruit; saveConfig(); renderPage(true)
			end },

			{ tab = "SETTING", kind = "sec", title = "Config Auto-Save & Auto-Load" },
			{ tab = "SETTING", kind = "tog", label = "Auto Save Config", sub = "Automatically saves settings whenever changed", val = CFG.AutoSaveConfig, fn = function()
				CFG.AutoSaveConfig = not CFG.AutoSaveConfig; saveConfig(true); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Auto Load Config", sub = "Automatically loads saved config on script start", val = CFG.AutoLoadConfig, fn = function()
				CFG.AutoLoadConfig = not CFG.AutoLoadConfig; saveConfig(true); renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Save Config Now", btn = "Save", fn = function()
				saveConfig(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Load Config Now", btn = "Load", fn = function()
				loadConfig(true)
				applyThemeVisuals()
				local _, _, r = getRig()
				rebuildEspTargets(r and r.Position)
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Reset Default Config", btn = "Reset", fn = function()
				resetConfig()
				applyThemeVisuals()
				local _, _, r = getRig()
				rebuildEspTargets(r and r.Position)
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "sec", title = "Theme, Anti-Lag & System" },
			{ tab = "SETTING", kind = "sel", label = "UI Color Theme:", val = CFG.ThemeName, fn = function()
				local idx = 1
				for i, th in ipairs(THEMES) do
					if th.name == CFG.ThemeName then idx = i break end
				end
				CFG.ThemeName = THEMES[(idx % #THEMES) + 1].name
				saveConfig()
				applyThemeVisuals()
				local _, _, r = getRig()
				rebuildEspTargets(r and r.Position)
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Server Hop (Smart V2)", btn = "Hop V2", fn = serverHopV2 },
			{ tab = "SETTING", kind = "tog", label = "White Screen", val = CFG.WhiteScreen, fn = function()
				CFG.WhiteScreen = not CFG.WhiteScreen
				if CFG.WhiteScreen then CFG.BlackScreen = false end
				syncScreenOverlay(); saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Black Screen", val = CFG.BlackScreen, fn = function()
				CFG.BlackScreen = not CFG.BlackScreen
				if CFG.BlackScreen then CFG.WhiteScreen = false end
				syncScreenOverlay(); saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Remove Notifications", val = CFG.RemoveNotifications, fn = function()
				CFG.RemoveNotifications = not CFG.RemoveNotifications
				pcall(function()
					local nGui = playerGui:FindFirstChild("Notifications")
					if nGui then nGui.Enabled = not CFG.RemoveNotifications end
				end)
				saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Auto rejoin Disconnect", val = CFG.AutoRejoinDisconnect, fn = function()
				CFG.AutoRejoinDisconnect = not CFG.AutoRejoinDisconnect; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Boost Fps (Anti-Lag)", val = CFG.BoostFps, fn = function()
				CFG.BoostFps = not CFG.BoostFps
				if CFG.BoostFps then applyAntiLagVisuals() end
				saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Copy Config", btn = "Copy", fn = function()
				if type(setclipboard) == "function" then
					local enc = safeEncode(CFG)
					if enc then pcall(function() setclipboard(enc) end) end
				end
			end },
			{ tab = "SETTING", kind = "tog", label = "Walk On Water", val = CFG.WalkOnWater, fn = function()
				CFG.WalkOnWater = not CFG.WalkOnWater; saveConfig(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Anti AFK", val = CFG.AntiAFK, fn = function()
				CFG.AntiAFK = not CFG.AntiAFK; saveConfig(); renderPage(true)
			end },
		}
	end

	local function fitScreen()
		local cam = workspace and workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = math.clamp(vp.X - 48, 360, 560)
		local h = math.clamp(vp.Y - 76, 230, 330)
		mainFrame.Size = UDim2.fromOffset(w, h)
		leftSide.Size = UDim2.new(0, math.clamp(math.floor(w * 0.32), 135, 175), 1, -38)
		rightSide.Position = UDim2.fromOffset(leftSide.Size.X.Offset + 14, 30)
		rightSide.Size = UDim2.new(1, -(leftSide.Size.X.Offset + 22), 1, -38)
	end

	renderPage = function(preserveScroll)
		if isUnloaded then return end
		pcall(function()
			fitScreen()
			mainFrame.Visible = true
			leftSide.Visible = true
			rightSide.Visible = true
			contentScroll.Visible = true
			tabListScroll.Visible = true

			local th = getTheme()
			local prevY = preserveScroll and contentScroll.CanvasPosition.Y or 0
			local q = string.lower(string.gsub(searchInput.Text or "", "^%s*(.-)%s*$", "%1"))
			local searching = #q > 0

			for id, tb in pairs(tabBtns) do
				local active = (id == activeTabId) and not searching
				tb.btn.BackgroundTransparency = active and 0 or 1
				tb.btn.BackgroundColor3 = PAL.RowAlt
				tb.btn.TextColor3 = active and th.accent or PAL.Text
				tb.bar.BackgroundColor3 = th.accent
				tb.bar.Visible = active
			end

			local curTabObj = nil
			for _, t in ipairs(TABS) do if t.id == activeTabId then curTabObj = t break end end
			rightTitle.Text = searching and ("Search: " .. q) or (curTabObj and curTabObj.title or activeTabId)

			clearContent()
			local okBuild, all = pcall(buildAllEntries)
			if not okBuild or type(all) ~= "table" then
				addStatusLineRow("Error building entries, retrying...", 1)
				return
			end

			local idx = 1
			for _, item in ipairs(all) do
				local match = searching
					and (string.find(string.lower(item.label or item.text or item.title or ""), q, 1, true) ~= nil)
					or (item.tab == activeTabId)
				if match then
					if item.kind == "sec" then
						addSectionBar(item.title, idx); idx = idx + 1
					elseif item.kind == "btn" then
						addClickBtnRow(item.label, item.btn, idx, item.fn); idx = idx + 1
					elseif item.kind == "tog" then
						addToggleRow(item.label, item.sub, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "sel" then
						addSelectorRow(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "box" then
						addValueBoxRow(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "input" then
						addInputCardRow(item.title, item.ph, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "info" then
						addStatusLineRow(item.text, idx); idx = idx + 1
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
		b.Name = "Tab_" .. t.id
		b.LayoutOrder = i
		b.Size = UDim2.new(1, 0, 0, 28)
		b.BackgroundTransparency = 1
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = PAL.Text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10.5
		b.Text = t.title
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 54
		sharp(b)
		b.Parent = tabListScroll
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		local pad = Instance.new("UIPadding", b)
		pad.PaddingLeft = UDim.new(0, 10)

		local bar = Instance.new("Frame")
		bar.Position = UDim2.new(0, -7, 0.5, -7)
		bar.Size = UDim2.fromOffset(3, 14)
		bar.BorderSizePixel = 0
		bar.Visible = false
		bar.ZIndex = 55
		bar.Parent = b
		Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

		onConn(b.MouseButton1Click:Connect(function()
			activeTabId = t.id
			if searchInput.Text ~= "" then searchInput.Text = "" end
			renderPage(false)
		end))
		tabBtns[t.id] = { btn = b, bar = bar }
	end
	tabListScroll.CanvasSize = UDim2.fromOffset(0, (#TABS * 30) + 8)

	fitScreen()

	local bDragging, bMoved, bStart, bPosStart = false, false, Vector2.zero, UDim2.new()
	onConn(chibiBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			bDragging, bMoved = true, false
			bStart = Vector2.new(inp.Position.X, inp.Position.Y)
			bPosStart = chibiBtn.Position
		end
	end))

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
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement then
				local cur = Vector2.new(inp.Position.X, inp.Position.Y)
				if bDragging then
					local d = cur - bStart
					if d.Magnitude > 7 then
						bMoved = true
						chibiBtn.Position = UDim2.fromOffset(math.clamp(bPosStart.X.Offset + d.X, 6, 900), math.clamp(bPosStart.Y.Offset + d.Y, 6, 600))
					end
				elseif mDragging then
					local d = cur - mStart
					mainFrame.AnchorPoint = Vector2.new(0, 0)
					local absX = (mPosStart.X.Scale * (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280)) + mPosStart.X.Offset + d.X
					local absY = (mPosStart.Y.Scale * (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720)) + mPosStart.Y.Offset + d.Y
					mainFrame.Position = UDim2.fromOffset(math.clamp(absX, 8, 950), math.clamp(absY, 8, 620))
				end
			end
		end))
		onConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				if bDragging then
					bDragging = false
					if not bMoved then
						mainFrame.Visible = not mainFrame.Visible
						if mainFrame.Visible then renderPage(true) end
					end
				end
				mDragging = false
			end
		end))
	end

	if GuiService then
		onConn(GuiService.ErrorMessageChanged:Connect(function()
			if not isUnloaded and (CFG.AutoRejoinDisconnect or CFG.AFKEndurance) then
				triggerRejoin()
			end
		end))
	end

	onConn(reloadBtn.MouseButton1Click:Connect(function()
		applyThemeVisuals()
		renderPage(false)
	end))
	onConn(hideBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end))
	onConn(searchInput:GetPropertyChangedSignal("Text"):Connect(function() renderPage(false) end))
	if Players then
		onConn(Players.PlayerAdded:Connect(refreshPlayerList))
		onConn(Players.PlayerRemoving:Connect(refreshPlayerList))
	end

	if VirtualUser then
		onConn(player.Idled:Connect(function()
			if not isUnloaded and (CFG.AntiAFK or CFG.AFKEndurance) then
				pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
			end
		end))
	end

	if RunService then
		onConn(RunService.Heartbeat:Connect(function()
			if isUnloaded then return end
			pcall(function()
				local now = os.clock()
				pulseAntiAfk(now)
				local c, h, r = getRig()
				if c and h and r then
					if not lastAnchorPos then
						lastAnchorPos = r.Position
						lastMoveClock = now
					elseif (r.Position - lastAnchorPos).Magnitude > 6 then
						lastAnchorPos = r.Position
						lastMoveClock = now
					elseif CFG.AntiStuckReset and CFG.AutoFarmMobBoss and (now - lastMoveClock) >= 35 then
						lastMoveClock = now
						lastAnchorPos = r.Position
						pcall(function() h.Health = 0 end)
					end

					local moonActiveNow = isFullMoonActive()
					if moonActiveNow then
						if CFG.AutoTPFullMoon then
							teleportToFullMoonTarget(CFG.FullMoonTPTarget, false)
						end
						if CFG.AutoLockMoonCam then
							lockCameraOnMoon(r.Position)
						end
						if CFG.AutoRaceV3OnMirageMoon and isNearMirageIsland(r.Position) and (now - lastMirageRaceV3Clock) >= 12 then
							lastMirageRaceV3Clock = now
							triggerRaceV3Ability()
						end
					end

					if CFG.AutoAwakenV4Full and (now - lastAwakenV4Clock) >= 6 and isRaceV4MeterFull(c) then
						lastAwakenV4Clock = now
						triggerRaceV4Awakening()
					end

					if CFG.HopFindKatakuri and (now - lastKatakuriHopClock) >= 8 then
						lastKatakuriHopClock = now
						if not hasKatakuriPresent() then
							serverHopV2()
						end
					elseif CFG.AutoHopFullMoon then
						if moonActiveNow then
							lastFullMoonHopClock = now
						else
							local moonDelay = tonumber(CFG.FullMoonHopDelay) or 10
							local baseMoonT = math.max(serverEnterClock, lastFullMoonHopClock)
							if (now - baseMoonT) >= moonDelay then
								lastFullMoonHopClock = now
								serverHopV2()
							end
						end
					elseif CFG.AutoHopNoFruit then
						local fruitObj = findSpawnedFruitInWorld()
						if fruitObj then
							lastNoFruitCheckClock = now
							if fruitObj.part then
								pcall(function() r.CFrame = fruitObj.part.CFrame + Vector3.new(0, 2, 0) end)
							end
						else
							local delaySec = tonumber(CFG.NoFruitHopDelay) or 12
							local baseT = math.max(serverEnterClock, lastNoFruitCheckClock)
							if (now - baseT) >= delaySec then
								lastNoFruitCheckClock = now
								serverHopV2()
							end
						end
					else
						lastFullMoonHopClock = now
						lastNoFruitCheckClock = now
					end

					if (now - lastEspDistClock) >= 0.16 then
						lastEspDistClock = now
						tickEspDistances(r.Position)
					end
					if (now - lastEspScanClock) >= 0.65 then
						lastEspScanClock = now
						rebuildEspTargets(r.Position)
					end

					ensureKen(now)

					if (CFG.AutoGetHakiColor or CFG.AutoEquipHakiColor) and (now - lastHakiColorClock) >= 6 then
						lastHakiColorClock = now
						tryUnlockOrEquipHakiColor(CFG.SelectedHakiColor, not CFG.AutoGetHakiColor)
					end

					if CFG.AutoLearnFightingStyle and (now - lastStyleLearnClock) >= 8 then
						lastStyleLearnClock = now
						buyFightingStyle(CFG.SelectedFightingStyle)
					end

					if (CFG.AutoFullRaceV1ToV4 or CFG.AutoRaceV2 or CFG.AutoRaceV3 or CFG.AutoUpgradeRaceDraco or CFG.AutoTrialDraco or CFG.AutoBuyGearDraco or CFG.AutoGetUpgradeItems) and (now - lastRaceUpClock) >= 3.0 then
						lastRaceUpClock = now
						runRaceUpgradeStep(c, r)
					end

					local itemInterval = CFG.FastFarmMode and 0.75 or 1.2
					if CFG.AutoGetItems and (now - lastItemGetClock) >= itemInterval then
						lastItemGetClock = now
						collectNearbyItems(r)
					end

					if CFG.ApplyMoveStats then
						pcall(function()
							h.WalkSpeed = CFG.WalkSpeedVal
							h.JumpPower = CFG.JumpPowerVal
						end)
					end

					local aimActive = CFG.KeepTargetAim or CFG.SkillAim
					if aimActive then
						local tpChar = findTargetPlayer()
						local tpRoot = tpChar and tpChar:FindFirstChild("HumanoidRootPart")
						if tpRoot then
							applyTargetAndSkillAim(c, r, tpChar, tpRoot, now)
						end
					elseif CFG.AutoFarmMobBoss then
						ensureBuso(c, now)
						local qInterval = CFG.FastFarmMode and 1.5 or 2.5
						if (now - lastQuestClock) >= qInterval then
							lastQuestClock = now
							tryAutoQuest(r)
						end
						equipPreferredWeapon(c, h)
						local target = findNearestEnemy(CFG.DistanceFarmAura)
						if target then
							local tr = target:FindFirstChild("HumanoidRootPart")
							if tr then
								local off = Vector3.new(0, 7, 0)
								if CFG.SelectMethodFarm == "Behind" then off = -tr.CFrame.LookVector * 6
								elseif CFG.SelectMethodFarm == "Below" then off = Vector3.new(0, -7, 0) end
								local anchor = tr.Position + off
								pcall(function()
									r.AssemblyLinearVelocity = Vector3.zero
									r.CFrame = r.CFrame:Lerp(CFrame.lookAt(anchor, tr.Position), CFG.FastFarmMode and 0.86 or 0.72)
								end)
								bringNearbyMobsSmooth(anchor, target, now)
							end
							local atkInterval = CFG.FastFarmMode and 0.1 or 0.16
							if (now - lastFarmAttackClock) >= atkInterval then
								lastFarmAttackClock = now
								local tool = c:FindFirstChildOfClass("Tool")
								if tool then pcall(function() tool:Activate() end) end
							end
							local skInterval = CFG.FastFarmMode and 0.45 or 0.7
							if (CFG.UseSkillsPlusM1 or CFG.AutoUseAllSkills or CFG.AutoMasteryFarm) and (now - lastSkillClock) >= skInterval then
								lastSkillClock = now
								local keys = getConfiguredSkillKeys()
								if #keys > 0 then
									if CFG.AutoUseAllSkills or CFG.AutoMasteryFarm then
										local kc = keys[((skillCycleIndex - 1) % #keys) + 1]
										skillCycleIndex = skillCycleIndex + 1
										tapKey(kc)
									else
										tapKey(keys[1])
									end
								end
							end
						end
					end

					if CFG.AutoSeaAttack and (now - lastFarmAttackClock) >= 0.24 then
						local sbFolder = workspace:FindFirstChild("SeaBeasts")
						if sbFolder then
							for _, sb in ipairs(sbFolder:GetChildren()) do
								local part = sb:FindFirstChildWhichIsA("BasePart")
								if part and (part.Position - r.Position).Magnitude <= 900 then
									lastFarmAttackClock = now
									equipPreferredWeapon(c, h)
									pcall(function() r.CFrame = r.CFrame:Lerp(CFrame.lookAt(part.Position + Vector3.new(0, 25, 0), part.Position), 0.65) end)
									local tool = c:FindFirstChildOfClass("Tool")
									if tool then pcall(function() tool:Activate() end) end
									break
								end
							end
						end
					end

					if CFG.AutoRaid and (now - lastRaidClock) >= 1.8 then
						lastRaidClock = now
						pcall(function()
							commF("RaidsNpc", "Start")
							local map = workspace:FindFirstChild("Map")
							if map then
								for _, desc in ipairs(map:GetChildren()) do
									if string.find(string.lower(desc.Name), "raid", 1, true) then
										local p = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart")
										if p then r.CFrame = r.CFrame:Lerp(p.CFrame + Vector3.new(0, 4, 0), 0.65); break end
									end
								end
							end
						end)
					end

					if CFG.AutoCollectChests and (now - lastChestClock) >= 0.75 then
						lastChestClock = now
						for _, obj in ipairs(workspace:GetChildren()) do
							if string.find(string.lower(obj.Name), "chest", 1, true) then
								local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
								if p and (p.Position - r.Position).Magnitude <= 1400 then
									pcall(function() r.CFrame = p.CFrame + Vector3.new(0, 2, 0) end)
									break
								end
							end
						end
					end

					if CFG.TeleportToFruit and (now - lastCollectClock) >= 1.0 then
						lastCollectClock = now
						for _, obj in ipairs(workspace:GetChildren()) do
							if obj:IsA("Tool") and string.find(string.lower(obj.Name), "fruit", 1, true) then
								local hdl = obj:FindFirstChild("Handle")
								if hdl then
									pcall(function() r.CFrame = hdl.CFrame + Vector3.new(0, 2, 0) end)
									break
								end
							end
						end
					end

					if CFG.AutoClick and (now - lastClickClock) >= 0.14 then
						lastClickClock = now
						local tool = c:FindFirstChildOfClass("Tool")
						if tool then pcall(function() tool:Activate() end) end
					end

					if CFG.WalkOnWater and (now - lastWaterClock) >= 0.16 then
						lastWaterClock = now
						pcall(function()
							local minB = Vector3.new(math.floor((r.Position.X - 2)/4)*4, math.floor((r.Position.Y - 12)/4)*4, math.floor((r.Position.Z - 2)/4)*4)
							local maxB = Vector3.new(math.floor((r.Position.X + 2)/4)*4, math.floor((r.Position.Y + 1)/4)*4, math.floor((r.Position.Z + 2)/4)*4)
							local reg = Region3.new(minB, maxB):ExpandToGrid(4)
							local mats = workspace.Terrain:ReadVoxels(reg, 4)
							local topY = nil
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
						end)
					end

					if (now - lastFruitClock) >= 2.5 then
						lastFruitClock = now
						if CFG.RandomDevilFruit then commF("Cousin", "Buy") end
						if CFG.AutoStoreFruit then
							local bp = player:FindFirstChildOfClass("Backpack")
							for _, bag in ipairs({ bp, c }) do
								if bag then
									for _, t in ipairs(bag:GetChildren()) do
										if t:IsA("Tool") and string.find(string.lower(t.Name), "fruit", 1, true) then
											local fn = string.gsub(t.Name, "%s*[Ff]ruit%s*", "")
											commF("StoreFruit", fn .. "-" .. fn, t)
											if CFG.WebhookStoreFruit and (now - lastWebhookClock) >= 5 then
												lastWebhookClock = now
												sendWebhookNotice("Stored Fruit", "Stored **" .. t.Name .. "** for **" .. player.Name .. "**")
											end
										end
									end
								end
							end
						end
					end
				end
			end)
		end))
	end

	_G.AriAnimeHubV3Cleanup = function()
		if isUnloaded then return end
		isUnloaded = true
		saveConfig()
		for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
		table.clear(conns)
		clearEsp()
		if waterPart then pcall(function() waterPart:Destroy() end) end
		if screenModeGui then pcall(function() screenModeGui:Destroy() end) end
		if gui then pcall(function() gui:Destroy() end) end
		_G.AriAnimeHubV3Cleanup = nil
	end

	local _, _, initRoot = getRig()
	applyThemeVisuals()
	renderPage(false)
	rebuildEspTargets(initRoot and initRoot.Position)
	print("[ARI Anime Hub V4.7 - Delta Ready]")
end)()
