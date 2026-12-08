-- ARI BANANA HUB V6.2 (VIP EDITION - COMPLETE AUTO FARM SYSTEM)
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
	local TweenService = safeSrv("TweenService")

	if not Players then return end
	local player = Players.LocalPlayer
	if not player then return end

	local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5)
	if not playerGui then return end

	-- Dọn dẹp bản cũ
	for _, k in ipairs({ "AriBananaHubV62Cleanup", "AriBananaHubV61Cleanup", "AriBananaHubV60Cleanup", "AriBananaHubV59Cleanup" }) do
		if type(_G[k]) == "function" then pcall(_G[k]) end
	end

	local isUnloaded = false
	local conns = {}
	local function onConn(c) if c then table.insert(conns, c) end return c end

	local CFG = {
		StartFarm = false,
		FarmBones = false,
		FarmMastery = false,
		FarmMaterial = false,
		KillBoss = false,
		KillMob = false,
		AutoEliteHunter = false,
		SelectWeapon = "Melee",
		SelectMethodFarm = "Above",
		SelectMaterial = "Ectoplasm",
		SelectMethodMastery = "Level Farm",
		HealthMasteryPct = 40,
		SelectedMobName = "Nearest Mob",
		FastTweenSpeed = 400,
		BringMob = true,
		BringMobCount = 4,
		AutoBuso = true,
		AutoKen = true,
		AutoUseSkills = true,
		FastAttackSafe = true,
	}

	-- Bảng tra cứu bãi quái rớt nguyên liệu VIP
	local MATERIAL_MOB_MAP = {
		["Ectoplasm"] = { "Ship Steward", "Ship Officer", "Ship Deckhand", "Engineer" },
		["Magma Ore"] = { "Military Soldier", "Military Spy", "Magma Ninja" },
		["Mystic Droplet"] = { "Water Fighter", "Sea Soldier" },
		["Demonic Wisp"] = { "Demonic Soul" },
		["Vampire Fang"] = { "Vampire" },
		["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
		["Gunpowder"] = { "Pistol Billionaire" },
		["Fish Tail"] = { "Fishman Warrior", "Fishman Commando" },
	}

	local function getRig()
		if isUnloaded or not player then return nil, nil, nil end
		local c = player.Character
		if not c then return nil, nil, nil end
		local h = c:FindFirstChildOfClass("Humanoid")
		local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")
		if not h or not r or h.Health <= 0 then return nil, nil, nil end
		return c, h, r
	end

	local hoverBodyVel, hoverBodyGyro = nil, nil
	local function flyToVIP(c, h, r, targetPos, lookPos, dt)
		if not r or not targetPos then return end
		pcall(function()
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end)

		if not hoverBodyVel or not hoverBodyVel.Parent then
			hoverBodyVel = Instance.new("BodyVelocity")
			hoverBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			hoverBodyVel.P = 2500
			hoverBodyVel.Parent = r
		end

		local dist = (targetPos - r.Position).Magnitude
		if dist > 300 then
			r.CFrame = CFrame.new(targetPos)
		else
			local step = math.min(dist, (CFG.FastTweenSpeed or 400) * (dt or 0.016))
			r.CFrame = CFrame.new(r.Position:Lerp(targetPos, step / dist))
		end
		r.AssemblyLinearVelocity = Vector3.zero

		if lookPos then
			if not hoverBodyGyro or not hoverBodyGyro.Parent then
				hoverBodyGyro = Instance.new("BodyGyro")
				hoverBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
				hoverBodyGyro.P = 20000
				hoverBodyGyro.Parent = r
			end
			hoverBodyGyro.CFrame = CFrame.lookAt(r.Position, lookPos)
		end
	end

	local function equipWeaponCategory(c, h, category)
		if not c or not h then return end
		local want = string.lower(category or CFG.SelectWeapon or "Melee")
		local bp = player:FindFirstChildOfClass("Backpack")
		if not bp then return end

		for _, tool in ipairs(c:GetChildren()) do
			if tool:IsA("Tool") and string.find(string.lower(tool.ToolTip or tool.Name), want, 1, true) then return end
		end

		for _, tool in ipairs(bp:GetChildren()) do
			if tool:IsA("Tool") then
				local meta = string.lower((tool.ToolTip or "") .. " " .. tool.Name)
				if string.find(meta, want, 1, true) or (want == "melee" and string.find(meta, "fighting", 1, true)) then
					pcall(function() h:EquipTool(tool) end)
					return
				end
			end
		end

		local fallback = bp:FindFirstChildOfClass("Tool")
		if fallback then pcall(function() h:EquipTool(fallback) end) end
	end

	local function autoAttackVIP(c)
		local tool = c:FindFirstChildOfClass("Tool")
		if tool then pcall(function() tool:Activate() end) end
		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(400, 300, 0, true, game, 0)
				task.delay(0.01, function() VirtualInputManager:SendMouseButtonEvent(400, 300, 0, false, game, 0) end)
			end)
		end
	end

	-- Gom quái theo phong cách Hub VIP
	local function bringMobsVIP(centerPos, mainEnemy)
		if not CFG.BringMob or not centerPos then return end
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end

		local count = 0
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m ~= mainEnemy and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
				local mr = m:FindFirstChild("HumanoidRootPart")
				if mr and (mr.Position - centerPos).Magnitude <= 300 then
					count = count + 1
					if count > (CFG.BringMobCount or 4) then break end
					pcall(function()
						m.Humanoid.WalkSpeed = 0
						mr.CanCollide = false
						mr.CFrame = CFrame.new(centerPos + Vector3.new((count%2==0 and 2 or -2), 0, (count>2 and 2 or -2)))
					end)
				end
			end
		end
	end

	-- Tìm mục tiêu VIP dựa theo chế độ đang bật
	local function getVIPTarget(r)
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return nil end

		local bestMob, minDist = nil, 6000

		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
				local mr = m:FindFirstChild("HumanoidRootPart")
				if mr then
					local nameLow = string.lower(m.Name)
					local isMatch = false

					if CFG.FarmBones then
						isMatch = string.find(nameLow, "reborn skeleton") or string.find(nameLow, "living zombie") or string.find(nameLow, "demonic soul") or string.find(nameLow, "mummy")
					elseif CFG.FarmMaterial then
						local targets = MATERIAL_MOB_MAP[CFG.SelectMaterial]
						if targets then
							for _, tName in ipairs(targets) do
								if string.find(nameLow, string.lower(tName), 1, true) then isMatch = true; break end
							end
						end
					elseif CFG.KillBoss then
						isMatch = string.find(nameLow, "boss") or string.find(nameLow, "king") or string.find(nameLow, "admiral") or string.find(nameLow, "prince")
					elseif CFG.AutoEliteHunter then
						isMatch = string.find(nameLow, "diablo") or string.find(nameLow, "deandre") or string.find(nameLow, "urban")
					elseif CFG.KillMob and CFG.SelectedMobName ~= "Nearest Mob" then
						isMatch = string.find(nameLow, string.lower(CFG.SelectedMobName), 1, true)
					else
						isMatch = true
					end

					if isMatch then
						local d = (mr.Position - r.Position).Magnitude
						if d < minDist then
							minDist = d
							bestMob = m
						end
					end
				end
			end
		end
		return bestMob
	end

	-- Vòng lặp chính xử lý Farm VIP
	if RunService then
		onConn(RunService.Heartbeat:Connect(function(dt)
			if isUnloaded then return end
			local c, h, r = getRig()
			if not (c and h and r) then return end

			local activeFarm = CFG.StartFarm or CFG.FarmBones or CFG.FarmMastery or CFG.FarmMaterial or CFG.KillBoss or CFG.KillMob or CFG.AutoEliteHunter

			if activeFarm then
				local target = getVIPTarget(r)
				if target then
					local tr = target:FindFirstChild("HumanoidRootPart")
					local th = target:FindFirstChildOfClass("Humanoid")
					if tr and th then
						-- Xử lý chuyển đổi vũ khí khi cày Mastery
						if CFG.FarmMastery and th.MaxHealth > 0 and ((th.Health / th.MaxHealth) * 100) <= (CFG.HealthMasteryPct or 40) then
							equipWeaponCategory(c, h, CFG.SelectWeapon)
						else
							equipWeaponCategory(c, h, "Melee")
						end

						-- Đứng vị trí chuẩn (Above / Behind / Below)
						local off = Vector3.new(0, 11, 0)
						if CFG.SelectMethodFarm == "Behind" then off = -tr.CFrame.LookVector * 5 + Vector3.new(0, 2, 0)
						elseif CFG.SelectMethodFarm == "Below" then off = Vector3.new(0, -6, 0) end

						flyToVIP(c, h, r, tr.Position + off, tr.Position, dt)
						bringMobsVIP(tr.Position, target)
						autoAttackVIP(c)
					end
				end
			end
		end))
	end

	_G.AriBananaHubV62Cleanup = function()
		isUnloaded = true
		if hoverBodyVel then pcall(function() hoverBodyVel:Destroy() end) end
		if hoverBodyGyro then pcall(function() hoverBodyGyro:Destroy() end) end
		for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
		table.clear(conns)
	end

	print("[ARI BANANA HUB V6.2 - VIP FARM ALL MODES READY]")
end)()
