-- pvppro V1 Beta (Siêu Xịn) | 2 cột xanh biển bo tròn + Tự ngắt aim vùng an toàn + Tối ưu FPS & UX
return (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")

	if _G.PvpproV1BetaCleanup then
		pcall(_G.PvpproV1BetaCleanup)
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

	local HUB_TITLE = "pvppro V1 Beta - Ultra"
	local DEFAULT_BUBBLE_POS = UDim2.fromOffset(18, 68)
	local savedBubblePos = DEFAULT_BUBBLE_POS

	local BF_MODE_ORDER = { "PVP", "FARM" }
	local BF_MODE_LABELS = {
		PVP = "PVP",
		FARM = "FARM",
	}

	local SAFE_FARM_DIST_PRESETS = { 10, 13, 18, 24 }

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
	local ESP_RANGE_PRESETS = { 250, 450, 750, 1200 }
	local ESP_COLOR_ORDER = { "OCEAN", "TEAL", "AMBER", "CRIMSON" }
	local ESP_COLOR_LABELS = {
		OCEAN = "XANH BIỂN",
		TEAL = "XANH NGỌC",
		AMBER = "HỔ PHÁCH",
		CRIMSON = "ĐỎ ĐẬM",
	}
	local ESP_COLOR_PALETTES = {
		OCEAN = {
			Normal = Color3.fromRGB(2, 132, 199),
			Locked = Color3.fromRGB(56, 189, 248),
			Text = Color3.fromRGB(224, 242, 254),
		},
		TEAL = {
			Normal = Color3.fromRGB(13, 148, 136),
			Locked = Color3.fromRGB(45, 212, 191),
			Text = Color3.fromRGB(240, 253, 250),
		},
		AMBER = {
			Normal = Color3.fromRGB(217, 119, 6),
			Locked = Color3.fromRGB(253, 224, 71),
			Text = Color3.fromRGB(255, 251, 235),
		},
		CRIMSON = {
			Normal = Color3.fromRGB(220, 38, 38),
			Locked = Color3.fromRGB(251, 113, 133),
			Text = Color3.fromRGB(254, 242, 242),
		},
	}

	local FOV_COLOR_ORDER = { "CYAN", "OCEAN", "TEAL", "AMBER" }
	local FOV_COLOR_LABELS = {
		CYAN = "XANH LƠ",
		OCEAN = "XANH BIỂN",
		TEAL = "XANH NGỌC",
		AMBER = "HỔ PHÁCH",
	}
	local FOV_COLOR_PALETTES = {
		CYAN = {
			Stroke = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		OCEAN = {
			Stroke = Color3.fromRGB(56, 189, 248),
			Btn = Color3.fromRGB(2, 132, 199),
		},
		TEAL = {
			Stroke = Color3.fromRGB(45, 212, 191),
			Btn = Color3.fromRGB(13, 148, 136),
		},
		AMBER = {
			Stroke = Color3.fromRGB(251, 191, 36),
			Btn = Color3.fromRGB(217, 119, 6),
		},
	}

	local TRACER_COLOR_ORDER = { "CYAN", "OCEAN", "TEAL", "CRIMSON" }
	local TRACER_COLOR_LABELS = {
		CYAN = "XANH LƠ",
		OCEAN = "XANH BIỂN",
		TEAL = "XANH NGỌC",
		CRIMSON = "ĐỎ ĐẬM",
	}
	local TRACER_COLOR_PALETTES = {
		CYAN = {
			Line = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		OCEAN = {
			Line = Color3.fromRGB(56, 189, 248),
			Btn = Color3.fromRGB(2, 132, 199),
		},
		TEAL = {
			Line = Color3.fromRGB(45, 212, 191),
			Btn = Color3.fromRGB(13, 148, 136),
		},
		CRIMSON = {
			Line = Color3.fromRGB(248, 113, 113),
			Btn = Color3.fromRGB(220, 38, 38),
		},
	}

	local DEFAULT_TOGGLES = {
		CompactMode = false,
		BfMode = "PVP",
		AutoPvpOnAttackEnabled = true,
		SafeFarmEnabled = false,
		SafeFarmBackOffset = 13,
		ShowFOVCircle = true,
		FOVColorMode = "CYAN",
		ShowTracerLine = true,
		TracerColorMode = "CYAN",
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
		EnemiesFolderName = "Enemies",
		MaxESPDistance = 450,
		ESPColorMode = "OCEAN",
		AutoEvadeEnabled = true,
		AntiPhysicsEnabled = true,
		WalkOnWaterEnabled = true,
		FastSpeedEnabled = false,
		HighJumpEnabled = false,
	}

	local CFG = {
		StartExpanded = true, CompactMode = false, BfMode = "PVP", ActivePreset = "CLOSE",
		AutoPvpOnAttackEnabled = true, AutoPvpDetectRange = 85, AutoPvpHpDropThreshold = 8, AutoPvpCooldown = 1.5,
		SafeFarmEnabled = false, SafeFarmBackOffset = 13, SafeFarmSideOffset = 6, SafeFarmMaxEngageDist = 140,
		ShowFOVCircle = true, FOVColorMode = "CYAN", ShowTracerLine = true, TracerColorMode = "CYAN",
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
		MaxESPDistance = 450, ESPColorMode = "OCEAN", ESPUpdateInterval = 0.12,
		IncludePlayers = true, IncludeNPCs = false, EnemiesFolderName = "Enemies",
		AutoEvadeEnabled = true, HpDropThreshold = 20, LowHpRatioTrigger = 0.28,
		UpwardLiftSpeed = 72, GlideForwardSpeed = 30, AscendDuration = 0.42, HoverDuration = 0.35,
		SkyEvadeCooldown = 3.2, MaxCeilingCheck = 75,
		AntiPhysicsEnabled = true, MaxHorizontalImpulseSpeed = 65, MaxVerticalImpulseSpeed = 95,
		DampenExternalForces = true, PreventRagdollStates = true,
		WalkOnWaterEnabled = true, WaterScanDepth = 16, WaterFloorThickness = 1.2, WaterFloorSizeXZ = 18,
		FastSpeedEnabled = false, NormalWalkSpeed = 16, FastWalkSpeed = 38,
		HighJumpEnabled = false, NormalJumpPower = 50, HighJumpPower = 95, NormalJumpHeight = 7.2, HighJumpHeight = 22,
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
	local espEntries, lastESPClock = {}, 0
	local delayedVel, aimOffset, nextOffsetClock = Vector3.zero, Vector3.zero, 0
	local lastSkyEvadeClock, isSkyEvading = 0, false
	local lastKnownHealth, lastHealthSampleClock = nil, 0
	local lastAutoPvpClock = 0
	local waterPlatform, lastWaterCheckClock = nil, 0
	local safeFarmPosObj, safeFarmSideSign, nextSafeSideClock = nil, 1, 0
	local lastSafeHorizontalVel = Vector3.zero
	local lastStatusSignature = ""

	local lockedTargetValue = Instance.new("ObjectValue")
	lockedTargetValue.Name = "CurrentLockedTarget"
	lockedTargetValue.Parent = player

	local lockMarkerGui, lockMarkerLabel = nil, nil

	local THEME = {
		BgDark = Color3.fromRGB(4, 24, 42),
		BgCard = Color3.fromRGB(8, 42, 70),
		BgCardHover = Color3.fromRGB(12, 58, 96),
		HeaderBg = Color3.fromRGB(7, 54, 92),
		TabActiveBg = Color3.fromRGB(2, 132, 199),
		TabIdleBg = Color3.fromRGB(6, 34, 58),
		InputBoxBg = Color3.fromRGB(5, 31, 52),
		CheckOnBg = Color3.fromRGB(14, 165, 233),
		CheckOffBg = Color3.fromRGB(7, 37, 62),
		Accent = Color3.fromRGB(56, 189, 248),
		Border = Color3.fromRGB(14, 116, 144),
		Text = Color3.fromRGB(240, 249, 255),
		Sub = Color3.fromRGB(125, 211, 252),
		Danger = Color3.fromRGB(185, 28, 28),
		FarmCol = Color3.fromRGB(13, 148, 136),
		PvpCol = Color3.fromRGB(2, 132, 199),
		SafeCol = Color3.fromRGB(217, 119, 6),
	}

	local function styleLabelSharp(lbl)
		lbl.TextStrokeColor3 = Color3.fromRGB(2, 16, 30)
		lbl.TextStrokeTransparency = 0.25
	end

	local function formatHpCompact(hp)
		local n = math.floor(math.max(0, hp))
		if n >= 1000000 then
			return string.format("%.1fM", n / 1000000)
		elseif n >= 1000 then
			return string.format("%.1fk", n / 1000)
		end
		return tostring(n)
	end

	local function shortNameCompact(name, maxLen)
		maxLen = maxLen or 12
		if #name <= maxLen then return name end
		return string.sub(name, 1, maxLen) .. ".."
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
	hudGui.Name = "PvpproV1BetaDeltaGui"
	hudGui.ResetOnSpawn = false
	hudGui.IgnoreGuiInset = true
	hudGui.Parent = playerGui

	local tracerLine = Instance.new("Frame")
	tracerLine.Name = "LockedTargetTracer2D"
	tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	tracerLine.BorderSizePixel = 0
	tracerLine.BackgroundColor3 = Color3.fromRGB(34, 211, 238)
	tracerLine.BackgroundTransparency = 0.22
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
	fovStroke.Color = Color3.fromRGB(34, 211, 238)
	fovStroke.Thickness = 1.6
	fovStroke.Transparency = 0.35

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
			bp.Name = "PvpproSafeFarmPos"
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
		local tPal = TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.CYAN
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
			lockMarkerLabel.BackgroundColor3 = Color3.fromRGB(6, 48, 72)
			lockMarkerLabel.BackgroundTransparency = 0.20
			lockMarkerLabel.TextColor3 = Color3.fromRGB(165, 243, 252)
			lockMarkerLabel.Font = Enum.Font.GothamBold
			lockMarkerLabel.TextSize = 10.5
			lockMarkerLabel.TextWrapped = true
			styleLabelSharp(lockMarkerLabel)
			lockMarkerLabel.Parent = lockMarkerGui

			Instance.new("UICorner", lockMarkerLabel).CornerRadius = UDim.new(0, 8)
			local mkStroke = Instance.new("UIStroke", lockMarkerLabel)
			mkStroke.Color = Color3.fromRGB(34, 211, 238)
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
		if CFG.DisableAimInSafeZone and (isLocalInSafeZone(player.Character, false) or isCharacterInSafeZone(char)) then
			return false, nil
		end
		local part = getAimPart(char)
		if not part then
			return false, nil
		end
		local now = os.clock()
		local maxHoldDist = CFG.MaxAimDistance * 1.3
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

	local function findTarget(useSkip, ignoreFov)
		local localChar, _, root = getRig()
		if isLocalInSafeZone(localChar, false) then return nil end
		local cam = getCamera()
		if not root or not cam then return nil end
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local best, bestScore = nil, math.huge

		local function considerCandidate(char)
			if not char or char == localChar or (useSkip and skippedTargets[char]) then return end
			if CFG.DisableAimInSafeZone and isCharacterInSafeZone(char) then return end
			local part = getAimPart(char)
			if not part then return end
			local wDist = (part.Position - root.Position).Magnitude
			if wDist > CFG.MaxAimDistance then return end
			local sPos, onScr = cam:WorldToViewportPoint(part.Position)
			if not ignoreFov then
				if not onScr or sPos.Z <= 0 then return end
				local sDist = (Vector2.new(sPos.X, sPos.Y) - center).Magnitude
				if sDist > CFG.FOVRadius then return end
			end
			if not isClearPath(cam.CFrame.Position, part, char) then return end
			local sDist = (onScr and sPos.Z > 0) and (Vector2.new(sPos.X, sPos.Y) - center).Magnitude or (wDist * 2)
			local score
			if CFG.AimPriorityMode == "FOV" then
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
				considerCandidate(p.Character)
			end
		end

		if CFG.AimNPCs then
			local f = workspace:FindFirstChild(CFG.EnemiesFolderName)
			if f then
				for _, m in ipairs(f:GetChildren()) do
					if m:IsA("Model") then
						considerCandidate(m)
					end
				end
			end
		end

		if not best and not ignoreFov then
			for _, p in ipairs(Players:GetPlayers()) do
				if CFG.AimPlayers and p ~= player and not isTeammate(p) then
					considerCandidate(p.Character)
				end
			end
			if CFG.AimNPCs then
				local f = workspace:FindFirstChild(CFG.EnemiesFolderName)
				if f then
					for _, m in ipairs(f:GetChildren()) do
						if m:IsA("Model") then
							considerCandidate(m)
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
		local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.CYAN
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
		if isUnloaded or not CFG.AutoFireEnabled or isRunningCombo then return end
		if isLocalInSafeZone(char, false) or (CFG.DisableAimInSafeZone and isCharacterInSafeZone(lockedCharacter)) then return end
		if not char or not root or not targetPart then return end
		local dist = (targetPart.Position - root.Position).Magnitude
		if dist > CFG.MaxAimDistance then return end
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
				elseif obj:IsA("BodyPosition") and obj.Name ~= "PvpproSafeFarmPos" then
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

	local function updateESP()
		local localChar, _, root = getRig()
		local seen = {}
		local pal = ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.OCEAN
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
							if h and r and h.Health > 0 then table.insert(list, { m = m, h = h, r = r, n = m.Name }) end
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
						lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.fromRGB(4, 24, 42), 0.25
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
						e.lbl.Text = string.format("%s%s\n%s HP | %.0fm", shortNameCompact(it.n, 11), isLocked and " *" or "", formatHpCompact(hpRounded), distRounded)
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
		end
		for m, e in pairs(espEntries) do
			if not seen[m] or not m.Parent or isUnloaded then
				if e.bb then pcall(function() e.bb:Destroy() end) end
				if e.hl then pcall(function() e.hl:Destroy() end) end
				espEntries[m] = nil
			end
		end
	end

	local bubbleBtn = Instance.new("TextButton")
	bubbleBtn.Size = UDim2.fromOffset(56, 56)
	bubbleBtn.Position = savedBubblePos
	bubbleBtn.BackgroundColor3 = Color3.fromRGB(7, 54, 92)
	bubbleBtn.BackgroundTransparency = 0.12
	bubbleBtn.TextColor3 = THEME.Text
	bubbleBtn.Font = Enum.Font.GothamBold
	bubbleBtn.TextSize = 12
	bubbleBtn.Text = "MỞ"
	styleLabelSharp(bubbleBtn)
	bubbleBtn.Parent = hudGui
	Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
	local bStroke = Instance.new("UIStroke", bubbleBtn)
	bStroke.Color = THEME.Accent; bStroke.Thickness = 1.8; bStroke.Transparency = 0.15

	local function clampBubble(pos)
		local cam = getCamera()
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return UDim2.fromOffset(
			math.clamp(pos.X.Offset + (pos.X.Scale * vp.X), 10, math.max(10, vp.X - 66)),
			math.clamp(pos.Y.Offset + (pos.Y.Scale * vp.Y), 10, math.max(10, vp.Y - 66))
		)
	end

	local function applyBubblePos()
		if isUnloaded or not bubbleBtn then return end
		savedBubblePos = clampBubble(savedBubblePos)
		bubbleBtn.Position = savedBubblePos
	end

	local mainHub = Instance.new("Frame")
	mainHub.Name = "OceanTwoColumnHub"
	mainHub.BackgroundColor3 = THEME.BgDark
	mainHub.BackgroundTransparency = 0.12
	mainHub.BorderSizePixel = 0
	mainHub.Visible = isExpanded
	mainHub.Parent = hudGui
	Instance.new("UICorner", mainHub).CornerRadius = UDim.new(0, 12)
	local hubStroke = Instance.new("UIStroke", mainHub)
	hubStroke.Color = THEME.Border; hubStroke.Thickness = 1.6; hubStroke.Transparency = 0.15

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 30)
	topBar.BackgroundColor3 = THEME.HeaderBg
	topBar.BackgroundTransparency = 0.1
	topBar.BorderSizePixel = 0
	topBar.Parent = mainHub
	Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

	local topTitle = Instance.new("TextLabel")
	topTitle.Size = UDim2.new(1, -76, 1, 0)
	topTitle.Position = UDim2.fromOffset(12, 0)
	topTitle.BackgroundTransparency = 1
	topTitle.TextXAlignment = Enum.TextXAlignment.Left
	topTitle.TextColor3 = THEME.Accent
	topTitle.Font = Enum.Font.GothamBold
	topTitle.TextSize = 12.5
	topTitle.Text = HUB_TITLE
	styleLabelSharp(topTitle)
	topTitle.Parent = topBar

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Size = UDim2.fromOffset(58, 22)
	minimizeBtn.Position = UDim2.new(1, -66, 0.5, -11)
	minimizeBtn.BackgroundColor3 = THEME.TabActiveBg
	minimizeBtn.BackgroundTransparency = 0.15
	minimizeBtn.TextColor3 = THEME.Text
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 11
	minimizeBtn.Text = "THU GỌN"
	styleLabelSharp(minimizeBtn)
	minimizeBtn.Parent = topBar
	Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 7)

	local statusStrip = Instance.new("TextLabel")
	statusStrip.Name = "StatusStrip"
	statusStrip.Size = UDim2.new(1, -16, 0, 20)
	statusStrip.Position = UDim2.fromOffset(8, 33)
	statusStrip.BackgroundColor3 = Color3.fromRGB(6, 38, 65)
	statusStrip.BackgroundTransparency = 0.18
	statusStrip.TextColor3 = THEME.Sub
	statusStrip.Font = Enum.Font.GothamBold
	statusStrip.TextSize = 10.5
	statusStrip.TextXAlignment = Enum.TextXAlignment.Left
	statusStrip.Text = "  PVP | AIM: TẮT | NGOÀI VÙNG AN TOÀN"
	styleLabelSharp(statusStrip)
	statusStrip.Parent = mainHub
	Instance.new("UICorner", statusStrip).CornerRadius = UDim.new(0, 6)
	local statusStroke = Instance.new("UIStroke", statusStrip)
	statusStroke.Color = THEME.Border; statusStroke.Thickness = 1; statusStroke.Transparency = 0.45

	local function refreshStatusStrip()
		if isUnloaded or not statusStrip then return end
		local c = player.Character
		local inSafe = CFG.DisableAimInSafeZone and isLocalInSafeZone(c, false)
		local modeTxt = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode
		local aimTxt = CFG.AimEnabled and "BẬT" or "TẮT"
		local safeTxt = inSafe and "TRONG VÙNG AN TOÀN (NGẮT AIM)" or "NGOÀI VÙNG AN TOÀN"
		local lockTxt = (not inSafe and lockedCharacter) and (" | KHÓA: " .. shortNameCompact(lockedCharacter.Name, 9)) or ""
		local sig = string.format("%s|%s|%s|%s", modeTxt, aimTxt, safeTxt, lockTxt)
		if sig == lastStatusSignature then return end
		lastStatusSignature = sig

		statusStrip.Text = string.format("  %s | AIM: %s | %s%s", modeTxt, aimTxt, safeTxt, lockTxt)
		if inSafe then
			statusStrip.TextColor3 = Color3.fromRGB(253, 224, 71)
			statusStroke.Color = THEME.SafeCol
		elseif CFG.AimEnabled then
			statusStrip.TextColor3 = THEME.Text
			statusStroke.Color = THEME.Accent
		else
			statusStrip.TextColor3 = THEME.Sub
			statusStroke.Color = THEME.Border
		end
	end

	local leftCol = Instance.new("Frame")
	leftCol.Name = "LeftNavColumn"
	leftCol.Position = UDim2.fromOffset(8, 58)
	leftCol.BackgroundColor3 = Color3.fromRGB(5, 30, 51)
	leftCol.BackgroundTransparency = 0.2
	leftCol.BorderSizePixel = 0
	leftCol.Parent = mainHub
	Instance.new("UICorner", leftCol).CornerRadius = UDim.new(0, 10)
	local leftStroke = Instance.new("UIStroke", leftCol)
	leftStroke.Color = THEME.Border; leftStroke.Thickness = 1; leftStroke.Transparency = 0.35

	local searchBox = Instance.new("TextBox")
	searchBox.Name = "SearchBox"
	searchBox.Size = UDim2.new(1, -12, 0, 26)
	searchBox.Position = UDim2.fromOffset(6, 6)
	searchBox.BackgroundColor3 = THEME.InputBoxBg
	searchBox.BackgroundTransparency = 0.12
	searchBox.TextColor3 = THEME.Text
	searchBox.PlaceholderColor3 = THEME.Sub
	searchBox.PlaceholderText = "🔍 Tìm chức năng..."
	searchBox.Font = Enum.Font.GothamBold
	searchBox.TextSize = 11
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.Parent = leftCol
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 7)
	local sPad = Instance.new("UIPadding", searchBox)
	sPad.PaddingLeft = UDim.new(0, 7); sPad.PaddingRight = UDim.new(0, 7)

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Name = "TabList"
	tabScroll.Position = UDim2.fromOffset(6, 38)
	tabScroll.Size = UDim2.new(1, -12, 1, -44)
	tabScroll.BackgroundTransparency = 1
	tabScroll.BorderSizePixel = 0
	tabScroll.ScrollBarThickness = 3
	tabScroll.ScrollBarImageColor3 = THEME.Accent
	tabScroll.CanvasSize = UDim2.fromOffset(0, 0)
	tabScroll.Parent = leftCol

	local tabLayout = Instance.new("UIListLayout", tabScroll)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 4)

	local rightCol = Instance.new("ScrollingFrame")
	rightCol.Name = "RightContentColumn"
	rightCol.Position = UDim2.fromOffset(146, 58)
	rightCol.BackgroundColor3 = Color3.fromRGB(5, 30, 51)
	rightCol.BackgroundTransparency = 0.22
	rightCol.BorderSizePixel = 0
	rightCol.ScrollBarThickness = 4
	rightCol.ScrollBarImageColor3 = THEME.Accent
	rightCol.CanvasSize = UDim2.fromOffset(0, 0)
	rightCol.Parent = mainHub
	Instance.new("UICorner", rightCol).CornerRadius = UDim.new(0, 10)
	local rightStroke = Instance.new("UIStroke", rightCol)
	rightStroke.Color = THEME.Border; rightStroke.Thickness = 1; rightStroke.Transparency = 0.35

	local rightLayout = Instance.new("UIListLayout", rightCol)
	rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rightLayout.Padding = UDim.new(0, 6)

	local rightPad = Instance.new("UIPadding", rightCol)
	rightPad.PaddingTop = UDim.new(0, 7)
	rightPad.PaddingBottom = UDim.new(0, 8)
	rightPad.PaddingLeft = UDim.new(0, 8)
	rightPad.PaddingRight = UDim.new(0, 8)

	local TABS = {
		{ id = "FARM", title = "Cày & BF" },
		{ id = "AIM", title = "Nhắm & Combo" },
		{ id = "ESP", title = "ESP & Tia" },
		{ id = "MOVE", title = "Di Chuyển" },
		{ id = "SYS", title = "Hệ Thống" },
	}

	local tabButtons = {}
	local rightRowOrder = 1

	local function clearRightContent()
		for _, child in ipairs(rightCol:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
		rightRowOrder = 1
	end

	local function addSectionHeader(text)
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = rightRowOrder; rightRowOrder += 1
		lbl.Size = UDim2.new(1, 0, 0, 22)
		lbl.BackgroundColor3 = THEME.HeaderBg
		lbl.BackgroundTransparency = 0.25
		lbl.TextColor3 = THEME.Sub
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = "  " .. text
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		styleLabelSharp(lbl)
		lbl.Parent = rightCol
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 7)
	end

	local function addNumberRow(labelText, valueText, onStep)
		local row = Instance.new("Frame")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = THEME.BgCard
		row.BackgroundTransparency = 0.15
		row.BorderSizePixel = 0
		row.Parent = rightCol
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", row)
		st.Color = THEME.Border; st.Thickness = 1; st.Transparency = 0.55

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -108, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local boxBtn = Instance.new("TextButton")
		boxBtn.Size = UDim2.fromOffset(90, 24)
		boxBtn.Position = UDim2.new(1, -98, 0.5, -12)
		boxBtn.BackgroundColor3 = THEME.InputBoxBg
		boxBtn.BackgroundTransparency = 0.1
		boxBtn.TextColor3 = THEME.Accent
		boxBtn.Font = Enum.Font.GothamBold
		boxBtn.TextSize = 11.5
		boxBtn.Text = tostring(valueText)
		styleLabelSharp(boxBtn)
		boxBtn.Parent = row
		Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 6)
		local bSt = Instance.new("UIStroke", boxBtn)
		bSt.Color = THEME.Accent; bSt.Thickness = 1; bSt.Transparency = 0.45
		trackConn(boxBtn.MouseButton1Click:Connect(onStep))
	end

	local function addCycleRow(labelText, currentValText, badgeColor, onCycle)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = THEME.BgCard
		row.BackgroundTransparency = 0.15
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = rightCol
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", row)
		st.Color = THEME.Border; st.Thickness = 1; st.Transparency = 0.55

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -126, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.fromOffset(92, 22)
		valLbl.Position = UDim2.new(1, -118, 0.5, -11)
		valLbl.BackgroundColor3 = badgeColor or THEME.TabActiveBg
		valLbl.BackgroundTransparency = 0.2
		valLbl.TextColor3 = THEME.Text
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 10.5
		valLbl.Text = tostring(currentValText)
		styleLabelSharp(valLbl)
		valLbl.Parent = row
		Instance.new("UICorner", valLbl).CornerRadius = UDim.new(0, 6)

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Size = UDim2.fromOffset(18, 22)
		arrowLbl.Position = UDim2.new(1, -22, 0.5, -11)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.TextColor3 = THEME.Accent
		arrowLbl.Font = Enum.Font.GothamBold
		arrowLbl.TextSize = 13
		arrowLbl.Text = ">"
		styleLabelSharp(arrowLbl)
		arrowLbl.Parent = row

		trackConn(row.MouseButton1Click:Connect(onCycle))
	end

	local function addCheckRow(labelText, isChecked, onToggle, accentOverride)
		local row = Instance.new("TextButton")
		row.LayoutOrder = rightRowOrder; rightRowOrder += 1
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = isChecked and THEME.BgCardHover or THEME.BgCard
		row.BackgroundTransparency = 0.15
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = rightCol
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", row)
		st.Color = isChecked and (accentOverride or THEME.Accent) or THEME.Border
		st.Thickness = 1
		st.Transparency = isChecked and 0.25 or 0.55

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -46, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = THEME.Text
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11.5
		lbl.Text = labelText
		styleLabelSharp(lbl)
		lbl.Parent = row

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(22, 22)
		box.Position = UDim2.new(1, -32, 0.5, -11)
		box.BackgroundColor3 = isChecked and (accentOverride or THEME.CheckOnBg) or THEME.CheckOffBg
		box.BackgroundTransparency = 0.1
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
		local boxSt = Instance.new("UIStroke", box)
		boxSt.Color = isChecked and THEME.Text or THEME.Accent
		boxSt.Thickness = 1.3
		boxSt.Transparency = 0.2

		local tick = Instance.new("TextLabel")
		tick.Size = UDim2.fromScale(1, 1)
		tick.BackgroundTransparency = 1
		tick.TextColor3 = THEME.Text
		tick.Font = Enum.Font.GothamBold
		tick.TextSize = 13
		tick.Text = isChecked and "✓" or ""
		styleLabelSharp(tick)
		tick.Parent = box

		trackConn(row.MouseButton1Click:Connect(onToggle))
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
		local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.CYAN
		fovStroke.Color = pal.Stroke
		fovCircle.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
		fovCircle.Size = UDim2.fromOffset(CFG.FOVRadius * 2, CFG.FOVRadius * 2)
		fovCircle.Visible = CFG.AimEnabled and CFG.ShowFOVCircle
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
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, 260)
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
		elseif CFG.AimEnabled or (isExecutingSkill and CFG.FullSkillAimAllTools) then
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
			CFG.MaxAimDistance = math.max(CFG.MaxAimDistance, 260)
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
		if isUnloaded or not mainHub then return end
		local cam = getCamera()
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local hubW = math.clamp(vp.X - 48, 330, 520)
		local hubH = math.clamp(vp.Y - 96, 240, 430)
		local leftW = math.clamp(math.floor(hubW * 0.34), 118, 165)

		mainHub.Size = UDim2.fromOffset(hubW, hubH)
		mainHub.Position = UDim2.fromOffset(
			math.floor((vp.X - hubW) * 0.5),
			math.floor((vp.Y - hubH) * 0.5)
		)

		leftCol.Position = UDim2.fromOffset(8, 58)
		leftCol.Size = UDim2.new(0, leftW, 1, -66)
		rightCol.Position = UDim2.fromOffset(leftW + 14, 58)
		rightCol.Size = UDim2.new(1, -(leftW + 22), 1, -66)

		local tabTotalH = (#TABS * 34) + 10
		tabScroll.CanvasSize = UDim2.fromOffset(0, tabTotalH)
	end

	local function rebuildRightItems()
		if isUnloaded then return end
		clearRightContent()
		local q = string.lower(string.gsub(searchQuery or "", "^%s*(.-)%s*$", "%1"))
		local searching = (#q > 0)

		local items = {
			{
				tab = "FARM", section = "Cài Đặt Cày & Chế Độ BF", kind = "cycle",
				label = "Chọn kiểu chế độ BF", val = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode,
				col = (CFG.BfMode == "FARM") and THEME.FarmCol or THEME.PvpCol, cb = cycleBfMode
			},
			{
				tab = "FARM", section = "Cài Đặt Cày & Chế Độ BF", kind = "check",
				label = "Tự chuyển PVP khi bị đánh", val = CFG.AutoPvpOnAttackEnabled,
				cb = function() CFG.AutoPvpOnAttackEnabled = not CFG.AutoPvpOnAttackEnabled; refreshUI() end
			},
			{
				tab = "FARM", section = "Cài Đặt Cày & Chế Độ BF", kind = "check",
				label = "Lùi né quanh quái khi Farm", val = CFG.SafeFarmEnabled,
				cb = function()
					CFG.SafeFarmEnabled = not CFG.SafeFarmEnabled
					if not CFG.SafeFarmEnabled then clearSafeFarmAnchor() end
					refreshUI()
				end
			},
			{
				tab = "FARM", section = "Cài Đặt Cày & Chế Độ BF", kind = "num",
				label = "Khoảng cách lùi né (m)", val = CFG.SafeFarmBackOffset, cb = cycleSafeFarmDist
			},
			{
				tab = "FARM", section = "Cài Đặt Cày & Chế Độ BF", kind = "cycle",
				label = "Thư mục NPC / Quái", val = CFG.EnemiesFolderName,
				col = THEME.TabActiveBg, cb = cycleEnemiesFolder
			},

			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Bật khóa & nhắm mục tiêu", val = CFG.AimEnabled, cb = toggleAim
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Không kích hoạt aim ở vùng an toàn", val = CFG.DisableAimInSafeZone,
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
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Cấu hình tầm & tốc đạn", val = PRESET_LABELS[CFG.ActivePreset] or CFG.ActivePreset,
				col = THEME.TabActiveBg, cb = cyclePreset
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "num",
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
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Ưu tiên chọn mục tiêu", val = AIM_PRIORITY_LABELS[CFG.AimPriorityMode] or CFG.AimPriorityMode,
				col = THEME.TabActiveBg, cb = cycleAimPriority
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Điểm khóa trên mục tiêu", val = AIM_PART_LABELS[CFG.AimPartMode] or CFG.AimPartMode,
				col = THEME.TabActiveBg, cb = cycleAimPart
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Độ mượt bám mục tiêu", val = AIM_SMOOTH_LABELS[CFG.AimSmoothMode] or CFG.AimSmoothMode,
				col = THEME.TabActiveBg, cb = cycleAimSmooth
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Chế độ đón đầu đường đạn", val = LEAD_MODE_LABELS[CFG.LeadMode] or CFG.LeadMode,
				col = THEME.TabActiveBg, cb = cycleLeadMode
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Độ lệch tâm tự nhiên", val = AIM_OFFSET_LABELS[CFG.AimOffsetMode] or CFG.AimOffsetMode,
				col = THEME.TabActiveBg, cb = cycleAimOffset
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Nhắm người chơi", val = CFG.AimPlayers,
				cb = function()
					CFG.AimPlayers = not CFG.AimPlayers
					if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then setTarget(findTarget(true) or findTarget(false)) end
					refreshUI()
				end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Nhắm NPC / Quái", val = CFG.AimNPCs,
				cb = function()
					CFG.AimNPCs = not CFG.AimNPCs
					if CFG.AimEnabled and not isLocalInSafeZone(player.Character, true) then setTarget(findTarget(true) or findTarget(false)) end
					refreshUI()
				end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Khóa camera theo mục tiêu", val = CFG.LockCamera,
				cb = function() CFG.LockCamera = not CFG.LockCamera; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Xoay nhân vật theo mục tiêu", val = CFG.LockCharacterFacing,
				cb = function() CFG.LockCharacterFacing = not CFG.LockCharacterFacing; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Nhắm góc dọc lên/xuống", val = CFG.VerticalCharacterAim,
				cb = function() CFG.VerticalCharacterAim = not CFG.VerticalCharacterAim; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Bỏ qua mục tiêu bị che tường", val = CFG.CheckLineOfSight,
				cb = function() CFG.CheckLineOfSight = not CFG.CheckLineOfSight; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Bỏ qua đồng đội", val = CFG.IgnoreTeamMates,
				cb = function() CFG.IgnoreTeamMates = not CFG.IgnoreTeamMates; updateESP(); refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Tự đổi mục tiêu khi hạ gục", val = CFG.AutoSwitchOnKill,
				cb = function() CFG.AutoSwitchOnKill = not CFG.AutoSwitchOnKill; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Tự kích hoạt vũ khí (Auto Fire)", val = CFG.AutoFireEnabled,
				cb = function() CFG.AutoFireEnabled = not CFG.AutoFireEnabled; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Nhắm bám xuyên suốt khi dùng chiêu", val = CFG.FullSkillAimAllTools,
				cb = function() CFG.FullSkillAimAllTools = not CFG.FullSkillAimAllTools; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Tự bật nhắm khi chạy Combo", val = CFG.AutoEnableAimOnCombo,
				cb = function() CFG.AutoEnableAimOnCombo = not CFG.AutoEnableAimOnCombo; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Xoay vòng các Tool trong Combo", val = CFG.CycleToolsInCombo,
				cb = function() CFG.CycleToolsInCombo = not CFG.CycleToolsInCombo; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "check",
				label = "Trả về Tool đầu sau Combo", val = CFG.ReturnToFirstTool,
				cb = function() CFG.ReturnToFirstTool = not CFG.ReturnToFirstTool; refreshUI() end
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Chạy / Dừng chuỗi Combo", val = isRunningCombo and "ĐANG CHẠY" or "CHẠY",
				col = isRunningCombo and THEME.FarmCol or THEME.TabActiveBg, cb = toggleCombo
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Đổi mục tiêu kế tiếp (Tab)",
				val = lockedCharacter and shortNameCompact(lockedCharacter.Name, 8) or "TỰ ĐỘNG",
				col = THEME.TabActiveBg, cb = cycleNext
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "cycle",
				label = "Mở khóa & tạm bỏ qua mục tiêu",
				val = lockedCharacter and "ĐANG KHÓA" or "TRỐNG",
				col = lockedCharacter and Color3.fromRGB(180, 83, 9) or THEME.BgCard, cb = unlockTarget
			},
			{
				tab = "AIM", section = "Nhắm Mục Tiêu & Combo", kind = "num",
				label = "Xóa danh sách tạm bỏ qua", val = countSkipped(), cb = clearSkippedTargets
			},

			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "Bật ESP tổng thể", val = CFG.ESPEnabled,
				cb = function() CFG.ESPEnabled = not CFG.ESPEnabled; updateESP(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị chữ tên / HP / khoảng cách", val = CFG.ShowESPText,
				cb = function() CFG.ShowESPText = not CFG.ShowESPText; updateESP(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị viền sáng Highlight", val = CFG.ShowHighlight,
				cb = function() CFG.ShowHighlight = not CFG.ShowHighlight; updateESP(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "ESP người chơi", val = CFG.IncludePlayers,
				cb = function() CFG.IncludePlayers = not CFG.IncludePlayers; updateESP(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "ESP NPC / Quái", val = CFG.IncludeNPCs,
				cb = function() CFG.IncludeNPCs = not CFG.IncludeNPCs; updateESP(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "num",
				label = "Tầm quét ESP tối đa (m)", val = CFG.MaxESPDistance, cb = cycleEspRange
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc ESP", val = ESP_COLOR_LABELS[CFG.ESPColorMode] or CFG.ESPColorMode,
				col = (ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.OCEAN).Normal,
				cb = cycleEspColor
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị vòng FOV", val = CFG.ShowFOVCircle,
				cb = function() CFG.ShowFOVCircle = not CFG.ShowFOVCircle; updateFOV(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc vòng FOV", val = FOV_COLOR_LABELS[CFG.FOVColorMode] or CFG.FOVColorMode,
				col = (FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.CYAN).Btn,
				cb = cycleFovColor
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "check",
				label = "Hiển thị tia nối mục tiêu", val = CFG.ShowTracerLine,
				cb = function() CFG.ShowTracerLine = not CFG.ShowTracerLine; updateTracer2D(); refreshUI() end
			},
			{
				tab = "ESP", section = "Hiển Thị ESP, FOV & Tia", kind = "cycle",
				label = "Màu sắc tia mục tiêu", val = TRACER_COLOR_LABELS[CFG.TracerColorMode] or CFG.TracerColorMode,
				col = (TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.CYAN).Btn,
				cb = cycleTracerColor
			},

			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "check",
				label = "Chống đẩy văng / ragdoll vật lý", val = CFG.AntiPhysicsEnabled,
				cb = function() CFG.AntiPhysicsEnabled = not CFG.AntiPhysicsEnabled; refreshUI() end
			},
			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "check",
				label = "Tự bay né khi tụt máu nhanh", val = CFG.AutoEvadeEnabled,
				cb = function() CFG.AutoEvadeEnabled = not CFG.AutoEvadeEnabled; lastKnownHealth = nil; refreshUI() end
			},
			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "cycle",
				label = "Kích hoạt né lên không ngay", val = isSkyEvading and "ĐANG BAY" or "BẬT NÉ",
				col = THEME.TabActiveBg, cb = skyEvade
			},
			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "check",
				label = "Đi trên mặt nước", val = CFG.WalkOnWaterEnabled,
				cb = function() CFG.WalkOnWaterEnabled = not CFG.WalkOnWaterEnabled; updateWater(); refreshUI() end
			},
			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "check",
				label = "Tăng tốc chạy (WalkSpeed)", val = CFG.FastSpeedEnabled,
				cb = function()
					CFG.FastSpeedEnabled = not CFG.FastSpeedEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},
			{
				tab = "MOVE", section = "Di Chuyển & Chống Đẩy Lùi", kind = "check",
				label = "Tăng chiều cao nhảy (Jump)", val = CFG.HighJumpEnabled,
				cb = function()
					CFG.HighJumpEnabled = not CFG.HighJumpEnabled
					local _, h = getRig()
					if h then applyStats(h) end
					refreshUI()
				end
			},

			{
				tab = "SYS", section = "Quản Lý Cấu Hình & Script", kind = "cycle",
				label = "Đặt lại toàn bộ cài đặt", val = "RESET CFG",
				col = THEME.TabActiveBg,
				cb = function()
					if isUnloaded then return end
					if isRunningCombo or isExecutingSkill then
						cancelCombo = true
						isRunningCombo = false
						isExecutingSkill = false
					end
					clearSafeFarmAnchor()
					for k, v in pairs(DEFAULT_TOGGLES) do
						CFG[k] = v
					end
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
				tab = "SYS", section = "Quản Lý Cấu Hình & Script", kind = "cycle",
				label = "Đặt lại vị trí bong bóng", val = "RESET POS",
				col = THEME.TabActiveBg,
				cb = function() savedBubblePos = DEFAULT_BUBBLE_POS; applyBubblePos(); refreshUI() end
			},
			{
				tab = "SYS", section = "Quản Lý Cấu Hình & Script", kind = "cycle",
				label = "Gỡ script & dọn giao diện", val = "GỠ",
				col = THEME.Danger, cb = unloadHub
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
					addSectionHeader(it.section)
				end
				if it.kind == "check" then
					addCheckRow(it.label, it.val, it.cb, it.col)
				elseif it.kind == "num" then
					addNumberRow(it.label, it.val, it.cb)
				elseif it.kind == "cycle" then
					addCycleRow(it.label, it.val, it.col, it.cb)
				end
			end
		end

		if matchedCount == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.LayoutOrder = rightRowOrder; rightRowOrder += 1
			emptyLbl.Size = UDim2.new(1, 0, 0, 36)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.TextColor3 = THEME.Sub
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 11.5
			emptyLbl.Text = "Không tìm thấy chức năng phù hợp."
			styleLabelSharp(emptyLbl)
			emptyLbl.Parent = rightCol
		end

		local totalH = 16
		for _, child in ipairs(rightCol:GetChildren()) do
			if child:IsA("GuiObject") then
				totalH += child.Size.Y.Offset + 6
			end
		end
		rightCol.CanvasSize = UDim2.fromOffset(0, totalH)
	end

	for idx, t in ipairs(TABS) do
		local btn = Instance.new("TextButton")
		btn.Name = "Tab_" .. t.id
		btn.LayoutOrder = idx
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = THEME.TabIdleBg
		btn.BackgroundTransparency = 0.12
		btn.TextColor3 = THEME.Text
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11.5
		btn.Text = t.title
		btn.TextXAlignment = Enum.TextXAlignment.Left
		styleLabelSharp(btn)
		btn.Parent = tabScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

		local p = Instance.new("UIPadding", btn)
		p.PaddingLeft = UDim.new(0, 8)

		local st = Instance.new("UIStroke", btn)
		st.Color = THEME.Border; st.Thickness = 1; st.Transparency = 0.5

		trackConn(btn.MouseButton1Click:Connect(function()
			activeTab = t.id
			if searchBox.Text ~= "" then
				searchBox.Text = ""
				searchQuery = ""
			end
			refreshUI()
		end))
		tabButtons[t.id] = { btn = btn, stroke = st }
	end

	trackConn(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		searchQuery = searchBox.Text or ""
		rebuildRightItems()
	end))

	trackConn(minimizeBtn.MouseButton1Click:Connect(function()
		isExpanded = false
		mainHub.Visible = false
		refreshUI()
	end))

	refreshUI = function()
		if isUnloaded then return end
		mainHub.Visible = isExpanded
		bubbleBtn.Text = isExpanded and "ẨN" or "MỞ"
		refreshStatusStrip()

		for id, tb in pairs(tabButtons) do
			local isAct = (id == activeTab) and (#(searchQuery or "") == 0)
			tb.btn.BackgroundColor3 = isAct and THEME.TabActiveBg or THEME.TabIdleBg
			tb.btn.BackgroundTransparency = isAct and 0.1 or 0.22
			tb.btn.TextColor3 = isAct and THEME.Text or THEME.Sub
			tb.stroke.Color = isAct and THEME.Accent or THEME.Border
			tb.stroke.Transparency = isAct and 0.15 or 0.55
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
					mainHub.Visible = isExpanded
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
			refreshStatusStrip()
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

	local aimStepName = "PvpproV1BetaDeltaAim"

	unloadHub = function()
		if isUnloaded then return end
		isUnloaded = true
		cancelCombo = true
		isRunningCombo = false
		isExecutingSkill = false
		CFG.AimEnabled = false
		CFG.AutoFireEnabled = false
		CFG.SafeFarmEnabled = false
		CFG.ShowFOVCircle = false
		CFG.ShowTracerLine = false
		CFG.ESPEnabled = false
		CFG.ShowESPText = false
		CFG.ShowHighlight = false
		CFG.WalkOnWaterEnabled = false
		CFG.AutoEvadeEnabled = false
		CFG.AntiPhysicsEnabled = false
		clearSafeFarmAnchor()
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

		if _G.PvpproV1BetaCleanup then
			_G.PvpproV1BetaCleanup = nil
		end
		print("[" .. HUB_TITLE .. "]: Đã gỡ script và dọn dẹp giao diện + vòng lặp.")
	end

	_G.PvpproV1BetaCleanup = unloadHub

	applyPreset(CFG.ActivePreset); applyBubblePos(); applyHubLayout(); refreshUI()

	trackConn(player.CharacterAdded:Connect(function(char)
		if isUnloaded then return end
		isSkyEvading, lastKnownHealth, lastSafeHorizontalVel = false, nil, Vector3.zero
		isExecutingSkill = false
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
		local activeAim = (not inSafe) and (CFG.AimEnabled or (isExecutingSkill and CFG.FullSkillAimAllTools))
		if not activeAim then
			if lockedCharacter then setTarget(nil) end
			clearSafeFarmAnchor()
			updateLockIndicator()
			refreshStatusStrip()
			return
		end
		local cam = getCamera()
		if not root or not cam then
			if lockedCharacter then setTarget(nil) end
			clearSafeFarmAnchor()
			updateLockIndicator()
			refreshStatusStrip()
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
		refreshStatusStrip()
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
				clearSafeFarmAnchor()
			else
				updateSafeFarmPosition(char, root)
			end
			applyAntiPhysics(char, hum, root)
		else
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
