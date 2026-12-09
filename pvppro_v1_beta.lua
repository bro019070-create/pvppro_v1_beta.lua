-- ARI BANANA HUB V26.0 (SMOOTH WALK ON WATER + RESPONSIVE RUN SPEED + HIGH JUMP + AUTO CONDITION SKIP)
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
	local VirtualInputManager = srv("VirtualInputManager")
	local Lighting = srv("Lighting")
	local TeleportService = srv("TeleportService")
	local GuiService = srv("GuiService")
	local CoreGui = srv("CoreGui")
	local HttpService = srv("HttpService")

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

	for _, name in ipairs({ "AriBananaHubV260Gui", "AriBananaHubV250Gui", "AriBananaHubV240Gui", "AriBananaHubV230Gui", "AriBananaHubV220Gui", "AriBananaHubV210Gui", "AriBananaHubV200Gui", "AriBananaHubV190Gui", "AriBananaHubV180Gui", "AriBananaHubV170Gui", "AriBananaHubV160Gui", "AriBananaHubV150Gui", "AriBananaHubV140Gui", "AriBananaHubV130Gui", "AriBananaHubV120Gui", "AriBananaHubV110Gui", "AriBananaHubV100Gui", "AriBananaHubV99Gui", "AriBananaHubV98Gui", "AriBananaHubV97Gui", "AriBananaHubV96Gui", "AriBananaHubV95Gui", "AriBananaHubV94Gui", "AriBananaHubV93Gui", "AriBananaHubV92Gui", "AriBananaHubV91Gui", "AriBananaHubV90Gui", "AriBananaHubV89Gui", "AriBananaHubV88Gui", "AriBananaHubV87Gui", "AriBananaHubV86Gui", "AriBananaHubV85Gui", "AriBananaHubV84Gui", "AriBananaHubV83Gui", "AriBananaHubV82Gui", "AriBananaHubV81Gui", "AriBananaHubV80Gui", "AriBananaHubV79Gui", "AriBananaHubV78Gui", "AriBananaHubV77Gui", "AriBananaHubV76Gui", "AriBananaHubV75Gui", "AriBananaHubV74Gui", "AriBananaHubV73Gui", "AriBananaHubV72Gui", "AriBananaHubV71Gui", "AriBananaHubV70Gui", "AriBananaHubV69Gui", "AriBananaHubV68Gui", "AriBananaHubV67Gui", "AriBananaHubV66Gui", "AriBananaHubV65Gui", "AriBananaHubV64Gui", "AriBananaHubV63Gui", "AriBananaHubV62Gui", "AriV62ScreenGui" }) do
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

	local ISLAND_POINTS = {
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

	local ISLAND_CHOICES = { "Tất Cả Đảo (Tuần Tự)" }
	for _, pt in ipairs(ISLAND_POINTS) do
		table.insert(ISLAND_CHOICES, pt.name)
	end

	local QUEST_PROGRESSION = {
		{ minLv = 1, qName = "BanditQuest1", qNum = 1, mobHint = "bandit" },
		{ minLv = 10, qName = "JungleQuest", qNum = 1, mobHint = "monkey" },
		{ minLv = 30, qName = "BuggyQuest1", qNum = 1, mobHint = "pirate" },
		{ minLv = 60, qName = "DesertQuest", qNum = 1, mobHint = "desert" },
		{ minLv = 90, qName = "SnowQuest", qNum = 1, mobHint = "snow" },
		{ minLv = 120, qName = "MarineQuest2", qNum = 1, mobHint = "marine" },
		{ minLv = 150, qName = "SkyQuest", qNum = 1, mobHint = "sky" },
		{ minLv = 250, qName = "PrisonQuest", qNum = 1, mobHint = "prisoner" },
		{ minLv = 450, qName = "ColosseumQuest", qNum = 1, mobHint = "gladiator" },
		{ minLv = 625, qName = "MagmaQuest", qNum = 1, mobHint = "magma" },
		{ minLv = 700, qName = "Area1Quest", qNum = 1, mobHint = "raider" },
		{ minLv = 875, qName = "Area2Quest", qNum = 1, mobHint = "merc" },
		{ minLv = 1000, qName = "ZombieQuest", qNum = 1, mobHint = "zombie" },
		{ minLv = 1500, qName = "PortQuest", qNum = 1, mobHint = "pirate" },
		{ minLv = 1900, qName = "HydraQuest", qNum = 1, mobHint = "dragon" },
		{ minLv = 2200, qName = "TikiQuest1", qNum = 1, mobHint = "crew" },
	}

	local RACE_UP_STEPS = {
		{ id = "race_s1", step = 1, label = "Kiểm tra/nhận nhiệm vụ Race & tìm NPC liên quan", locKey = "Kingdom of Rose / Cafe", needMob = false, findNpc = true },
		{ id = "race_s2", step = 2, label = "Đánh quái / Boss / tích lũy tiến độ Race", locKey = "Hydra Island", needMob = true, findNpc = false },
		{ id = "race_s3", step = 3, label = "Gọi xác nhận / nâng cấp Race & kích hoạt năng lực tộc", locKey = "Floating Turtle", needMob = false, findNpc = true },
		{ id = "race_s4", step = 4, label = "Hoàn tất chặng Race & chuẩn bị vòng kế tiếp", locKey = "Tiki Outpost", needMob = true, findNpc = false },
	}

	local HAKI_UNLOCK_STEPS = {
		{ id = "haki_s1", step = 1, label = "Tìm & tới NPC màu Haki / nhiệm vụ", locKey = "Kingdom of Rose / Cafe", needMob = false, findNpc = true },
		{ id = "haki_s2", step = 2, label = "Nhận nhiệm vụ & gọi mở khóa/mua màu Haki", locKey = "Port Town", needMob = false, findNpc = true },
		{ id = "haki_s3", step = 3, label = "Làm nhiệm vụ / đánh quái hoàn tất điều kiện", locKey = "Hydra Island", needMob = true, findNpc = false },
		{ id = "haki_s4", step = 4, label = "Quay lại NPC xác nhận & đổi màu Haki", locKey = "Tiki Outpost", needMob = false, findNpc = true },
	}

	local RAID_CHIPS = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Human", "Buddha", "Dough", "Phoenix" }
	local HAKI_COLORS = { "Pure Red", "Snow White", "Winter Sky", "Warmth", "Fiend", "Emerald", "Bright Yellow", "Summer" }
	local STAT_CHOICES = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }
	local BOAT_CHOICES = { "Guardian", "Mirage", "Lantern", "Beast Hunter", "Brigade" }
	local BOAT_SPEED_PRESETS = { 280, 360, 450, 550 }
	local BOAT_HEIGHT_PRESETS = { 2.5, 4.0, 6.0, 8.5 }
	local SPEED_PRESETS = { 260, 340, 420, 500 }
	local WALK_SPEED_PRESETS = { 90, 125, 165, 220 }
	local JUMP_POWER_PRESETS = { 95, 125, 155, 195 }
	local HOVER_HEIGHT_PRESETS = { 4.2, 5.5, 7.0, 9.0 }
	local STRIKE_RANGE_PRESETS = { 25, 45, 65, 90 }
	local FARM_POS_CHOICES = { "Above", "Behind", "Below" }

	local THEMES = {
		{ name = "Banana Gold", accent = Color3.fromRGB(250, 204, 21), ink = Color3.fromRGB(20, 16, 4) },
		{ name = "Maru Crimson", accent = Color3.fromRGB(255, 34, 62), ink = Color3.fromRGB(255, 250, 252) },
		{ name = "Cyan", accent = Color3.fromRGB(82, 224, 245), ink = Color3.fromRGB(10, 24, 30) },
		{ name = "Emerald", accent = Color3.fromRGB(78, 232, 152), ink = Color3.fromRGB(10, 26, 18) },
	}

	local CFG = {
		ThemeName = "Banana Gold",
		WalkSpeedVal = 125,
		ChangeWalkSpeed = true,
		JumpPowerVal = 125,
		ChangeJumpPower = true,
		WalkOnWater = true,
		EspMob = false,
		EspPlayer = false,
		EspChestFruit = false,
		StrikeRange = 45,
		FastHitInterval = 0.08,
		AutoClickM1 = true,
		AutoBuso = true,
		AutoKen = true,
		BringMobCount = 6,
		BringMob = true,
		GatherLiftOffset = 0.2,
		FastTweenSpeed = 360,
		HoverHeight = 4.5,
		FlyClearanceOffset = 8.0,
		SelectMethodFarm = "Above",
		DistanceFarmAura = 6000,
		AutoQuest = true,
		StartFarm = false,
		AutoRaceUp = false,
		AutoRaceAbility = true,
		SelectedRaidChip = "Buddha",
		AutoBuyChipAndStartRaid = true,
		AutoActivateRaidChip = true,
		AutoFarmRaid = false,
		AutoFullRaidLoop = false,
		SelectedHakiColor = "Pure Red",
		AutoUnlockHakiSteps = false,
		AutoUnlockAllHakiColors = false,
		AutoFindHakiNpcAndQuest = true,
		AutoGetHakiColor = false,
		AutoAwakenFruit = false,
		SelectedStat = "Melee",
		StatPointsPerTick = 5,
		AutoAddStats = false,
		AutoRemoteFruitSpin = false,
		FruitSpinInterval = 2.5,
		SelectedBoat = "Guardian",
		AutoGoBoatDealerAndBuy = false,
		AutoAdjustBoatHeight = true,
		BoatHeightOffset = 4.0,
		BoatSpeedVal = 380,
		AutoDriveBoat = true,
		AutoSeaAttack = false,
		AutoSailSpawnEvent = false,
		SelectedTargetIsland = "Tất Cả Đảo (Tuần Tự)",
		AutoHuntIsland = false,
		AutoStepIslandChain = false,
		AutoOffIslandOnComplete = false,
		AutoHopWhenMissingTarget = true,
		AutoSkipCompleted = true,
		FixLag = true,
		AutoRejoinDisconnect = false,
		AntiAFK = true,
	}

	local statusState = {
		dest = "None",
		step = "Idle",
		race = "Chưa up tộc",
		fruit = "Chưa gọi",
		haki = "Chưa mở khóa / chưa đổi",
		raid = "Sẵn sàng mua chip",
		awaken = "Chưa thức tỉnh",
		stats = "Chưa cộng",
		sea = "Chưa săn Sea",
		island = "Chưa chọn đảo",
		notify = "Chưa có thông báo",
	}

	local statusRefs = {
		dest = {}, step = {}, race = {}, fruit = {}, haki = {},
		raid = {}, awaken = {}, stats = {}, sea = {}, island = {},
	}

	local notifyBannerFrame, notifyBannerLabel = nil, nil
	local notifyToken = 0
	local lastHopAt = 0
	local missingTargetSince = 0
	local completedMap = {}

	local function markDone(key)
		if key then completedMap[key] = true end
	end

	local function isDone(key)
		return CFG.AutoSkipCompleted and key and completedMap[key] == true
	end

	local function resetCompletedGroup(prefix)
		for k, _ in pairs(completedMap) do
			if string.find(tostring(k), prefix, 1, true) == 1 then
				completedMap[k] = nil
			end
		end
	end

	local function refreshStatusLabels()
		for k, list in pairs(statusRefs) do
			local val = statusState[k] or ""
			for _, lbl in ipairs(list) do
				if lbl and lbl.Parent then
					lbl.Text = string.upper(string.sub(k, 1, 1)) .. string.sub(k, 2) .. ": " .. val
				end
			end
		end
	end

	local function showNotify(msg)
		statusState.notify = tostring(msg or "Hoàn thành")
		notifyToken = notifyToken + 1
		local tok = notifyToken
		if notifyBannerFrame and notifyBannerLabel then
			pcall(function()
				notifyBannerLabel.Text = "THÔNG BÁO: " .. statusState.notify
				notifyBannerFrame.Visible = true
			end)
			task.delay(4, function()
				if notifyToken == tok and notifyBannerFrame and notifyBannerFrame.Parent then
					pcall(function() notifyBannerFrame.Visible = false end)
				end
			end)
		end
	end

	local function setDest(label, pos, rootPart)
		if not label then
			statusState.dest = "None"
		elseif pos and rootPart then
			statusState.dest = string.format("%s (%dm)", tostring(label), math.floor((pos - rootPart.Position).Magnitude))
		else
			statusState.dest = tostring(label)
		end
		refreshStatusLabels()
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

	local function hopServerNow(reason)
		if not TeleportService or not HttpService or not player then return false end
		local now = os.clock()
		if (now - lastHopAt) < 12 then return false end
		lastHopAt = now
		showNotify("Đang Hop Server: " .. tostring(reason or "Tìm mục tiêu mới"))
		local okHop = false
		pcall(function()
			local raw = game:HttpGet(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=50", game.PlaceId))
			local data = HttpService:JSONDecode(raw)
			for _, s in ipairs(data.data or {}) do
				if s.id and s.id ~= game.JobId and (tonumber(s.playing) or 0) < (tonumber(s.maxPlayers) or 12) then
					okHop = true
					TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, player)
					return
				end
			end
		end)
		if not okHop then
			pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
		end
		return true
	end

	local function maybeHopOnMissing(now, contextLabel, hasTarget)
		if not CFG.AutoHopWhenMissingTarget then
			missingTargetSince = 0
			return false
		end
		if hasTarget then
			missingTargetSince = 0
			return false
		end
		if missingTargetSince == 0 then
			missingTargetSince = now
			return false
		end
		if (now - missingTargetSince) >= 8 then
			missingTargetSince = 0
			return hopServerNow(contextLabel)
		end
		return false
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

	local function getSelectedIslandPoint(cycleIdx)
		if not CFG.AutoStepIslandChain and CFG.SelectedTargetIsland and CFG.SelectedTargetIsland ~= "Tất Cả Đảo (Tuần Tự)" then
			for _, pt in ipairs(ISLAND_POINTS) do
				if pt.name == CFG.SelectedTargetIsland then
					return pt
				end
			end
		end
		return ISLAND_POINTS[cycleIdx] or ISLAND_POINTS[1]
	end

	local function pickNextUnfinishedIsland(startIdx)
		if not CFG.AutoSkipCompleted then
			return getSelectedIslandPoint(startIdx), startIdx
		end
		local total = #ISLAND_POINTS
		for offset = 0, total - 1 do
			local idx = ((startIdx - 1 + offset) % total) + 1
			local pt = ISLAND_POINTS[idx]
			if pt and not isDone("island_" .. pt.name) then
				return pt, idx
			end
		end
		resetCompletedGroup("island_")
		return ISLAND_POINTS[1], 1
	end

	local function findLocationByKeyword(kw)
		local low = string.lower(tostring(kw or ""))
		if #low == 0 then return nil end
		for _, pt in ipairs(ISLAND_POINTS) do
			if type(pt.name) == "string" and string.find(string.lower(pt.name), low, 1, true) then
				return pt.pos
			end
		end
		return nil
	end

	local function findNpcPos(keywords)
		local npcs = workspace:FindFirstChild("NPCs")
		if npcs then
			for _, npc in ipairs(npcs:GetChildren()) do
				local low = string.lower(npc.Name)
				for _, kw in ipairs(keywords) do
					if string.find(low, string.lower(kw), 1, true) then
						local p = npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true)
						if p then return p.Position, npc.Name end
					end
				end
			end
		end
		for _, kw in ipairs(keywords) do
			local lp = findLocationByKeyword(kw)
			if lp then return lp, kw end
		end
		return nil, nil
	end

	local HAKI_NPC_KEYWORDS = { "haki", "color", "colors", "dealer", "barista", "aura", "ken", "buso", "quest", "master", "race", "awk", "ancient" }

	local function findMatchingNpc(r, extraKeywords)
		if not r then return nil, nil, nil end
		local list = {}
		for _, kw in ipairs(HAKI_NPC_KEYWORDS) do table.insert(list, kw) end
		if extraKeywords then
			for _, kw in ipairs(extraKeywords) do table.insert(list, string.lower(kw)) end
		end
		local bestPos, bestObj, bestName, bestDist = nil, nil, nil, 15000
		local searchRoots = {}
		local npcsFolder = workspace:FindFirstChild("NPCs")
		if npcsFolder then table.insert(searchRoots, npcsFolder) end
		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Model") or child:IsA("Folder") then
				table.insert(searchRoots, child)
			end
		end
		for _, rootObj in ipairs(searchRoots) do
			for _, obj in ipairs(rootObj:GetDescendants()) do
				if obj:IsA("Model") or obj:IsA("BasePart") then
					local low = string.lower(obj.Name)
					local matched = false
					for _, kw in ipairs(list) do
						if string.find(low, kw, 1, true) then
							matched = true
							break
						end
					end
					if matched then
						local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
						if part then
							local d = (part.Position - r.Position).Magnitude
							if d < bestDist then
								bestDist = d
								bestPos = part.Position
								bestObj = obj
								bestName = obj.Name
							end
						end
					end
				end
			end
		end
		return bestPos, bestObj, bestName
	end

	local function interactWithNpcAndQuest(npcObj, col)
		pcall(function()
			if npcObj then
				for _, desc in ipairs(npcObj:GetDescendants()) do
					if desc:IsA("ProximityPrompt") then
						pcall(function() fireproximityprompt(desc) end)
					elseif desc:IsA("ClickDetector") then
						pcall(function() fireclickdetector(desc) end)
					end
				end
			end
			commF("StartQuest", "HakiQuest", 1)
			commF("ColorsDealer", "ChangeColor", col)
			commF("ColorsDealer", "Buy", col)
			commF("ColorsDealer", "Unlock", col)
		end)
	end

	local function findRaidChipTool(c)
		local containers = {}
		if c then table.insert(containers, c) end
		local bp = player and player:FindFirstChildOfClass("Backpack")
		if bp then table.insert(containers, bp) end
		for _, box in ipairs(containers) do
			for _, item in ipairs(box:GetChildren()) do
				if item:IsA("Tool") then
					local low = string.lower(item.Name)
					if string.find(low, "chip", 1, true) or string.find(low, "microchip", 1, true) then
						return item
					end
				end
			end
		end
		return nil
	end

	local function buyAndStartRaid(c, h)
		local ch = tostring(CFG.SelectedRaidChip or "Buddha")
		pcall(function()
			if CFG.AutoBuyChipAndStartRaid then
				commF("RaidsNpc", "Select", ch)
				commF("RaidsNpc", "BuyChip", ch)
				commF("RaidsNpc", "RaidChip", ch)
			end
		end)

		local chipTool = findRaidChipTool(c)
		local activated = false
		if CFG.AutoActivateRaidChip and chipTool and c and h then
			pcall(function()
				if chipTool.Parent ~= c then h:EquipTool(chipTool) end
				chipTool:Activate()
				if VirtualUser then
					VirtualUser:CaptureController()
					VirtualUser:ClickButton1(Vector2.new(640, 360), workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.identity)
				end
				activated = true
			end)
		end

		pcall(function()
			if CFG.AutoBuyChipAndStartRaid or CFG.AutoActivateRaidChip then
				commF("RaidsNpc", "Start")
				commF("RaidsNpc", "Join")
			end
		end)

		if activated then
			statusState.raid = "Đã mua & kích chip: " .. ch
		else
			statusState.raid = "Đã gọi mua/vào Raid: " .. ch
		end
		refreshStatusLabels()
		return activated
	end

	local function findBoatSeat(r)
		if not r then return nil, nil end
		local bestSeat, bestModel, bestDist = nil, nil, 1500
		local boatKeywords = { "boat", "ship", "guardian", "mirage", "lantern", "beast", "brigade", "caravel", "sloop", "raft" }
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj:IsA("Model") then
				local low = string.lower(obj.Name)
				local isBoat = false
				for _, kw in ipairs(boatKeywords) do
					if string.find(low, kw, 1, true) then isBoat = true; break end
				end
				if isBoat then
					local seat = obj:FindFirstChildWhichIsA("VehicleSeat", true)
					if seat then
						local d = (seat.Position - r.Position).Magnitude
						if d < bestDist then
							bestDist = d
							bestSeat = seat
							bestModel = obj
						end
					end
				end
			end
		end
		return bestSeat, bestModel
	end

	local function driveBoatToward(c, h, r, targetPos, dt, waterTopY)
		if not CFG.AutoDriveBoat or not r or not targetPos then return false end
		local seat, boatModel = findBoatSeat(r)
		if not seat then return false end

		pcall(function()
			if h.SeatPart ~= seat and (seat.Position - r.Position).Magnitude <= 140 then
				r.CFrame = seat.CFrame * CFrame.new(0, 2.5, 0)
				seat:Sit(h)
			end
		end)

		if h.SeatPart == seat then
			local lookTarget = Vector3.new(targetPos.X, seat.Position.Y, targetPos.Z)
			local delta = lookTarget - seat.Position
			local dist = delta.Magnitude
			local spd = math.clamp(tonumber(CFG.BoatSpeedVal) or 380, 120, 650)
			local stepDt = math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)
			local desiredY = seat.Position.Y
			if CFG.AutoAdjustBoatHeight then
				desiredY = (waterTopY or seat.Position.Y) + (tonumber(CFG.BoatHeightOffset) or 4.0)
			end

			pcall(function()
				if boatModel then
					for _, part in ipairs(boatModel:GetDescendants()) do
						if part:IsA("BasePart") then part.CanCollide = false end
					end
				end
				seat.MaxSpeed = math.max(seat.MaxSpeed or 120, spd)
				seat.Throttle = 1
				local curPos = seat.Position
				local nextFlatPos = curPos
				if dist > 3 then
					nextFlatPos = curPos + (delta.Unit * math.min(dist, spd * stepDt))
				end
				local finalPos = Vector3.new(nextFlatPos.X, desiredY, nextFlatPos.Z)
				if (lookTarget - finalPos).Magnitude > 0.2 then
					seat.CFrame = CFrame.lookAt(finalPos, Vector3.new(lookTarget.X, desiredY, lookTarget.Z))
				else
					seat.CFrame = CFrame.new(finalPos)
				end
				seat.AssemblyLinearVelocity = Vector3.zero
			end)
			return true
		end

		return false
	end

	local function spinFruitRemote()
		local res = nil
		pcall(function()
			res = commF("Cousin", "Buy")
			if res == nil then res = commF("Cousin") end
		end)
		if type(res) == "string" and #res > 0 then
			statusState.fruit = "Kết quả: " .. res
		elseif res ~= nil then
			statusState.fruit = "Đã gọi Cousin/Buy (" .. tostring(res) .. ")"
		else
			statusState.fruit = "Không nhận phản hồi (kiểm tra NPC/Belis/cooldown)"
		end
		refreshStatusLabels()
	end

	local function claimHakiColor(targetColor, npcObj)
		local col = tostring(targetColor or CFG.SelectedHakiColor or "Pure Red")
		interactWithNpcAndQuest(npcObj, col)
		statusState.haki = "Đã tìm NPC & gọi mở/đổi màu: " .. col
		refreshStatusLabels()
	end

	local raceStepIdx = 1
	local raceStepTimer = 0
	local lastRaceAbility = 0

	local function triggerRaceAbility()
		pcall(function()
			commF("RaceV3", "Activate")
			commF("RaceV4", "Activate")
			if VirtualInputManager then
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
			end
		end)
	end

	local function awakenNow()
		pcall(function() commF("Awakener", "Awaken") end)
		statusState.awaken = "Đã gửi lệnh Awaken"
		refreshStatusLabels()
	end

	local function addStatsNow()
		local amt = math.clamp(tonumber(CFG.StatPointsPerTick) or 5, 1, 50)
		pcall(function() commF("AddPoint", CFG.SelectedStat or "Melee", amt) end)
		statusState.stats = string.format("+%d %s", amt, tostring(CFG.SelectedStat))
		refreshStatusLabels()
	end

	local function buyBoatNow()
		local bn = tostring(CFG.SelectedBoat or "Guardian")
		pcall(function() commF("BuyBoat", bn) end)
		statusState.sea = "Đã gọi mua thuyền: " .. bn
		refreshStatusLabels()
	end

	local hoverVel, hoverGyro = nil, nil
	local isHovering = false
	local isNoClip = false
	local waterPart = nil
	local cachedWaterY = nil

	local function applyNoClip(c, on)
		if not c then return end
		pcall(function()
			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = not on end
			end
		end)
	end

	local function clearHover(h)
		if hoverVel then pcall(function() hoverVel:Destroy() end); hoverVel = nil end
		if hoverGyro then pcall(function() hoverGyro:Destroy() end); hoverGyro = nil end
		if h then pcall(function() h.PlatformStand = false end) end
		isHovering = false
		if isNoClip then
			isNoClip = false
			local c = player.Character
			if c then applyNoClip(c, false) end
		end
	end

	local function hoverAt(c, h, r, pos, lookPos, dt, speed, lockedY)
		if not r or not pos then return end
		isNoClip = true
		applyNoClip(c, true)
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
				hoverVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
				hoverVel.P = 4500
				hoverVel.Velocity = Vector3.zero
				hoverVel.Parent = r
			else
				hoverVel.Velocity = Vector3.zero
			end

			if lookPos and (lookPos - r.Position).Magnitude > 0.1 then
				if not hoverGyro or not hoverGyro.Parent then
					hoverGyro = Instance.new("BodyGyro")
					hoverGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
					hoverGyro.P = 30000
					hoverGyro.D = 450
					hoverGyro.Parent = r
				end
				hoverGyro.CFrame = CFrame.lookAt(r.Position, lookPos)
			elseif hoverGyro then
				hoverGyro:Destroy(); hoverGyro = nil
			end

			local targetGoal = (lockedY ~= nil) and Vector3.new(pos.X, lockedY, pos.Z) or pos
			local delta = targetGoal - r.Position
			local dist = delta.Magnitude
			local spd = math.clamp(tonumber(speed or CFG.FastTweenSpeed) or 360, 140, 680)
			if dist < 28 then spd = math.max(140, spd * (dist / 28)) end
			local stepDt = math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)

			local nextPos
			if dist > 0.3 then
				local step = math.min(dist, spd * stepDt)
				nextPos = r.Position + (delta.Unit * step)
			else
				nextPos = targetGoal
			end

			if lockedY ~= nil then
				nextPos = Vector3.new(nextPos.X, lockedY, nextPos.Z)
			end

			local finalCf = lookPos and (lookPos - nextPos).Magnitude > 0.1 and CFrame.lookAt(nextPos, lookPos) or CFrame.new(nextPos)
			r.CFrame = finalCf
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end)
	end

	local function getHighTravelGoal(r, destPos, clearOffset)
		local extra = math.clamp(tonumber(clearOffset or CFG.FlyClearanceOffset) or 8.0, 2.0, 28.0)
		local baseY = (destPos and destPos.Y or 0) + extra
		if r and destPos and (destPos - r.Position).Magnitude > 45 then
			baseY = math.max(baseY, r.Position.Y + (extra * 0.5))
		end
		return Vector3.new(destPos.X, baseY, destPos.Z), baseY
	end

	local function applySpeedAndJump(h)
		if not h then return end
		pcall(function()
			if CFG.ChangeWalkSpeed then
				h.WalkSpeed = math.clamp(tonumber(CFG.WalkSpeedVal) or 125, 16, 350)
			end
			if CFG.ChangeJumpPower then
				local jp = math.clamp(tonumber(CFG.JumpPowerVal) or 125, 50, 260)
				h.UseJumpPower = true
				h.JumpPower = jp
				local jh = math.clamp(jp * 0.18, 8.0, 48.0)
				pcall(function() h.JumpHeight = jh end)
			end
		end)
	end

	local function sampleWaterTopY(pos)
		local okW, wy = pcall(function()
			local bMin = Vector3.new(math.floor((pos.X - 6)/4)*4, math.floor((pos.Y - 24)/4)*4, math.floor((pos.Z - 6)/4)*4)
			local bMax = Vector3.new(math.floor((pos.X + 6)/4)*4, math.floor((pos.Y + 10)/4)*4, math.floor((pos.Z + 6)/4)*4)
			local reg = Region3.new(bMin, bMax):ExpandToGrid(4)
			local mats = workspace.Terrain:ReadVoxels(reg, 4)
			local foundY = nil
			for x = 1, mats.Size.X do
				for y = 1, mats.Size.Y do
					for z = 1, mats.Size.Z do
						if mats[x][y][z] == Enum.Material.Water then
							local candY = reg.CFrame.Position.Y - (reg.Size.Y * 0.5) + (y * 4)
							if not foundY or candY > foundY then foundY = candY end
						end
					end
				end
			end
			return foundY
		end)
		if okW and wy then
			cachedWaterY = wy
			return wy
		end
		return cachedWaterY
	end

	local function syncWalkOnWater(r, activeWalkMode)
		if not CFG.WalkOnWater or not activeWalkMode or not r then
			if waterPart and waterPart.Parent then
				pcall(function() waterPart.CanCollide = false end)
			end
			return cachedWaterY
		end
		local wy = sampleWaterTopY(r.Position)
		if wy and r.Position.Y >= (wy - 28) then
			if not waterPart or not waterPart.Parent then
				waterPart = Instance.new("Part")
				waterPart.Name = "AriWalkOnWaterFloor"
				waterPart.Anchored = true
				waterPart.CanCollide = true
				waterPart.Transparency = 1
				waterPart.Size = Vector3.new(128, 6, 128)
				waterPart.Parent = workspace
			end
			waterPart.CanCollide = true
			waterPart.CFrame = CFrame.new(r.Position.X, wy - 3.0, r.Position.Z)
			if r.Position.Y < (wy + 2.6) then
				pcall(function()
					r.CFrame = CFrame.new(r.Position.X, wy + 3.2, r.Position.Z)
					local curV = r.AssemblyLinearVelocity
					if curV.Y < 0 then
						r.AssemblyLinearVelocity = Vector3.new(curV.X, 0, curV.Z)
					end
				end)
			end
		elseif waterPart and waterPart.Parent then
			pcall(function() waterPart.CanCollide = false end)
		end
		return wy
	end

	local function findNearestMob(r, maxDist, hintLower)
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies or not r then return nil end
		local bestMob, bestD = nil, maxDist or 6000
		local fallbackMob, fallbackD = nil, maxDist or 6000
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and isAlive(m) then
				local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
				if hrp then
					local d = (hrp.Position - r.Position).Magnitude
					if d < fallbackD then
						fallbackD = d
						fallbackMob = m
					end
					if (not hintLower) or string.find(cleanMobName(m.Name), hintLower, 1, true) then
						if d < bestD then
							bestD = d
							bestMob = m
						end
					end
				end
			end
		end
		return bestMob or fallbackMob
	end

	local function findSeaTarget(r)
		if not r then return nil, nil end
		local bestPos, bestLabel, bestD = nil, nil, 9000
		local seaKeywords = { "terror", "shark", "piranha", "ship", "leviathan", "beast", "sea", "ghost", "hydra", "kraken" }
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and isAlive(m) then
					local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
					if hrp then
						local d = (hrp.Position - r.Position).Magnitude
						if d < bestD then
							bestD = d
							bestPos = hrp.Position
							bestLabel = "Sea Mob: " .. m.Name
						end
					end
				end
			end
		end
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj:IsA("Model") then
				local low = string.lower(obj.Name)
				for _, kw in ipairs(seaKeywords) do
					if string.find(low, kw, 1, true) then
						local p = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart", true)
						if p then
							local d = (p.Position - r.Position).Magnitude
							if d < bestD then
								bestD = d
								bestPos = p.Position
								bestLabel = "Sea Event: " .. obj.Name
							end
						end
						break
					end
				end
			end
		end
		return bestPos, bestLabel
	end

	local lastAttack = 0
	local lastSkill = 0
	local lastBring = 0
	local lastQuest = 0
	local lastFruitTick = 0
	local lastHakiTick = 0
	local lastRaidTick = 0
	local lastAwakenTick = 0
	local lastStatsTick = 0
	local lastBoatTick = 0
	local lastUiSync = 0
	local lastFixLag = 0
	local lastRejoin = 0
	local huntIslandIdx = 1
	local sailAngle = 0

	local function equipTool(c, h)
		if not c or not h then return nil end
		local cur = c:FindFirstChildOfClass("Tool")
		if cur then
			local low = string.lower(cur.Name)
			if not (string.find(low, "chip", 1, true) or string.find(low, "microchip", 1, true)) then
				return cur
			end
		end
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") then
					local low = string.lower(t.Name)
					if not (string.find(low, "chip", 1, true) or string.find(low, "microchip", 1, true)) then
						pcall(function() h:EquipTool(t) end)
						return t
					end
				end
			end
		end
		return nil
	end

	local function fireRealM1(tool, pos2D, camCf)
		pcall(function()
			local char = player and player.Character
			if tool and char and tool.Parent == char then
				pcall(function() tool:Activate() end)
			end
			if VirtualInputManager then
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(pos2D.X, pos2D.Y, 0, true, game, 1)
					VirtualInputManager:SendMouseButtonEvent(pos2D.X, pos2D.Y, 0, false, game, 1)
				end)
			end
			if VirtualUser then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:Button1Down(pos2D, camCf)
					VirtualUser:Button1Up(pos2D, camCf)
					VirtualUser:ClickButton1(pos2D, camCf)
				end)
			end
		end)
	end

	local function attackMob(c, mob, now)
		if not CFG.AutoClickM1 then return end
		local interval = math.clamp(tonumber(CFG.FastHitInterval) or 0.08, 0.065, 0.35)
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local tool = c and c:FindFirstChildOfClass("Tool")
		if not tool and c and hum then
			tool = equipTool(c, hum)
		end
		if (now - lastAttack) >= interval then
			lastAttack = now
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local pos2D = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
			local camCf = workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.identity
			fireRealM1(tool, pos2D, camCf)
		end
		if (now - lastSkill) >= 1.1 then
			lastSkill = now
			pcall(function()
				if VirtualInputManager then
					for _, keyCode in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }) do
						VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
						VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
					end
				end
			end)
		end
	end

	local function bringMobs(r, mainAnchorPos, mainMob, now)
		if not CFG.BringMob or not mainAnchorPos or (now - lastBring) < 0.1 then return end
		lastBring = now
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end
		local mainClean = mainMob and cleanMobName(mainMob.Name) or nil
		local maxC = math.clamp(tonumber(CFG.BringMobCount) or 6, 1, 6)
		local lift = math.clamp(tonumber(CFG.GatherLiftOffset) or 0.2, 0, 1.5)
		local reach = math.clamp(tonumber(CFG.StrikeRange) or 45, 15, 120)
		local strikeCenter = r and (r.Position + (r.CFrame.LookVector * 3.4)) or mainAnchorPos
		local n = 0
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and isAlive(m) and n < maxC then
				local mr = m:FindFirstChild("HumanoidRootPart")
				local mh = m:FindFirstChildOfClass("Humanoid")
				if mr and mh and (mr.Position - mainAnchorPos).Magnitude <= reach then
					if (not mainClean) or cleanMobName(m.Name) == mainClean then
						n = n + 1
						local ang = (n / math.max(1, maxC)) * math.pi * 2
						local gx = strikeCenter.X + math.cos(ang) * 0.85
						local gz = strikeCenter.Z + math.sin(ang) * 0.85
						local gy = mainAnchorPos.Y + lift
						pcall(function()
							mh.WalkSpeed = 0
							mr.CanCollide = false
							mr.AssemblyLinearVelocity = Vector3.zero
							mr.AssemblyAngularVelocity = Vector3.zero
							mr.CFrame = CFrame.new(gx, gy, gz)
						end)
					end
				end
			end
		end
	end

	local function getAboveMobPos(mr)
		local hOff = math.clamp(tonumber(CFG.HoverHeight) or 4.5, 3.4, 12.0)
		if CFG.SelectMethodFarm == "Behind" then
			return (-mr.CFrame.LookVector * 2.0) + Vector3.new(0, math.min(hOff, 3.8), 0)
		elseif CFG.SelectMethodFarm == "Below" then
			return Vector3.new(0, -2.6, 0)
		end
		return Vector3.new(0, hOff, 0)
	end

	local function stepRaceUp(c, h, r, dt, now)
		for _ = 1, #RACE_UP_STEPS do
			local st = RACE_UP_STEPS[raceStepIdx] or RACE_UP_STEPS[1]
			if isDone(st.id) then
				raceStepIdx = (raceStepIdx % #RACE_UP_STEPS) + 1
				raceStepTimer = 0
			else
				break
			end
		end
		if CFG.AutoSkipCompleted then
			local allRaceDone = true
			for _, st in ipairs(RACE_UP_STEPS) do
				if not isDone(st.id) then allRaceDone = false; break end
			end
			if allRaceDone then
				resetCompletedGroup("race_")
				raceStepIdx = 1
			end
		end

		local st = RACE_UP_STEPS[raceStepIdx] or RACE_UP_STEPS[1]
		raceStepTimer = raceStepTimer + math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)

		if CFG.AutoRaceAbility and (now - lastRaceAbility) >= 4.0 then
			lastRaceAbility = now
			triggerRaceAbility()
		end

		if st.needMob then
			local mob = findNearestMob(r, 2500)
			local mr = mob and mob:FindFirstChild("HumanoidRootPart")
			if mr then
				statusState.race = string.format("B%d/4: %s (%s)", st.step, st.label, mob.Name)
				setDest(mob.Name, mr.Position, r)
				equipTool(c, h)
				local fixedGoal = Vector3.new(mr.Position.X, mr.Position.Y + getAboveMobPos(mr).Y, mr.Position.Z)
				hoverAt(c, h, r, fixedGoal, mr.Position, dt, CFG.FastTweenSpeed, fixedGoal.Y)
				bringMobs(r, mr.Position, mob, now)
				attackMob(c, mob, now)
				if raceStepTimer >= 2.2 then
					markDone(st.id)
					raceStepTimer = 0
					raceStepIdx = (raceStepIdx % #RACE_UP_STEPS) + 1
				end
				return
			elseif CFG.AutoSkipCompleted then
				markDone(st.id)
				raceStepTimer = 0
				raceStepIdx = (raceStepIdx % #RACE_UP_STEPS) + 1
				statusState.race = string.format("B%d/4 xong/không có quái -> Bỏ qua", st.step)
				refreshStatusLabels()
				return
			end
		end

		local npcPos, npcObj, npcName = findMatchingNpc(r, { st.locKey })
		local targetPos = npcPos or findLocationByKeyword(st.locKey)
		local destName = npcName or st.locKey or "Race NPC"
		if targetPos and (targetPos - r.Position).Magnitude > 14 then
			statusState.race = string.format("B%d/4: Bay tới %s", st.step, destName)
			setDest(destName, targetPos, r)
			local highPos, highY = getHighTravelGoal(r, targetPos, CFG.FlyClearanceOffset)
			hoverAt(c, h, r, highPos, targetPos, dt, CFG.FastTweenSpeed, highY)
		else
			interactWithNpcAndQuest(npcObj, CFG.SelectedHakiColor)
			pcall(function()
				commF("RaceV3", "Buy")
				commF("RaceV3", "Upgrade")
				commF("RaceV4", "Buy")
				commF("RaceV4", "Upgrade")
			end)
			markDone(st.id)
			statusState.race = string.format("B%d/4 hoàn tất -> Bước tiếp", st.step)
			setDest(destName, targetPos or r.Position, r)
			raceStepTimer = 0
			raceStepIdx = (raceStepIdx % #RACE_UP_STEPS) + 1
		end
		refreshStatusLabels()
	end

	local hakiColorIdx = 1
	local hakiUnlockIdx = 1
	local hakiStepTimer = 0

	local function stepHakiUnlock(c, h, r, dt, now)
		pcall(function()
			if not c:FindFirstChild("HasBuso") then commF("Buso") end
			commF("Ken")
		end)

		for _ = 1, #HAKI_UNLOCK_STEPS do
			local st = HAKI_UNLOCK_STEPS[hakiUnlockIdx] or HAKI_UNLOCK_STEPS[1]
			if isDone(st.id) then
				hakiUnlockIdx = (hakiUnlockIdx % #HAKI_UNLOCK_STEPS) + 1
				hakiStepTimer = 0
			else
				break
			end
		end
		if CFG.AutoSkipCompleted then
			local allHakiDone = true
			for _, st in ipairs(HAKI_UNLOCK_STEPS) do
				if not isDone(st.id) then allHakiDone = false; break end
			end
			if allHakiDone then
				resetCompletedGroup("haki_")
				hakiUnlockIdx = 1
				if CFG.AutoUnlockAllHakiColors then
					hakiColorIdx = (hakiColorIdx % #HAKI_COLORS) + 1
				end
			end
		end

		local st = HAKI_UNLOCK_STEPS[hakiUnlockIdx] or HAKI_UNLOCK_STEPS[1]
		local allMode = CFG.AutoUnlockAllHakiColors
		local col = tostring(CFG.SelectedHakiColor or "Pure Red")
		if allMode then
			col = HAKI_COLORS[hakiColorIdx] or HAKI_COLORS[1]
		end

		hakiStepTimer = hakiStepTimer + math.clamp(tonumber(dt) or 0.016, 0.008, 0.05)
		local prefix = allMode and string.format("[%s %d/%d] ", col, hakiColorIdx, #HAKI_COLORS) or string.format("[%s] ", col)

		local npcPos, npcObj, npcName = nil, nil, nil
		if CFG.AutoFindHakiNpcAndQuest and st.findNpc then
			npcPos, npcObj, npcName = findMatchingNpc(r, { st.locKey })
		end

		if st.needMob then
			local mob = findNearestMob(r, 1200)
			local mr = mob and mob:FindFirstChild("HumanoidRootPart")
			if mr then
				statusState.haki = string.format("%sB%d/4: Đánh quái hoàn tất điều kiện", prefix, st.step)
				setDest(mob.Name, mr.Position, r)
				equipTool(c, h)
				local fixedGoal = Vector3.new(mr.Position.X, mr.Position.Y + getAboveMobPos(mr).Y, mr.Position.Z)
				hoverAt(c, h, r, fixedGoal, mr.Position, dt, CFG.FastTweenSpeed, fixedGoal.Y)
				bringMobs(r, mr.Position, mob, now)
				attackMob(c, mob, now)
				if hakiStepTimer >= 2.0 then
					markDone(st.id)
					hakiStepTimer = 0
					hakiUnlockIdx = (hakiUnlockIdx % #HAKI_UNLOCK_STEPS) + 1
				end
				return
			elseif CFG.AutoSkipCompleted then
				markDone(st.id)
				hakiStepTimer = 0
				hakiUnlockIdx = (hakiUnlockIdx % #HAKI_UNLOCK_STEPS) + 1
				statusState.haki = string.format("%sB%d/4 không có quái -> Bỏ qua", prefix, st.step)
				refreshStatusLabels()
				return
			end
		end

		local targetPos = npcPos or findNpcPos({ "Colors Dealer", st.locKey }) or findLocationByKeyword(st.locKey)
		local destName = npcName or st.locKey or "Haki NPC"
		if targetPos and (targetPos - r.Position).Magnitude > 14 then
			statusState.haki = string.format("%sB%d/4: Bay tới %s", prefix, st.step, destName)
			setDest(destName, targetPos, r)
			local highPos, highY = getHighTravelGoal(r, targetPos, CFG.FlyClearanceOffset)
			hoverAt(c, h, r, highPos, targetPos, dt, CFG.FastTweenSpeed, highY)
		else
			if CFG.AutoFindHakiNpcAndQuest then
				interactWithNpcAndQuest(npcObj, col)
			end
			if st.step == 2 or st.step == 4 then
				claimHakiColor(col, npcObj)
			end
			markDone(st.id)
			statusState.haki = string.format("%sB%d/4 xong -> Bước tiếp", prefix, st.step)
			setDest(destName, targetPos or r.Position, r)
			hakiStepTimer = 0
			hakiUnlockIdx = (hakiUnlockIdx % #HAKI_UNLOCK_STEPS) + 1
		end
		refreshStatusLabels()
	end

	local function runLightFixLag()
		if not CFG.FixLag then return end
		pcall(function()
			if Lighting then Lighting.GlobalShadows = false; Lighting.FogEnd = 1e9 end
			if workspace.Terrain then workspace.Terrain.WaterWaveSize = 0; workspace.Terrain.WaterWaveSpeed = 0 end
		end)
	end

	local espFolder = Instance.new("Folder")
	espFolder.Name = "AriEspFolder"
	espFolder.Parent = guiRoot
	local espCache = {}
	local lastEspTick = 0

	local function clearEsp()
		for k, item in pairs(espCache) do
			if item.bb then pcall(function() item.bb:Destroy() end) end
			if item.hl then pcall(function() item.hl:Destroy() end) end
			espCache[k] = nil
		end
	end

	local function ensureEspTag(key, part, hlModel, text, dist, col, useHl)
		if not part or not part.Parent then return end
		local it = espCache[key]
		if not it then
			it = {}
			local bb = Instance.new("BillboardGui")
			bb.Adornee = part
			bb.AlwaysOnTop = true
			bb.Size = UDim2.fromOffset(150, 20)
			bb.StudsOffset = Vector3.new(0, 2.4, 0)
			bb.Parent = espFolder
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.fromScale(1, 1)
			tl.BackgroundTransparency = 0.4
			tl.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
			tl.Font = Enum.Font.GothamBold
			tl.TextSize = 10
			tl.Parent = bb
			Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 4)
			it.bb, it.lbl = bb, tl
			if useHl and hlModel and hlModel.Parent then
				local hl = Instance.new("Highlight")
				hl.Adornee = hlModel
				hl.FillTransparency = 0.8
				hl.OutlineTransparency = 0.15
				hl.Parent = espFolder
				it.hl = hl
			end
			espCache[key] = it
		end
		if it.bb then it.bb.Adornee = part end
		if it.lbl then
			it.lbl.TextColor3 = col
			it.lbl.Text = string.format("%s [%dm]", tostring(text), math.floor(dist))
		end
	end

	local function stepEsp(now, r)
		if not (CFG.EspMob or CFG.EspPlayer or CFG.EspChestFruit) then
			if next(espCache) ~= nil then clearEsp() end
			return
		end
		if (now - lastEspTick) < 0.25 or not r then return end
		lastEspTick = now
		local seen = {}

		if CFG.EspMob then
			local enemies = workspace:FindFirstChild("Enemies")
			if enemies then
				local n = 0
				for _, m in ipairs(enemies:GetChildren()) do
					if n >= 20 then break end
					if m:IsA("Model") and isAlive(m) then
						local hrp = m:FindFirstChild("HumanoidRootPart")
						if hrp then
							local d = (hrp.Position - r.Position).Magnitude
							if d <= 1800 then
								n = n + 1
								local k = "m_" .. tostring(m:GetDebugId())
								seen[k] = true
								ensureEspTag(k, hrp, nil, m.Name, d, Color3.fromRGB(255, 90, 90), false)
							end
						end
					end
				end
			end
		end

		if CFG.EspPlayer and Players then
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= player and pl.Character then
					local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
					if hrp and isAlive(pl.Character) then
						local d = (hrp.Position - r.Position).Magnitude
						local k = "p_" .. tostring(pl.UserId)
						seen[k] = true
						ensureEspTag(k, hrp, pl.Character, pl.Name, d, Color3.fromRGB(82, 224, 245), true)
					end
				end
			end
		end

		if CFG.EspChestFruit then
			for _, ch in ipairs(workspace:GetChildren()) do
				if ch:IsA("Tool") then
					local hp = ch:FindFirstChild("Handle") or ch:FindFirstChildWhichIsA("BasePart")
					if hp then
						local d = (hp.Position - r.Position).Magnitude
						local k = "f_" .. tostring(ch:GetDebugId())
						seen[k] = true
						ensureEspTag(k, hp, ch, "Fruit: " .. ch.Name, d, Color3.fromRGB(250, 204, 21), false)
					end
				end
			end
		end

		for k, _ in pairs(espCache) do
			if not seen[k] then
				local item = espCache[k]
				if item.bb then pcall(function() item.bb:Destroy() end) end
				if item.hl then pcall(function() item.hl:Destroy() end) end
				espCache[k] = nil
			end
		end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "AriBananaHubV260Gui"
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

	notifyBannerFrame = Instance.new("Frame")
	notifyBannerFrame.AnchorPoint = Vector2.new(0.5, 0)
	notifyBannerFrame.Position = UDim2.new(0.5, 0, 0, 14)
	notifyBannerFrame.Size = UDim2.fromOffset(420, 30)
	notifyBannerFrame.BackgroundColor3 = PAL.Bg
	notifyBannerFrame.BorderSizePixel = 0
	notifyBannerFrame.ZIndex = 130
	notifyBannerFrame.Visible = false
	notifyBannerFrame.Parent = gui
	Instance.new("UICorner", notifyBannerFrame).CornerRadius = UDim.new(0, 7)
	local nbStroke = Instance.new("UIStroke", notifyBannerFrame)
	nbStroke.Color = Color3.fromRGB(78, 232, 152)
	nbStroke.Thickness = 1.5

	notifyBannerLabel = Instance.new("TextLabel")
	notifyBannerLabel.Size = UDim2.new(1, -16, 1, 0)
	notifyBannerLabel.Position = UDim2.fromOffset(8, 0)
	notifyBannerLabel.BackgroundTransparency = 1
	notifyBannerLabel.TextColor3 = Color3.fromRGB(78, 232, 152)
	notifyBannerLabel.Font = Enum.Font.GothamBold
	notifyBannerLabel.TextSize = 10.5
	notifyBannerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	notifyBannerLabel.Text = ""
	notifyBannerLabel.ZIndex = 131
	notifyBannerLabel.Parent = notifyBannerFrame

	local menuBtn = Instance.new("TextButton")
	menuBtn.Size = UDim2.fromOffset(78, 34)
	menuBtn.Position = UDim2.fromOffset(14, 118)
	menuBtn.Font = Enum.Font.GothamBold
	menuBtn.TextSize = 11.5
	menuBtn.Text = "ARI V26.0"
	menuBtn.ZIndex = 80
	menuBtn.Visible = false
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
	topTitle.Text = "ARI Banana Hub V26.0"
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
	rightTitle.Text = "Auto Raid Mọi Đảo"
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
		{ id = "AUTO_RAID", title = "Auto Raid Mọi Đảo" },
		{ id = "FARMING", title = "Đánh Quái & Up Tộc" },
		{ id = "ISLAND_HUNT", title = "Kiếm Đảo Từng Bước" },
		{ id = "HAKI_AWAKEN", title = "Màu Haki & Awaken" },
		{ id = "MOVEMENT", title = "Bay Cao / Xuyên Tường / Nước" },
		{ id = "SEA_EVENT", title = "Săn Sea & Lái Thuyền" },
		{ id = "STATS_HOP", title = "Auto Stats & Hop Server" },
		{ id = "ESP_TAB", title = "ESP Quái / Người / Trái" },
		{ id = "FRUIT_SPIN", title = "Quay Trái (Cousin)" },
		{ id = "NPC_INFO", title = "NPC Guide & TP" },
		{ id = "SETTING", title = "Setting / Fix Lag" },
	}

	local activeTab = "MOVEMENT"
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
	end

	local function clearRows()
		for k, _ in pairs(statusRefs) do statusRefs[k] = {} end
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

	local function addInfo(txt, ord, key)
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
		if key and statusRefs[key] then table.insert(statusRefs[key], l) end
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
		return {
			{ tab = "MOVEMENT", kind = "sec", title = "Đi Trên Mặt Nước + Chạy Nhanh + Nhảy Cao (Mặc Định ON)" },
			{ tab = "MOVEMENT", kind = "tog", label = "Đi Trên Mặt Nước (Không Rớt / Không Chìm)", val = CFG.WalkOnWater, fn = function()
				CFG.WalkOnWater = not CFG.WalkOnWater
				if not CFG.WalkOnWater and waterPart then pcall(function() waterPart:Destroy() end); waterPart = nil end
				renderPage(true)
			end },
			{ tab = "MOVEMENT", kind = "tog", label = "Chạy Nhanh (WalkSpeed)", val = CFG.ChangeWalkSpeed, fn = function()
				CFG.ChangeWalkSpeed = not CFG.ChangeWalkSpeed
				local _, h = getRig()
				if h and not CFG.ChangeWalkSpeed then pcall(function() h.WalkSpeed = 16 end) end
				renderPage(true)
			end },
			{ tab = "MOVEMENT", kind = "sel", label = "Tốc Độ Chạy Nhanh:", val = tostring(CFG.WalkSpeedVal), fn = function()
				local i = table.find(WALK_SPEED_PRESETS, CFG.WalkSpeedVal) or 2
				CFG.WalkSpeedVal = WALK_SPEED_PRESETS[(i % #WALK_SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "MOVEMENT", kind = "tog", label = "Nhảy Cao (JumpPower / JumpHeight)", val = CFG.ChangeJumpPower, fn = function()
				CFG.ChangeJumpPower = not CFG.ChangeJumpPower
				local _, h = getRig()
				if h and not CFG.ChangeJumpPower then
					pcall(function()
						h.JumpPower = 50
						pcall(function() h.JumpHeight = 7.2 end)
					end)
				end
				renderPage(true)
			end },
			{ tab = "MOVEMENT", kind = "sel", label = "Lực Nhảy Cao:", val = tostring(CFG.JumpPowerVal), fn = function()
				local i = table.find(JUMP_POWER_PRESETS, CFG.JumpPowerVal) or 2
				CFG.JumpPowerVal = JUMP_POWER_PRESETS[(i % #JUMP_POWER_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "MOVEMENT", kind = "sel", label = "Độ Cao Bay Vượt Chướng Ngại:", val = "+" .. tostring(CFG.FlyClearanceOffset) .. " studs", fn = function()
				local opts = { 6.0, 8.0, 12.0, 16.0 }
				local i = table.find(opts, CFG.FlyClearanceOffset) or 2
				CFG.FlyClearanceOffset = opts[(i % #opts) + 1]; renderPage(true)
			end },

			{ tab = "AUTO_RAID", kind = "sec", title = "Auto Raid Mọi Đảo (Tự Mua Chip + Kích Chip + Vào Đảo)" },
			{ tab = "AUTO_RAID", kind = "info", key = "raid", text = "Raid: " .. statusState.raid },
			{ tab = "AUTO_RAID", kind = "sel", label = "Chip Raid:", val = CFG.SelectedRaidChip, fn = function()
				local i = table.find(RAID_CHIPS, CFG.SelectedRaidChip) or 1
				CFG.SelectedRaidChip = RAID_CHIPS[(i % #RAID_CHIPS) + 1]; renderPage(true)
			end },
			{ tab = "AUTO_RAID", kind = "tog", label = "Tự Mua Chip & Vào Đảo Raid", val = CFG.AutoBuyChipAndStartRaid, fn = function()
				CFG.AutoBuyChipAndStartRaid = not CFG.AutoBuyChipAndStartRaid; renderPage(true)
			end },
			{ tab = "AUTO_RAID", kind = "tog", label = "Tự Kích Hoạt Chip Raid", val = CFG.AutoActivateRaidChip, fn = function()
				CFG.AutoActivateRaidChip = not CFG.AutoActivateRaidChip; renderPage(true)
			end },
			{ tab = "AUTO_RAID", kind = "tog", label = "Auto Full Raid Loop (Tự Mua Chip & Đánh Liên Tục)", val = CFG.AutoFullRaidLoop, fn = function()
				CFG.AutoFullRaidLoop = not CFG.AutoFullRaidLoop
				if CFG.AutoFullRaidLoop then
					CFG.AutoBuyChipAndStartRaid = true
					CFG.AutoFarmRaid = true
					local c, h = getRig()
					if c and h then buyAndStartRaid(c, h) end
				end
				renderPage(true)
			end },
			{ tab = "AUTO_RAID", kind = "tog", label = "Auto Farm Raid (Tự Mua Chip + Vào Đảo + Đánh)", val = CFG.AutoFarmRaid, fn = function()
				CFG.AutoFarmRaid = not CFG.AutoFarmRaid
				if CFG.AutoFarmRaid then
					local c, h = getRig()
					if c and h then buyAndStartRaid(c, h) end
				end
				renderPage(true)
			end },
			{ tab = "AUTO_RAID", kind = "btn", label = "Mua Chip & Kích Hoạt Raid Ngay", btn = "MUA CHIP", fn = function()
				local c, h = getRig()
				if c and h then buyAndStartRaid(c, h) end
				renderPage(true)
			end },

			{ tab = "FARMING", kind = "sec", title = "Đánh Quái & Up Tộc (Tự Dò Điều Kiện + Bỏ Qua Cái Xong)" },
			{ tab = "FARMING", kind = "info", key = "dest", text = "Dest: " .. statusState.dest },
			{ tab = "FARMING", kind = "info", key = "step", text = "Step: " .. statusState.step },
			{ tab = "FARMING", kind = "info", key = "race", text = "Race: " .. statusState.race },
			{ tab = "FARMING", kind = "tog", label = "Tự Dò Điều Kiện & Bỏ Qua Bước Đã Xong", val = CFG.AutoSkipCompleted, fn = function()
				CFG.AutoSkipCompleted = not CFG.AutoSkipCompleted; renderPage(true)
			end },
			{ tab = "FARMING", kind = "btn", label = "Reset Trạng Thái Đã Xong Để Chạy Lại", btn = "RESET", fn = function()
				completedMap = {}
				showNotify("Đã xóa danh sách hoàn thành, chạy lại từ đầu")
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Up Tộc Từng Bước (Tự Bỏ Qua Bước Xong)", val = CFG.AutoRaceUp, fn = function()
				CFG.AutoRaceUp = not CFG.AutoRaceUp
				raceStepIdx = 1
				raceStepTimer = 0
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Tự Kích Hoạt Năng Lực Tộc (T / Y)", val = CFG.AutoRaceAbility, fn = function()
				CFG.AutoRaceAbility = not CFG.AutoRaceAbility; renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Tầm Gom Gây Sát Thương:", val = tostring(CFG.StrikeRange) .. " studs", fn = function()
				local i = table.find(STRIKE_RANGE_PRESETS, CFG.StrikeRange) or 2
				CFG.StrikeRange = STRIKE_RANGE_PRESETS[(i % #STRIKE_RANGE_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Gom Quái Vào Tầm Đánh Võ/Trái/Kiếm", val = CFG.BringMob, fn = function() CFG.BringMob = not CFG.BringMob; renderPage(true) end },
			{ tab = "FARMING", kind = "tog", label = "Bắt Đầu Farm (Bay Xuyên Tường + M1)", val = CFG.StartFarm, fn = function()
				CFG.StartFarm = not CFG.StartFarm
				if not CFG.StartFarm then clearHover(nil) end
				renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Click M1 Liên Tục", val = CFG.AutoClickM1, fn = function() CFG.AutoClickM1 = not CFG.AutoClickM1; renderPage(true) end },
			{ tab = "FARMING", kind = "sel", label = "Độ Cao Bay Khi Đánh:", val = tostring(CFG.HoverHeight) .. " studs", fn = function()
				local i = table.find(HOVER_HEIGHT_PRESETS, CFG.HoverHeight) or 1
				CFG.HoverHeight = HOVER_HEIGHT_PRESETS[(i % #HOVER_HEIGHT_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Auto Quest", val = CFG.AutoQuest, fn = function() CFG.AutoQuest = not CFG.AutoQuest; renderPage(true) end },
			{ tab = "FARMING", kind = "sel", label = "Tốc Độ Bay Xuyên Tường:", val = tostring(CFG.FastTweenSpeed), fn = function()
				local i = table.find(SPEED_PRESETS, CFG.FastTweenSpeed) or 2
				CFG.FastTweenSpeed = SPEED_PRESETS[(i % #SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Vị Trí Đánh:", val = CFG.SelectMethodFarm, fn = function()
				local i = table.find(FARM_POS_CHOICES, CFG.SelectMethodFarm) or 1
				CFG.SelectMethodFarm = FARM_POS_CHOICES[(i % #FARM_POS_CHOICES) + 1]; renderPage(true)
			end },

			{ tab = "ISLAND_HUNT", kind = "sec", title = "Kiếm Đảo Từng Bước (Xong Đảo -> Bỏ Qua & Sang Đảo Mới)" },
			{ tab = "ISLAND_HUNT", kind = "info", key = "island", text = "Island: " .. statusState.island },
			{ tab = "ISLAND_HUNT", kind = "info", text = "Thông báo: " .. statusState.notify },
			{ tab = "ISLAND_HUNT", kind = "sel", label = "Đảo Đích:", val = CFG.SelectedTargetIsland, fn = function()
				local i = table.find(ISLAND_CHOICES, CFG.SelectedTargetIsland) or 1
				CFG.SelectedTargetIsland = ISLAND_CHOICES[(i % #ISLAND_CHOICES) + 1]; renderPage(true)
			end },
			{ tab = "ISLAND_HUNT", kind = "tog", label = "Kiếm Đảo Từng Bước (Bỏ Qua Đảo Đã Xong)", val = CFG.AutoStepIslandChain, fn = function()
				CFG.AutoStepIslandChain = not CFG.AutoStepIslandChain
				if CFG.AutoStepIslandChain then CFG.AutoHuntIsland = true end
				renderPage(true)
			end },
			{ tab = "ISLAND_HUNT", kind = "tog", label = "Bay Tới Đảo Đích Đã Chọn", val = CFG.AutoHuntIsland, fn = function() CFG.AutoHuntIsland = not CFG.AutoHuntIsland; renderPage(true) end },
			{ tab = "ISLAND_HUNT", kind = "tog", label = "Tự Hop Server Khi Không Có Mục Tiêu Cần Tìm", val = CFG.AutoHopWhenMissingTarget, fn = function()
				CFG.AutoHopWhenMissingTarget = not CFG.AutoHopWhenMissingTarget; renderPage(true)
			end },
			{ tab = "ISLAND_HUNT", kind = "tog", label = "Tới Đảo Tự Tắt & Báo", val = CFG.AutoOffIslandOnComplete, fn = function() CFG.AutoOffIslandOnComplete = not CFG.AutoOffIslandOnComplete; renderPage(true) end },

			{ tab = "HAKI_AWAKEN", kind = "sec", title = "Màu Haki (Tự Dò Điều Kiện & Bỏ Qua Bước Đã Xong) & Awaken" },
			{ tab = "HAKI_AWAKEN", kind = "info", key = "haki", text = "Haki: " .. statusState.haki },
			{ tab = "HAKI_AWAKEN", kind = "info", key = "awaken", text = "Awaken: " .. statusState.awaken },
			{ tab = "HAKI_AWAKEN", kind = "tog", label = "Tự Tìm NPC & Làm Nhiệm Vụ Mở Khóa Haki", val = CFG.AutoFindHakiNpcAndQuest, fn = function()
				CFG.AutoFindHakiNpcAndQuest = not CFG.AutoFindHakiNpcAndQuest; renderPage(true)
			end },
			{ tab = "HAKI_AWAKEN", kind = "tog", label = "Tự Động Làm Hết Mở Tất Cả Màu Haki (1->8)", val = CFG.AutoUnlockAllHakiColors, fn = function()
				CFG.AutoUnlockAllHakiColors = not CFG.AutoUnlockAllHakiColors
				if CFG.AutoUnlockAllHakiColors then
					CFG.AutoUnlockHakiSteps = true
					CFG.AutoFindHakiNpcAndQuest = true
					hakiColorIdx = 1
					hakiUnlockIdx = 1
					hakiStepTimer = 0
				end
				renderPage(true)
			end },
			{ tab = "HAKI_AWAKEN", kind = "tog", label = "Tự Làm Từng Bước Cho Màu Đang Chọn", val = CFG.AutoUnlockHakiSteps, fn = function()
				CFG.AutoUnlockHakiSteps = not CFG.AutoUnlockHakiSteps
				hakiUnlockIdx = 1
				hakiStepTimer = 0
				renderPage(true)
			end },
			{ tab = "HAKI_AWAKEN", kind = "sel", label = "Màu Haki:", val = CFG.SelectedHakiColor, fn = function()
				local i = table.find(HAKI_COLORS, CFG.SelectedHakiColor) or 1
				CFG.SelectedHakiColor = HAKI_COLORS[(i % #HAKI_COLORS) + 1]; renderPage(true)
			end },
			{ tab = "HAKI_AWAKEN", kind = "btn", label = "Đổi / Mua Màu Haki Ngay", btn = "ĐỔI MÀU", fn = function() claimHakiColor(CFG.SelectedHakiColor, nil); renderPage(true) end },
			{ tab = "HAKI_AWAKEN", kind = "tog", label = "Auto Đổi Màu Haki", val = CFG.AutoGetHakiColor, fn = function() CFG.AutoGetHakiColor = not CFG.AutoGetHakiColor; renderPage(true) end },
			{ tab = "HAKI_AWAKEN", kind = "btn", label = "Thức Tỉnh Trái Ngay", btn = "AWAKEN", fn = function() awakenNow(); renderPage(true) end },
			{ tab = "HAKI_AWAKEN", kind = "tog", label = "Auto Awaken", val = CFG.AutoAwakenFruit, fn = function() CFG.AutoAwakenFruit = not CFG.AutoAwakenFruit; renderPage(true) end },

			{ tab = "SEA_EVENT", kind = "sec", title = "Săn Sea Event & Tự Động Chạy Thuyền" },
			{ tab = "SEA_EVENT", kind = "info", key = "sea", text = "Sea: " .. statusState.sea },
			{ tab = "SEA_EVENT", kind = "tog", label = "Tự Lái Thuyền Tới Đảo Đích", val = CFG.AutoDriveBoat, fn = function() CFG.AutoDriveBoat = not CFG.AutoDriveBoat; renderPage(true) end },
			{ tab = "SEA_EVENT", kind = "sel", label = "Loại Thuyền:", val = CFG.SelectedBoat, fn = function()
				local i = table.find(BOAT_CHOICES, CFG.SelectedBoat) or 1
				CFG.SelectedBoat = BOAT_CHOICES[(i % #BOAT_CHOICES) + 1]; renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Bay Đến Nơi Bán Thuyền & Mua", val = CFG.AutoGoBoatDealerAndBuy, fn = function()
				CFG.AutoGoBoatDealerAndBuy = not CFG.AutoGoBoatDealerAndBuy; renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Nâng Độ Cao Thuyền So Với Mặt Nước", val = CFG.AutoAdjustBoatHeight, fn = function()
				CFG.AutoAdjustBoatHeight = not CFG.AutoAdjustBoatHeight; renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "sel", label = "Độ Cao Thuyền:", val = tostring(CFG.BoatHeightOffset), fn = function()
				local i = table.find(BOAT_HEIGHT_PRESETS, CFG.BoatHeightOffset) or 2
				CFG.BoatHeightOffset = BOAT_HEIGHT_PRESETS[(i % #BOAT_HEIGHT_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "sel", label = "Tốc Độ Thuyền:", val = tostring(CFG.BoatSpeedVal), fn = function()
				local i = table.find(BOAT_SPEED_PRESETS, CFG.BoatSpeedVal) or 2
				CFG.BoatSpeedVal = BOAT_SPEED_PRESETS[(i % #BOAT_SPEED_PRESETS) + 1]; renderPage(true)
			end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Hunt Sea (Chạy Thuyền / Săn Sea & Hop)", val = CFG.AutoSeaAttack, fn = function() CFG.AutoSeaAttack = not CFG.AutoSeaAttack; renderPage(true) end },
			{ tab = "SEA_EVENT", kind = "tog", label = "Auto Sail Patrol (Chạy Thuyền Tuần Tra)", val = CFG.AutoSailSpawnEvent, fn = function() CFG.AutoSailSpawnEvent = not CFG.AutoSailSpawnEvent; renderPage(true) end },

			{ tab = "STATS_HOP", kind = "sec", title = "Auto Stats & Hop Server" },
			{ tab = "STATS_HOP", kind = "info", key = "stats", text = "Stats: " .. statusState.stats },
			{ tab = "STATS_HOP", kind = "sel", label = "Chỉ Số:", val = CFG.SelectedStat, fn = function()
				local i = table.find(STAT_CHOICES, CFG.SelectedStat) or 1
				CFG.SelectedStat = STAT_CHOICES[(i % #STAT_CHOICES) + 1]; renderPage(true)
			end },
			{ tab = "STATS_HOP", kind = "btn", label = "Cộng Điểm Ngay", btn = "+ ĐIỂM", fn = function() addStatsNow(); renderPage(true) end },
			{ tab = "STATS_HOP", kind = "tog", label = "Auto Cộng Điểm", val = CFG.AutoAddStats, fn = function() CFG.AutoAddStats = not CFG.AutoAddStats; renderPage(true) end },
			{ tab = "STATS_HOP", kind = "btn", label = "Hop Server Tìm Mục Tiêu Ngay", btn = "HOP", fn = function() hopServerNow("Thủ công") end },

			{ tab = "ESP_TAB", kind = "sec", title = "ESP" },
			{ tab = "ESP_TAB", kind = "tog", label = "ESP Mob", val = CFG.EspMob, fn = function() CFG.EspMob = not CFG.EspMob; renderPage(true) end },
			{ tab = "ESP_TAB", kind = "tog", label = "ESP Player", val = CFG.EspPlayer, fn = function() CFG.EspPlayer = not CFG.EspPlayer; renderPage(true) end },
			{ tab = "ESP_TAB", kind = "tog", label = "ESP Fruit", val = CFG.EspChestFruit, fn = function() CFG.EspChestFruit = not CFG.EspChestFruit; renderPage(true) end },

			{ tab = "FRUIT_SPIN", kind = "sec", title = "Quay Trái (Cousin)" },
			{ tab = "FRUIT_SPIN", kind = "info", key = "fruit", text = "Fruit: " .. statusState.fruit },
			{ tab = "FRUIT_SPIN", kind = "btn", label = "Quay Trái Ngay", btn = "QUAY", fn = function() spinFruitRemote(); renderPage(true) end },
			{ tab = "FRUIT_SPIN", kind = "tog", label = "Tự Động Quay", val = CFG.AutoRemoteFruitSpin, fn = function() CFG.AutoRemoteFruitSpin = not CFG.AutoRemoteFruitSpin; renderPage(true) end },

			{ tab = "NPC_INFO", kind = "sec", title = "NPC Guide & TP" },
			{ tab = "NPC_INFO", kind = "btn", label = "Port Town (Boat Dealer)", btn = "TP", fn = function()
				local c, h, r = getRig()
				local p = findNpcPos({ "Boat Dealer", "Port Town" })
				if p and c and h and r then
					local hp, hy = getHighTravelGoal(r, p, CFG.FlyClearanceOffset)
					hoverAt(c, h, r, hp, p, 0.02, CFG.FastTweenSpeed, hy)
				end
			end },
			{ tab = "NPC_INFO", kind = "btn", label = "Cafe / Kingdom of Rose (Fruit/NPC)", btn = "TP", fn = function()
				local c, h, r = getRig()
				local p = findLocationByKeyword("Kingdom of Rose / Cafe")
				if p and c and h and r then
					local hp, hy = getHighTravelGoal(r, p, CFG.FlyClearanceOffset)
					hoverAt(c, h, r, hp, p, 0.02, CFG.FastTweenSpeed, hy)
				end
			end },
			{ tab = "NPC_INFO", kind = "btn", label = "Hot and Cold (Raid/Awaken)", btn = "TP", fn = function()
				local c, h, r = getRig()
				local p = findLocationByKeyword("Hot and Cold")
				if p and c and h and r then
					local hp, hy = getHighTravelGoal(r, p, CFG.FlyClearanceOffset)
					hoverAt(c, h, r, hp, p, 0.02, CFG.FastTweenSpeed, hy)
				end
			end },

			{ tab = "SETTING", kind = "sec", title = "Setting / Fix Lag" },
			{ tab = "SETTING", kind = "tog", label = "Fix Lag (Nhẹ Máy)", val = CFG.FixLag, fn = function() CFG.FixLag = not CFG.FixLag; runLightFixLag(); renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Chạy Nhanh (WalkSpeed)", val = CFG.ChangeWalkSpeed, fn = function() CFG.ChangeWalkSpeed = not CFG.ChangeWalkSpeed; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Nhảy Cao (JumpPower)", val = CFG.ChangeJumpPower, fn = function() CFG.ChangeJumpPower = not CFG.ChangeJumpPower; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Đi Trên Mặt Nước", val = CFG.WalkOnWater, fn = function() CFG.WalkOnWater = not CFG.WalkOnWater; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Anti AFK", val = CFG.AntiAFK, fn = function() CFG.AntiAFK = not CFG.AntiAFK; renderPage(true) end },
			{ tab = "SETTING", kind = "tog", label = "Auto Rejoin", val = CFG.AutoRejoinDisconnect, fn = function() CFG.AutoRejoinDisconnect = not CFG.AutoRejoinDisconnect; renderPage(true) end },
			{ tab = "SETTING", kind = "sel", label = "Theme:", val = CFG.ThemeName, fn = function()
				local idx = 1
				for i, th in ipairs(THEMES) do if th.name == CFG.ThemeName then idx = i break end end
				CFG.ThemeName = THEMES[(idx % #THEMES) + 1].name
				applyTheme(); renderPage(true)
			end },
		}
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
				local okMatch = searching
					and (string.find(string.lower(item.label or item.title or item.text or ""), q, 1, true) ~= nil)
					or (item.tab == activeTab)
				if okMatch then
					if item.kind == "sec" then addSec(item.title, idx); idx = idx + 1
					elseif item.kind == "info" then addInfo(item.text, idx, item.key); idx = idx + 1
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
			if not isUnloaded and CFG.AutoRejoinDisconnect and (os.clock() - lastRejoin) > 4 then
				lastRejoin = os.clock()
				pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			end
		end))
	end

	if RunService then
		track(RunService.Heartbeat:Connect(function(dt)
			if isUnloaded then return end
			pcall(function()
				local now = os.clock()

				if CFG.FixLag and (now - lastFixLag) >= 5 then
					lastFixLag = now; runLightFixLag()
				end
				if CFG.AutoRemoteFruitSpin and (now - lastFruitTick) >= (tonumber(CFG.FruitSpinInterval) or 2.5) then
					lastFruitTick = now; spinFruitRemote()
				end
				if CFG.AutoGetHakiColor and (now - lastHakiTick) >= 2.5 then
					lastHakiTick = now; claimHakiColor(CFG.SelectedHakiColor, nil)
				end
				if CFG.AutoAwakenFruit and (now - lastAwakenTick) >= 3.0 then
					lastAwakenTick = now; awakenNow()
				end
				if CFG.AutoAddStats and (now - lastStatsTick) >= 0.6 then
					lastStatsTick = now; addStatsNow()
				end

				local c, h, r = getRig()
				if not (c and h and r) then
					clearEsp(); clearHover(nil); return
				end

				applySpeedAndJump(h)
				stepEsp(now, r)
				if mainFrame.Visible and (now - lastUiSync) >= 0.45 then
					lastUiSync = now; refreshStatusLabels()
				end

				local hasWork = CFG.StartFarm or CFG.AutoRaceUp or CFG.AutoGoBoatDealerAndBuy or CFG.AutoHuntIsland
					or CFG.AutoStepIslandChain or CFG.AutoFarmRaid or CFG.AutoFullRaidLoop
					or CFG.AutoSeaAttack or CFG.AutoSailSpawnEvent or CFG.AutoUnlockHakiSteps or CFG.AutoUnlockAllHakiColors

				local waterTopY = syncWalkOnWater(r, not hasWork)

				if not hasWork then
					missingTargetSince = 0
					if isHovering then clearHover(h) end
					setDest(nil, nil, r)
				else
					isNoClip = true
					applyNoClip(c, true)
					if CFG.AutoBuso and not c:FindFirstChild("HasBuso") then pcall(function() commF("Buso") end) end
					if CFG.AutoKen then pcall(function() commF("Ken") end) end

					if CFG.AutoRaceUp then
						stepRaceUp(c, h, r, dt, now)
						return
					end

					if CFG.AutoUnlockHakiSteps or CFG.AutoUnlockAllHakiColors then
						stepHakiUnlock(c, h, r, dt, now)
						return
					end

					if CFG.AutoGoBoatDealerAndBuy then
						local dealerPos = findNpcPos({ "Boat Dealer", "Port Town" })
						if dealerPos and (dealerPos - r.Position).Magnitude > 14 then
							statusState.sea = "Đang bay xuyên tường tới nơi bán thuyền..."
							setDest("Boat Dealer", dealerPos, r)
							local hp, hy = getHighTravelGoal(r, dealerPos, CFG.FlyClearanceOffset)
							hoverAt(c, h, r, hp, dealerPos, dt, CFG.FastTweenSpeed, hy)
							return
						elseif (now - lastBoatTick) >= 1.5 then
							lastBoatTick = now
							buyBoatNow()
							CFG.AutoGoBoatDealerAndBuy = false
							showNotify("Đã tới nơi bán thuyền & gọi mua " .. tostring(CFG.SelectedBoat))
							renderPage(true)
						end
					end

					if CFG.AutoHuntIsland or CFG.AutoStepIslandChain then
						local pt, nextIdx = pickNextUnfinishedIsland(huntIslandIdx)
						huntIslandIdx = nextIdx
						if pt then
							local doneKey = "island_" .. tostring(pt.name)
							local nearMob = findNearestMob(r, 250)
							local mr = nearMob and nearMob:FindFirstChild("HumanoidRootPart")
							if mr and (mr.Position - pt.pos).Magnitude <= 350 then
								missingTargetSince = 0
								statusState.island = string.format("Dọn quái tại %s", tostring(pt.name))
								setDest(tostring(pt.name), mr.Position, r)
								equipTool(c, h)
								local fixedY = mr.Position.Y + getAboveMobPos(mr).Y
								hoverAt(c, h, r, Vector3.new(mr.Position.X, fixedY, mr.Position.Z), mr.Position, dt, CFG.FastTweenSpeed, fixedY)
								bringMobs(r, mr.Position, nearMob, now)
								attackMob(c, nearMob, now)
								return
							elseif (pt.pos - r.Position).Magnitude > 26 then
								missingTargetSince = 0
								statusState.island = string.format("Bay tới đảo %s (%dm)", tostring(pt.name), math.floor((pt.pos - r.Position).Magnitude))
								setDest(tostring(pt.name), pt.pos, r)
								local drove = driveBoatToward(c, h, r, pt.pos, dt, waterTopY)
								if not drove then
									local hp, hy = getHighTravelGoal(r, pt.pos, CFG.FlyClearanceOffset)
									hoverAt(c, h, r, hp, pt.pos, dt, CFG.FastTweenSpeed, hy)
								end
								return
							else
								local msg = "Đã xong đảo: " .. tostring(pt.name)
								statusState.island = msg
								markDone(doneKey)
								if CFG.AutoStepIslandChain or CFG.SelectedTargetIsland == "Tất Cả Đảo (Tuần Tự)" then
									huntIslandIdx = (huntIslandIdx % #ISLAND_POINTS) + 1
									showNotify(msg .. " -> Bỏ qua & sang đảo kế")
									renderPage(true)
								elseif CFG.AutoOffIslandOnComplete then
									CFG.AutoHuntIsland = false
									clearHover(h)
									showNotify(msg .. " -> Đã tự tắt")
									renderPage(true)
								else
									showNotify(msg)
								end
								return
							end
						end
					end

					if CFG.AutoFarmRaid or CFG.AutoFullRaidLoop then
						if (now - lastRaidTick) >= 1.4 then
							lastRaidTick = now
							buyAndStartRaid(c, h)
						end
						local mob = findNearestMob(r, 8000)
						local mr = mob and mob:FindFirstChild("HumanoidRootPart")
						if mr then
							missingTargetSince = 0
							statusState.raid = "Diệt quái Raid: " .. mob.Name
							setDest(mob.Name, mr.Position, r)
							equipTool(c, h)
							local fixedY = mr.Position.Y + getAboveMobPos(mr).Y
							hoverAt(c, h, r, Vector3.new(mr.Position.X, fixedY, mr.Position.Z), mr.Position, dt, CFG.FastTweenSpeed, fixedY)
							bringMobs(r, mr.Position, mob, now)
							attackMob(c, mob, now)
							return
						else
							local raidHubPos = findLocationByKeyword("Hot and Cold") or Vector3.new(-6027, 15, -5071)
							statusState.raid = "Đang mua/kích chip & bay tới Raid"
							setDest("Raid Zone", raidHubPos, r)
							if (raidHubPos - r.Position).Magnitude > 24 then
								local hp, hy = getHighTravelGoal(r, raidHubPos, CFG.FlyClearanceOffset)
								hoverAt(c, h, r, hp, raidHubPos, dt, CFG.FastTweenSpeed, hy)
							end
							return
						end
					end

					if CFG.AutoSeaAttack or CFG.AutoSailSpawnEvent then
						local seaPos, seaLabel = findSeaTarget(r)
						if seaPos then
							missingTargetSince = 0
							statusState.sea = seaLabel or "Đang săn Sea mục tiêu"
							setDest(seaLabel or "Sea Target", seaPos, r)
							equipTool(c, h)
							local hoverPos = seaPos + Vector3.new(0, math.max(10, CFG.FlyClearanceOffset), 0)
							local droveSea = driveBoatToward(c, h, r, hoverPos, dt, waterTopY)
							if not droveSea then
								hoverAt(c, h, r, hoverPos, seaPos, dt, CFG.BoatSpeedVal, hoverPos.Y)
							end
							local nearSeaMob = findNearestMob(r, 140)
							if nearSeaMob then attackMob(c, nearSeaMob, now) end
							return
						else
							if maybeHopOnMissing(now, "Không thấy Sea Event / quái biển", false) then
								return
							end
							sailAngle = sailAngle + (math.clamp(tonumber(dt) or 0.016, 0.008, 0.05) * 0.22)
							local yOff = math.max(14, (tonumber(CFG.BoatHeightOffset) or 4.0) + CFG.FlyClearanceOffset)
							local p = Vector3.new(math.cos(sailAngle) * 2400, yOff, math.sin(sailAngle) * 2400)
							statusState.sea = string.format("Bay/Lái Sea | Cao +%.1f | Spd %d", CFG.BoatHeightOffset, CFG.BoatSpeedVal)
							setDest("Sea Patrol", p, r)
							local droveSea = driveBoatToward(c, h, r, p, dt, waterTopY)
							if not droveSea then
								hoverAt(c, h, r, p, p + Vector3.new(-math.sin(sailAngle), 0, math.cos(sailAngle)), dt, CFG.BoatSpeedVal, yOff)
							end
							return
						end
					end

					if CFG.StartFarm then
						local chosen = QUEST_PROGRESSION[1]
						if CFG.AutoQuest and (now - lastQuest) >= 2.2 then
							lastQuest = now
							local lv = 1
							pcall(function()
								local d = player:FindFirstChild("Data")
								if d and d:FindFirstChild("Level") then lv = tonumber(d.Level.Value) or 1 end
							end)
							for _, q in ipairs(QUEST_PROGRESSION) do
								if lv >= q.minLv then chosen = q else break end
							end
							pcall(function() commF("StartQuest", chosen.qName, chosen.qNum) end)
						end
						local mob = findNearestMob(r, CFG.DistanceFarmAura, chosen and chosen.mobHint)
						local mr = mob and mob:FindFirstChild("HumanoidRootPart")
						if mr then
							missingTargetSince = 0
							statusState.step = "Đánh: " .. mob.Name
							setDest(mob.Name, mr.Position, r)
							equipTool(c, h)
							local fixedY = mr.Position.Y + getAboveMobPos(mr).Y
							hoverAt(c, h, r, Vector3.new(mr.Position.X, fixedY, mr.Position.Z), mr.Position, dt, CFG.FastTweenSpeed, fixedY)
							bringMobs(r, mr.Position, mob, now)
							attackMob(c, mob, now)
						else
							statusState.step = "Không thấy quái gần"
							setDest("None", nil, r)
							maybeHopOnMissing(now, "Hết quái ở đảo hiện tại", false)
						end
					end
				end
			end)
		end))
	end

	applyTheme()
	renderPage(false)

	task.spawn(function()
		local th = getTheme()
		local loadFrame = Instance.new("Frame")
		loadFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		loadFrame.Position = UDim2.fromScale(0.5, 0.5)
		loadFrame.Size = UDim2.fromOffset(320, 124)
		loadFrame.BackgroundColor3 = PAL.Bg
		loadFrame.BorderSizePixel = 0
		loadFrame.ZIndex = 120
		loadFrame.Parent = gui
		Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 8)
		local lStroke = Instance.new("UIStroke", loadFrame)
		lStroke.Color = th.accent
		lStroke.Thickness = 1.5

		local tLbl = Instance.new("TextLabel")
		tLbl.Position = UDim2.fromOffset(14, 12)
		tLbl.Size = UDim2.new(1, -28, 0, 20)
		tLbl.BackgroundTransparency = 1
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextColor3 = th.accent
		tLbl.Font = Enum.Font.GothamBold
		tLbl.TextSize = 13
		tLbl.Text = "ARI BANANA HUB V26.0"
		tLbl.ZIndex = 121
		tLbl.Parent = loadFrame

		local sLbl = Instance.new("TextLabel")
		sLbl.Position = UDim2.fromOffset(14, 36)
		sLbl.Size = UDim2.new(1, -28, 0, 18)
		sLbl.BackgroundTransparency = 1
		sLbl.TextXAlignment = Enum.TextXAlignment.Left
		sLbl.TextColor3 = PAL.Text
		sLbl.Font = Enum.Font.GothamBold
		sLbl.TextSize = 10
		sLbl.Text = "Loading ARI BANANA HUB V26.0..."
		sLbl.ZIndex = 121
		sLbl.Parent = loadFrame

		local bg = Instance.new("Frame")
		bg.Position = UDim2.fromOffset(14, 62)
		bg.Size = UDim2.new(1, -28, 0, 12)
		bg.BackgroundColor3 = PAL.Row
		bg.BorderSizePixel = 0
		bg.ZIndex = 121
		bg.Parent = loadFrame
		Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = th.accent
		fill.BorderSizePixel = 0
		fill.ZIndex = 122
		fill.Parent = bg
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local pct = Instance.new("TextLabel")
		pct.Position = UDim2.fromOffset(14, 82)
		pct.Size = UDim2.new(1, -28, 0, 18)
		pct.BackgroundTransparency = 1
		pct.TextXAlignment = Enum.TextXAlignment.Right
		pct.TextColor3 = PAL.Sub
		pct.Font = Enum.Font.GothamBold
		pct.TextSize = 10
		pct.Text = "0%"
		pct.ZIndex = 121
		pct.Parent = loadFrame

		local steps = {
			{ 30, "Enabling walk on water, run speed & high jump..." },
			{ 65, "Locking continuous movement overrides..." },
			{ 100, "Ready!" },
		}
		local cur = 0
		for _, st in ipairs(steps) do
			sLbl.Text = st[2]
			while cur < st[1] do
				cur = math.min(st[1], cur + 5)
				fill.Size = UDim2.fromScale(cur / 100, 1)
				pct.Text = tostring(cur) .. "%"
				task.wait(0.02)
			end
			task.wait(0.06)
		end

		pcall(function() loadFrame:Destroy() end)
		menuBtn.Visible = true
		mainFrame.Visible = true
		renderPage(true)
	end)
end)()
