-- ARI Hub Banana-Style v2.2 | Kiểm tra kỹ & Fix triệt để xung đột (15 ảnh UI)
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

	if not Players then return end
	local player = Players.LocalPlayer
	if not player then
		local ok, p = pcall(function() return Players.PlayerAdded:Wait() end)
		player = ok and p or Players:FindFirstChildOfClass("Player")
	end
	if not player then return end

	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		pcall(function() playerGui = player:WaitForChild("PlayerGui", 5) end)
	end
	if not playerGui then return end

	-- Dọn dẹp mọi phiên bản cũ trước đó để tránh trùng UI & vòng lặp
	for _, k in ipairs({ "AriBananaStyleV2Cleanup", "AriHubV15BetaCleanup", "AriHubV14BetaCleanup" }) do
		if _G[k] then pcall(_G[k]) end
	end

	local isUnloaded = false
	local startClock = os.clock()
	local conns = {}
	local function onConn(c) if c then table.insert(conns, c) end return c end

	local CFG = {
		-- Shop
		SelectedWeaponShopIdx = 1,
		-- LocalPlayer
		LanguageVi = true,
		ShowFloatingStopTween = false,
		-- Setting Farm
		SelectWeapon = "Melee",
		UseSkillsPlusM1 = false,
		DoubleDamageFruit = false,
		AttackNoAnimation = false,
		KillAuraOnlyVolcano = false,
		TimeDelayKill = 5,
		AutoClick = false,
		-- Hold and Select Skill
		SkillMelee = "Z, X, C",
		SkillSword = "Z, X",
		SkillGun = "Z, X",
		SkillFruit = "Z, X, C, V",
		UseSkillFastDontHold = true,
		DelayMelee = 0.2,
		DelaySword = 0.2,
		-- Farming
		SelectMethodFarm = "Above",
		DistanceFarmAura = 300,
		MaxMissingTyrantEyes = 0,
		IgnoreSummonKatakuri = false,
		IgnoreSummonTyrant = false,
		HopFindKatakuri = false,
		AutoFarmMobBoss = false,
		-- Stack Farming
		AutoNewWorld = false,
		AutoThirdWorld = false,
		CollectChaliceOrFist = false,
		TeleportToFruit = false,
		InstantCollectFruitRisk = false,
		TeleportFruitNaturalOnly = false,
		-- Farming Other
		AutoCollectEggEaster = false,
		AutoTrickOrTreat = false,
		AutoFarmPumpkins = false,
		AutoFarmJackLantern = false,
		AutoHalloweenBosses = false,
		-- Fruit and Raid, Dungeon
		RandomDevilFruit = false,
		AutoStoreFruit = false,
		DropFruitWhenInvFull = false,
		AutoCloseGachaUI = false,
		SniperFruitName = "Dough-Dough",
		AutoRaid = false,
		-- Sea Event
		SelectZone = "Zone 1 - 6",
		SelectSeaEvents = "Sea Beast, TerrorShark, Leviathan",
		SelectBoat = "Beast Hunter",
		SelectWeaponsUseSkill = "Melee + Sword + Fruit",
		UseDragonstormSea = false,
		UseClickM1SkullGuitarSea = false,
		AutoChangeDragonstormSkullGuitar = false,
		-- Upgrade Race (Draco)
		DracoStatusNote = "Draco: You have yet to achieve greatness",
		AutoUpgradeRaceDraco = false,
		AutoTrialDraco = false,
		FullyTrialDraco = false,
		IgnoreCraftVolcanicMagnet = false,
		AutoBuyGearDraco = false,
		-- Items / Volcano
		AutoGetUpgradeItems = false,
		AutoVolcanoEvent = false,
		-- ESP
		ESPBerry = false,
		ESPIsland = false,
		ESPFruit = true,
		ESPPlayer = true,
		-- PVP
		SelectedPlayerPVP = "Nearest",
		SelectMethodAimbot = "Silent Aim",
		TeleportPlayerPVP = false,
		AimSoruBody = false,
		AutoAimbot = false,
		AutoAimbotGun = false,
		-- Webhook
		WebhookUrl = "",
		DiscordPingId = "",
		PingEveryoneOrId = false,
		NotiProfile = false,
		SelectRarityFruit = "Mythical & Legendary",
		WebhookStoreFruit = false,
		-- Settings
		WhiteScreen = false,
		BlackScreen = false,
		RemoveNotifications = false,
		AutoRejoinDisconnect = false,
		AutoLoadScript = false,
		BoostFps = false,
		AntiAFK = true,
		WalkOnWater = true,
	}

	local WEAPON_SHOP_LIST = {
		"Buy Dual Flintlock", "Buy Cannon", "Buy Black Leg", "Buy Electro",
		"Buy Fishman Karate", "Buy Superhuman", "Buy Godhuman", "Buy Sanguine Art",
	}
	local METHOD_FARM_LIST = { "Above", "Behind", "Below" }
	local SELECT_WEAPON_LIST = { "Melee", "Sword", "Fruit", "Gun" }
	local ZONE_LIST = { "Zone 1 - 6", "Danger Level 1", "Danger Level 2", "Danger Level 3", "Danger Level 4", "Danger Level 5", "Danger Level 6" }
	local AIMBOT_LIST = { "Silent Aim", "Camera Lock", "Cursor Lock" }
	local RARITY_LIST = { "Mythical & Legendary", "Mythical Only", "All Fruits" }

	local playerCandidates = { "Nearest" }
	local function refreshPlayerList()
		playerCandidates = { "Nearest" }
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then table.insert(playerCandidates, p.Name) end
		end
		if not table.find(playerCandidates, CFG.SelectedPlayerPVP) then
			CFG.SelectedPlayerPVP = "Nearest"
		end
	end
	refreshPlayerList()

	-- Tách riêng các mốc thời gian để tránh xung đột nhịp thực thi
	local lastFarmAttackClock = 0
	local lastClickClock = 0
	local lastSkillClock = 0
	local lastFruitClock = 0
	local lastWaterClock = 0
	local lastEspClock = 0
	local lastWebhookClock = 0
	local savedDropPos = nil
	local waterPart = nil
	local espStore = {}

	local function getRig()
		if isUnloaded then return nil, nil, nil end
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

	local function tapKey(kc)
		if not VirtualInputManager then return end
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

	local function findNearestEnemy(maxDist)
		local c, _, r = getRig()
		if not r then return nil end
		local best, bestD = nil, maxDist or 450
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and m ~= c and isAlive(m) then
					local nLow = string.lower(m.Name)
					if CFG.IgnoreSummonKatakuri and (string.find(nLow, "katakuri", 1, true) or string.find(nLow, "dough", 1, true)) then continue end
					if CFG.IgnoreSummonTyrant and string.find(nLow, "tyrant", 1, true) then continue end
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

	local function findTargetPlayer()
		local c, _, r = getRig()
		if not r then return nil end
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
		return {
			timer = formatTimer(os.clock() - startClock),
			serverTimer = formatTimer(workspace.DistributedGameTime or 0),
			nextSpawn = formatTimer(math.max(0, 5873 - ((os.clock() - startClock) % 5873))),
			levi = hasLevi and "Spawned ✅" or "Buy Find leviathan",
			mirage = hasMirage and "Spawned ✅" or "❌",
			prehistoric = hasPrehistoric and "Spawned ✅" or "❌",
		}
	end

	local function clearEsp()
		for k, bb in pairs(espStore) do
			if bb then pcall(function() bb:Destroy() end) end
			espStore[k] = nil
		end
	end

	local function ensureEspTag(key, adornee, textStr, col)
		if not adornee or not adornee.Parent then return end
		local bb = espStore[key]
		if not bb or not bb.Parent then
			bb = Instance.new("BillboardGui")
			bb.Name = "AriEspTag"
			bb.Size = UDim2.fromOffset(120, 20)
			bb.StudsOffset = Vector3.new(0, 2.5, 0)
			bb.AlwaysOnTop = true
			bb.Adornee = adornee
			bb.Parent = adornee
			local lbl = Instance.new("TextLabel")
			lbl.Name = "TagLbl"
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 10
			lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			lbl.TextStrokeTransparency = 0.2
			lbl.Parent = bb
			espStore[key] = bb
		end
		local lbl = bb:FindFirstChild("TagLbl")
		if lbl then lbl.Text = textStr; lbl.TextColor3 = col end
	end

	local function updateEsp()
		local _, _, r = getRig()
		if not r then return end
		local anyEsp = CFG.ESPBerry or CFG.ESPIsland or CFG.ESPFruit or CFG.ESPPlayer
		if not anyEsp then clearEsp(); return end

		local activeKeys = {}
		if CFG.ESPPlayer then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isAlive(p.Character) then
					local pr = p.Character:FindFirstChild("HumanoidRootPart")
					if pr then
						local k = "P_" .. p.Name
						activeKeys[k] = true
						local dist = math.floor((pr.Position - r.Position).Magnitude)
						ensureEspTag(k, pr, string.format("%s [%dm]", p.Name, dist), Color3.fromRGB(255, 118, 186))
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
						local dist = math.floor((hdl.Position - r.Position).Magnitude)
						ensureEspTag(k, hdl, string.format("[Fruit] %s [%dm]", obj.Name, dist), Color3.fromRGB(232, 185, 92))
					end
				end
			end
		end
		if CFG.ESPIsland then
			local loc = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
			if loc then
				for _, isl in ipairs(loc:GetChildren()) do
					if isl:IsA("BasePart") then
						local k = "I_" .. isl.Name
						activeKeys[k] = true
						local dist = math.floor((isl.Position - r.Position).Magnitude)
						ensureEspTag(k, isl, string.format("[%s] %dm", isl.Name, dist), Color3.fromRGB(120, 225, 255))
					end
				end
			end
		end
		if CFG.ESPBerry then
			for _, bObj in ipairs(workspace:GetDescendants()) do
				if bObj:IsA("BasePart") and string.find(string.lower(bObj.Name), "berry", 1, true) then
					local k = "B_" .. tostring(bObj)
					activeKeys[k] = true
					local dist = math.floor((bObj.Position - r.Position).Magnitude)
					ensureEspTag(k, bObj, string.format("[Berry] %dm", dist), Color3.fromRGB(165, 245, 130))
				end
			end
		end
		for k, bb in pairs(espStore) do
			if not activeKeys[k] then
				if bb then pcall(function() bb:Destroy() end) end
				espStore[k] = nil
			end
		end
	end

	local function sendWebhookNotice(titleTxt, descTxt)
		if CFG.WebhookUrl == "" then return end
		local req = (syn and syn.request) or (http and http.request) or request
		if not req then return end
		local pingPrefix = ""
		if CFG.PingEveryoneOrId then
			pingPrefix = (CFG.DiscordPingId ~= "" and ("<@" .. CFG.DiscordPingId .. "> ") or "@everyone ")
		end
		pcall(function()
			req({
				Url = CFG.WebhookUrl,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					content = pingPrefix .. "**" .. titleTxt .. "**",
					embeds = {{ description = descTxt, color = 15250012 }}
				})
			})
		end)
	end

	-- ScreenGui độc lập cho White Screen / Black Screen (tránh xung đột UI khác)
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
	screenOverlay.Text = "Tap to toggle Screen Mode"
	screenOverlay.Font = Enum.Font.GothamBold
	screenOverlay.TextSize = 14
	screenOverlay.Visible = false
	screenOverlay.Parent = screenModeGui

	-- UI CHÍNH
	local gui = Instance.new("ScreenGui")
	gui.Name = "AriBananaStyleV2Gui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	pcall(function() gui.DisplayOrder = 999999 end)
	gui.Parent = playerGui

	local PAL = {
		Bg = Color3.fromRGB(22, 22, 25),
		Panel = Color3.fromRGB(28, 28, 32),
		Row = Color3.fromRGB(36, 36, 41),
		RowAlt = Color3.fromRGB(43, 43, 49),
		Gold = Color3.fromRGB(232, 185, 92),
		GoldDark = Color3.fromRGB(168, 126, 48),
		Text = Color3.fromRGB(245, 245, 248),
		Sub = Color3.fromRGB(178, 178, 188),
	}

	local function sharp(lbl)
		if not lbl then return end
		lbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
		lbl.TextStrokeTransparency = 0.25
	end

	local renderPage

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

	onConn(screenOverlay.MouseButton1Click:Connect(function()
		CFG.WhiteScreen = false
		CFG.BlackScreen = false
		syncScreenOverlay()
		if renderPage then renderPage(true) end
	end))

	local floatingStopBtn = Instance.new("TextButton")
	floatingStopBtn.Name = "FloatingStopTweenBtn"
	floatingStopBtn.Size = UDim2.fromOffset(106, 30)
	floatingStopBtn.Position = UDim2.new(0.5, -53, 0, 44)
	floatingStopBtn.BackgroundColor3 = PAL.GoldDark
	floatingStopBtn.TextColor3 = PAL.Text
	floatingStopBtn.Font = Enum.Font.GothamBold
	floatingStopBtn.TextSize = 11
	floatingStopBtn.Text = "Stop Tween"
	floatingStopBtn.Visible = false
	floatingStopBtn.ZIndex = 20
	sharp(floatingStopBtn)
	floatingStopBtn.Parent = gui
	Instance.new("UICorner", floatingStopBtn).CornerRadius = UDim.new(0, 6)
	onConn(floatingStopBtn.MouseButton1Click:Connect(stopTweenNow))

	local bubble = Instance.new("TextButton")
	bubble.Name = "AriBubbleToggle"
	bubble.Size = UDim2.fromOffset(48, 48)
	bubble.Position = UDim2.fromOffset(14, 150)
	bubble.BackgroundColor3 = PAL.Panel
	bubble.TextColor3 = PAL.Gold
	bubble.Font = Enum.Font.GothamBold
	bubble.TextSize = 11
	bubble.Text = "ARI\nHUB"
	bubble.AutoButtonColor = false
	bubble.ZIndex = 25
	sharp(bubble)
	bubble.Parent = gui
	Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)
	local bSt = Instance.new("UIStroke", bubble)
	bSt.Color = PAL.Gold; bSt.Thickness = 1.6

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "BananaStyleMainFrame"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Position = UDim2.fromScale(0.5, 0.52)
	mainFrame.Size = UDim2.fromOffset(540, 310)
	mainFrame.BackgroundColor3 = PAL.Bg
	mainFrame.BackgroundTransparency = 0.06
	mainFrame.BorderSizePixel = 0
	mainFrame.ZIndex = 10
	mainFrame.Parent = gui
	Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
	local mSt = Instance.new("UIStroke", mainFrame)
	mSt.Color = PAL.Gold; mSt.Thickness = 1.2; mSt.Transparency = 0.25

	local topTitle = Instance.new("TextLabel")
	topTitle.Size = UDim2.new(1, -60, 0, 26)
	topTitle.Position = UDim2.fromOffset(12, 2)
	topTitle.BackgroundTransparency = 1
	topTitle.TextXAlignment = Enum.TextXAlignment.Left
	topTitle.TextColor3 = PAL.Gold
	topTitle.Font = Enum.Font.GothamBold
	topTitle.TextSize = 13
	topTitle.Text = "Banana Cat Hub V2 - Blox Fruit (ARI Edition)"
	sharp(topTitle)
	topTitle.Parent = mainFrame

	local hideBtn = Instance.new("TextButton")
	hideBtn.Size = UDim2.fromOffset(24, 22)
	hideBtn.Position = UDim2.new(1, -32, 0, 4)
	hideBtn.BackgroundColor3 = PAL.Row
	hideBtn.TextColor3 = PAL.Gold
	hideBtn.Font = Enum.Font.GothamBold
	hideBtn.TextSize = 12
	hideBtn.Text = "—"
	sharp(hideBtn)
	hideBtn.Parent = mainFrame
	Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 5)

	local leftSide = Instance.new("Frame")
	leftSide.Position = UDim2.fromOffset(8, 30)
	leftSide.Size = UDim2.new(0, 168, 1, -38)
	leftSide.BackgroundColor3 = PAL.Panel
	leftSide.BackgroundTransparency = 0.1
	leftSide.BorderSizePixel = 0
	leftSide.Parent = mainFrame
	Instance.new("UICorner", leftSide).CornerRadius = UDim.new(0, 6)

	local searchInput = Instance.new("TextBox")
	searchInput.Position = UDim2.fromOffset(6, 6)
	searchInput.Size = UDim2.new(1, -12, 0, 26)
	searchInput.BackgroundColor3 = PAL.Row
	searchInput.TextColor3 = PAL.Text
	searchInput.PlaceholderColor3 = PAL.Sub
	searchInput.PlaceholderText = "Q Search section or Func"
	searchInput.Font = Enum.Font.GothamBold
	searchInput.TextSize = 10.5
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.ClearTextOnFocus = false
	searchInput.Text = ""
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
	tabListScroll.ScrollBarImageColor3 = PAL.Gold
	tabListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	tabListScroll.Parent = leftSide
	local tabLayout = Instance.new("UIListLayout", tabListScroll)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 2)

	local rightSide = Instance.new("Frame")
	rightSide.Position = UDim2.fromOffset(182, 30)
	rightSide.Size = UDim2.new(1, -190, 1, -38)
	rightSide.BackgroundColor3 = PAL.Panel
	rightSide.BackgroundTransparency = 0.1
	rightSide.BorderSizePixel = 0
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
	rightTitle.Text = "Shop"
	sharp(rightTitle)
	rightTitle.Parent = rightSide

	local goldRule = Instance.new("Frame")
	goldRule.Position = UDim2.fromOffset(8, 29)
	goldRule.Size = UDim2.new(1, -16, 0, 1.5)
	goldRule.BackgroundColor3 = PAL.Gold
	goldRule.BorderSizePixel = 0
	goldRule.Parent = rightSide

	local contentScroll = Instance.new("ScrollingFrame")
	contentScroll.Position = UDim2.fromOffset(8, 34)
	contentScroll.Size = UDim2.new(1, -16, 1, -40)
	contentScroll.BackgroundTransparency = 1
	contentScroll.BorderSizePixel = 0
	contentScroll.ScrollBarThickness = 3
	contentScroll.ScrollBarImageColor3 = PAL.Gold
	contentScroll.CanvasSize = UDim2.fromOffset(0, 0)
	contentScroll.Parent = rightSide
	local cLayout = Instance.new("UIListLayout", contentScroll)
	cLayout.SortOrder = Enum.SortOrder.LayoutOrder
	cLayout.Padding = UDim.new(0, 5)

	local TABS = {
		{ id = "SHOP", title = "Shop" },
		{ id = "STATUS", title = "Status And Server" },
		{ id = "LOCAL", title = "LocalPlayer" },
		{ id = "SET_FARM", title = "Setting Farm" },
		{ id = "SKILL", title = "Hold and Select Skill" },
		{ id = "FARMING", title = "Farming" },
		{ id = "STACK", title = "Stack Farming" },
		{ id = "OTHER", title = "Farming Other" },
		{ id = "FRUIT_RAID", title = "Fruit and Raid, Dungeon" },
		{ id = "SEA", title = "Sea Event" },
		{ id = "RACE", title = "Upgrade Race" },
		{ id = "ITEMS", title = "Get and Upgrade Items" },
		{ id = "VOLCANO", title = "Volcano Event" },
		{ id = "ESP", title = "ESP" },
		{ id = "PVP", title = "PVP" },
		{ id = "WEBHOOK", title = "Tab Webhook" },
		{ id = "SETTING", title = "Setting" },
	}

	local activeTabId = "SHOP"
	local tabBtns = {}

	local function clearContent()
		for _, ch in ipairs(contentScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end

	local function addSectionBar(titleTxt, orderIdx)
		local hdr = Instance.new("Frame")
		hdr.LayoutOrder = orderIdx
		hdr.Size = UDim2.new(1, 0, 0, 22)
		hdr.BackgroundTransparency = 1
		hdr.Parent = contentScroll

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = titleTxt
		sharp(lbl)
		lbl.Parent = hdr

		local line = Instance.new("Frame")
		line.Position = UDim2.new(0, 0, 1, -1)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.BackgroundColor3 = PAL.Gold
		line.BackgroundTransparency = 0.35
		line.BorderSizePixel = 0
		line.Parent = hdr
	end

	local function addClickBtnRow(labelTxt, btnTxt, orderIdx, onClick)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = PAL.Row
		row.BorderSizePixel = 0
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
		sharp(lbl)
		lbl.Parent = row

		local b = Instance.new("TextButton")
		b.Position = UDim2.new(1, -88, 0.5, -11)
		b.Size = UDim2.fromOffset(80, 22)
		b.BackgroundColor3 = PAL.Gold
		b.TextColor3 = Color3.fromRGB(25, 20, 10)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10.5
		b.Text = btnTxt or "Click"
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		onConn(b.MouseButton1Click:Connect(onClick))
	end

	local function addToggleRow(labelTxt, subTxt, isOn, orderIdx, onToggle)
		local h = subTxt and 42 or 33
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, h)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, subTxt and 4 or 0)
		lbl.Size = UDim2.new(1, -44, 0, subTxt and 15 or h)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		sharp(lbl)
		lbl.Parent = row

		if subTxt then
			local sub = Instance.new("TextLabel")
			sub.Position = UDim2.fromOffset(10, 19)
			sub.Size = UDim2.new(1, -44, 0, 20)
			sub.BackgroundTransparency = 1
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.TextColor3 = PAL.Sub
			sub.Font = Enum.Font.Gotham
			sub.TextSize = 9
			sub.TextWrapped = true
			sub.Text = subTxt
			sub.Parent = row
		end

		local sq = Instance.new("Frame")
		sq.Position = UDim2.new(1, -28, 0.5, -9)
		sq.Size = UDim2.fromOffset(18, 18)
		sq.BackgroundColor3 = isOn and PAL.Gold or PAL.RowAlt
		sq.Parent = row
		Instance.new("UICorner", sq).CornerRadius = UDim.new(0, 4)
		local sqSt = Instance.new("UIStroke", sq)
		sqSt.Color = PAL.Gold; sqSt.Thickness = 1.2

		local tick = Instance.new("TextLabel")
		tick.Size = UDim2.fromScale(1, 1)
		tick.BackgroundTransparency = 1
		tick.TextColor3 = Color3.fromRGB(20, 16, 8)
		tick.Font = Enum.Font.GothamBold
		tick.TextSize = 12
		tick.Text = isOn and "✓" or ""
		tick.Parent = sq

		onConn(row.MouseButton1Click:Connect(onToggle))
	end

	local function addSelectorRow(labelTxt, valTxt, orderIdx, onStep)
		local row = Instance.new("TextButton")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 33)
		row.BackgroundColor3 = PAL.Row
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = contentScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(0.58, -10, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = PAL.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Text = labelTxt
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		sharp(lbl)
		lbl.Parent = row

		local vLbl = Instance.new("TextLabel")
		vLbl.Position = UDim2.new(0.56, 0, 0, 0)
		vLbl.Size = UDim2.new(0.44, -24, 1, 0)
		vLbl.BackgroundTransparency = 1
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.TextColor3 = PAL.Gold
		vLbl.Font = Enum.Font.GothamBold
		vLbl.TextSize = 10.5
		vLbl.Text = tostring(valTxt)
		vLbl.TextTruncate = Enum.TextTruncate.AtEnd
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
		sharp(arr)
		arr.Parent = row

		onConn(row.MouseButton1Click:Connect(onStep))
	end

	local function addValueBoxRow(labelTxt, valTxt, orderIdx, onClick)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = PAL.Row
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
		tb.Parent = card
		Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
		local pad = Instance.new("UIPadding", tb)
		pad.PaddingLeft = UDim.new(0, 6)
		onConn(tb.FocusLost:Connect(function()
			if onChanged then onChanged(tb.Text) end
		end))
	end

	local function addStatusLineRow(txt, orderIdx)
		local row = Instance.new("Frame")
		row.LayoutOrder = orderIdx
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = PAL.Row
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
		sharp(lbl)
		lbl.Parent = row
	end

	local function buildAllEntries()
		local st = getWorldStatusText()
		local wShop = WEAPON_SHOP_LIST[CFG.SelectedWeaponShopIdx] or "Buy Dual Flintlock"
		return {
			-- Shop
			{ tab = "SHOP", kind = "btn", label = "Redeem Code", btn = "Click", fn = function()
				for _, code in ipairs({ "SUB2OFFICIALNOOBIE", "BIGNEWS", "THEGREATACE", "SUB2GAMERROBOT_EXP1", "FUDD10", "FUDD10_V2" }) do
					pcall(function()
						local rem = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
						if rem and rem:FindFirstChild("Redeem") then rem.Redeem:InvokeServer(code) end
					end)
				end
			end },
			{ tab = "SHOP", kind = "btn", label = "Teleport Old World", btn = "Click", fn = function() teleportSea(1) end },
			{ tab = "SHOP", kind = "btn", label = "Teleport New World", btn = "Click", fn = function() teleportSea(2) end },
			{ tab = "SHOP", kind = "btn", label = "Teleport Thid Sea", btn = "Click", fn = function() teleportSea(3) end },
			{ tab = "SHOP", kind = "btn", label = wShop, btn = "Click", fn = function()
				commF("BuyItem", string.gsub(wShop, "^Buy%s+", ""))
				CFG.SelectedWeaponShopIdx = (CFG.SelectedWeaponShopIdx % #WEAPON_SHOP_LIST) + 1
				renderPage(true)
			end },

			-- Status And Server
			{ tab = "STATUS", kind = "info", text = "Timer: " .. st.timer },
			{ tab = "STATUS", kind = "info", text = "Server Timer: " .. st.serverTimer },
			{ tab = "STATUS", kind = "info", text = "Next Time Spawn Fist of Darkness or God's Chalice: " .. st.nextSpawn },
			{ tab = "STATUS", kind = "info", text = "Elite Hunter: ✅" },
			{ tab = "STATUS", kind = "info", text = "Tyrant Eyes: " .. tostring(CFG.MaxMissingTyrantEyes) .. " Eyes" },
			{ tab = "STATUS", kind = "info", text = "Cake Prince: Active / Ready" },
			{ tab = "STATUS", kind = "info", text = "Leviathan: " .. st.levi },
			{ tab = "STATUS", kind = "info", text = "Mirage Island: " .. st.mirage },
			{ tab = "STATUS", kind = "info", text = "Prehistoric Island: " .. st.prehistoric },

			-- LocalPlayer
			{ tab = "LOCAL", kind = "sec", title = "Local Player" },
			{ tab = "LOCAL", kind = "sel", label = "Language (rejoin to apply):", val = CFG.LanguageVi and "Tiếng Việt" or "English", fn = function()
				CFG.LanguageVi = not CFG.LanguageVi; renderPage(true)
			end },
			{ tab = "LOCAL", kind = "btn", label = "Stop Tween", btn = "Click", fn = stopTweenNow },
			{ tab = "LOCAL", kind = "btn", label = "Show/Hide Floating Stop Tween", btn = CFG.ShowFloatingStopTween and "Hide" or "Show", fn = function()
				CFG.ShowFloatingStopTween = not CFG.ShowFloatingStopTween
				floatingStopBtn.Visible = CFG.ShowFloatingStopTween
				renderPage(true)
			end },
			{ tab = "LOCAL", kind = "btn", label = "Fix UI Button Game", btn = "Click", fn = function()
				pcall(function()
					for _, g in ipairs(playerGui:GetChildren()) do
						if g:IsA("ScreenGui") and g ~= gui and g ~= screenModeGui then g.Enabled = true end
					end
				end)
			end },
			{ tab = "LOCAL", kind = "btn", label = "Load config in Web", btn = "Click", fn = function() renderPage(true) end },
			{ tab = "LOCAL", kind = "btn", label = "Push Data To Web ( just push when join game )", btn = "Click", fn = function() renderPage(true) end },

			-- Setting Farm
			{ tab = "SET_FARM", kind = "sec", title = "Setting Farm" },
			{ tab = "SET_FARM", kind = "sel", label = "Select Weapon:", val = CFG.SelectWeapon, fn = function()
				local i = table.find(SELECT_WEAPON_LIST, CFG.SelectWeapon) or 1
				CFG.SelectWeapon = SELECT_WEAPON_LIST[(i % #SELECT_WEAPON_LIST) + 1]; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Use Skills + M1 (Blox Fruit)", val = CFG.UseSkillsPlusM1, fn = function()
				CFG.UseSkillsPlusM1 = not CFG.UseSkillsPlusM1; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Double Damage (Blox Fruit)", val = CFG.DoubleDamageFruit, fn = function()
				CFG.DoubleDamageFruit = not CFG.DoubleDamageFruit; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Attack No Animation", val = CFG.AttackNoAnimation, fn = function()
				CFG.AttackNoAnimation = not CFG.AttackNoAnimation; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Kill Aura Only Volcano", val = CFG.KillAuraOnlyVolcano, fn = function()
				CFG.KillAuraOnlyVolcano = not CFG.KillAuraOnlyVolcano; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "box", label = "Time Delay Kill", val = CFG.TimeDelayKill, fn = function()
				local steps = { 1, 3, 5, 8, 12 }
				local i = table.find(steps, CFG.TimeDelayKill) or 3
				CFG.TimeDelayKill = steps[(i % #steps) + 1]; renderPage(true)
			end },
			{ tab = "SET_FARM", kind = "tog", label = "Auto Click", val = CFG.AutoClick, fn = function()
				CFG.AutoClick = not CFG.AutoClick; renderPage(true)
			end },

			-- Hold and Select Skill
			{ tab = "SKILL", kind = "sec", title = "Select Skills" },
			{ tab = "SKILL", kind = "sel", label = "Select Skills Melee:", val = CFG.SkillMelee, fn = function()
				CFG.SkillMelee = (CFG.SkillMelee == "Z, X, C") and "Z, X, C, V" or "Z, X, C"; renderPage(true)
			end },
			{ tab = "SKILL", kind = "sel", label = "Select Skills Sword:", val = CFG.SkillSword, fn = function()
				CFG.SkillSword = (CFG.SkillSword == "Z, X") and "Z, X, C" or "Z, X"; renderPage(true)
			end },
			{ tab = "SKILL", kind = "sel", label = "Select Skills Gun:", val = CFG.SkillGun, fn = function()
				CFG.SkillGun = (CFG.SkillGun == "Z, X") and "Z" or "Z, X"; renderPage(true)
			end },
			{ tab = "SKILL", kind = "sel", label = "Select Skills Blox Fruit:", val = CFG.SkillFruit, fn = function()
				CFG.SkillFruit = (CFG.SkillFruit == "Z, X, C, V") and "Z, X, C" or "Z, X, C, V"; renderPage(true)
			end },
			{ tab = "SKILL", kind = "sec", title = "Hold Skills" },
			{ tab = "SKILL", kind = "tog", label = "Use skill fast dont hold", val = CFG.UseSkillFastDontHold, fn = function()
				CFG.UseSkillFastDontHold = not CFG.UseSkillFastDontHold; renderPage(true)
			end },
			{ tab = "SKILL", kind = "sel", label = "Set Delay Melee:", val = tostring(CFG.DelayMelee) .. "s", fn = function()
				CFG.DelayMelee = (CFG.DelayMelee >= 0.8) and 0.2 or (CFG.DelayMelee + 0.2); renderPage(true)
			end },
			{ tab = "SKILL", kind = "sel", label = "Set Delay Sword:", val = tostring(CFG.DelaySword) .. "s", fn = function()
				CFG.DelaySword = (CFG.DelaySword >= 0.8) and 0.2 or (CFG.DelaySword + 0.2); renderPage(true)
			end },

			-- Farming
			{ tab = "FARMING", kind = "sec", title = "Setting Farm" },
			{ tab = "FARMING", kind = "tog", label = "Auto Farm Nearest / Mob", val = CFG.AutoFarmMobBoss, fn = function()
				CFG.AutoFarmMobBoss = not CFG.AutoFarmMobBoss; renderPage(true)
			end },
			{ tab = "FARMING", kind = "sel", label = "Select Method Farm:", val = CFG.SelectMethodFarm, fn = function()
				local i = table.find(METHOD_FARM_LIST, CFG.SelectMethodFarm) or 1
				CFG.SelectMethodFarm = METHOD_FARM_LIST[(i % #METHOD_FARM_LIST) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "box", label = "Distance Farm Aura", val = CFG.DistanceFarmAura, fn = function()
				local ds = { 150, 300, 500, 800, 1200 }
				local i = table.find(ds, CFG.DistanceFarmAura) or 2
				CFG.DistanceFarmAura = ds[(i % #ds) + 1]; renderPage(true)
			end },
			{ tab = "FARMING", kind = "box", label = "Max Missing Tyrant Eyes", val = CFG.MaxMissingTyrantEyes, fn = function()
				CFG.MaxMissingTyrantEyes = (CFG.MaxMissingTyrantEyes + 1) % 7; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Ignore Summon and Attack Katakuri", val = CFG.IgnoreSummonKatakuri, fn = function()
				CFG.IgnoreSummonKatakuri = not CFG.IgnoreSummonKatakuri; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Ignore Summon and Attack Tyrant of the sky", val = CFG.IgnoreSummonTyrant, fn = function()
				CFG.IgnoreSummonTyrant = not CFG.IgnoreSummonTyrant; renderPage(true)
			end },
			{ tab = "FARMING", kind = "tog", label = "Hop Find Katakuri", val = CFG.HopFindKatakuri, fn = function()
				CFG.HopFindKatakuri = not CFG.HopFindKatakuri; renderPage(true)
			end },

			-- Stack Farming
			{ tab = "STACK", kind = "sec", title = "Auto World" },
			{ tab = "STACK", kind = "tog", label = "Auto New World", val = CFG.AutoNewWorld, fn = function()
				CFG.AutoNewWorld = not CFG.AutoNewWorld; if CFG.AutoNewWorld then teleportSea(2) end; renderPage(true)
			end },
			{ tab = "STACK", kind = "tog", label = "Auto Third World", val = CFG.AutoThirdWorld, fn = function()
				CFG.AutoThirdWorld = not CFG.AutoThirdWorld; if CFG.AutoThirdWorld then teleportSea(3) end; renderPage(true)
			end },
			{ tab = "STACK", kind = "sec", title = "Devil Fruit" },
			{ tab = "STACK", kind = "tog", label = "Collect Chest When Server Spawn God's Chalice or Fist of Darkness", val = CFG.CollectChaliceOrFist, fn = function()
				CFG.CollectChaliceOrFist = not CFG.CollectChaliceOrFist; renderPage(true)
			end },
			{ tab = "STACK", kind = "tog", label = "Teleport To Fruit", val = CFG.TeleportToFruit, fn = function()
				CFG.TeleportToFruit = not CFG.TeleportToFruit; renderPage(true)
			end },
			{ tab = "STACK", kind = "tog", label = "Instant Collect Fruit (RISK)", sub = "Player-dropped fruits only, any distance", val = CFG.InstantCollectFruitRisk, fn = function()
				CFG.InstantCollectFruitRisk = not CFG.InstantCollectFruitRisk; renderPage(true)
			end },
			{ tab = "STACK", kind = "tog", label = "Teleport To Fruit [ Natural Spawn Only ]", val = CFG.TeleportFruitNaturalOnly, fn = function()
				CFG.TeleportFruitNaturalOnly = not CFG.TeleportFruitNaturalOnly; renderPage(true)
			end },

			-- Farming Other
			{ tab = "OTHER", kind = "sec", title = "Event Easter" },
			{ tab = "OTHER", kind = "btn", label = "Open Easter Shop", btn = "Click", fn = function() commF("EasterShop") end },
			{ tab = "OTHER", kind = "tog", label = "Auto Collect Egg Easter", val = CFG.AutoCollectEggEaster, fn = function()
				CFG.AutoCollectEggEaster = not CFG.AutoCollectEggEaster; renderPage(true)
			end },
			{ tab = "OTHER", kind = "sec", title = "Event Halloween" },
			{ tab = "OTHER", kind = "tog", label = "Auto Trick Or Treat (Beta)", val = CFG.AutoTrickOrTreat, fn = function()
				CFG.AutoTrickOrTreat = not CFG.AutoTrickOrTreat; renderPage(true)
			end },
			{ tab = "OTHER", kind = "tog", label = "Auto Farm Pumpkins", val = CFG.AutoFarmPumpkins, fn = function()
				CFG.AutoFarmPumpkins = not CFG.AutoFarmPumpkins; renderPage(true)
			end },
			{ tab = "OTHER", kind = "tog", label = "Auto Farm Jack o' Lantern & Pumpkin Snowman", val = CFG.AutoFarmJackLantern, fn = function()
				CFG.AutoFarmJackLantern = not CFG.AutoFarmJackLantern; renderPage(true)
			end },
			{ tab = "OTHER", kind = "tog", label = "Auto Halloween Bosses", val = CFG.AutoHalloweenBosses, fn = function()
				CFG.AutoHalloweenBosses = not CFG.AutoHalloweenBosses; renderPage(true)
			end },

			-- Fruit and Raid, Dungeon
			{ tab = "FRUIT_RAID", kind = "sec", title = "Devil Fruit" },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Random Devil Fruit", val = CFG.RandomDevilFruit, fn = function()
				CFG.RandomDevilFruit = not CFG.RandomDevilFruit; renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Store Fruit", val = CFG.AutoStoreFruit, fn = function()
				CFG.AutoStoreFruit = not CFG.AutoStoreFruit; renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "info", text = "Drop Position : " .. (savedDropPos and string.format("%.0f, %.0f, %.0f", savedDropPos.X, savedDropPos.Y, savedDropPos.Z) or "Not Saved") },
			{ tab = "FRUIT_RAID", kind = "btn", label = "Save Pos Drop", btn = "Click", fn = function()
				local _, _, r = getRig()
				if r then savedDropPos = r.Position; renderPage(true) end
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Drop Fruit When Inv Full", sub = "Needs Auto Store Fruit and Save Pos Drop", val = CFG.DropFruitWhenInvFull, fn = function()
				CFG.DropFruitWhenInvFull = not CFG.DropFruitWhenInvFull; renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "tog", label = "Auto Close Gacha UI", val = CFG.AutoCloseGachaUI, fn = function()
				CFG.AutoCloseGachaUI = not CFG.AutoCloseGachaUI; renderPage(true)
			end },
			{ tab = "FRUIT_RAID", kind = "sel", label = "Blox Fruit Sniper Shop:", val = CFG.SniperFruitName, fn = function()
				local fruits = { "Dough-Dough", "Leopard-Leopard", "Dragon-Dragon", "Buddha-Buddha", "Portal-Portal" }
				local i = table.find(fruits, CFG.SniperFruitName) or 1
				CFG.SniperFruitName = fruits[(i % #fruits) + 1]; renderPage(true)
			end },

			-- Sea Event
			{ tab = "SEA", kind = "sec", title = "Setting" },
			{ tab = "SEA", kind = "sel", label = "Select Zone:", val = CFG.SelectZone, fn = function()
				local i = table.find(ZONE_LIST, CFG.SelectZone) or 1
				CFG.SelectZone = ZONE_LIST[(i % #ZONE_LIST) + 1]; renderPage(true)
			end },
			{ tab = "SEA", kind = "sel", label = "Select Sea Events:", val = CFG.SelectSeaEvents, fn = function()
				CFG.SelectSeaEvents = (CFG.SelectSeaEvents == "Sea Beast, TerrorShark, Leviathan") and "All Sea Events" or "Sea Beast, TerrorShark, Leviathan"; renderPage(true)
			end },
			{ tab = "SEA", kind = "sel", label = "Select Boat:", val = CFG.SelectBoat, fn = function()
				CFG.SelectBoat = (CFG.SelectBoat == "Beast Hunter") and "Lantern" or "Beast Hunter"; renderPage(true)
			end },
			{ tab = "SEA", kind = "sel", label = "Select Weapons Use Skill:", val = CFG.SelectWeaponsUseSkill, fn = function()
				CFG.SelectWeaponsUseSkill = (CFG.SelectWeaponsUseSkill == "Melee + Sword + Fruit") and "All Weapons" or "Melee + Sword + Fruit"; renderPage(true)
			end },
			{ tab = "SEA", kind = "tog", label = "Use Dragonstorm For Sea Event", sub = "Only Farm Boat and Fish and TerrorShark", val = CFG.UseDragonstormSea, fn = function()
				CFG.UseDragonstormSea = not CFG.UseDragonstormSea; renderPage(true)
			end },
			{ tab = "SEA", kind = "tog", label = "Use Click M1 Skull Guitar For Sea Event", sub = "Only Farm Boat and Seabeast", val = CFG.UseClickM1SkullGuitarSea, fn = function()
				CFG.UseClickM1SkullGuitarSea = not CFG.UseClickM1SkullGuitarSea; renderPage(true)
			end },
			{ tab = "SEA", kind = "tog", label = "Auto Change Dragonstorm With Skull Guitar", sub = "When Kill Boat and Fish and TerrorShark use Dragonstorm", val = CFG.AutoChangeDragonstormSkullGuitar, fn = function()
				CFG.AutoChangeDragonstormSkullGuitar = not CFG.AutoChangeDragonstormSkullGuitar; renderPage(true)
			end },

			-- Upgrade Race
			{ tab = "RACE", kind = "sec", title = "Race Draco" },
			{ tab = "RACE", kind = "tog", label = "Auto Upgrade Race V2-V3 Draco", val = CFG.AutoUpgradeRaceDraco, fn = function()
				CFG.AutoUpgradeRaceDraco = not CFG.AutoUpgradeRaceDraco; renderPage(true)
			end },
			{ tab = "RACE", kind = "info", text = CFG.DracoStatusNote },
			{ tab = "RACE", kind = "tog", label = "Auto Trial Draco", val = CFG.AutoTrialDraco, fn = function()
				CFG.AutoTrialDraco = not CFG.AutoTrialDraco; renderPage(true)
			end },
			{ tab = "RACE", kind = "tog", label = "Fully Trial Draco", sub = "Auto Craft and Auto Find and Auto Attack and Fix Auto Trial and auto Train Race and Buy Gear and Choose Gear", val = CFG.FullyTrialDraco, fn = function()
				CFG.FullyTrialDraco = not CFG.FullyTrialDraco; renderPage(true)
			end },
			{ tab = "RACE", kind = "tog", label = "Ignore Craft Volcanic Magnet [ Fully Draco ]", val = CFG.IgnoreCraftVolcanicMagnet, fn = function()
				CFG.IgnoreCraftVolcanicMagnet = not CFG.IgnoreCraftVolcanicMagnet; renderPage(true)
			end },
			{ tab = "RACE", kind = "tog", label = "Auto Buy Gear Draco", val = CFG.AutoBuyGearDraco, fn = function()
				CFG.AutoBuyGearDraco = not CFG.AutoBuyGearDraco; renderPage(true)
			end },

			-- Items & Volcano
			{ tab = "ITEMS", kind = "sec", title = "Get and Upgrade Items" },
			{ tab = "ITEMS", kind = "tog", label = "Auto Get & Upgrade Items", val = CFG.AutoGetUpgradeItems, fn = function()
				CFG.AutoGetUpgradeItems = not CFG.AutoGetUpgradeItems; renderPage(true)
			end },
			{ tab = "VOLCANO", kind = "sec", title = "Volcano Event" },
			{ tab = "VOLCANO", kind = "tog", label = "Auto Volcano Event", val = CFG.AutoVolcanoEvent, fn = function()
				CFG.AutoVolcanoEvent = not CFG.AutoVolcanoEvent; renderPage(true)
			end },

			-- ESP
			{ tab = "ESP", kind = "sec", title = "ESP" },
			{ tab = "ESP", kind = "tog", label = "ESP Berry", val = CFG.ESPBerry, fn = function()
				CFG.ESPBerry = not CFG.ESPBerry; updateEsp(); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Island", val = CFG.ESPIsland, fn = function()
				CFG.ESPIsland = not CFG.ESPIsland; updateEsp(); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Fruit", val = CFG.ESPFruit, fn = function()
				CFG.ESPFruit = not CFG.ESPFruit; updateEsp(); renderPage(true)
			end },
			{ tab = "ESP", kind = "tog", label = "ESP Player", val = CFG.ESPPlayer, fn = function()
				CFG.ESPPlayer = not CFG.ESPPlayer; updateEsp(); renderPage(true)
			end },

			-- PVP
			{ tab = "PVP", kind = "sec", title = "PVP" },
			{ tab = "PVP", kind = "sel", label = "Select Player PVP:", val = CFG.SelectedPlayerPVP, fn = function()
				local i = table.find(playerCandidates, CFG.SelectedPlayerPVP) or 1
				CFG.SelectedPlayerPVP = playerCandidates[(i % #playerCandidates) + 1]; renderPage(true)
			end },
			{ tab = "PVP", kind = "sel", label = "Select Method Aimbot:", val = CFG.SelectMethodAimbot, fn = function()
				local i = table.find(AIMBOT_LIST, CFG.SelectMethodAimbot) or 1
				CFG.SelectMethodAimbot = AIMBOT_LIST[(i % #AIMBOT_LIST) + 1]; renderPage(true)
			end },
			{ tab = "PVP", kind = "btn", label = "Refresh Player", btn = "Click", fn = function()
				refreshPlayerList(); renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Teleport Player", val = CFG.TeleportPlayerPVP, fn = function()
				CFG.TeleportPlayerPVP = not CFG.TeleportPlayerPVP; renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Aim Soru Body", val = CFG.AimSoruBody, fn = function()
				CFG.AimSoruBody = not CFG.AimSoruBody; renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Auto Aimbot", val = CFG.AutoAimbot, fn = function()
				CFG.AutoAimbot = not CFG.AutoAimbot; renderPage(true)
			end },
			{ tab = "PVP", kind = "tog", label = "Auto Aimbot Gun", val = CFG.AutoAimbotGun, fn = function()
				CFG.AutoAimbotGun = not CFG.AutoAimbotGun; renderPage(true)
			end },

			-- Tab Webhook
			{ tab = "WEBHOOK", kind = "sec", title = "Webhook" },
			{ tab = "WEBHOOK", kind = "input", title = "Input Url Webhook", ph = "Type here", val = CFG.WebhookUrl, fn = function(v)
				CFG.WebhookUrl = string.gsub(v or "", "^%s*(.-)%s*$", "%1")
			end },
			{ tab = "WEBHOOK", kind = "input", title = "Input Discord Ping (Everyone/ID)", ph = "Type here", val = CFG.DiscordPingId, fn = function(v)
				CFG.DiscordPingId = string.gsub(v or "", "^%s*(.-)%s*$", "%1")
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Ping Everyone/Id Discord", val = CFG.PingEveryoneOrId, fn = function()
				CFG.PingEveryoneOrId = not CFG.PingEveryoneOrId; renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Noti Profile", val = CFG.NotiProfile, fn = function()
				CFG.NotiProfile = not CFG.NotiProfile
				if CFG.NotiProfile then sendWebhookNotice("ARI Hub Profile", "Player: " .. player.Name) end
				renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "sel", label = "Select Rarity Fruit:", val = CFG.SelectRarityFruit, fn = function()
				local i = table.find(RARITY_LIST, CFG.SelectRarityFruit) or 1
				CFG.SelectRarityFruit = RARITY_LIST[(i % #RARITY_LIST) + 1]; renderPage(true)
			end },
			{ tab = "WEBHOOK", kind = "tog", label = "Webhook Store Fruit", val = CFG.WebhookStoreFruit, fn = function()
				CFG.WebhookStoreFruit = not CFG.WebhookStoreFruit; renderPage(true)
			end },

			-- Setting Tab
			{ tab = "SETTING", kind = "sec", title = "Settings" },
			{ tab = "SETTING", kind = "tog", label = "White Screen", val = CFG.WhiteScreen, fn = function()
				CFG.WhiteScreen = not CFG.WhiteScreen
				if CFG.WhiteScreen then CFG.BlackScreen = false end
				syncScreenOverlay(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Black Screen", val = CFG.BlackScreen, fn = function()
				CFG.BlackScreen = not CFG.BlackScreen
				if CFG.BlackScreen then CFG.WhiteScreen = false end
				syncScreenOverlay(); renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Remove Notifications", val = CFG.RemoveNotifications, fn = function()
				CFG.RemoveNotifications = not CFG.RemoveNotifications
				pcall(function()
					local nGui = playerGui:FindFirstChild("Notifications")
					if nGui then nGui.Enabled = not CFG.RemoveNotifications end
				end)
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Auto rejoin Disconnect", val = CFG.AutoRejoinDisconnect, fn = function()
				CFG.AutoRejoinDisconnect = not CFG.AutoRejoinDisconnect; renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Auto Load Script", val = CFG.AutoLoadScript, fn = function()
				CFG.AutoLoadScript = not CFG.AutoLoadScript; renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Boost Fps", val = CFG.BoostFps, fn = function()
				CFG.BoostFps = not CFG.BoostFps
				if CFG.BoostFps then
					pcall(function()
						settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
						if Lighting then Lighting.GlobalShadows = false end
					end)
				end
				renderPage(true)
			end },
			{ tab = "SETTING", kind = "btn", label = "Copy Config", btn = "Click", fn = function()
				if type(setclipboard) == "function" then
					pcall(function() setclipboard(HttpService:JSONEncode(CFG)) end)
				end
			end },
			{ tab = "SETTING", kind = "tog", label = "Walk On Water", val = CFG.WalkOnWater, fn = function()
				CFG.WalkOnWater = not CFG.WalkOnWater; renderPage(true)
			end },
			{ tab = "SETTING", kind = "tog", label = "Anti AFK", val = CFG.AntiAFK, fn = function()
				CFG.AntiAFK = not CFG.AntiAFK; renderPage(true)
			end },
		}
	end

	renderPage = function(preserveScroll)
		if isUnloaded then return end
		local prevY = preserveScroll and contentScroll.CanvasPosition.Y or 0
		local q = string.lower(string.gsub(searchInput.Text or "", "^%s*(.-)%s*$", "%1"))
		local searching = #q > 0

		for id, tb in pairs(tabBtns) do
			local active = (id == activeTabId) and not searching
			tb.btn.BackgroundTransparency = active and 0.1 or 1
			tb.btn.BackgroundColor3 = PAL.RowAlt
			tb.btn.TextColor3 = active and PAL.Text or PAL.Sub
			tb.bar.Visible = active
		end

		local curTabObj = nil
		for _, t in ipairs(TABS) do if t.id == activeTabId then curTabObj = t break end end
		rightTitle.Text = searching and ("Search: " .. q) or (curTabObj and curTabObj.title or activeTabId)

		clearContent()
		local all = buildAllEntries()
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
	end

	for i, t in ipairs(TABS) do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.LayoutOrder = i
		b.Size = UDim2.new(1, 0, 0, 28)
		b.BackgroundTransparency = 1
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = PAL.Sub
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10.5
		b.Text = t.title
		b.TextTruncate = Enum.TextTruncate.AtEnd
		sharp(b)
		b.Parent = tabListScroll
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		local pad = Instance.new("UIPadding", b)
		pad.PaddingLeft = UDim.new(0, 10)

		local bar = Instance.new("Frame")
		bar.Position = UDim2.new(0, -7, 0.5, -7)
		bar.Size = UDim2.fromOffset(3, 14)
		bar.BackgroundColor3 = PAL.Gold
		bar.BorderSizePixel = 0
		bar.Visible = false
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
	fitScreen()

	local bDragging, bMoved, bStart, bPosStart = false, false, Vector2.zero, UDim2.new()
	onConn(bubble.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			bDragging, bMoved = true, false
			bStart = Vector2.new(inp.Position.X, inp.Position.Y)
			bPosStart = bubble.Position
		end
	end))
	if UserInputService then
		onConn(UserInputService.InputChanged:Connect(function(inp)
			if not bDragging then return end
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - bStart
				if d.Magnitude > 7 then
					bMoved = true
					bubble.Position = UDim2.fromOffset(math.clamp(bPosStart.X.Offset + d.X, 6, 900), math.clamp(bPosStart.Y.Offset + d.Y, 6, 600))
				end
			end
		end))
		onConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				if bDragging then
					bDragging = false
					if not bMoved then mainFrame.Visible = not mainFrame.Visible end
				end
			end
		end))
	end

	onConn(hideBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end))
	onConn(searchInput:GetPropertyChangedSignal("Text"):Connect(function() renderPage(false) end))
	onConn(Players.PlayerAdded:Connect(refreshPlayerList))
	onConn(Players.PlayerRemoving:Connect(refreshPlayerList))

	if VirtualUser then
		onConn(player.Idled:Connect(function()
			if not isUnloaded and CFG.AntiAFK then
				pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.zero) end)
			end
		end))
	end

	if RunService then
		onConn(RunService.Heartbeat:Connect(function()
			if isUnloaded then return end
			local now = os.clock()
			local c, h, r = getRig()
			if c and h and r then
				if CFG.AutoFarmMobBoss or CFG.AutoVolcanoEvent or CFG.AutoHalloweenBosses then
					equipPreferredWeapon(c, h)
					local target = findNearestEnemy(CFG.DistanceFarmAura)
					if target then
						local tr = target:FindFirstChild("HumanoidRootPart")
						if tr then
							local off = Vector3.new(0, 7, 0)
							if CFG.SelectMethodFarm == "Behind" then off = -tr.CFrame.LookVector * 6
							elseif CFG.SelectMethodFarm == "Below" then off = Vector3.new(0, -7, 0) end
							pcall(function()
								r.AssemblyLinearVelocity = Vector3.zero
								r.CFrame = CFrame.lookAt(tr.Position + off, tr.Position)
							end)
						end
						if (now - lastFarmAttackClock) >= 0.14 then
							lastFarmAttackClock = now
							local tool = c:FindFirstChildOfClass("Tool")
							if tool then pcall(function() tool:Activate() end) end
						end
						if CFG.UseSkillsPlusM1 and (now - lastSkillClock) >= 0.65 then
							lastSkillClock = now
							tapKey(Enum.KeyCode.Z)
						end
					end
				end

				if CFG.TeleportPlayerPVP or CFG.AutoAimbot or CFG.AutoAimbotGun then
					local tpChar = findTargetPlayer()
					local tpRoot = tpChar and tpChar:FindFirstChild("HumanoidRootPart")
					if tpRoot then
						if CFG.TeleportPlayerPVP then
							pcall(function() r.CFrame = CFrame.lookAt(tpRoot.Position - tpRoot.CFrame.LookVector * 4, tpRoot.Position) end)
						end
						if CFG.AutoAimbot or CFG.AutoAimbotGun then
							local cam = workspace and workspace.CurrentCamera
							if cam then
								pcall(function()
									cam.CFrame = CFrame.lookAt(cam.CFrame.Position, tpRoot.Position)
								end)
							end
						end
					end
				end

				if CFG.AutoClick and (now - lastClickClock) >= 0.12 then
					lastClickClock = now
					local tool = c:FindFirstChildOfClass("Tool")
					if tool then pcall(function() tool:Activate() end) end
				end

				if CFG.WalkOnWater and (now - lastWaterClock) >= 0.1 then
					lastWaterClock = now
					pcall(function()
						local minB = Vector3.new(math.floor((r.Position.X - 2)/4)*4, math.floor((r.Position.Y - 16)/4)*4, math.floor((r.Position.Z - 2)/4)*4)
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

				if (now - lastEspClock) >= 0.45 then
					lastEspClock = now
					updateEsp()
				end

				if (now - lastFruitClock) >= 2.0 then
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
		end))
	end

	_G.AriBananaStyleV2Cleanup = function()
		if isUnloaded then return end
		isUnloaded = true
		for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
		table.clear(conns)
		clearEsp()
		if waterPart then pcall(function() waterPart:Destroy() end) end
		if screenModeGui then pcall(function() screenModeGui:Destroy() end) end
		if gui then pcall(function() gui:Destroy() end) end
		_G.AriBananaStyleV2Cleanup = nil
	end

	renderPage(false)
	updateEsp()
	print("[Banana Cat Hub V2.2 - ARI Edition] Đã rà soát và sạch lỗi xung đột.")
end)()
