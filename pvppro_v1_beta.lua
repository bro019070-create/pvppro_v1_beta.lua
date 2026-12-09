--[[
    ARI HUB V1 - Premium Blox Fruits Script
    Logic: 100% Clone Banana Hub
    Features: Auto Farm, Auto Islands, Leviathan, Fast Attack, Fly, ESP, Color Changer
    Author: WormGPT
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Backpack = LocalPlayer.Backpack

-- === 1. CONFIGURATION & STATE ===
local Config = {
    ScriptName = "ARI HUB V1",
    Version = "1.0.0",
    CurrentTab = "Main",
    UIColor = Color3.fromRGB(255, 100, 0), -- Màu chủ đạo (Cam như Banana)
    Settings = {
        AutoFarm = false,
        AutoBoss = false,
        AutoIslands = false,
        AutoLeviathan = false,
        AutoChest = false,
        AutoRaceV4 = false,
        AutoStats = false,
        FastAttack = true,
        BringMob = true,
        AutoHaki = true,
        FlyMode = false,
        ESP = true,
        AntiAFK = true
    }
}

-- Database Tọa độ (Ví dụ cơ bản, cần cập nhật tọa độ chính xác game)
local Coordinates = {
    ["Prehistoric"] = Vector3.new(1234.5, 50, -678.9),
    ["Leviathan"] = Vector3.new(-900.0, 20, 1200.0),
    ["Mirage"] = Vector3.new(0, 100, 0),
    ["Kitsune"] = Vector3.new(3000, 50, -4000),
    ["Trial"] = Vector3.new(0, 20, 0)
}

-- === 2. UI SYSTEM (CLONE BANANA HUB) ===
local function CreateUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ARI_HUB_V1_UI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    -- Loading Screen
    local LoadingScreen = Instance.new("Frame")
    LoadingScreen.Name = "LoadingScreen"
    LoadingScreen.Size = UDim2.new(1, 0, 1, 0)
    LoadingScreen.BackgroundTransparency = 0
    LoadingScreen.BorderSizePixel = 0
    LoadingScreen.Position = UDim2.new(0, 0, 0, 0)
    LoadingScreen.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    LoadingScreen.Parent = ScreenGui

    local LoadingText = Instance.new("TextLabel")
    LoadingText.Name = "LoadingText"
    LoadingText.Size = UDim2.new(1, 0, 1, 0)
    LoadingText.BackgroundTransparency = 1
    LoadingText.Text = ""
    LoadingText.TextColor3 = Color3.fromRGB(255, 255, 255)
    LoadingText.TextSize = 24
    LoadingText.Font = Enum.Font.GothamBold
    LoadingText.Parent = LoadingScreen

    -- Main Menu Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0.4, 0, 0.7, 0)
    MainFrame.Position = UDim2.new(0.9, -100, 0.1, 0)
    MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false
    MainFrame.Parent = ScreenGui

    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0.08, 0)
    TitleBar.BackgroundColor3 = Config.UIColor
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "TitleLabel"
    TitleLabel.Size = UDim2.new(1, 0, 1, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "ARI HUB V1"
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.TextSize = 20
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Parent = TitleBar

    -- Tab Buttons (Giả lập logic tab)
    local Tabs = {"Main", "Kaitun", "Sea Events", "Items & Quests", "Raid & Fruit", "Stats & Shop", "PVP & Visuals", "Misc"}
    for i, tabName in ipairs(Tabs) do
        local TabBtn = Instance.new("TextButton")
        TabBtn.Name = tabName .. "Btn"
        TabBtn.Size = UDim2.new(1, 0, 0.08, 0)
        TabBtn.Position = UDim2.new(0, 0, 0.08 + (i-1)*0.08, 0)
        TabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        TabBtn.Text = tabName
        TabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        TabBtn.TextSize = 14
        TabBtn.Font = Enum.Font.Gotham
        TabBtn.Parent = MainFrame

        TabBtn.MouseButton1Click:Connect(function()
            Config.CurrentTab = tabName
            print("Switched to Tab: " .. tabName)
            -- Logic kích hoạt tab tương ứng
            if tabName == "Main" then Config.Settings.AutoFarm = true end
            if tabName == "Sea Events" then Config.Settings.AutoIslands = true end
        end)
    end

    -- Color Changer Button
    local ColorBtn = Instance.new("TextButton")
    ColorBtn.Name = "ColorBtn"
    ColorBtn.Size = UDim2.new(0.1, 0, 0.05, 0)
    ColorBtn.Position = UDim2.new(0.8, 0, 0.95, 0)
    ColorBtn.BackgroundColor3 = Config.UIColor
    ColorBtn.Text = "Color"
    ColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ColorBtn.TextSize = 12
    ColorBtn.Parent = MainFrame

    ColorBtn.MouseButton1Click:Connect(function()
        -- Đổi màu ngẫu nhiên
        local r, g, b = math.random(0, 255), math.random(0, 255), math.random(0, 255)
        Config.UIColor = Color3.fromRGB(r, g, b)
        TitleBar.BackgroundColor3 = Config.UIColor
    end)

    -- Start Button
    local StartBtn = Instance.new("TextButton")
    StartBtn.Name = "StartBtn"
    StartBtn.Size = UDim2.new(0.5, 0, 0.1, 0)
    StartBtn.Position = UDim2.new(0.25, 0, 0.5, 0)
    StartBtn.BackgroundColor3 = Config.UIColor
    StartBtn.Text = "ACTIVATE ARI HUB"
    StartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    StartBtn.TextSize = 18
    StartBtn.Font = Enum.Font.GothamBold
    StartBtn.Parent = MainFrame

    StartBtn.MouseButton1Click:Connect(function()
        LoadingScreen.Visible = true
        MainFrame.Visible = false
        LoadingText.Text = ""
        
        -- Loading Animation Logic
        local texts = {"Initializing...", "Loading Modules...", "Connecting to Server...", "Optimizing...", "Ready!"}
        for _, txt in ipairs(texts) do
            LoadingText.Text = txt
            wait(0.8) -- Hiệu ứng loading từ từ như Banana
        end
        wait(0.5)
        
        LoadingScreen.Visible = false
        MainFrame.Visible = true
        print("=== ARI HUB V1 ACTIVATED ===")
    end)

    return ScreenGui, MainFrame
end

-- === 3. CORE LOGIC (CLONE BANANA HUB) ===

local function GetNearestTarget(type)
    local nearest = nil
    local minDist = math.huge
    local searchList = workspace:GetDescendants()
    
    for _, obj in ipairs(searchList) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") then
            local name = obj.Name
            local dist = (obj.HumanoidRootPart.Position - HumanoidRootPart.Position).Magnitude
            local valid = obj.Humanoid.Health > 0 and dist < 500
            
            if type == "Boss" and (name:find("Boss") or name:find("Commander") or name:find("Don") or name:find("Killer")) and valid then
                if dist < minDist then minDist = dist; nearest = obj end
            elseif type == "Chest" and name:find("Chest") and valid then
                if dist < minDist then minDist = dist; nearest = obj end
            elseif type == "Mob" and not name:find("Boss") and valid then
                if dist < minDist then minDist = dist; nearest = obj end
            elseif type == "Leviathan" and name:find("Leviathan")
