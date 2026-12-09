-- ARI BANANA HUB V8.1 (NO-TOUCH-UI AUTO ATTACK + WIDE FLIGHT DAMAGE + NOCLIP)
return (function()
	local function srv(n)
		local ok, s = pcall(function() return game:GetService(n) end)
		return ok and s or nil
	end

	local Players = srv("Players")
	local RunService = srv("RunService")
	local UserInputService = srv("UserInputService")
	local ReplicatedStorage = srv("ReplicatedStorage")
	local VirtualUser = srv("VirtualUser")
	local Lighting = srv("Lighting")
	local TeleportService = srv("TeleportService")
	local GuiService = srv("GuiService")
	local CoreGui = srv("CoreGui")

	local player = Players and Players.LocalPlayer
	if not player and Players then pcall(function() player = Players.PlayerAdded:Wait() end) end
	if not player then return end

	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then pcall(function() playerGui = player:WaitForChild("PlayerGui", 6) end) end
	if not playerGui then return end

	local function getGuiRoot()
		if CoreGui then
			local ok, cg = pcall(function() return gethui and gethui() or CoreGui end)
			if ok and cg then return cg end
		end
		return playerGui
	end

	local guiRoot = getGuiRoot()

	for _, name in ipairs({ "AriBananaHubV81Gui", "AriBananaHubV80Gui", "AriBananaHubV79Gui", "AriBananaHubV78Gui", "AriBananaHubV77Gui", "AriBananaHubV76Gui", "AriBananaHubV75Gui", "AriBananaHubV74Gui", "AriBananaHubV73Gui", "AriBananaHubV72Gui", "AriBananaHubV71Gui", "AriBananaHubV70Gui", "AriBananaHubV69Gui", "AriBananaHubV68Gui", "AriBananaHubV67Gui", "AriBananaHubV66Gui", "AriBananaHubV65Gui", "AriBananaHubV64Gui", "AriBananaHubV63Gui", "AriBananaHubV62Gui", "AriV62ScreenGui" }) do
		for _, root in ipairs({ playerGui, CoreGui, guiRoot }) do
			if root then
				local old = root:FindFirstChild(name)
				if old then pcall(function() old:Destroy() end) end
			end
		end
	end

	local isUnloaded = false
	local conns = {}
	local function track(c) if c then table.insert(conns, c) end return c end

	local CHEST_ISLAND_POINTS = {
		{ name = "Starter Pirate", pos = Vector3.new(1059, 16, 1545) },
		{ name = "Starter Marine", pos = Vector3.new(-2573, 7, 2046) },
		{ name = "Middle Town", pos = Vector3.new(-655, 8, 1435) },
		{ name = "Jungle", pos = Vector3.new(-1612, 37, 149) },
		{ name = "Pirate Village", pos = Vector3.new(-1140, 5, 3828) },
		{ name = "Desert", pos = Vector3.new(945, 7, 4373) },
		{ name = "Frozen Village", pos = Vector3.new(1348, 87, -1325) },
		{ name = "Marine Fortress", pos = Vector3.new(-4505, 21, 4260) },
		{ name = "Skylands Lower", pos = Vector3.new(-4895, 717, -2622) },
		{ name = "Skylands Upper", pos = Vector3.new(-7864, 5545, -379) },
		{ name = "Prison", pos = Vector3.new(4854, 6, 736) },
		{ name = "Colosseum", pos = Vector3.new(-1428, 7, -3014) },
		{ name = "Magma Village", pos = Vector3.new(-5231, 9, 8467) },
		{ name = "Underwater City", pos = Vector3.new(61164, 11, 1567) },
		{ name = "Fountain City", pos = Vector3.new(5127, 60, 4105) },
		{ name = "Kingdom of Rose / Cafe", pos = Vector3.new(-385, 73, 298) },
		{ name = "Green Zone", pos = Vector3.new(-2448, 73, -3211) },
		{ name = "Graveyard", pos = Vector3.new(-5411, 49, -712) },
		{ name = "Snow Mountain", pos = Vector3.new(1384, 427, -4576) },
		{ name = "Hot and Cold", pos = Vector3.new(-6027, 15, -5071) },
		{ name = "Cursed Ship", pos = Vector3.new(923, 125, 32853) },
		{ name = "Ice Castle", pos = Vector3.new(6148, 294, -6741) },
		{ name = "Forgotten Island", pos = Vector3.new(-3032, 317, -10075) },
		{ name = "Dark Arena", pos = Vector3.new(3780, 22, -3498) },
		{ name = "Port Town", pos = Vector3.new(-290, 44, 5580) },
		{ name = "Hydra Island", pos = Vector3.new(5228, 604, 345) },
		{ name = "Great Tree", pos = Vector3.new(2287, 25, -6496) },
		{ name = "Floating Turtle", pos = Vector3.new(-13274, 332, -7762) },
		{ name = "Mansion", pos = Vector3.new(-12463, 375, -7552) },
		{ name = "Haunted Castle", pos = Vector3.new(-9505, 142, 6055) },
		{ name = "Sea of Treats", pos = Vector3.new(-2066, 67, -12370) },
		{ name = "Tiki Outpost", pos = Vector3.new(-16220, 9, 439) },
	}

	local QUEST_PROGRESSION = {
		{ minLv = 1, qName = "BanditQuest1", qNum = 1, mob = "Bandit" },
		{ minLv = 10, qName = "JungleQuest", qNum = 1, mob = "Monkey" },
		{ minLv = 30, qName = "BuggyQuest1", qNum = 1, mob = "Pirate" },
		{ minLv = 60, qName = "DesertQuest", qNum = 1, mob = "Desert Bandit" },
		{ minLv = 90, qName = "SnowQuest", qNum = 1, mob = "Snow Bandit" },
		{ minLv = 120, qName = "MarineQuest2", qNum = 1, mob = "Chief Petty Officer" },
		{ minLv = 150, qName = "SkyQuest", qNum = 1, mob = "Sky Bandit" },
		{ minLv = 250, qName = "PrisonQuest", qNum = 1, mob = "Prisoner" },
		{ minLv = 450, qName = "ColosseumQuest", qNum = 1, mob = "Gladiator" },
		{ minLv = 625, qName = "MagmaQuest", qNum = 1, mob = "Military Soldier" },
		{ minLv = 700, qName = "Area1Quest", qNum = 1, mob = "Raider" },
		{ minLv = 875, qName = "Area2Quest", qNum = 1, mob = "Swan Pirate" },
		{ minLv = 1000, qName = "ZombieQuest", qNum = 1, mob = "Zombie" },
		{ minLv = 1500, qName = "PortQuest", qNum = 1, mob = "Pistol Billionaire" },
		{ minLv = 1900, qName = "HydraQuest", qNum = 1, mob = "Dragon Crew Warrior" },
		{ minLv = 2200, qName = "TikiQuest1", qNum = 1, mob = "Isle Outlaw" },
	}

	local NPC_GUIDE_DATA = {
		{ name = "Military Detective (S1)", info = "Mở đường S2 (Lv700) -> Nhận: Key Ice Admiral", tpLoc = "Prison" },
		{ name = "Experienced Captain (S1)", info = "Sang Second Sea -> Nhận: Dịch chuyển Sea 2", tpLoc = "Middle Town" },
		{ name = "King Red Head (S2)", info = "Nhiệm vụ mở S3 -> Nhận: Quest đánh rip_indra", tpLoc = "Colosseum" },
		{ name = "Mr. Captain (S2)", info = "Sang Third Sea -> Nhận: Dịch chuyển Sea 3", tpLoc = "Green Zone" },
		{ name = "Elite Hunter (S3)", info = "Săn Elite -> Nhận: Beli, Fragments, tiến độ đồ", tpLoc = "Mansion" },
		{ name = "Dark Step Teacher (S1)", info = "Dạy võ (150k Beli) -> Nhận: Dark Step", tpLoc = "Pirate Village" },
		{ name = "Water Kung Fu NPC (S1)", info = "Dạy võ (750k Beli) -> Nhận: Water Kung Fu", tpLoc = "Underwater City" },
		{ name = "Martial Arts Master (S2)", info = "Dạy võ (3M Beli) -> Nhận: Superhuman", tpLoc = "Snow Mountain" },
		{ name = "Phoeyu Reformed (S2)", info = "Dạy võ (2.5M+5k Frag) -> Nhận: Death Step", tpLoc = "Ice Castle" },
		{ name = "Sharkman NPC (S2)", info = "Dạy võ (2.5M+5k Frag) -> Nhận: Sharkman Karate", tpLoc = "Forgotten Island" },
		{ name = "Previous Hero (S3)", info = "Dạy võ (5M+5k Frag) -> Nhận: Elec Claw / Godhuman", tpLoc = "Floating Turtle" },
		{ name = "Shafi (S3)", info = "Dạy võ (5M+5k Frag) -> Nhận: Sanguine Art", tpLoc = "Tiki Outpost" },
		{ name = "Blox Fruit Dealer", info = "Mua trái theo stock -> Nhận: Trái ác quỷ", tpLoc = "Kingdom of Rose / Cafe" },
		{ name = "Fruit Gacha / Cousin", info = "Quay trái ngẫu nhiên -> Nhận: Trái vật lý random", tpLoc = "Kingdom of Rose / Cafe" },
		{ name = "Mysterious Scientist", info = "Vào Raid S2/S3 -> Nhận: Phòng Raid, Fragments, Awaken", tpLoc = "Hot and Cold" },
		{ name = "Blacksmith (S2/S3)", info = "Nâng cấp Kiếm/Súng -> Nhận: Tăng chỉ số vũ khí", tpLoc = "Kingdom of Rose / Cafe" },
		{ name = "Boat Dealer", info = "Mua/triệu hồi thuyền -> Nhận: Thuyền đi biển", tpLoc = "Port Town" },
	}

	local ITEM_QUEST_RECIPES = {
		["Cursed Dual Katana"] = {
			keywords = { "cursed dual katana", "cdk" },
			checkRemote = function(comm) return comm("CDKQuest", "Progress", "Check") end,
			fallbackLoc = "Haunted Castle",
			stepsText = "B1: Kiểm tra tiến độ CDK -> B2: Bỏ qua nếu đã có CDK -> B3: Bay xuyên tường đến Haunted Castle",
		},
		["Soul Guitar"] = {
			keywords = { "soul guitar" },
			checkRemote = function(comm) return comm("GuitarPuzzleProgress", "Check") end,
			fallbackLoc = "Haunted Castle",
			stepsText = "B1: Kiểm tra tiến độ Soul Guitar -> B2: Bỏ qua nếu đã có -> B3: Bay xuyên tường đến Haunted Castle",
		},
		["Yama"] = {
			keywords = { "yama" },
			checkRemote = function(comm) return comm("YamaQuest", "Check") end,
			fallbackLoc = "Hydra Island",
			stepsText = "B1: Kiểm tra Yama -> B2: Bỏ qua nếu đã có Yama -> B3: Bay xuyên tường đến Hydra Island",
		},
		["Tushita"] = {
			keywords = { "tushita" },
			checkRemote = function(comm) return comm("TushitaQuest", "Check") end,
			fallbackLoc = "Floating Turtle",
			stepsText = "B1: Kiểm tra Tushita -> B2: Bỏ qua nếu đã có Tushita -> B3: Bay xuyên tường đến Floating Turtle",
		},
		["Dropped Tool / Fruit"] = {
			keywords = {},
			checkRemote = nil,
			fallbackLoc = "Kingdom of Rose / Cafe",
			stepsText = "B1: Quét vật phẩm/trái rơi -> B2: Bỏ qua nếu không có -> B3: Bay xuyên tường tới nhặt",
		},
	}

	local TARGET_ITEM_CHOICES = {
		"Cursed Dual Katana",
		"Soul Guitar",
		"Yama",
		"Tushita",
		"Dropped Tool / Fruit",
	}

	local SPEED_PRESETS = { 240, 310, 380, 450 }
	local HITBOX_PRESETS = { 18, 24, 30 }

	local THEMES = {
		{ name = "Banana Gold", accent = Color3.fromRGB(250, 204, 21), ink = Color3.fromRGB(20, 16, 4) },
		{ name = "Maru Crimson", accent = Color3.fromRGB(255, 34, 62), ink = Color3.fromRGB(255, 250, 252) },
		{ name = "Cyan", accent = Color3.fromRGB(82, 224, 245), ink = Color3.fromRGB(10, 24, 30) },
		{ name = "Emerald", accent = Color3.fromRGB(78, 232, 152), ink = Color3.fromRGB(10, 26, 18) },
	}

	local WEAPON_CHOICES = { "Melee + Fruit + Sword", "Melee", "Fruit", "Sword" }
	local FARM_POS_CHOICES = { "Above", "Behind", "Below" }
	local MATERIAL_CHOICES = { "All Materials", "Ectoplasm", "Mystic Droplet", "Magma Ore", "Demonic Wisp", "Vampire Fang", "Dragon Scale", "Gunpowder", "Fish Tail", "Leather", "Scrap Metal" }

	local FIGHTING_STYLES = {
		{ name = "Dark Step", args = { "BlackLeg" }, loc = "Pirate Village", keys = { "dark step", "black leg" } },
		{ name = "Electro", args = { "Electro" }, loc = "Skylands Lower", keys = { "electro" } },
		{ name = "Water Kung Fu", args = { "WaterKungFu" }, loc = "Underwater City", keys = { "water kung fu" } },
		{ name = "Dragon Claw", args = { "DragonClaw" }, loc = "Green Zone", keys = { "dragon claw" } },
		{ name = "Superhuman", args = { "Superhuman" }, loc = "Snow Mountain", keys = { "superhuman" } },
		{ name = "Death Step", args = { "DeathStep" }, loc = "Ice Castle", keys = { "death step" } },
		{ name = "Sharkman Karate", args = { "SharkmanKarate" }, loc = "Forgotten Island", keys = { "sharkman karate" } },
		{ name = "Electric Claw", args = { "ElectricClaw" }, loc = "Floating Turtle", keys = { "electric claw" } },
		{ name = "Dragon Talon", args = { "DragonTalon" }, loc = "Floating Turtle", keys = { "dragon talon" } },
		{ name = "Godhuman", args = { "Godhuman" }, loc = "Floating Turtle", keys = { "godhuman" } },
		{ name = "Sanguine Art", args = { "SanguineArt" }, loc = "Tiki Outpost", keys = { "sanguine art" } },
	}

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

	local CFG = {
		ThemeName = "Banana Gold",
		WalkSpeedVal = 85,
		ChangeWalkSpeed = false,
		WalkOnWater = true,

		SelectWeapon = "Melee + Fruit + Sword",
		AutoM1Cycle = true,
		BigMobHitbox = true,
		MobHitboxSize = 24,
		FlightDamageReach = 32,
		NoAttackAnim = true,
		AutoBuso = true,
		AutoKen = true,
		BringMobCount = 4,
		BringMob = true,
		FastTweenSpeed = 310,
		HoverHeight = 3.8,

		SelectMethodFarm = "Above",
		DistanceFarmAura = 5000,
		AutoQuest = true,
		StartFarm = false,
		SelectMaterial = "Ectoplasm",
		FarmMaterial = false,

		AutoSeaAttack = false,
		AutoSailSpawnEvent = false,
		BoatSpeedVal = 280,

		AutoBuyAllFightingStyle = false,
		SelectedStyleToBuy = "Godhuman",
		AutoBuySelectedStyle = false,

		SelectedTargetItem = "Cursed Dual Katana",
		AutoGetTargetItem = false,
		AutoCollectChests = false,

		FixLag = false,
		WhiteScreen = false,
		BlackScreen = false,
		AutoRejoinDisconnect = false,
		AntiAFK = true,
	}

	local lastStepSummary = "Idle"
	local lastDestSummary = "None"
	local destLabels = {}
	local stepLabels = {}

	local function refreshStatusLabels()
		for _, lbl in ipairs(destLabels) do
			if lbl and lbl.Parent then lbl.Text = "Destination: " .. lastDestSummary end
		end
		for _, lbl in ipairs(stepLabels) do
			if lbl and lbl.Parent then lbl.Text = "Step: " .. lastStepSummary end
		end
	end

	local function setDestination(label, pos, rootPart)
		if not label then
			lastDestSummary = "None"
			refreshStatusLabels()
			return
		end
		if pos and rootPart then
			local dist = math.floor((pos - rootPart.Position).Magnitude)
			lastDestSummary = string.format("%s (%d studs)", tostring(label), dist)
		else
			lastDestSummary = tostring(label)
		end
		refreshStatusLabels()
	end

	local function runSteps(steps)
		for _, st in ipairs(steps) do
			local shouldSkip = false
			if st.skipWhen then
				local okSkip, resSkip = pcall(st.skipWhen)
				shouldSkip = (okSkip and resSkip == true)
			end
			if not shouldSkip then
				lastStepSummary = st.name or "Step"
				refreshStatusLabels()
				local okAct, consume = pcall(st.action)
				if okAct and consume == true then
					return true
				end
			end
		end
		return false
	end

	local fixLagAppliedOnce = false
	local lastFixLagSweep = 0
	local optimizedSet = setmetatable({}, { __mode = "k" })

	local function optimizeInstance(obj)
		if not obj or optimizedSet[obj] then return end
		optimizedSet[obj] = true
		pcall(function()
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.SmoothPlastic
				obj.Reflectance = 0
				if obj:IsA("MeshPart") then obj.TextureID = "" end
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
				obj.Enabled = false
			elseif obj:IsA("Explosion") then
				obj.Visible = false
			elseif obj:IsA("PostEffect") or obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect") or obj:IsA("DepthOfFieldEffect") or obj:IsA("ColorCorrectionEffect") then
				obj.Enabled = false
			end
		end)
	end

	local function runFixLag(forceFull)
		if not CFG.FixLag then return end
		pcall(function()
			if Lighting then
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 1e9
				Lighting.Brightness = 1.5
				pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
				pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
				pcall(function()
					if sethiddenproperty then sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility) end
				end)
				for _, ch in ipairs(Lighting:GetChildren()) do optimizeInstance(ch) end
			end
			if workspace.Terrain then
				workspace.Terrain.WaterWaveSize = 0
				workspace.Terrain.WaterWaveSpeed = 0
				workspace.Terrain.WaterReflectance = 0
				workspace.Terrain.WaterTransparency = 0.2
			end
			if forceFull or not fixLagAppliedOnce then
				fixLagAppliedOnce = true
				for _, d in ipairs(workspace:GetDescendants()) do
					if not d:IsDescendantOf(player.Character) then optimizeInstance(d) end
				end
			else
				local enemies = workspace:FindFirstChild("Enemies")
				if enemies then
					for _, d in ipairs(enemies:GetDescendants()) do optimizeInstance(d) end
				end
			end
		end)
	end

	local function getTheme()
		for _, th in ipairs(THEMES) do if th.name == CFG.ThemeName then return th end end
		return THEMES[1]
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

	local function getRig()
		if isUnloaded or not player then return nil, nil, nil end
		local c = player.Character
		if not c then return nil, nil, nil end
		local h = c:FindFirstChildOfClass("Humanoid")
		local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")
		if not h or not r or h.Health <= 0 then return nil, nil, nil end
		return c, h, r
	end

	local function isAlive(m)
		if not m or not m.Parent then return false end
		local h = m:FindFirstChildOfClass("Humanoid")
		return h ~= nil and h.Health > 0
	end

	local function cleanMobName(n)
		local s = tostring(n or "")
		s = string.gsub(s, "%s*%[.-%]", "")
		s = string.gsub(s, "^%s*(.-)%s*$", "%1")
		return string.lower(s)
	end

	local function playerOwnsItem(keywords, c)
		if not keywords or #keywords == 0 then return false end
		local bp = player:FindFirstChildOfClass("Backpack")
		for _, cont in ipairs({ c, bp }) do
			if cont then
				for _, it in ipairs(cont:GetChildren()) do
					if it:IsA("Tool") then
						local low = string.lower(it.Name .. " " .. tostring(it.ToolTip or ""))
						for _, kw in ipairs(keywords) do
							if string.find(low, kw, 1, true) then return true end
						end
					end
				end
			end
		end
		return false
	end

	local function hasFightingStyle(st, c)
		return playerOwnsItem(st.keys or {}, c)
	end

	local hoverVel, hoverGyro = nil, nil
	local isHovering = false
	local isNoClip = false
	local waterPart = nil
	local lastAttack = 0
	local lastHitPacket = 0
	local lastBring = 0
	local lastQuest = 0
	local lastActionTick = 0
	local lastItemCheck = 0
	local lastWater = 0
	local lastLabelSync = 0
	local lastWeaponSwitch = 0
	local m1CycleOrder = { "Melee", "Fruit", "Sword" }
	local m1CycleIdx = 1
	local styleBuyIdx = 1
	local chestIslandIdx = 1
	local lastChestScan = 0
	local cachedChestPart = nil
	local lastRejoin = 0
	local sailAngle = 0

	local originalPartSizes = setmetatable({}, { __mode = "k" })
	local activeHitboxMobs = {}

	local function restoreMobHitbox(mob)
		if not mob then return end
		for _, partName in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso" }) do
			local p = mob:FindFirstChild(partName)
			if p and p:IsA("BasePart") and originalPartSizes[p] then
				pcall(function()
					p.Size = originalPartSizes[p]
					p.CanCollide = false
				end)
			end
		end
	end

	local function restoreAllMobHitboxes()
		for m, _ in pairs(activeHitboxMobs) do
			restoreMobHitbox(m)
		end
		for p, origSize in pairs(originalPartSizes) do
			if p and p.Parent and origSize then
				pcall(function()
					p.Size = origSize
					p.CanCollide = false
				end)
			end
		end
		activeHitboxMobs = {}
	end

	local function syncMobHitbox(keepSet)
		if not CFG.BigMobHitbox then
			restoreAllMobHitboxes()
			return
		end
		for m, _ in pairs(activeHitboxMobs) do
			if (not keepSet or not keepSet[m]) or not isAlive(m) then
				restoreMobHitbox(m)
				activeHitboxMobs[m] = nil
			end
		end
		if not keepSet then return end
		local sz = math.clamp(tonumber(CFG.MobHitboxSize) or 24, 10, 36)
		local vec = Vector3.new(sz, sz, sz)
		for m, _ in pairs(keepSet) do
			if m and isAlive(m) then
				activeHitboxMobs[m] = true
				for _, partName in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso" }) do
					local p = m:FindFirstChild(partName)
					if p and p:IsA("BasePart") then
						if not originalPartSizes[p] then
							originalPartSizes[p] = p.Size
						end
						pcall(function()
							p.CanCollide = false
							p.Size = vec
						end)
					end
				end
			end
		end
	end

	local function clearHover(h)
		if hoverVel then pcall(function() hoverVel:Destroy() end); hoverVel = nil end
		if hoverGyro then pcall(function() hoverGyro:Destroy() end); hoverGyro = nil end
		if h then pcall(function() h.PlatformStand = false end) end
		isHovering = false
	end

	local function applyNoClipToCharacter(c, enabled)
		if not c then return end
		pcall(function()
			for _, obj in ipairs(c:GetDescendants()) do
				if obj:IsA("BasePart") then
					obj.CanCollide = not enabled
				end
			end
		end)
	end

	local function setNoClip(c, on)
		if not c then
			isNoClip = false
			return
		end
		if on then
			isNoClip = true
			applyNoClipToCharacter(c, true)
		elseif isNoClip then
			isNoClip = false
			applyNoClipToCharacter(c, false)
		end
	end

	local function suppressAttackAnim(c)
		if not CFG.NoAttackAnim or not c then return end
		pcall(function()
			local hum = c:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if not animator then return end
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
				local nm = string.lower(tostring(tr.Name or ""))
				if tr.Priority == Enum.AnimationPriority.Action
					or tr.Priority == Enum.AnimationPriority.Action2
					or string.find(nm, "attack", 1, true)
					or string.find(nm, "punch", 1, true)
					or string.find(nm, "combat", 1, true)
					or string.find(nm, "slash", 1, true)
				then
					tr:Stop(0)
				end
			end
		end)
	end

	local function hoverAt(c, h, r, pos, lookPos, dt, customSpeed)
		if not r or not pos then return end
		setNoClip(c, true)
		pcall(function()
			if not isHovering then
				h:ChangeState(Enum.HumanoidStateType.Jumping)
				isHovering = true
			end
			h.PlatformStand = false
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero

			if not hoverVel or not hoverVel.Parent then
				hoverVel = Instance.new("BodyVelocity")
				hoverVel.Name = "AriHoverVel"
				hoverVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				hoverVel.P = 3000
				hoverVel.Velocity = Vector3.zero
				hoverVel.Parent = r
			else
				hoverVel.Velocity = Vector3.zero
			end

			if lookPos then
				if not hoverGyro or not hoverGyro.Parent then
					hoverGyro = Instance.new("BodyGyro")
					hoverGyro.Name = "AriHoverGyro"
					hoverGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
					hoverGyro.P = 30000
					hoverGyro.D = 500
					hoverGyro.Parent = r
				end
				if (lookPos - r.Position).Magnitude > 0.05 then
					hoverGyro.CFrame = CFrame.lookAt(r.Position, lookPos)
				end
			elseif hoverGyro then
				hoverGyro:Destroy(); hoverGyro = nil
			end

			local delta = pos - r.Position
			local dist = delta.Magnitude
			local baseSpd = math.clamp(tonumber(customSpeed or CFG.FastTweenSpeed) or 310, 140, 600)
			local effSpd = baseSpd
			if dist < 45 then
				effSpd = math.max(95, baseSpd * (dist / 45))
			end
			local stepDt = math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)

			if dist > 0.6 then
				local step = math.min(dist, effSpd * stepDt)
				r.CFrame = CFrame.new(r.Position + (delta.Unit * step))
			else
				r.CFrame = CFrame.new(pos)
			end
			r.AssemblyLinearVelocity = Vector3.zero
		end)
	end

	local function getPlayerLevel()
		local lv = 1
		pcall(function()
			local data = player:FindFirstChild("Data")
			local lObj = data and data:FindFirstChild("Level")
			if lObj and tonumber(lObj.Value) then lv = tonumber(lObj.Value) end
		end)
		return lv
	end

	local function getBestQuestForLevel()
		local lv = getPlayerLevel()
		local chosen = QUEST_PROGRESSION[1]
		for _, q in ipairs(QUEST_PROGRESSION) do
			if lv >= q.minLv then
				chosen = q
			else
				break
			end
		end
		return chosen
	end

	local function findLocationByKeyword(kw)
		local low = string.lower(tostring(kw or ""))
		if #low == 0 then return nil end
		for _, pt in ipairs(CHEST_ISLAND_POINTS) do
			if string.find(string.lower(pt.name), low, 1, true) then return pt.pos end
		end
		return nil
	end

	local function findNpcOrTargetPos(keywords)
		local npcs = workspace:FindFirstChild("NPCs")
		if npcs then
			for _, npc in ipairs(npcs:GetChildren()) do
				local low = string.lower(npc.Name)
				for _, kw in ipairs(keywords) do
					if string.find(low, string.lower(kw), 1, true) then
						local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
						if p then return p.Position end
					end
				end
			end
		end
		for _, kw in ipairs(keywords) do
			local locPos = findLocationByKeyword(kw)
			if locPos then return locPos end
		end
		return nil
	end

	local function buyFightingStyleByName(styleName)
		for _, st in ipairs(FIGHTING_STYLES) do
			if st.name == styleName then
				pcall(function()
					commF("Buy" .. st.args[1])
					commF(st.args[1], "Buy")
					commF("Buy" .. st.args[1], true)
				end)
				return st
			end
		end
		return nil
	end

	local function findNearestChest(r, now)
		if not r then return nil end
		if cachedChestPart and cachedChestPart.Parent and cachedChestPart:IsA("BasePart") and (now - lastChestScan) < 0.25 then
			return cachedChestPart
		end
		lastChestScan = now
		local bestPart, bestDist = nil, 15000
		pcall(function()
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") then
					local low = string.lower(obj.Name)
					local parentLow = obj.Parent and string.lower(obj.Parent.Name) or ""
					if string.find(low, "chest", 1, true) or string.find(parentLow, "chest", 1, true) then
						if obj.Transparency < 0.98 then
							local d = (obj.Position - r.Position).Magnitude
							if d < bestDist then bestDist, bestPart = d, obj end
						end
					end
				end
			end
		end)
		cachedChestPart = bestPart
		return bestPart
	end

	local function getNextChestIsland(r)
		if not r then return nil, nil end
		for _ = 1, #CHEST_ISLAND_POINTS do
			local pt = CHEST_ISLAND_POINTS[chestIslandIdx]
			if pt and (pt.pos - r.Position).Magnitude > 140 then return pt.name, pt.pos + Vector3.new(0, 18, 0) end
			chestIslandIdx = (chestIslandIdx % #CHEST_ISLAND_POINTS) + 1
		end
		local fallback = CHEST_ISLAND_POINTS[chestIslandIdx]
		chestIslandIdx = (chestIslandIdx % #CHEST_ISLAND_POINTS) + 1
		return fallback and fallback.name or "Island", fallback and (fallback.pos + Vector3.new(0, 18, 0)) or nil
	end

	local function findDroppedItem(r)
		if not r then return nil end
		local bestPart, bestDist = nil, 6000
		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Tool") then
				local hPart = child:FindFirstChild("Handle") or child:FindFirstChildWhichIsA("BasePart")
				if hPart then
					local d = (hPart.Position - r.Position).Magnitude
					if d < bestDist then bestDist, bestPart = d, hPart end
				end
			end
		end
		return bestPart
	end

	local function hasActiveQuest()
		local ok, res = pcall(function()
			local q = playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
			return q and q.Visible == true
		end)
		return ok and res == true
	end

	local function getQuestMob()
		local found = nil
		pcall(function()
			local q = playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
			if q and q.Visible then
				for _, d in ipairs(q:GetDescendants()) do
					if d:IsA("TextLabel") and d.Visible and type(d.Text) == "string" and not found then
						local cleaned = string.gsub(d.Text, "%s+", " ")
						local m = string.match(cleaned, "Defeat%s+%d*%s*(.-)%s*%(")
							or string.match(cleaned, "Defeat%s+(.-)%s*%(")
							or string.match(cleaned, "Defeat%s+(.+)$")
						if m and #m > 1 then
							m = string.gsub(m, "%s*x%d+$", "")
							found = cleanMobName(m)
						end
					end
				end
			end
		end)
		return found
	end

	local function findTargetMob(maxDist)
		local c, _, r = getRig()
		if not r then return nil end
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return nil end
		local qMob = CFG.AutoQuest and getQuestMob() or nil
		local limit = math.max(tonumber(maxDist) or 5000, 6000)
		local bestPri, bestPriD = nil, limit
		local bestAny, bestAnyD = nil, limit
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= c and isAlive(m) then
				local mr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
				if mr then
					local d = (mr.Position - r.Position).Magnitude
					if d < bestAnyD then bestAnyD, bestAny = d, m end
					local cn = cleanMobName(m.Name)
					local match = false
					if CFG.FarmMaterial and CFG.SelectMaterial ~= "All Materials" and MATERIAL_MOB_MAP[CFG.SelectMaterial] then
						for _, mn in ipairs(MATERIAL_MOB_MAP[CFG.SelectMaterial]) do
							if string.find(cn, string.lower(mn), 1, true) then match = true; break end
						end
					elseif qMob and #qMob > 1 then
						match = string.find(cn, qMob, 1, true) or string.find(qMob, cn, 1, true)
					end
					if match and d < bestPriD then bestPriD, bestPri = d, m end
				end
			end
		end
		if CFG.FarmMaterial then return bestPri end
		return bestPri or bestAny
	end

	local function matchesCategory(tool, want)
		if not tool or not tool:IsA("Tool") then return false end
		local w = string.lower(tostring(want or "melee"))
		local n = string.lower(tool.Name .. " " .. tostring(tool.ToolTip or ""))
		if w == "melee" then
			return string.find(n, "melee", 1, true) or string.find(n, "combat", 1, true) or string.find(n, "step", 1, true)
				or string.find(n, "claw", 1, true) or string.find(n, "karate", 1, true) or string.find(n, "godhuman", 1, true)
				or string.find(n, "sanguine", 1, true) or string.find(n, "electro", 1, true) or string.find(n, "dragon", 1, true)
		elseif w == "sword" then
			return string.find(n, "sword", 1, true) or string.find(n, "katana", 1, true) or string.find(n, "blade", 1, true)
				or string.find(n, "cutlass", 1, true) or string.find(n, "saber", 1, true)
		elseif w == "fruit" then
			return string.find(n, "fruit", 1, true) or string.find(n, "nomi", 1, true)
		end
		return false
	end

	local function findToolInContainers(c, bp, category)
		for _, cont in ipairs({ c, bp }) do
			if cont then
				for _, it in ipairs(cont:GetChildren()) do
					if it:IsA("Tool") and matchesCategory(it, category) then
						return it
					end
				end
			end
		end
		return nil
	end

	local function equipSelectedWeapon(c, h, now)
		if not c or not h then return end
		local bp = player:FindFirstChildOfClass("Backpack")
		local cur = c:FindFirstChildOfClass("Tool")
		local sel = CFG.SelectWeapon or "Melee + Fruit + Sword"

		if sel == "Melee + Fruit + Sword" and CFG.AutoM1Cycle then
			if (now - lastWeaponSwitch) >= 1.35 or not cur then
				lastWeaponSwitch = now
				for _ = 1, #m1CycleOrder do
					local cat = m1CycleOrder[m1CycleIdx]
					m1CycleIdx = (m1CycleIdx % #m1CycleOrder) + 1
					local found = findToolInContainers(c, bp, cat)
					if found then
						if cur ~= found then pcall(function() h:EquipTool(found) end) end
						return
					end
				end
			end
			return
		end

		local want = string.lower(sel)
		if cur and matchesCategory(cur, want) then return end
		local targetTool = findToolInContainers(c, bp, want)
		if targetTool then
			pcall(function() h:EquipTool(targetTool) end)
			return
		end
		if not cur and bp then
			local anyT = bp:FindFirstChildOfClass("Tool")
			if anyT then pcall(function() h:EquipTool(anyT) end) end
		end
	end

	local function bringNearbyMobs(centerPos, mainMob, now)
		if not CFG.BringMob or not centerPos or (now - lastBring) < 0.08 then return end
		lastBring = now
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end
		local mainClean = mainMob and cleanMobName(mainMob.Name) or nil
		local maxC = math.clamp(tonumber(CFG.BringMobCount) or 4, 1, 6)
		local pulled = 0
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= mainMob and isAlive(m) and pulled < maxC then
				local mr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
				local mh = m:FindFirstChildOfClass("Humanoid")
				if mr and mh and (mr.Position - centerPos).Magnitude <= 240 then
					if (not mainClean) or cleanMobName(m.Name) == mainClean then
						pulled = pulled + 1
						pcall(function()
							mh.WalkSpeed = 0; mh.JumpPower = 0; mr.Anchored = false; mr.CanCollide = false
							mr.AssemblyLinearVelocity = Vector3.zero
							mr.CFrame = CFrame.new(centerPos + Vector3.new((pulled % 2 == 0 and 0.45 or -0.45), 0, (pulled > 2 and 0.45 or -0.45)))
						end)
					end
				end
			end
		end
	end

	-- Tự động kích hoạt vũ khí (M1) trực tiếp qua Tool:Activate(), KHÔNG chạm tọa độ trên màn hình ĐT / UI
	local function triggerM1Attack(tool)
		if tool then
			pcall(function() tool:Activate() end)
		end
	end

	local function doAttackAndHit(c, r, targetMob, now)
		suppressAttackAnim(c)
		local primaryTarget = targetMob and (targetMob:FindFirstChild("HumanoidRootPart") or targetMob:FindFirstChildWhichIsA("BasePart")) or nil
		local inRangeSet = {}
		local validParts = {}
		local reach = math.max(tonumber(CFG.FlightDamageReach) or 32, (tonumber(CFG.MobHitboxSize) or 24) * 1.25)

		if targetMob and isAlive(targetMob) and primaryTarget then
			inRangeSet[targetMob] = true
			table.insert(validParts, primaryTarget)
		end

		local enemies = workspace:FindFirstChild("Enemies")
		if r and enemies then
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and m ~= c and m ~= targetMob and isAlive(m) then
					local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
					if p and (p.Position - r.Position).Magnitude <= reach then
						inRangeSet[m] = true
						table.insert(validParts, p)
						if #validParts >= 10 then break end
					end
				end
			end
		end

		syncMobHitbox(inRangeSet)

		local tool = c and c:FindFirstChildOfClass("Tool")
		if (now - lastAttack) >= 0.10 then
			lastAttack = now
			triggerM1Attack(tool)
		end

		if r and #validParts > 0 and (now - lastHitPacket) >= 0.10 then
			lastHitPacket = now
			pcall(function()
				local net = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
				local regAtk = net and net:FindFirstChild("RegisterAttack")
				if regAtk and regAtk:IsA("RemoteEvent") then regAtk:FireServer(0.10) end
				local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
				if rem then
					local mainHit = primaryTarget or validParts[1]
					for _, ch in ipairs(rem:GetChildren()) do
						if ch:IsA("RemoteEvent") then
							local nl = string.lower(ch.Name)
							if string.find(nl, "hit", 1, true) or string.find(nl, "combat", 1, true) then
								ch:FireServer(mainHit, validParts)
							end
						end
					end
				end
			end)
		end
	end

	local function findSeaTarget(r)
		if not r then return nil end
		local bestPart, bestDist = nil, 8000
		local keywords = { "sea beast", "seabeast", "terror", "shark", "piranha", "ship", "leviathan", "ghost", "hydra" }
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and isAlive(m) then
					local low = string.lower(m.Name)
					for _, kw in ipairs(keywords) do
						if string.find(low, kw, 1, true) then
							local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
							if p then
								local d = (p.Position - r.Position).Magnitude
								if d < bestDist then bestDist, bestPart = d, p end
							end
							break
						end
					end
				end
			end
		end
		return bestPart
	end

	local function rejoinServer()
		if (os.clock() - lastRejoin) < 4 or not TeleportService then return end
		lastRejoin = os.clock()
		pcall(function()
			if game.JobId and #game.JobId > 0 then TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			else TeleportService:Teleport(game.PlaceId, player) end
		end)
	end

	-- UI
	local screenModeGui = Instance.new("ScreenGui")
	screenModeGui.Name = "AriV62ScreenGui"
	screenModeGui.ResetOnSpawn = false
	screenModeGui.IgnoreGuiInset = true
	screenModeGui.Parent = guiRoot

	local screenOverlay = Instance.new("TextButton")
	screenOverlay.Size = UDim2.fromScale(1, 1)
	screenOverlay.BorderSizePixel = 0
	screenOverlay.Text = "Tap to exit Screen Mode"
	screenOverlay.Font = Enum.Font.GothamBold
	screenOverlay.TextSize = 14
	screenOverlay.ZIndex = 100
	screenOverlay.Visible = false
	screenOverlay.Parent = screenModeGui

	local function syncScreen()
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
	gui.Name = "AriBananaHubV81Gui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	pcall(function() gui.DisplayOrder = 999999 end)
	gui.Parent = guiRoot

	local PAL = {
		Bg = Color3.fromRGB(14, 14, 18),
		Panel = Color3.fromRGB(22, 22, 28),
		Row = Color3.fromRGB(32, 32, 40),
		RowAlt = Color3.fromRGB(46, 46, 58),
		Text = Color3.fromRGB(252, 252, 255),
		Sub = Color3.fromRGB(205, 205, 218),
	}

	local menuBtn = Instance.new("TextButton")
	menuBtn.Size = UDim2.fromOffset(78, 34)
	menuBtn.Position = UDim2.fromOffset(14, 118)
	menuBtn.Font = Enum.Font.GothamBold
	menuBtn.TextSize = 11.5
	menuBtn.Text = "ARI V8.1"
	menuBtn.ZIndex = 80
	menuBtn.Parent = gui
	Instance.new("UICorner", menuBtn).CornerRadius = UDim.new(0, 8)
	local mStroke = Instance.new("UIStroke", menuBtn)
	mStroke.Thickness = 1.5

	local mainFrame = Instance.new("Frame")
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Position = UDim2.fromScale(0.5, 0.52)
	mainFrame.Size = UDim2.fromOffset(550, 315)
	mainFrame.BackgroundColor3 = PAL.Bg
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Visible = true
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
	topTitle.Text = "ARI Banana Hub V8.1"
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
	leftSide.Size = UDim2.new(0, 170, 1, -38)
	leftSide.BackgroundColor3 = PAL.Panel
	leftSide.BorderSizePixel = 0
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
	rightSide.Position = UDim2.fromOffset(184, 30)
	rightSide.Size = UDim2.new(1, -192, 1, -38)
	rightSide.BackgroundColor3 = PAL.Panel
	rightSide.BorderSizePixel = 0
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
	rightTitle.Text = "Get Items / Steps"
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
		{ id = "GET_ITEMS", title = "Get Items / Steps" },
		{ id = "SEA_EVENT", title = "Sea Event / Step Flow" },
		{ id = "FARMING", title = "Main / Auto Farm" },
		{ id = "FIGHTING_STYLE", title = "Buy Fighting Style" },
		{ id = "NPC_INFO", title = "NPC Guide & TP" },
		{ id = "SETTING", title = "Setting / Fix Lag" },
	}

	local activeTab = "GET_ITEMS"
	local tabButtons = {}

	local function applyTheme()
		local th = getTheme()
		menuBtn.BackgroundColor3 = PAL.Bg
		menuBtn.TextColor3 = th.accent
		mStroke.Color = th.accent
		mainStroke.Color = th.accent
		topTitle.TextColor3 = th.accent
		hideBtn.TextColor3 = th.accent
		rule.BackgroundColor3 = th.accent
		tabScroll.ScrollBarImageColor3 = th.accent
		contentScroll.ScrollBarImageColor3 = th.accent
		syncScreen()
	end

	local function clearRows()
		destLabels = {}
		stepLabels = {}
		for _, ch in ipairs(contentScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function addSec(txt, ord)
		local th = getTheme()
		local f = Instance.new("Frame")
		f.LayoutOrder = ord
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
		l.Text = txt
		l.ZIndex = 55
		l.Parent = f
	end

	local function addInfo(txt, ord, kindTag)
		local row = Instance.new("Frame")
		row.LayoutOrder = ord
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
		if kindTag == "dest" then table.insert(destLabels, l)
		elseif kindTag == "step" then table.insert(stepLabels, l) end
	end

	local function addTog(lbl, val, ord, fn)
		local th = getTheme()
		local row = Instance.new("TextButton")
		row.LayoutOrder = ord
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
		l.Text = lbl
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row

		local pill = Instance.new("Frame")
		pill.Position = UDim2.new(1, -42, 0.5, -9)
		pill.Size = UDim2.fromOffset(32, 18)
		pill.BackgroundColor3 = val and th.accent or PAL.RowAlt
		pill.ZIndex = 55
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextColor3 = val and th.ink or PAL.Sub
		t.Font = Enum.Font.GothamBold
		t.TextSize = 9.5
		t.Text = val and "ON" or "OFF"
		t.ZIndex = 56
		t.Parent = pill

		track(row.MouseButton1Click:Connect(fn))
	end

	local function addSel(lbl, val, ord, fn)
		local th = getTheme()
		local row = Instance.new("TextButton")
		row.LayoutOrder = ord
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
		l.Text = lbl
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
		v.Text = tostring(val) .. " >"
		v.TextTruncate = Enum.TextTruncate.AtEnd
		v.ZIndex = 55
		v.Parent = row

		track(row.MouseButton1Click:Connect(fn))
	end

	local function addBtn(lbl, bTxt, ord, fn)
		local th = getTheme()
		local row = Instance.new("Frame")
		row.LayoutOrder = ord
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
		l.Text = lbl
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = 55
		l.Parent = row

		local b = Instance.new("TextButton")
		b.Position = UDim2.new(1, -88, 0.5, -10.5)
		b.Size = UDim2.fromOffset(80, 21)
		b.BackgroundColor3 = th.accent
		b.TextColor3 = th.ink
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Text = bTxt
		b.ZIndex = 55
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		track(b.MouseButton1Click:Connect(fn))
	end

	local function buildItems()
		local rec = ITEM_QUEST_RECIPES[CFG.SelectedTargetItem] or ITEM_QUEST_RECIPES["Cursed Dual Katana"]
		local items = {
			{ tab = "GET_ITEMS", kind = "sec", title = "Thứ Cần Đến & Từng Bước Lấy Vật Phẩm" },
			{ tab = "GET_ITEMS", kind = "info", tag = "dest", text = "Destination: " .. lastDestSummary },
			{ tab = "GET_ITEMS", kind = "info", tag = "step", text = "Step: " .. lastStepSummary },
			{ tab = "GET_ITEMS", kind = "info", text = rec.stepsText },
			{ tab = "GET_ITEMS", kind = "sel", label = "Tốc Độ Bay Xuyên Tường:", val = tostring(CFG.FastTweenSpeed) .. " spd", fn = function()
				local i = table.find(SPEED_PRESETS, CFG.FastTweenSpeed) or 2
				CFG.FastTweenSpeed = SPEED_PRESETS[(i % #SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "sel", label = "Vật Phẩm Cần Lấy:", val = CFG.SelectedTargetItem, fn = function()
				local i = table.find(TARGET_ITEM_CHOICES, CFG.SelectedTargetItem) or 1
				CFG.SelectedTargetItem = TARGET_ITEM_CHOICES[(i % #TARGET_ITEM_CHOICES) + 1]; renderPage(true)
			end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Get Target Item (Bay Xuyên Tường & Bỏ Qua Khi Đã Có)", val = CFG.AutoGetTargetItem, fn = function() CFG.AutoGetTargetItem = not CFG.AutoGetTargetItem; renderPage(true) end },
			{ tab = "GET_ITEMS", kind = "tog", label = "Auto Collect Chests (Bay Xuyên Tường All Islands)", val = CFG.AutoCollectChests, fn = function() CFG.AutoCollectChests = not CFG.AutoCollectChests; renderPage(true) end },

			{ tab = "SEA_EVENT", kind = "sec", title = "Săn Sea Theo Bước (Bay Xuyên Tường & Bỏ Qua Khi Không Có)" },
			{ tab = "SEA_EVENT", kind = "info", tag = "dest", text = "Destination: " .. lastDestSummary },
			{ tab = "SEA_EVENT", kind = "info", tag = "step", text = "Step: " .. lastStepSummary },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Hunt Sea (Bước 1: Đánh Sea Không Chạm UI -> Bỏ Qua Nếu Không Có)", val = CFG.AutoSeaAttack, fn = function() CFG.AutoSeaAttack = not CFG.AutoSeaAttack; renderPage(true) end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Sail Patrol (Bước 2: Bay Tuần Tra Tìm Mục Tiêu)", val = CFG.AutoSailSpawnEvent, fn = function() CFG.AutoSailSpawnEvent = not CFG.AutoSailSpawnEvent; renderPage(true) end },

			{ tab = "FARMING", kind = "sec", title = "Auto Farm M1 (Không Chạm UI/Nút ĐT + Vùng Dame Rộng)" },
			{ tab = "FARMING", kind = "info", tag = "dest", text = "Destination: " .. lastDestSummary },
			{ tab = "FARMING", kind = "info", tag = "step", text = "Step: " .. lastStepSummary },
			{ tab = "FARMING", kind = "tog", label = "Auto Farm Level (Bỏ Qua Nhận Quest Nếu Đã Có)", val = CFG.StartFarm, fn = function()
				CFG.StartFarm = not CFG.StartFarm
				if not CFG.StartFarm then restoreAllMobHitboxes() end
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Vùng Nhận Dame Rộng Khi Bay (Auto Khôi Phục)", val = CFG.BigMobHitbox, fn = function()
				CFG.BigMobHitbox = not CFG.BigMobHitbox
				if not CFG.BigMobHitbox then restoreAllMobHitboxes() end
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Cỡ Vùng Nhận Dame:", val = tostring(CFG.MobHitboxSize) .. " studs", fn = function()
				local i = table.find(HITBOX_PRESETS, CFG.MobHitboxSize) or 2
				CFG.MobHitboxSize = HITBOX_PRESETS[(i % #HITBOX_PRESETS) + 1]
				CFG.FlightDamageReach = math.max(32, CFG.MobHitboxSize + 8)
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Đổi M1 Võ / Trái / Kiếm", val = CFG.AutoM1Cycle, fn = function() CFG.AutoM1Cycle = not CFG.AutoM1Cycle; renderPage(true) end },
			{ tab = "FARMING", kind = "sel", label = "Chế Độ M1 Vũ Khí:", val = CFG.SelectWeapon, fn = function()
				local i = table.find(WEAPON_CHOICES, CFG.SelectWeapon) or 1
				CFG.SelectWeapon = WEAPON_CHOICES[(i % #WEAPON_CHOICES) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Quest", val = CFG.AutoQuest, fn = function() CFG.AutoQuest = not CFG.AutoQuest; renderPage(true) end },
			{ tab = "FARMING", kind = "sel", label = "Tốc Độ Bay Xuyên Tường:", val = tostring(CFG.FastTweenSpeed) .. " spd", fn = function()
				local i = table.find(SPEED_PRESETS, CFG.FastTweenSpeed) or 2
				CFG.FastTweenSpeed = SPEED_PRESETS[(i % #SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Farm Position:", val = CFG.SelectMethodFarm, fn = function()
				local i = table.find(FARM_POS_CHOICES, CFG.SelectMethodFarm) or 1
				CFG.SelectMethodFarm = FARM_POS_CHOICES[(i % #FARM_POS_CHOICES) + 1]; renderPage(true)
			end },

			{ tab = "FIGHTING_STYLE", kind = "sec", title = "Mua Võ (Bay Xuyên Tường & Bỏ Qua Nếu Đã Có Võ)" },
			{ tab = "FIGHTING_STYLE", kind = "tog", label = "Auto Buy Selected Style", val = CFG.AutoBuySelectedStyle, fn = function() CFG.AutoBuySelectedStyle = not CFG.AutoBuySelectedStyle; renderPage(true) end },
			{ tab = "FIGHTING_STYLE", kind = "tog", label = "Auto Buy All Fighting Styles (Skip Owned)", val = CFG.AutoBuyAllFightingStyle, fn = function() CFG.AutoBuyAllFightingStyle = not CFG.AutoBuyAllFightingStyle; renderPage(true) end },

			{ tab = "NPC_INFO", kind = "sec", title = "NPC Chức Năng & Phần Thưởng" },
		}

		for _, entry in ipairs(NPC_GUIDE_DATA) do
			table.insert(items, {
				tab = "NPC_INFO",
				kind = "btn",
				label = entry.name .. " | " .. entry.info,
				btn = "TP",
				fn = function()
					local p = findNpcOrTargetPos({ entry.name, entry.tpLoc })
					local c, h, r = getRig()
					if p and c and h and r then
						setDestination(entry.tpLoc, p, r)
						hoverAt(c, h, r, p + Vector3.new(0, 8, 0), p, 0.016, CFG.FastTweenSpeed)
					end
				end,
			})
		end

		local misc = {
			{ tab = "SETTING", kind = "sec", title = "Fix Lag & Misc" },
			{ tab = "SETTING", kind = "sel", label = "Tốc Độ Bay Xuyên Tường:", val = tostring(CFG.FastTweenSpeed) .. " spd", fn = function()
				local i = table.find(SPEED_PRESETS, CFG.FastTweenSpeed) or 2
				CFG.FastTweenSpeed = SPEED_PRESETS[(i % #SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Fix Lag (Boost FPS)", val = CFG.FixLag, fn = function()
				CFG.FixLag = not CFG.FixLag
				if CFG.FixLag then runFixLag(true) end
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Walk On Water", val = CFG.WalkOnWater, fn = function() CFG.WalkOnWater = not CFG.WalkOnWater; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Anti AFK", val = CFG.AntiAFK, fn = function() CFG.AntiAFK = not CFG.AntiAFK; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Auto Rejoin Disconnect", val = CFG.AutoRejoinDisconnect, fn = function() CFG.AutoRejoinDisconnect = not CFG.AutoRejoinDisconnect; renderPage(true) end },
			{ tab = "SETTING", kind = "sel", label = "UI Theme:", val = CFG.ThemeName, fn = function()
				local idx = 1
				for i, th in ipairs(THEMES) do if th.name == CFG.ThemeName then idx = i break end end
				CFG.ThemeName = THEMES[(idx % #THEMES) + 1].name
				applyTheme(); renderPage(true)
			end },
		}
		for _, it in ipairs(misc) do table.insert(items, it) end
		return items
	end

	function renderPage(preserve)
		if isUnloaded then return end
		pcall(function()
			local th = getTheme()
			local prevY = preserve and contentScroll.CanvasPosition.Y or 0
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

			clearRows()
			local idx = 1
			for _, item in ipairs(buildItems()) do
				local match = searching
					and (string.find(string.lower(item.label or item.title or item.text or ""), q, 1, true) ~= nil)
					or (item.tab == activeTab)
				if match then
					if item.kind == "sec" then addSec(item.title, idx); idx = idx + 1
					elseif item.kind == "info" then addInfo(item.text, idx, item.tag); idx = idx + 1
					elseif item.kind == "tog" then addTog(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "sel" then addSel(item.label, item.val, idx, item.fn); idx = idx + 1
					elseif item.kind == "btn" then addBtn(item.label, item.btn, idx, item.fn); idx = idx + 1
					end
				end
			end

			local totalH = 12
			for _, ch in ipairs(contentScroll:GetChildren()) do
				if ch:IsA("GuiObject") then totalH = totalH + ch.Size.Y.Offset + 5 end
			end
			contentScroll.CanvasSize = UDim2.fromOffset(0, totalH)
			if preserve then
				contentScroll.CanvasPosition = Vector2.new(0, math.clamp(prevY, 0, math.max(0, totalH - contentScroll.AbsoluteWindowSize.Y)))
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
		track(b.MouseButton1Click:Connect(function()
			activeTab = t.id
			if searchBox.Text ~= "" then searchBox.Text = "" end
			renderPage(false)
		end))
		tabButtons[t.id] = b
	end
	tabScroll.CanvasSize = UDim2.fromOffset(0, (#TABS * 29) + 8)

	track(workspace.DescendantAdded:Connect(function(obj)
		if not isUnloaded and CFG.FixLag and obj and not obj:IsDescendantOf(player.Character) then
			optimizeInstance(obj)
		end
	end))

	track(screenOverlay.MouseButton1Click:Connect(function()
		CFG.WhiteScreen = false; CFG.BlackScreen = false; applyTheme(); renderPage(true)
	end))
	track(menuBtn.MouseButton1Click:Connect(function()
		mainFrame.Visible = not mainFrame.Visible
		if mainFrame.Visible then renderPage(true) end
	end))
	track(hideBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end))
	track(searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderPage(false) end))

	local dragging, dragStart, posStart = false, Vector2.zero, UDim2.new()
	track(dragHandle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
			posStart = mainFrame.Position
		end
	end))
	if UserInputService then
		track(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
				mainFrame.AnchorPoint = Vector2.new(0, 0)
				local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
				local ax = (posStart.X.Scale * vp.X) + posStart.X.Offset + d.X
				local ay = (posStart.Y.Scale * vp.Y) + posStart.Y.Offset + d.Y
				mainFrame.Position = UDim2.fromOffset(math.clamp(ax, 8, math.max(8, vp.X - mainFrame.AbsoluteSize.X - 8)), math.clamp(ay, 8, math.max(8, vp.Y - mainFrame.AbsoluteSize.Y - 8)))
			end
		end))
		track(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end))
	end

	if VirtualUser then
		track(player.Idled:Connect(function()
			if not isUnloaded and CFG.AntiAFK then
				pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
			end
		end))
	end

	if GuiService then
		track(GuiService.ErrorMessageChanged:Connect(function()
			if not isUnloaded and CFG.AutoRejoinDisconnect then rejoinServer() end
		end))
	end

	if RunService then
		track(RunService.Stepped:Connect(function()
			if isUnloaded or not isNoClip then return end
			local c = player.Character
			if c then applyNoClipToCharacter(c, true) end
		end))

		track(RunService.Heartbeat:Connect(function(dt)
			if isUnloaded then return end
			pcall(function()
				local now = os.clock()
				if CFG.FixLag and (now - lastFixLagSweep) >= 2.5 then
					lastFixLagSweep = now
					runFixLag(false)
				end

				local c, h, r = getRig()
				if not (c and h and r) then
					restoreAllMobHitboxes()
					clearHover(nil); setNoClip(nil, false); return
				end
				if CFG.ChangeWalkSpeed then h.WalkSpeed = tonumber(CFG.WalkSpeedVal) or 85 end

				if mainFrame.Visible and (now - lastLabelSync) >= 0.35 then
					lastLabelSync = now
					refreshStatusLabels()
				end

				local itemFlowActive = CFG.AutoGetTargetItem
				local chestActive = CFG.AutoCollectChests
				local buyActive = CFG.AutoBuySelectedStyle or CFG.AutoBuyAllFightingStyle
				local seaActive = CFG.AutoSeaAttack or CFG.AutoSailSpawnEvent
				local farmActive = CFG.StartFarm or CFG.FarmMaterial

				if not (farmActive or seaActive) then
					restoreAllMobHitboxes()
				end

				if itemFlowActive or chestActive or buyActive or seaActive or farmActive then
					if CFG.AutoBuso and not c:FindFirstChild("HasBuso") then pcall(function() commF("Buso") end) end
					if CFG.AutoKen then pcall(function() commF("Ken") end) end

					if itemFlowActive then
						local rec = ITEM_QUEST_RECIPES[CFG.SelectedTargetItem] or ITEM_QUEST_RECIPES["Cursed Dual Katana"]
						local alreadyHas = playerOwnsItem(rec.keywords, c)
						local dropPart = findDroppedItem(r)
						local consumed = runSteps({
							{
								name = "Item Step 1: Skip If Already Owned",
								skipWhen = function() return not alreadyHas end,
								action = function()
									CFG.AutoGetTargetItem = false
									setDestination("Done (" .. CFG.SelectedTargetItem .. ")", nil, r)
									return false
								end,
							},
							{
								name = "Item Step 2: Check Progress",
								skipWhen = function() return alreadyHas or not rec.checkRemote or (now - lastItemCheck) < 2.0 end,
								action = function()
									lastItemCheck = now
									pcall(function() rec.checkRemote(commF) end)
									return false
								end,
							},
							{
								name = "Item Step 3: Collect Dropped Item",
								skipWhen = function() return alreadyHas or dropPart == nil end,
								action = function()
									setDestination(dropPart.Parent and dropPart.Parent.Name or "Dropped Item", dropPart.Position, r)
									hoverAt(c, h, r, dropPart.Position + Vector3.new(0, 2.5, 0), dropPart.Position, dt, CFG.FastTweenSpeed)
									return true
								end,
							},
							{
								name = "Item Step 4: Move To Item Zone",
								skipWhen = function() return alreadyHas or dropPart ~= nil or not rec.fallbackLoc end,
								action = function()
									local p = findLocationByKeyword(rec.fallbackLoc)
									if p then
										setDestination(rec.fallbackLoc, p, r)
										if (p - r.Position).Magnitude > 18 then
											hoverAt(c, h, r, p + Vector3.new(0, 12, 0), p, dt, CFG.FastTweenSpeed)
											return true
										end
									end
									return false
								end,
							},
						})
						if consumed then return end
					end

					if seaActive then
						local consumed = runSteps({
							{
								name = "Sea Step 1: Attack Sea Target",
								skipWhen = function() return not CFG.AutoSeaAttack or findSeaTarget(r) == nil end,
								action = function()
									local st = findSeaTarget(r)
									setDestination(st.Parent and st.Parent.Name or "Sea Target", st.Position, r)
									equipSelectedWeapon(c, h, now)
									hoverAt(c, h, r, st.Position + Vector3.new(0, 7.5, 0), st.Position, dt, CFG.FastTweenSpeed)
									doAttackAndHit(c, r, st.Parent, now)
									return true
								end,
							},
							{
								name = "Sea Step 2: Sail Patrol",
								skipWhen = function() return not CFG.AutoSailSpawnEvent end,
								action = function()
									sailAngle = sailAngle + (math.clamp(tonumber(dt) or 0.016, 0.008, 0.05) * 0.22)
									local radius = 2600
									local sailPos = Vector3.new(math.cos(sailAngle) * radius, 35, math.sin(sailAngle) * radius)
									setDestination("Sea Patrol Zone", sailPos, r)
									hoverAt(c, h, r, sailPos, sailPos + Vector3.new(-math.sin(sailAngle), 0, math.cos(sailAngle)), dt, CFG.BoatSpeedVal)
									return true
								end,
							},
						})
						if consumed then return end
					end

					if chestActive then
						local consumed = runSteps({
							{
								name = "Chest Step 1: Nearest Chest",
								skipWhen = function() return findNearestChest(r, now) == nil end,
								action = function()
									local chPart = findNearestChest(r, now)
									setDestination("Chest", chPart.Position, r)
									hoverAt(c, h, r, chPart.Position + Vector3.new(0, 1.5, 0), chPart.Position, dt, CFG.FastTweenSpeed)
									return true
								end,
							},
							{
								name = "Chest Step 2: Next Island",
								skipWhen = function()
									local _, nextPos = getNextChestIsland(r)
									return nextPos == nil
								end,
								action = function()
									local nextName, nextPos = getNextChestIsland(r)
									setDestination(nextName, nextPos, r)
									hoverAt(c, h, r, nextPos, nextPos, dt, CFG.FastTweenSpeed)
									return true
								end,
							},
						})
						if consumed then return end
					end

					if buyActive then
						local targetStyle = nil
						if CFG.AutoBuySelectedStyle then
							for _, s in ipairs(FIGHTING_STYLES) do if s.name == CFG.SelectedStyleToBuy then targetStyle = s; break end end
						elseif CFG.AutoBuyAllFightingStyle then
							for _ = 1, #FIGHTING_STYLES do
								local cand = FIGHTING_STYLES[styleBuyIdx]
								styleBuyIdx = (styleBuyIdx % #FIGHTING_STYLES) + 1
								if cand and not hasFightingStyle(cand, c) then
									targetStyle = cand
									break
								end
							end
						end
						if targetStyle and not hasFightingStyle(targetStyle, c) then
							if (now - lastActionTick) >= 1.2 then
								lastActionTick = now
								buyFightingStyleByName(targetStyle.name)
							end
							local npcPos = findNpcOrTargetPos({ targetStyle.name, targetStyle.loc })
							if npcPos then
								lastStepSummary = "Buy Style: " .. targetStyle.name
								setDestination(targetStyle.loc .. " (" .. targetStyle.name .. ")", npcPos, r)
								hoverAt(c, h, r, npcPos + Vector3.new(0, 5, 0), npcPos, dt, CFG.FastTweenSpeed)
								return
							end
						end
					end

					if farmActive then
						runSteps({
							{
								name = "Farm Step 1: Quest",
								skipWhen = function() return not CFG.AutoQuest or hasActiveQuest() or (now - lastQuest) < 1.8 end,
								action = function()
									lastQuest = now
									local bestQ = getBestQuestForLevel()
									pcall(function() commF("StartQuest", bestQ.qName, bestQ.qNum) end)
									return false
								end,
							},
							{
								name = "Farm Step 2: Đánh Không Chạm UI (Võ/Trái/Kiếm)",
								skipWhen = function() return findTargetMob(CFG.DistanceFarmAura) == nil end,
								action = function()
									local mob = findTargetMob(CFG.DistanceFarmAura)
									local mr = mob and (mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChildWhichIsA("BasePart"))
									if mr then
										setDestination(mob.Name, mr.Position, r)
										equipSelectedWeapon(c, h, now)
										local off = Vector3.new(0, CFG.HoverHeight, 0)
										if CFG.SelectMethodFarm == "Behind" then off = -mr.CFrame.LookVector * 3.5 + Vector3.new(0, 1.5, 0)
										elseif CFG.SelectMethodFarm == "Below" then off = Vector3.new(0, -3.8, 0) end
										hoverAt(c, h, r, mr.Position + off, mr.Position, dt, CFG.FastTweenSpeed)
										bringNearbyMobs(mr.Position + off, mob, now)
										doAttackAndHit(c, r, mob, now)
										return true
									end
									return false
								end,
							},
						})
					end
				else
					restoreAllMobHitboxes()
					setDestination("None", nil, r)
					setNoClip(c, false)
					if isHovering then clearHover(h) end
				end

				if CFG.WalkOnWater and (now - lastWater) >= 0.12 then
					lastWater = now
					local minB = Vector3.new(math.floor((r.Position.X - 2)/4)*4, math.floor((r.Position.Y - 8)/4)*4, math.floor((r.Position.Z - 2)/4)*4)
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

	applyTheme()
	renderPage(false)
	print("[ARI BANANA HUB V8.1 READY]")
end)()
