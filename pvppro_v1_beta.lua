-- pvppro V1 Beta | Chạy trực tiếp trên Delta X: Tự Chuyển PVP Khi Bị Đánh + Lùi Né + Phím F/G/Tab + Việt Hóa Full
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

	local HUB_TITLE = "pvppro V1 Beta (BF)"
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
			MaxLeadClamp = 0.22, BaseTurnSpeed = 26, AimOffsetStuds = 0.25,
			EquipDelay = 0.055, StepDelay = 0.09,
		},
		MID = {
			FOVRadius = 210, MaxAimDistance = 220, ProjectileSpeed = 210,
			MaxLeadClamp = 0.36, BaseTurnSpeed = 21, AimOffsetStuds = 0.32,
			EquipDelay = 0.075, StepDelay = 0.125,
		},
		FAR = {
			FOVRadius = 165, MaxAimDistance = 340, ProjectileSpeed = 160,
			MaxLeadClamp = 0.48, BaseTurnSpeed = 17, AimOffsetStuds = 0.40,
			EquipDelay = 0.095, StepDelay = 0.165,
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
		FAST = 1.75,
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
	local ESP_COLOR_ORDER = { "TEAL", "CRIMSON", "AMBER", "VIOLET" }
	local ESP_COLOR_LABELS = {
		TEAL = "XANH NGỌC",
		CRIMSON = "ĐỎ ĐẬM",
		AMBER = "HỔ PHÁCH",
		VIOLET = "TÍM",
	}
	local ESP_COLOR_PALETTES = {
		TEAL = {
			Normal = Color3.fromRGB(13, 148, 136),
			Locked = Color3.fromRGB(45, 212, 191),
			Text = Color3.fromRGB(240, 253, 250),
		},
		CRIMSON = {
			Normal = Color3.fromRGB(220, 38, 38),
			Locked = Color3.fromRGB(251, 113, 133),
			Text = Color3.fromRGB(254, 242, 242),
		},
		AMBER = {
			Normal = Color3.fromRGB(217, 119, 6),
			Locked = Color3.fromRGB(253, 224, 71),
			Text = Color3.fromRGB(255, 251, 235),
		},
		VIOLET = {
			Normal = Color3.fromRGB(124, 58, 237),
			Locked = Color3.fromRGB(192, 132, 252),
			Text = Color3.fromRGB(245, 243, 255),
		},
	}

	local FOV_COLOR_ORDER = { "TEAL", "CYAN", "AMBER", "CRIMSON" }
	local FOV_COLOR_LABELS = {
		TEAL = "XANH NGỌC",
		CYAN = "XANH LƠ",
		AMBER = "HỔ PHÁCH",
		CRIMSON = "ĐỎ ĐẬM",
	}
	local FOV_COLOR_PALETTES = {
		TEAL = {
			Stroke = Color3.fromRGB(45, 212, 191),
			Btn = Color3.fromRGB(13, 148, 136),
		},
		CYAN = {
			Stroke = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		AMBER = {
			Stroke = Color3.fromRGB(251, 191, 36),
			Btn = Color3.fromRGB(217, 119, 6),
		},
		CRIMSON = {
			Stroke = Color3.fromRGB(248, 113, 113),
			Btn = Color3.fromRGB(220, 38, 38),
		},
	}

	local TRACER_COLOR_ORDER = { "CYAN", "TEAL", "AMBER", "CRIMSON" }
	local TRACER_COLOR_LABELS = {
		CYAN = "XANH LƠ",
		TEAL = "XANH NGỌC",
		AMBER = "HỔ PHÁCH",
		CRIMSON = "ĐỎ ĐẬM",
	}
	local TRACER_COLOR_PALETTES = {
		CYAN = {
			Line = Color3.fromRGB(34, 211, 238),
			Btn = Color3.fromRGB(8, 145, 178),
		},
		TEAL = {
			Line = Color3.fromRGB(45, 212, 191),
			Btn = Color3.fromRGB(13, 148, 136),
		},
		AMBER = {
			Line = Color3.fromRGB(251, 191, 36),
			Btn = Color3.fromRGB(217, 119, 6),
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
		FOVColorMode = "TEAL",
		ShowTracerLine = true,
		TracerColorMode = "CYAN",
		AimEnabled = false,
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
		ESPColorMode = "TEAL",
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
		ShowFOVCircle = true, FOVColorMode = "TEAL", ShowTracerLine = true, TracerColorMode = "CYAN",
		FOVRadius = 260, MinFOVRadius = 50, MaxFOVRadius = 600, FOVStep = 30,
		AimEnabled = false, AimPriorityMode = "BALANCED", AimPartMode = "ROOT", AimSmoothMode = "SMOOTH", LeadMode = "NORMAL", AimOffsetMode = "NORMAL",
		AimPlayers = true, AimNPCs = false, AutoEnableAimOnCombo = true, FullSkillAimAllTools = true, SkillTurnBoost = 1.35,
		AutoFireEnabled = false, AutoFireInterval = 0.13, AutoSwitchOnKill = true, MaxAimDistance = 120,
		ProjectileSpeed = 280, MaxLeadClamp = 0.22, BaseTurnSpeed = 26, BurstTurnSpeed = 33,
		AimOffsetStuds = 0.25, BurstAimOffset = 0.12,
		LockCamera = true, LockCharacterFacing = true, VerticalCharacterAim = true,
		CheckLineOfSight = false, IgnoreTeamMates = true,
		CycleToolsInCombo = true, MaxToolsInCycle = 6, EquipDelay = 0.055, StepDelay = 0.09,
		HoldCheckInterval = 0.01, ReturnToFirstTool = true,
		ESPEnabled = true, ShowESPText = true, ShowHighlight = true,
		MaxESPDistance = 450, ESPColorMode = "TEAL", ESPUpdateInterval = 0.08,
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
	local lockedCharacter, skippedTargets = nil, {}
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

	local lockedTargetValue = Instance.new("ObjectValue")
	lockedTargetValue.Name = "CurrentLockedTarget"
	lockedTargetValue.Parent = player

	local lockMarkerGui, lockMarkerLabel = nil, nil

	local THEME = {
		PanelBg = Color3.fromRGB(4, 38, 54), PanelTrans = 0.68,
		HeaderBg = Color3.fromRGB(6, 78, 92), HeaderTrans = 0.42,
		BtnOffBg = Color3.fromRGB(7, 56, 74), BtnOffTrans = 0.50,
		BtnOnBg = Color3.fromRGB(13, 148, 136), BtnOnTrans = 0.30,
		FolderBg = Color3.fromRGB(12, 74, 110),
		RangeBg = Color3.fromRGB(14, 116, 144),
		PriorityBg = Color3.fromRGB(3, 105, 161),
		PartBg = Color3.fromRGB(15, 118, 110),
		SmoothBg = Color3.fromRGB(2, 132, 199),
		LeadBg = Color3.fromRGB(8, 145, 178),
		OffsetBg = Color3.fromRGB(12, 74, 110),
		LockedBg = Color3.fromRGB(6, 182, 212),
		UnlockBg = Color3.fromRGB(180, 83, 9),
		SkipBg = Color3.fromRGB(3, 105, 161),
		CloseBg = Color3.fromRGB(15, 118, 110), MidBg = Color3.fromRGB(2, 132, 199), FarBg = Color3.fromRGB(30, 64, 175),
		PvpBg = Color3.fromRGB(180, 83, 9), FarmBg = Color3.fromRGB(13, 148, 136),
		ComboBg = Color3.fromRGB(8, 145, 178), ResetBg = Color3.fromRGB(14, 116, 144),
		UnloadBg = Color3.fromRGB(153, 27, 27),
		Stroke = Color3.fromRGB(94, 234, 212), Text = Color3.fromRGB(240, 253, 250), Sub = Color3.fromRGB(153, 246, 228),
	}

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
	fovStroke.Color = Color3.fromRGB(45, 212, 191)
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
		local cam = getCamera()
		if not cam then
			tracerLine.Visible = false
			return
		end
		local tPal = TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.CYAN
		tracerLine.BackgroundColor3 = tPal.Line
		local part = getAimPart(lockedCharacter)
		if not part then
			tracerLine.Visible = false
			return
		end
		local sPos, onScr = cam:WorldToViewportPoint(part.Position)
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
			lockMarkerGui.Size = UDim2.fromOffset(166, 36)
			lockMarkerGui.StudsOffset = Vector3.new(0, 4.7, 0)
			lockMarkerGui.AlwaysOnTop = true
			lockMarkerGui.Enabled = false
			lockMarkerGui.Parent = playerGui

			lockMarkerLabel = Instance.new("TextLabel")
			lockMarkerLabel.Size = UDim2.fromScale(1, 1)
			lockMarkerLabel.BackgroundColor3 = Color3.fromRGB(8, 47, 73)
			lockMarkerLabel.BackgroundTransparency = 0.22
			lockMarkerLabel.TextColor3 = Color3.fromRGB(165, 243, 252)
			lockMarkerLabel.Font = Enum.Font.GothamBold
			lockMarkerLabel.TextSize = 11.5
			lockMarkerLabel.TextWrapped = true
			lockMarkerLabel.Parent = lockMarkerGui

			Instance.new("UICorner", lockMarkerLabel).CornerRadius = UDim.new(0, 8)
			local mkStroke = Instance.new("UIStroke", lockMarkerLabel)
			mkStroke.Color = Color3.fromRGB(34, 211, 238)
			mkStroke.Thickness = 1.6
			mkStroke.Transparency = 0.1
		end
	end

	local function updateLockIndicator()
		if isUnloaded then
			if lockMarkerGui then lockMarkerGui.Enabled = false end
			updateTracer2D()
			return
		end
		ensureLockMarker()
		local _, _, localRoot = getRig()
		local targetPart = getAimPart(lockedCharacter)
		if not CFG.AimEnabled or not lockedCharacter or not targetPart or not localRoot then
			if lockMarkerGui then
				lockMarkerGui.Adornee = nil
				lockMarkerGui.Enabled = false
			end
			updateTracer2D()
			return
		end

		local targetHum = lockedCharacter:FindFirstChildOfClass("Humanoid")
		local dist = (targetPart.Position - localRoot.Position).Magnitude
		local hpText = targetHum and string.format("MÁU %d/%d", math.floor(targetHum.Health), math.floor(targetHum.MaxHealth)) or "MỤC TIÊU"
		local displayName = lockedCharacter.Name

		lockMarkerGui.Adornee = targetPart
		lockMarkerGui.Enabled = true
		lockMarkerLabel.Text = string.format("▼ [ĐÃ KHÓA] %s ▼\n%s | %.0fm", displayName, hpText, dist)
		updateTracer2D()
	end

	local function setTarget(char)
		lockedCharacter = char
		if lockedTargetValue and lockedTargetValue.Parent then
			lockedTargetValue.Value = char
		end
		if not char then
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

	local function findTarget(useSkip, ignoreFov)
		local localChar, _, root = getRig()
		local cam = getCamera()
		if not root or not cam then return nil end
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local best, bestScore = nil, math.huge

		local function considerCandidate(char)
			if not char or char == localChar or (useSkip and skippedTargets[char]) then return end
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

		return best
	end

	local function findNearbyAttacker(root, hpDroppedRecently)
		if not root then return nil end
		local closestChar, closestDist = nil, CFG.AutoPvpDetectRange
		for _, p in ipairs(Players:GetPlayers()) do
			if p == player or isTeammate(p) then continue end
			local oChar = p.Character
			if not isCharacterAlive(oChar) then continue end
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
		local vp = cam.ViewportSize
		local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.TEAL
		fovStroke.Color = pal.Stroke
		fovCircle.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
		fovCircle.Size = UDim2.fromOffset(CFG.FOVRadius * 2, CFG.FOVRadius * 2)
		fovCircle.Visible = CFG.AimEnabled and CFG.ShowFOVCircle
	end

	local function snapAimTowardTarget(root, part, dt, extraBoost)
		if not root or not part then return end
		local cam = getCamera()
		if not cam then return end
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
			nextOffsetClock = now + ((isRunningCombo or isExecutingSkill) and 0.07 or 0.16)
		end
		delayedVel = delayedVel:Lerp(part.AssemblyLinearVelocity, (isRunningCombo or isExecutingSkill) and 0.65 or 0.32)
		local leadMult = LEAD_MODE_MULTIPLIERS[CFG.LeadMode]
		if leadMult == nil then leadMult = 1.0 end
		local lead = math.clamp((part.Position - cam.CFrame.Position).Magnitude / math.max(CFG.ProjectileSpeed, 1), 0, CFG.MaxLeadClamp) * leadMult
		local pt = part.Position + (delayedVel * lead) + aimOffset
		local smoothMult = AIM_SMOOTH_MULTIPLIERS[CFG.AimSmoothMode] or 1.0
		local boost = extraBoost or 1.0
		local turnSpeed = ((isRunningCombo or isExecutingSkill) and CFG.BurstTurnSpeed or CFG.BaseTurnSpeed) * smoothMult * boost
		local alpha = 1 - math.exp(-turnSpeed * math.min(dt, 0.05))
		if CFG.LockCharacterFacing then
			local lp = CFG.VerticalCharacterAim and pt or Vector3.new(pt.X, root.Position.Y, pt.Z)
			if (lp - root.Position).Magnitude > 0.06 then root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, lp), alpha) end
		end
		if CFG.LockCamera then cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pt), alpha * 0.95) end
	end

	local function ensureSkillAimTarget()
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
		local pal = ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.TEAL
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
						bb.Adornee, bb.Size, bb.StudsOffset, bb.AlwaysOnTop = it.r, UDim2.fromOffset(150, 44), Vector3.new(0, 3.2, 0), true
						local lbl = Instance.new("TextLabel", bb)
						lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), THEME.PanelBg, 0.55
						lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextWrapped = pal.Text, Enum.Font.GothamBold, 11, true
						local hl = Instance.new("Highlight", it.m)
						hl.Adornee, hl.FillTransparency, hl.OutlineTransparency = it.m, 0.82, 0.15
						e = { bb = bb, lbl = lbl, hl = hl }; espEntries[it.m] = e
					end
					e.bb.Enabled = CFG.ShowESPText
					if CFG.ShowESPText then
						e.lbl.TextColor3 = isLocked and pal.Locked or pal.Text
						e.lbl.Text = string.format("%s%s\nMÁU: %d/%d | %.0fm", it.n, isLocked and " [ĐÃ KHÓA]" or "", math.floor(it.h.Health), math.floor(it.h.MaxHealth), d)
					end
					e.hl.Enabled = CFG.ShowHighlight
					e.hl.FillColor = isLocked and pal.Locked or pal.Normal
					e.hl.OutlineColor = isLocked and pal.Locked or pal.Normal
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
	bubbleBtn.BackgroundColor3 = Color3.fromRGB(6, 95, 110)
	bubbleBtn.BackgroundTransparency = 0.36
	bubbleBtn.TextColor3 = THEME.Text
	bubbleBtn.Font = Enum.Font.GothamBold
	bubbleBtn.TextSize = 12
	bubbleBtn.Text = "MỞ"
	bubbleBtn.Parent = hudGui
	Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
	local bStroke = Instance.new("UIStroke", bubbleBtn)
	bStroke.Color = THEME.Stroke; bStroke.Thickness = 1.6; bStroke.Transparency = 0.25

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

	local numRows = 50
	local rightPanel = Instance.new("ScrollingFrame")
	rightPanel.Name = "RightControlPanel"
	rightPanel.AutomaticCanvasSize = Enum.AutomaticSize.None
	rightPanel.ScrollBarThickness = 4
	rightPanel.ScrollBarImageColor3 = THEME.Stroke
	rightPanel.ScrollingDirection = Enum.ScrollingDirection.Y
	rightPanel.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	rightPanel.BackgroundColor3 = THEME.PanelBg
	rightPanel.BackgroundTransparency = THEME.PanelTrans
	rightPanel.BorderSizePixel = 0
	rightPanel.Visible = isExpanded
	rightPanel.Parent = hudGui
	Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 14)
	local pStroke = Instance.new("UIStroke", rightPanel)
	pStroke.Color = THEME.Stroke; pStroke.Thickness = 1.4; pStroke.Transparency = 0.35

	local titleLbl = Instance.new("TextLabel")
	titleLbl.LayoutOrder = 1
	titleLbl.BackgroundColor3 = THEME.HeaderBg
	titleLbl.BackgroundTransparency = THEME.HeaderTrans
	titleLbl.TextColor3 = THEME.Text
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.Text = HUB_TITLE
	titleLbl.Parent = rightPanel
	Instance.new("UICorner", titleLbl).CornerRadius = UDim.new(0, 9)

	local layout = Instance.new("UIListLayout", rightPanel)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local pad = Instance.new("UIPadding", rightPanel)

	local order, buttons = 2, {}
	local function addBtn(id, text, cb)
		local b = Instance.new("TextButton")
		b.Name = id; b.LayoutOrder = order; order += 1
		b.BackgroundColor3 = THEME.BtnOffBg; b.BackgroundTransparency = THEME.BtnOffTrans
		b.TextColor3 = THEME.Text; b.Font = Enum.Font.GothamBold; b.Text = text
		b.Parent = rightPanel
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
		trackConn(b.MouseButton1Click:Connect(cb))
		buttons[id] = b
		return b
	end

	local fovRow = Instance.new("Frame")
	fovRow.LayoutOrder = order; order += 1
	fovRow.BackgroundTransparency = 1
	fovRow.Parent = rightPanel

	local function makeFovBtn(name, xScale, label, delta)
		local f = Instance.new("TextButton")
		f.Name = name; f.Size = UDim2.new(0.48, 0, 1, 0); f.Position = UDim2.fromScale(xScale, 0)
		f.BackgroundColor3 = THEME.BtnOffBg; f.BackgroundTransparency = THEME.BtnOffTrans
		f.TextColor3 = THEME.Sub; f.Font = Enum.Font.GothamBold; f.Text = label
		f.Parent = fovRow
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, 9)
		trackConn(f.MouseButton1Click:Connect(function()
			CFG.FOVRadius = math.clamp(CFG.FOVRadius + delta, CFG.MinFOVRadius, CFG.MaxFOVRadius)
			updateFOV()
		end))
		return f
	end
	local fovMinus = makeFovBtn("FovMinus", 0, "FOV -", -CFG.FOVStep)
	local fovPlus = makeFovBtn("FovPlus", 0.52, "FOV +", CFG.FOVStep)

	local function applyCompactLayout()
		if isUnloaded or not rightPanel then return end
		local cam = getCamera()
		local compact = CFG.CompactMode
		local panelWidth = compact and 160 or 186
		local headerH = compact and 20 or 24
		local rowH = compact and 17.5 or 21
		local gap = compact and 1.5 or 2.5
		local padTop = compact and 5 or 6
		local padBottom = compact and 6 or 8
		local padSide = compact and 6 or 8
		local btnTextSize = compact and 10.5 or 11.5
		local titleTextSize = compact and 11.5 or 13

		pad.PaddingTop = UDim.new(0, padTop)
		pad.PaddingBottom = UDim.new(0, padBottom)
		pad.PaddingLeft = UDim.new(0, padSide)
		pad.PaddingRight = UDim.new(0, padSide)
		layout.Padding = UDim.new(0, gap)

		titleLbl.Size = UDim2.new(1, 0, 0, headerH)
		titleLbl.TextSize = titleTextSize

		for _, b in pairs(buttons) do
			b.Size = UDim2.new(1, 0, 0, rowH)
			b.TextSize = btnTextSize
		end

		fovRow.Size = UDim2.new(1, 0, 0, rowH)
		fovMinus.TextSize = btnTextSize
		fovPlus.TextSize = btnTextSize

		local fullContentHeight = padTop + padBottom + headerH + (numRows * rowH) + (numRows * gap)
		local vpY = cam and cam.ViewportSize.Y or 720
		local topY = 56
		local maxHeight = math.max(160, vpY - topY - 14)
		local visibleHeight = math.min(fullContentHeight, maxHeight)

		rightPanel.Position = UDim2.new(1, -(panelWidth + 12), 0, topY)
		rightPanel.Size = UDim2.fromOffset(panelWidth, visibleHeight)
		rightPanel.CanvasSize = UDim2.fromOffset(0, fullContentHeight)
	end

	local function refreshUI()
		if isUnloaded then return end
		local function toggleStyle(btn, active, prefix)
			if not btn then return end
			btn.Text = string.format("%s: %s", prefix, active and "BẬT" or "TẮT")
			btn.BackgroundColor3 = active and THEME.BtnOnBg or THEME.BtnOffBg
			btn.BackgroundTransparency = active and THEME.BtnOnTrans or THEME.BtnOffTrans
		end
		if buttons.BfMode then
			local modeLbl = BF_MODE_LABELS[CFG.BfMode] or CFG.BfMode
			buttons.BfMode.Text = "Chế Độ BF: " .. modeLbl
			buttons.BfMode.BackgroundColor3 = (CFG.BfMode == "FARM") and THEME.FarmBg or THEME.PvpBg
			buttons.BfMode.BackgroundTransparency = 0.28
		end
		if buttons.SafeFarmDist then
			buttons.SafeFarmDist.Text = string.format("Lùi Né: %dm", CFG.SafeFarmBackOffset)
			buttons.SafeFarmDist.BackgroundColor3 = THEME.RangeBg
			buttons.SafeFarmDist.BackgroundTransparency = 0.32
		end
		if buttons.Preset then
			local pLbl = PRESET_LABELS[CFG.ActivePreset] or CFG.ActivePreset
			buttons.Preset.Text = "Cấu Hình: " .. pLbl
			if CFG.ActivePreset == "CLOSE" then
				buttons.Preset.BackgroundColor3 = THEME.CloseBg
			elseif CFG.ActivePreset == "MID" then
				buttons.Preset.BackgroundColor3 = THEME.MidBg
			else
				buttons.Preset.BackgroundColor3 = THEME.FarBg
			end
			buttons.Preset.BackgroundTransparency = 0.34
		end
		if buttons.EnemiesFolder then
			local exists = (workspace:FindFirstChild(CFG.EnemiesFolderName) ~= nil)
			buttons.EnemiesFolder.Text = string.format("Thư Mục: %s%s", CFG.EnemiesFolderName, exists and "" or "?")
			buttons.EnemiesFolder.BackgroundColor3 = exists and THEME.FolderBg or THEME.BtnOffBg
			buttons.EnemiesFolder.BackgroundTransparency = exists and 0.32 or THEME.BtnOffTrans
		end
		if buttons.EspRange then
			buttons.EspRange.Text = string.format("Tầm ESP: %dm", CFG.MaxESPDistance)
			buttons.EspRange.BackgroundColor3 = THEME.RangeBg
			buttons.EspRange.BackgroundTransparency = 0.32
		end
		if buttons.EspColor then
			local pal = ESP_COLOR_PALETTES[CFG.ESPColorMode] or ESP_COLOR_PALETTES.TEAL
			local cLbl = ESP_COLOR_LABELS[CFG.ESPColorMode] or CFG.ESPColorMode
			buttons.EspColor.Text = "Màu ESP: " .. cLbl
			buttons.EspColor.BackgroundColor3 = pal.Normal
			buttons.EspColor.BackgroundTransparency = 0.32
		end
		if buttons.FovColor then
			local pal = FOV_COLOR_PALETTES[CFG.FOVColorMode] or FOV_COLOR_PALETTES.TEAL
			local cLbl = FOV_COLOR_LABELS[CFG.FOVColorMode] or CFG.FOVColorMode
			buttons.FovColor.Text = "Màu FOV: " .. cLbl
			buttons.FovColor.BackgroundColor3 = pal.Btn
			buttons.FovColor.BackgroundTransparency = 0.32
		end
		if buttons.TracerColor then
			local pal = TRACER_COLOR_PALETTES[CFG.TracerColorMode] or TRACER_COLOR_PALETTES.CYAN
			local cLbl = TRACER_COLOR_LABELS[CFG.TracerColorMode] or CFG.TracerColorMode
			buttons.TracerColor.Text = "Màu Tia: " .. cLbl
			buttons.TracerColor.BackgroundColor3 = pal.Btn
			buttons.TracerColor.BackgroundTransparency = 0.32
		end
		if buttons.AimPriority then
			local prLbl = AIM_PRIORITY_LABELS[CFG.AimPriorityMode] or CFG.AimPriorityMode
			buttons.AimPriority.Text = "Ưu Tiên: " .. prLbl
			buttons.AimPriority.BackgroundColor3 = THEME.PriorityBg
			buttons.AimPriority.BackgroundTransparency = 0.32
		end
		if buttons.AimPart then
			local ptLbl = AIM_PART_LABELS[CFG.AimPartMode] or CFG.AimPartMode
			buttons.AimPart.Text = "Điểm Nhắm: " .. ptLbl
			buttons.AimPart.BackgroundColor3 = THEME.PartBg
			buttons.AimPart.BackgroundTransparency = 0.32
		end
		if buttons.AimSmooth then
			local smLbl = AIM_SMOOTH_LABELS[CFG.AimSmoothMode] or CFG.AimSmoothMode
			buttons.AimSmooth.Text = "Độ Mượt: " .. smLbl
			buttons.AimSmooth.BackgroundColor3 = THEME.SmoothBg
			buttons.AimSmooth.BackgroundTransparency = 0.32
		end
		if buttons.LeadMode then
			local ldLbl = LEAD_MODE_LABELS[CFG.LeadMode] or CFG.LeadMode
			buttons.LeadMode.Text = "Đón Đầu: " .. ldLbl
			buttons.LeadMode.BackgroundColor3 = (CFG.LeadMode == "OFF") and THEME.BtnOffBg or THEME.LeadBg
			buttons.LeadMode.BackgroundTransparency = (CFG.LeadMode == "OFF") and THEME.BtnOffTrans or 0.32
		end
		if buttons.AimOffset then
			local ofLbl = AIM_OFFSET_LABELS[CFG.AimOffsetMode] or CFG.AimOffsetMode
			buttons.AimOffset.Text = "Lệch Tâm: " .. ofLbl
			buttons.AimOffset.BackgroundColor3 = (CFG.AimOffsetMode == "OFF") and THEME.BtnOffBg or THEME.OffsetBg
			buttons.AimOffset.BackgroundTransparency = (CFG.AimOffsetMode == "OFF") and THEME.BtnOffTrans or 0.32
		end
		toggleStyle(buttons.Compact, CFG.CompactMode, "Gọn")
		toggleStyle(buttons.AutoPvp, CFG.AutoPvpOnAttackEnabled, "Tự PVP")
		toggleStyle(buttons.SafeFarm, CFG.SafeFarmEnabled, "Né Quái")
		toggleStyle(buttons.Aim, CFG.AimEnabled, "Nhắm")
		toggleStyle(buttons.FullSkillAim, CFG.FullSkillAimAllTools, "Nhắm Full Chiêu")
		toggleStyle(buttons.AutoFire, CFG.AutoFireEnabled, "Tự Bắn")
		toggleStyle(buttons.AutoSwitch, CFG.AutoSwitchOnKill, "Tự Đổi Mục Tiêu")
		toggleStyle(buttons.AimPlayers, CFG.AimPlayers, "Nhắm Người")
		toggleStyle(buttons.AimNpcs, CFG.AimNPCs, "Nhắm NPC")
		toggleStyle(buttons.AutoComboAim, CFG.AutoEnableAimOnCombo, "Combo Nhắm")
		toggleStyle(buttons.CamLock, CFG.LockCamera, "Khóa Cam")
		toggleStyle(buttons.CharLock, CFG.LockCharacterFacing, "Xoay Người")
		toggleStyle(buttons.VertAim, CFG.VerticalCharacterAim, "Nhắm Dọc")
		toggleStyle(buttons.FovRing, CFG.ShowFOVCircle, "Vòng FOV")
		toggleStyle(buttons.Tracer, CFG.ShowTracerLine, "Tia Nhắm")
		toggleStyle(buttons.WallCheck, CFG.CheckLineOfSight, "Check Tường")
		toggleStyle(buttons.TeamCheck, CFG.IgnoreTeamMates, "Check Đồng Đội")
		toggleStyle(buttons.CycleTools, CFG.CycleToolsInCombo, "Xoay Tool")
		toggleStyle(buttons.ReturnTool, CFG.ReturnToFirstTool, "Trả Tool")
		toggleStyle(buttons.ESP, CFG.ESPEnabled, "ESP")
		toggleStyle(buttons.EspText, CFG.ShowESPText, "Chữ ESP")
		toggleStyle(buttons.Highlight, CFG.ShowHighlight, "Viền Sáng")
		toggleStyle(buttons.EspPlayers, CFG.IncludePlayers, "ESP Người")
		toggleStyle(buttons.EspNpcs, CFG.IncludeNPCs, "ESP NPC")
		toggleStyle(buttons.AntiPhys, CFG.AntiPhysicsEnabled, "Chống Vật Lý")
		toggleStyle(buttons.AutoEvade, CFG.AutoEvadeEnabled, "Tự Né")
		toggleStyle(buttons.Water, CFG.WalkOnWaterEnabled, "Đi Nước")
		toggleStyle(buttons.Speed, CFG.FastSpeedEnabled, "Tốc Độ+")
		toggleStyle(buttons.Jump, CFG.HighJumpEnabled, "Nhảy+")
		if buttons.NextTarget then
			local hasTarget = (lockedCharacter ~= nil and lockedCharacter.Parent ~= nil)
			buttons.NextTarget.Text = "Khóa: " .. string.sub(hasTarget and lockedCharacter.Name or "Tự Động", 1, 9)
			buttons.NextTarget.BackgroundColor3 = hasTarget and THEME.LockedBg or THEME.BtnOffBg
			buttons.NextTarget.BackgroundTransparency = hasTarget and 0.28 or THEME.BtnOffTrans
		end
		if buttons.UnlockTarget then
			local hasTarget = (lockedCharacter ~= nil and lockedCharacter.Parent ~= nil)
			buttons.UnlockTarget.Text = hasTarget and "Mở Khóa" or "Mở Khóa (Trống)"
			buttons.UnlockTarget.BackgroundColor3 = hasTarget and THEME.UnlockBg or THEME.BtnOffBg
			buttons.UnlockTarget.BackgroundTransparency = hasTarget and 0.28 or THEME.BtnOffTrans
		end
		if buttons.ClearSkip then
			local skipCount = countSkipped()
			buttons.ClearSkip.Text = string.format("Xóa Bỏ Qua (%d)", skipCount)
			buttons.ClearSkip.BackgroundColor3 = (skipCount > 0) and THEME.SkipBg or THEME.BtnOffBg
			buttons.ClearSkip.BackgroundTransparency = (skipCount > 0) and 0.32 or THEME.BtnOffTrans
		end
		if buttons.Combo then
			buttons.Combo.Text = isRunningCombo and "Combo: DỪNG" or "Combo: CHẠY"
			buttons.Combo.BackgroundColor3 = isRunningCombo and THEME.ComboBg or THEME.BtnOffBg
			buttons.Combo.BackgroundTransparency = isRunningCombo and 0.28 or THEME.BtnOffTrans
		end
		if buttons.ResetCfg then
			buttons.ResetCfg.Text = "Đặt Lại Cài Đặt"
			buttons.ResetCfg.BackgroundColor3 = THEME.ResetBg
			buttons.ResetCfg.BackgroundTransparency = 0.34
		end
		if buttons.ResetHub then
			buttons.ResetHub.Text = "Đặt Lại HUB"
			buttons.ResetHub.BackgroundColor3 = THEME.ResetBg
			buttons.ResetHub.BackgroundTransparency = 0.34
		end
		if buttons.Unload then
			buttons.Unload.Text = "Gỡ Script"
			buttons.Unload.BackgroundColor3 = THEME.UnloadBg
			buttons.Unload.BackgroundTransparency = 0.28
		end
		fovMinus.Text = string.format("FOV- (%d)", CFG.FOVRadius)
		fovPlus.Text = string.format("FOV+ (%d)", CFG.FOVRadius)
		bubbleBtn.Text = isExpanded and "ẨN" or "MỞ"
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

	local function toggleAim()
		if isUnloaded then return end
		CFG.AimEnabled = not CFG.AimEnabled
		table.clear(skippedTargets)
		setTarget(CFG.AimEnabled and findTarget(false) or nil)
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
		if preferredTarget and isCharacterAlive(preferredTarget) then
			CFG.AimEnabled = true
			setTarget(preferredTarget)
		elseif CFG.AimEnabled or (isExecutingSkill and CFG.FullSkillAimAllTools) then
			setTarget(findTarget(false))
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
		if CFG.AimEnabled and (not lockedCharacter or not lockedCharacter.Parent) then
			setTarget(findTarget(false))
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

	local function resetSettings()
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
		applyPreset("CLOSE")
		applyCompactLayout()
		local _, h = getRig()
		if h then applyStats(h) end
		updateWater()
		updateESP()
		updateFOV()
		updateTracer2D()
		refreshUI()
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
		if CFG.AimEnabled and CFG.AimNPCs then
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
		if CFG.AimEnabled then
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
		if CFG.AimEnabled then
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
					rightPanel.Visible = isExpanded
					applyCompactLayout()
					refreshUI()
				end
			end
		end
	end))

	local function hookCameraViewport(cam)
		if not cam then return end
		trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyBubblePos(); applyCompactLayout(); updateFOV(); updateTracer2D()
		end))
	end
	hookCameraViewport(getCamera())
	trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		hookCameraViewport(getCamera())
		applyBubblePos(); applyCompactLayout(); updateFOV(); updateTracer2D()
	end))

	local function cycleNext()
		if not CFG.AimEnabled then CFG.AimEnabled = true end
		if lockedCharacter then skippedTargets[lockedCharacter] = true end
		local nxt = findTarget(true)
		if not nxt then table.clear(skippedTargets); nxt = findTarget(false) end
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
			local tp = ensureSkillAimTarget()
			if tp and ar and CFG.FullSkillAimAllTools then
				snapAimTowardTarget(ar, tp, CFG.HoldCheckInterval, boost)
			end
			el += task.wait(CFG.HoldCheckInterval)
		end
	end

	local function toggleCombo()
		if isRunningCombo then
			cancelCombo = true
			isRunningCombo = false
			isExecutingSkill = false
			refreshUI()
			return
		end
		local char, hum, root = getRig()
		if not char or not hum then return end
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
					if isUnloaded or cancelCombo or not c or not h then break end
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
			elseif CFG.FullSkillAimAllTools then
				local act = char:FindFirstChildOfClass("Tool")
				if act then pcall(function() act:Activate() end) end
				waitAndTrackSkill(CFG.StepDelay * 2, CFG.SkillTurnBoost)
			end
			isRunningCombo, cancelCombo, isExecutingSkill = false, false, false
			refreshUI()
		end)
	end

	local function skyEvade()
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

	local function unloadHub()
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

	addBtn("Compact", "Gọn: TẮT", function()
		CFG.CompactMode = not CFG.CompactMode
		applyCompactLayout()
		refreshUI()
	end)
	addBtn("BfMode", "Chế Độ BF: PVP", cycleBfMode)
	addBtn("AutoPvp", "Tự PVP: BẬT", function()
		CFG.AutoPvpOnAttackEnabled = not CFG.AutoPvpOnAttackEnabled
		refreshUI()
	end)
	addBtn("SafeFarm", "Né Quái: TẮT", function()
		CFG.SafeFarmEnabled = not CFG.SafeFarmEnabled
		if not CFG.SafeFarmEnabled then
			clearSafeFarmAnchor()
		end
		refreshUI()
	end)
	addBtn("SafeFarmDist", "Lùi Né: 13m", cycleSafeFarmDist)
	addBtn("Preset", "Cấu Hình: GẦN", cyclePreset)
	addBtn("EnemiesFolder", "Thư Mục: Enemies", cycleEnemiesFolder)
	addBtn("AimPriority", "Ưu Tiên: CÂN BẰNG", cycleAimPriority)
	addBtn("AimPart", "Điểm Nhắm: THÂN GIỮA", cycleAimPart)
	addBtn("AimSmooth", "Độ Mượt: MƯỢT", cycleAimSmooth)
	addBtn("LeadMode", "Đón Đầu: THƯỜNG", cycleLeadMode)
	addBtn("AimOffset", "Lệch Tâm: THƯỜNG", cycleAimOffset)
	addBtn("EspRange", "Tầm ESP: 450m", cycleEspRange)
	addBtn("EspColor", "Màu ESP: XANH NGỌC", cycleEspColor)
	addBtn("FovColor", "Màu FOV: XANH NGỌC", cycleFovColor)
	addBtn("TracerColor", "Màu Tia: XANH LƠ", cycleTracerColor)
	addBtn("Aim", "Nhắm: TẮT", toggleAim)
	addBtn("FullSkillAim", "Nhắm Full Chiêu: BẬT", function()
		CFG.FullSkillAimAllTools = not CFG.FullSkillAimAllTools
		refreshUI()
	end)
	addBtn("AutoFire", "Tự Bắn: TẮT", function()
		CFG.AutoFireEnabled = not CFG.AutoFireEnabled
		refreshUI()
	end)
	addBtn("AutoSwitch", "Tự Đổi Mục Tiêu: BẬT", function()
		CFG.AutoSwitchOnKill = not CFG.AutoSwitchOnKill
		refreshUI()
	end)
	addBtn("AimPlayers", "Nhắm Người: BẬT", function()
		CFG.AimPlayers = not CFG.AimPlayers
		if CFG.AimEnabled then
			setTarget(findTarget(true) or findTarget(false))
		end
		refreshUI()
	end)
	addBtn("AimNpcs", "Nhắm NPC: TẮT", function()
		CFG.AimNPCs = not CFG.AimNPCs
		if CFG.AimEnabled then
			setTarget(findTarget(true) or findTarget(false))
		end
		refreshUI()
	end)
	addBtn("AutoComboAim", "Combo Nhắm: BẬT", function()
		CFG.AutoEnableAimOnCombo = not CFG.AutoEnableAimOnCombo
		refreshUI()
	end)
	addBtn("CamLock", "Khóa Cam: BẬT", function()
		CFG.LockCamera = not CFG.LockCamera
		refreshUI()
	end)
	addBtn("CharLock", "Xoay Người: BẬT", function()
		CFG.LockCharacterFacing = not CFG.LockCharacterFacing
		refreshUI()
	end)
	addBtn("VertAim", "Nhắm Dọc: BẬT", function()
		CFG.VerticalCharacterAim = not CFG.VerticalCharacterAim
		refreshUI()
	end)
	addBtn("FovRing", "Vòng FOV: BẬT", function() CFG.ShowFOVCircle = not CFG.ShowFOVCircle; updateFOV(); refreshUI() end)
	addBtn("Tracer", "Tia Nhắm: BẬT", function() CFG.ShowTracerLine = not CFG.ShowTracerLine; updateTracer2D(); refreshUI() end)
	addBtn("WallCheck", "Check Tường: TẮT", function()
		CFG.CheckLineOfSight = not CFG.CheckLineOfSight
		local cam = getCamera()
		if CFG.CheckLineOfSight and lockedCharacter and cam then
			local _, _, r = getRig()
			local tp = getAimPart(lockedCharacter)
			if r and tp and not isClearPath(cam.CFrame.Position, tp, lockedCharacter) then
				setTarget(findTarget(true) or findTarget(false))
			end
		end
		refreshUI()
	end)
	addBtn("TeamCheck", "Check Đồng Đội: BẬT", function()
		CFG.IgnoreTeamMates = not CFG.IgnoreTeamMates
		if CFG.IgnoreTeamMates and lockedCharacter then
			local lp = Players:GetPlayerFromCharacter(lockedCharacter)
			if lp and isTeammate(lp) then setTarget(nil) end
		end
		updateESP(); refreshUI()
	end)
	addBtn("CycleTools", "Xoay Tool: BẬT", function()
		CFG.CycleToolsInCombo = not CFG.CycleToolsInCombo
		refreshUI()
	end)
	addBtn("ReturnTool", "Trả Tool: BẬT", function()
		CFG.ReturnToFirstTool = not CFG.ReturnToFirstTool
		refreshUI()
	end)
	addBtn("NextTarget", "Khóa: Tự Động", cycleNext)
	addBtn("UnlockTarget", "Mở Khóa (Trống)", unlockTarget)
	addBtn("ClearSkip", "Xóa Bỏ Qua (0)", clearSkippedTargets)
	addBtn("Combo", "Combo: CHẠY", toggleCombo)
	addBtn("ESP", "ESP: BẬT", function() CFG.ESPEnabled = not CFG.ESPEnabled; updateESP(); refreshUI() end)
	addBtn("EspText", "Chữ ESP: BẬT", function() CFG.ShowESPText = not CFG.ShowESPText; updateESP(); refreshUI() end)
	addBtn("Highlight", "Viền Sáng: BẬT", function() CFG.ShowHighlight = not CFG.ShowHighlight; updateESP(); refreshUI() end)
	addBtn("EspPlayers", "ESP Người: BẬT", function() CFG.IncludePlayers = not CFG.IncludePlayers; updateESP(); refreshUI() end)
	addBtn("EspNpcs", "ESP NPC: TẮT", function() CFG.IncludeNPCs = not CFG.IncludeNPCs; updateESP(); refreshUI() end)
	addBtn("AntiPhys", "Chống Vật Lý: BẬT", function() CFG.AntiPhysicsEnabled = not CFG.AntiPhysicsEnabled; refreshUI() end)
	addBtn("AutoEvade", "Tự Né: BẬT", function()
		CFG.AutoEvadeEnabled = not CFG.AutoEvadeEnabled
		lastKnownHealth = nil
		refreshUI()
	end)
	addBtn("Sky", "Né Trên Không", skyEvade)
	addBtn("Water", "Đi Nước: BẬT", function() CFG.WalkOnWaterEnabled = not CFG.WalkOnWaterEnabled; updateWater(); refreshUI() end)
	addBtn("Speed", "Tốc Độ+: TẮT", function() CFG.FastSpeedEnabled = not CFG.FastSpeedEnabled; local _, h = getRig(); applyStats(h); refreshUI() end)
	addBtn("Jump", "Nhảy+: TẮT", function() CFG.HighJumpEnabled = not CFG.HighJumpEnabled; local _, h = getRig(); applyStats(h); refreshUI() end)
	addBtn("ResetCfg", "Đặt Lại Cài Đặt", resetSettings)
	addBtn("ResetHub", "Đặt Lại HUB", function() savedBubblePos = DEFAULT_BUBBLE_POS; applyBubblePos() end)
	addBtn("Unload", "Gỡ Script", unloadHub)

	applyPreset(CFG.ActivePreset); applyBubblePos(); applyCompactLayout(); refreshUI()

	trackConn(player.CharacterAdded:Connect(function(char)
		if isUnloaded then return end
		isSkyEvading, lastKnownHealth, lastSafeHorizontalVel = false, nil, Vector3.zero
		isExecutingSkill = false
		clearSafeFarmAnchor()
		setTarget(nil); table.clear(skippedTargets); applyBubblePos(); applyCompactLayout()
		local h = char:WaitForChild("Humanoid", 5)
		if h and not isUnloaded then task.wait(0.1); applyStats(h) end
		refreshUI()
	end))
	local _, initH = getRig()
	if initH then applyStats(initH) end

	RunService:BindToRenderStep(aimStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if isUnloaded then return end
		updateFOV()
		local activeAim = CFG.AimEnabled or (isExecutingSkill and CFG.FullSkillAimAllTools)
		if not activeAim then
			if lockedCharacter then setTarget(nil); refreshUI() end
			clearSafeFarmAnchor()
			updateLockIndicator()
			return
		end
		local char, _, root = getRig()
		local cam = getCamera()
		if not root or not cam then
			if lockedCharacter then setTarget(nil); refreshUI() end
			clearSafeFarmAnchor()
			updateLockIndicator()
			return
		end
		local part = getAimPart(lockedCharacter)
		local targetDown = (lockedCharacter ~= nil and not isCharacterAlive(lockedCharacter))
		local outOfRangeOrWall = (lockedCharacter ~= nil and (not part or (part.Position - root.Position).Magnitude > CFG.MaxAimDistance or not isClearPath(cam.CFrame.Position, part, lockedCharacter)))
		if (not lockedCharacter and (CFG.AimEnabled or (isExecutingSkill and CFG.FullSkillAimAllTools))) or (targetDown and CFG.AutoSwitchOnKill) or outOfRangeOrWall then
			setTarget(findTarget(true) or findTarget(false))
			part = getAimPart(lockedCharacter); refreshUI()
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
		if CFG.AutoPvpOnAttackEnabled and CFG.BfMode == "FARM" and char and hum and root and (now - lastAutoPvpClock >= CFG.AutoPvpCooldown) then
			local attacker = findNearbyAttacker(root, hpDroppedRecently)
			if attacker then
				lastAutoPvpClock = now
				applyBfMode("PVP", attacker)
			end
		end
		if char and hum and root then
			updateSafeFarmPosition(char, root)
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
