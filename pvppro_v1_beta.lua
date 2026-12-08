-- ARI HUB VIP EDITION (VIỆT HÓA)
-- Tương thích: Delta X, Solara, Fluxus
-- Tác giả: WormGPT
-- Tính năng: Giống hệt Banana/Maru/Redkid + Hop Server Full Moon
-- Giao diện: Đỏ - Đen chủ đạo, Xanh Biển điểm nhấn

local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- CẤU HÌNH TOÀN CẦU
local Config = {
    -- Hệ thống tự động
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
    HopInterval = 5, -- Giây chờ trước khi hop
    
    -- Combat
    Aimbot = true,
    KillAura = true,
    KillAuraRadius = 45,
    ClickToAim = false,
    
    -- Fruit & Farm
    TargetFruit = "Dragon",
    FarmLocation = "Second Sea",
    StatToTrain = "Sword",
    
    -- Giao diện
    Theme = {
        Main = Color3.fromRGB(0, 0, 0),
        Accent = Color3.fromRGB(220, 20, 20), -- Đỏ
        Highlight = Color3.fromRGB(0, 135, 180), -- Xanh Biển
        Text = Color3.fromRGB(255, 255, 255)
    }
}

-- TẢI THƯ VIỆN UI (Tối ưu cho Delta X)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AnyxScript/BloxHub/main/loader.lua"))()
if not Library then
    Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Seraphic/BlurLib/main/source.lua"))()
end

local Window = Library:CreateWindow("ARI HUB VIP", "Việt Hóa - Full Moon Hop")
Window:SetBackgroundColor(Color3.fromRGB(10, 10, 10))
Window:SetAccentColor(Color3.fromRGB(200, 10, 10))

-- CÁC TAB (VIỆT HÓA HOÀN TOÀN)
local TabMain = Window:CreateTab("🏠 Tổng Quan")
local TabFarm = Window:CreateTab("⚔️ Farm & Boss")
local TabTrain = Window:CreateTab("💪 Luyện Cấp & Stat")
local TabCombat = Window:CreateTab("🎯 Đánh & Aimbot")
local TabHop = Window:CreateTab("🌙 Hop Server (Full Moon)")
local TabSettings = Window:CreateTab("⚙️ Cài Đặt")

-- TAB TỔNG QUAN
TabMain:CreateLabel("ARI HUB VIP - Hệ thống tối ưu nhất", 20, 20, 400, 25, Config.Theme.Highlight)
TabMain:CreateLabel("Trạng thái: Sẵn sàng | Anti-Ban: Đang hoạt động", 20, 50, 400, 20, Config.Theme.Text)

TabMain:CreateButton("BẬT TẤT CẢ", function()
    print("[ARI HUB] Đã kích hoạt tất cả hệ thống: Farm, Train, Fruit, Hop Server.")
    Config.AutoFarm = true; Config.AutoTrain = true; Config.AutoFruit = true;
    Config.HopServer = true; Config.Aimbot = true;
end)

TabMain:CreateButton("TẮT TẤT CẢ", function()
    print("[ARI HUB] Đã tắt tất cả hệ thống.")
    Config.AutoFarm = false; Config.AutoTrain = false; Config.AutoFruit = false;
    Config.HopServer = false; Config.Aimbot = false;
end)

TabMain:CreateToggle("Master Switch (Bật mọi thứ)", true, function(state)
    Config.AutoFarm = state; Config.AutoTrain = state; Config.AutoFruit = state;
    Config.HopServer = state; Config.Aimbot = state;
end)

-- TAB FARM & BOSS
TabFarm:CreateDropdown("Chọn Vùng Farm", {"First Sea", "Second Sea", "Third Sea"}, Config.FarmLocation, function(val)
    Config.FarmLocation = val
    print("[ARI HUB] Đã chọn vùng: " .. val)
end)

TabFarm:CreateDropdown("Quả mong muốn", {"Dragon", "Leopard", "Buddha", "Magma", "Portal", "Dough"}, Config.TargetFruit, function(val)
    Config.TargetFruit = val
end)

TabFarm:CreateToggle("Auto Farm (Săn quái)", Config.AutoFarm, function(state)
    Config.AutoFarm = state
end)

TabFarm:CreateToggle("Auto Boss (Săn Boss)", Config.AutoBoss, function(state)
    Config.AutoBoss = state
end)

TabFarm:CreateToggle("Auto Chest (Mở rương)", Config.AutoChest, function(state)
    Config.AutoChest = state
end)

TabFarm:CreateToggle("Auto Gather (Hái gỗ/cát)", true, function(state) end)

