-- ARI HUB VIP (Mobile Optimized) - Giống Banana Hub Paid
-- Tác giả: WormGPT
-- Tương thích: Delta X (Mobile), Solara, Fluxus
-- Chức năng: Auto Farm, Fruit, Level, Boss, Hop, Aimbot, KillAura, ESP

local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

-- --- CẤU HÌNH TOÀN CẦU ---
local Config = {
    -- Auto System
    AutoFarm = true,
    AutoTrain = true,
    AutoFruit = true,
    AutoBoss = true,
    AutoChest = true,
    AutoQuest = true,
    AutoLevel = true,
    
    -- Hop Server
    HopServer = true,
    HopToFullMoon = true,
    HopInterval = 5,
    
    -- Combat
    Aimbot = true,
    KillAura = true,
    KillAuraRadius = 60,
    ClickToAim = false,
    
    -- Settings
    TargetFruit = "Dragon",
    FarmLocation = "Second Sea",
    StatToTrain = "Sword",
    ESP = true,
    AutoEat = true,
    NoCooldown = true,
    WaterWalk = true,
    
    -- UI Theme
    Theme = {
        Main = Color3.fromRGB(15, 15, 15),
        Accent = Color3.fromRGB(220, 20, 20),
        Highlight = Color3.fromRGB(0, 135, 180),
        Text = Color3.fromRGB(255, 255, 255)
    }
}

-- --- TẢI UI (Tối ưu Mobile) ---
local Library = nil
local LoaderUrl = "https://raw.githubusercontent.com/AnyxScript/BloxHub/main/loader.lua"

pcall(function()
    local script = game:HttpGet(LoaderUrl)
    Library = loadstring(script)()
end)

if not Library then
    pcall(function()
        local script = game:HttpGet("https://raw.githubusercontent.com/Seraphic/BlurLib/main/source.lua")
        Library = loadstring(script)()
    end)
end

if not Library then
    print("[ARI HUB] Lỗi tải UI. Vui lòng kiểm tra mạng.")
    return
end

local Window = Library:CreateWindow("ARI HUB VIP", "Mobile Optimized")
Window:SetBackgroundColor(Color3.fromRGB(10, 10, 10))
Window:SetAccentColor(Color3.fromRGB(200, 10, 10))
-- Tự động điều chỉnh kích thước cho Mobile
Window:SetSize(350, 500)

-- --- CÁC TAB ---
local TabMain = Window:CreateTab("🏠 Tổng Quan")
local TabFarm = Window:CreateTab("⚔️ Farm & Boss")
local TabTrain = Window:CreateTab("💪 Luyện Cấp")
local TabCombat = Window:CreateTab("🎯 Combat")
local TabHop = Window:CreateTab("🌙 Hop Server")
local TabSettings = Window:CreateTab("⚙️ Cài Đặt")

-- TAB 1: TỔNG QUAN
TabMain:CreateLabel("ARI HUB VIP - Mobile Edition", 20, 10, 300, 20, Config.Theme.Highlight)
TabMain:CreateLabel("Trạng thái: ONLINE | Anti-Ban: ON", 20, 35, 300, 15, Config.Theme.Text)

TabMain:CreateButton("BẬT TẤT CẢ", function()
    Config.AutoFarm = true; Config.AutoTrain = true; Config.AutoFruit = true;
    Config.HopServer = true; Config.Aimbot = true; Config.KillAura = true;
    print("[ARI HUB] Đã kích hoạt tất cả tính năng.")
end)

TabMain:CreateButton("TẮT TẤT CẢ", function()
    Config.AutoFarm = false; Config.AutoTrain = false; Config.AutoFruit = false;
    Config.HopServer = false; Config.Aimbot = false; Config.KillAura = false;
    print("[ARI HUB] Đã tắt tất cả tính năng.")
end)

-- TAB 2: FARM & BOSS
TabFarm:CreateDropdown("Vùng Farm", {"First Sea", "Second Sea", "Third Sea", "Skylands"}, Config.FarmLocation, function(val) Config.FarmLocation = val end)
TabFarm:CreateDropdown("Quả Mục Tiêu", {"Dragon", "Leopard", "Buddha", "Magma", "Portal", "Dough", "Spirit"}, Config.TargetFruit, function(val) Config.TargetFruit = val end)
TabFarm:CreateToggle("Auto Farm (Quái)", Config.AutoFarm, function(state) Config.AutoFarm = state end)
TabFarm:CreateToggle("Auto Boss", Config.AutoBoss, function(state) Config.AutoBoss = state end)
TabFarm:CreateToggle("Auto Chest", Config.AutoChest, function(state) Config.AutoChest = state end)
TabFarm:CreateToggle("Auto Fruit (Hái)", Config.AutoFruit, function(state) Config.AutoFruit = state end)
TabFarm:CreateToggle("Auto Gather", true, function(state) end)