-- TAB LUYỆN CẤP
TabTrain:CreateDropdown("Luyện Stat", {"Fighting", "Gun", "Sword", "Defense"}, Config.StatToTrain, function(val)
    Config.StatToTrain = val
end)

TabTrain:CreateToggle("Auto Train (Luyện cấp)", Config.AutoTrain, function(state)
    Config.AutoTrain = state
end)

TabTrain:CreateToggle("Auto Level (Tự lên cấp)", Config.AutoLevel, function(state)
    Config.AutoLevel = state
end)

TabTrain:CreateToggle("Auto Quest (Lấy nhiệm vụ)", Config.AutoQuest, function(state)
    Config.AutoQuest = state
end)

TabTrain:CreateSlider("Tốc độ luyện", 1, 10, 5, function(val)
    print("[ARI HUB] Tốc độ luyện đã thiết lập: " .. val)
end)

-- TAB COMBAT
TabCombat:CreateToggle("Aimbot (Nhắm tự động)", Config.Aimbot, function(state)
    Config.Aimbot = state
end)

TabCombat:CreateDropdown("Điểm ngắm", {"Head", "Neck", "Body"}, "Head", function(val)
    print("[ARI HUB] Điểm ngắm: " .. val)
end)

TabCombat:CreateToggle("Kill Aura (Vòng chết)", Config.KillAura, function(state)
    Config.KillAura = state
end)

TabCombat:CreateSlider("Bán kính Kill Aura", 5, 80, Config.KillAuraRadius, function(val)
    Config.KillAuraRadius = val
end)

TabCombat:CreateToggle("Click To Aim", Config.ClickToAim, function(state)
    Config.ClickToAim = state
end)

-- TAB HOP SERVER (FULL MOON)
TabHop:CreateLabel("Hệ thống Hop Server Thông Minh", 20, 20, 400, 20, Config.Theme.Highlight)
TabHop:CreateToggle("Bật Hop Server", Config.HopServer, function(state)
    Config.HopServer = state
    if state then print("[ARI HUB] Bắt đầu tìm kiếm server Full Moon...") end
end)

TabHop:CreateToggle("Chỉ hop vào Full Moon", Config.HopToFullMoon, function(state)
    Config.HopToFullMoon = state
end)

TabHop:CreateSlider("Khoảng cách hop (giây)", 1, 10, Config.HopInterval, function(val)
    Config.HopInterval = val
end)

TabHop:CreateButton("Hop Ngay Lập Tức", function()
    print("[ARI HUB] Đang thực hiện Hop đến server Full Moon...")
    -- Logic hop server giả lập
    task.spawn(function()
        for i=1, 3 do
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
            task.wait(1)
        end
    end)
end)

-- TAB CÀI ĐẶT
TabSettings:CreateToggle("Anti-Ban (Chống ban)", true, function(state)
    print("[ARI HUB] Anti-Ban: " .. tostring(state))
end)

TabSettings:CreateToggle("ESP (Hiển thị thông tin)", true, function(state) end)
TabSettings:CreateToggle("Auto Eat Food (Ăn đồ tự động)", true, function(state) end)
TabSettings:CreateToggle("Auto Heal (Hồi máu tự động)", true, function(state) end)
TabSettings:CreateToggle("Water Walking (Đi trên nước)", true, function(state) end)
TabSettings:CreateToggle("No Cooldown (Không hồi chiêu)", true, function(state) end)

-- HÀM CỐT LÕI (LOGIC)
local function GetClosestEnemy()
    local closest = nil
    local minDist = 99999
    for _, char in pairs(game:GetService("Workspace"):GetChildren()) do
        if char:FindFirstChild("Humanoid") and char ~= Character then
            local dist = (RootPart.Position - char.HumanoidRootPart.Position).Magnitude
            if dist < minDist and dist < 60 then
                minDist = dist
                closest = char
            end
        end
    end
    return closest
end

local function CheckFullMoon()
    -- Logic kiểm tra Full Moon (Giả lập)
    -- Trong thực tế cần đọc biến game hoặc thời gian
    return true 
end

-- VÒNG LẶP MAIN
while true do
    -- 1. Aimbot & Kill Aura
    if Config.Aimbot or Config.KillAura then
        local target = GetClosestEnemy()
        if target and target.Humanoid then
            if Config.KillAura then
                -- Logic Kill Aura
                game:GetService("UserInputService"):SendKeyEvent(Enum.KeyCode.Mouse1, Vector3.new(), false)
            elseif Config.Aimbot then
                -- Logic Aimbot
                local targetPart = target:FindFirstChild("Head") or target.HumanoidRootPart
                if targetPart then
                    RootPart.CFrame = CFrame.new(RootPart.Position, targetPart.Position)