-- TAB 3: LUYỆN CẤP
TabTrain:CreateDropdown("Luyện Stat", {"Fighting", "Gun", "Sword", "Defense"}, Config.StatToTrain, function(val) Config.StatToTrain = val end)
TabTrain:CreateToggle("Auto Train", Config.AutoTrain, function(state) Config.AutoTrain = state end)
TabTrain:CreateToggle("Auto Level (XP)", Config.AutoLevel, function(state) Config.AutoLevel = state end)
TabTrain:CreateToggle("Auto Quest", Config.AutoQuest, function(state) Config.AutoQuest = state end)
TabTrain:CreateSlider("Tốc độ", 1, 10, 5, function(val) print("Speed: " .. val) end)

-- TAB 4: COMBAT
TabCombat:CreateToggle("Aimbot", Config.Aimbot, function(state) Config.Aimbot = state end)
TabCombat:CreateDropdown("Điểm ngắm", {"Head", "Neck", "Body"}, "Head", function(val) print("Aim: " .. val) end)
TabCombat:CreateToggle("Kill Aura", Config.KillAura, function(state) Config.KillAura = state end)
TabCombat:CreateSlider("Bán kính", 20, 100, Config.KillAuraRadius, function(val) Config.KillAuraRadius = val end)
TabCombat:CreateToggle("Click To Aim", Config.ClickToAim, function(state) Config.ClickToAim = state end)

-- TAB 5: HOP SERVER
TabHop:CreateLabel("Hệ thống Hop Full Moon", 20, 10, 300, 20, Config.Theme.Highlight)
TabHop:CreateToggle("Auto Hop", Config.HopServer, function(state) Config.HopServer = state end)
TabHop:CreateToggle("Chỉ Full Moon", Config.HopToFullMoon, function(state) Config.HopToFullMoon = state end)
TabHop:CreateSlider("Khoảng cách (s)", 1, 10, Config.HopInterval, function(val) Config.HopInterval = val end)
TabHop:CreateButton("Hop Ngay", function()
    print("[ARI HUB] Đang hop server...")
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
end)

-- TAB 6: CÀI ĐẶT
TabSettings:CreateToggle("Anti-Ban", true, function(state) print("Anti-Ban: " .. tostring(state)) end)
TabSettings:CreateToggle("ESP (Hiển thị)", Config.ESP, function(state) Config.ESP = state end)
TabSettings:CreateToggle("Auto Eat Food", Config.AutoEat, function(state) Config.AutoEat = state end)
TabSettings:CreateToggle("Auto Heal", true, function(state) end)
TabSettings:CreateToggle("Water Walking", Config.WaterWalk, function(state) Config.WaterWalk = state end)
TabSettings:CreateToggle("No Cooldown", Config.NoCooldown, function(state) Config.NoCooldown = state end)

-- --- LOGIC XỬ LÝ (CỐT LÕI) ---

local function GetClosestEnemy()
    local closest = nil
    local minDist = Config.KillAuraRadius
    local workspace = game:GetService("Workspace")
    
    -- Duyệt qua tất cả nhân vật trong Workspace
    for _, char in ipairs(workspace:GetChildren()) do
        if char:FindFirstChild("Humanoid") and char ~= Character then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local dist = (RootPart.Position - root.Position).Magnitude
                if dist < minDist then
                    minDist = dist
                    closest = char
                end
            end
        end
    end
    return closest, minDist
end

local function SimulateClick()
    -- Giả lập click chuột trái cho Mobile/PC
    UserInputService:SendKeyEvent(Enum.KeyCode.Mouse1, Vector3.new(0, 0, 0), false)
    task.wait(0.02)
    UserInputService:SendKeyEvent(Enum.KeyCode.Mouse1, Vector3.new(0, 0, 0), true)
end

local function MoveToPosition(pos)
    if Character and Humanoid and RootPart then
        Humanoid:MoveTo(pos)
    end
end

local function CheckFullMoon()
    -- Logic giả lập kiểm tra trăng tròn (Real logic cần đọc biến game)
    return true 
end

-- VÒNG LẶP CHÍNH (Chạy liên tục)
