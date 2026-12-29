-- =====================================================================
-- SUPERIOR AUTO FARM SCRIPT (YUIHUB / MARU STYLE) - [ULTIMATE V20 FULL]
-- Giao diện thu gọn Mobile (600x380). Giữ nguyên 100% cấu trúc gốc.
-- Tuyệt đối không cắt xén. Hiệu năng mượt mà tối đa.
-- [V17]: Tab Players (Quét, Tele, Bay theo, Dí theo, ESP Tên + Mét).
-- [V18]: UI Icon/Tween/Toast, Farm Quanh Đảo + Khóa Tâm, Cache Anti-Lag,
--        Tab FPS Boost (Xóa hiệu ứng, texture, ẩn map, màn hình đen AFK).
-- [V19]: Fix Auto Skill tuần tự, Auto Biến Hình chống spam, Safe Mode.
-- [V20 UPDATE]:
--   + Fix Auto Store All gọi thẳng RemoteFunctions.Inventory ("StoreAll").
--   + Hệ thống Lưu & Auto Load Config (JSON) tự nạp khi đổi Server.
--   + Danh sách Boss & Quái Đã Lưu riêng biệt (JSON - đổi SV không mất,
--     chỉ mất khi bấm Xóa; tự lấy tọa độ lưu để chờ hồi sinh).
--   + Auto Né Hitbox (sau mỗi X giây đánh tự né ra xa Y giây rồi đánh tiếp).
--   + Sắp xếp giao diện gọn gàng: Gộp 5 Slot vũ khí vào khung đóng/mở.
-- =====================================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Đợi LocalPlayer load xong để tránh đơ
while not Players.LocalPlayer do
    task.wait()
end

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- [ HỆ THỐNG QUẢN LÝ KẾT NỐI (CHỐNG MEMORY LEAK) ]
local RuntimeConnections = {}
local ScriptRunning = true

local function SafeConnect(signal, callback)
    local conn = signal:Connect(callback)
    table.insert(RuntimeConnections, conn)
    return conn
end

local function DisconnectAll()
    ScriptRunning = false
    for _, conn in ipairs(RuntimeConnections) do
        if conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(RuntimeConnections)
end

-- [ CẤU HÌNH FILE LƯU JSON (V20) ]
local CONFIG_FILE = "YuiHuB_V20_Config.json"
local ENTITIES_FILE = "YuiHuB_V20_SavedEntities.json"
local hasFileAPI = (writefile ~= nil and readfile ~= nil and isfile ~= nil)

-- [ CẤU HÌNH BIẾN TOÀN CỤC ]
local Config = {
    AutoSaveConfig = true,

    AutoFarm = false,
    AutoFarmNearby = false,
    NearbyRange = 350,
    LockIslandOrigin = true,
    IslandOriginPos = nil,

    -- HỆ THỐNG SAFE MODE HỒI MÁU (V19)
    SafeMode = false,
    SafeLowHP = 30,
    SafeHighHP = 80,
    SafeHeight = 250,

    -- HỆ THỐNG AUTO NÉ HITBOX QUÁI/BOSS (V20)
    AutoDodge = false,
    DodgeInterval = 5,
    DodgeDuration = 1.0,
    DodgeDistance = 45,

    -- HỆ THỐNG AUTO BIẾN HÌNH CHỐNG SPAM (V19)
    AutoTransform = false,
    TransformKey = "V",

    -- HỆ THỐNG AUTO STORE ALL (V20 REMOTE)
    AutoStoreAll = false,
    AutoStoreDelay = 5,

    AutoBoss = false,
    FarmAllBosses = false,
    AutoEgg = false,
    EggESP = false,
    SelectedEggRarity = "Tất cả",
    FruitESP = false,
    AutoAttack = false,
    FastAttack = false,
    AutoFishing = false,

    AutoSkillZ = false,
    AutoSkillX = false,
    AutoSkillC = false,
    AutoSkillV = false,
    AutoSkillB = false,
    AutoSkillN = false,
    AutoSkillE = false,
    AutoSkillF = false,
    AutoSkillT = false,
    AutoSkillJ = false,

    MovementMode = "Teleport",
    FarmPosition = "Trên đầu",
    Distance = 5,
    TweenDuration = 0.5,
    BossWaitTime = 0.5,

    -- HỆ THỐNG AUTO SWAP VŨ KHÍ 5 SLOT
    AutoSwapWeapons = false,
    WeaponSlot1 = "None",
    Delay1 = 5,
    WeaponSlot2 = "None",
    Delay2 = 5,
    WeaponSlot3 = "None",
    Delay3 = 5,
    WeaponSlot4 = "None",
    Delay4 = 5,
    WeaponSlot5 = "None",
    Delay5 = 5,

    -- HỆ THỐNG TRANG BỊ NHIỀU VŨ KHÍ CÙNG LÚC (V16)
    EquipMultipleWeapons = false,
    MultiSelectedWeapons = {},

    -- HỆ THỐNG QUÉT, TELE, BAY THEO, DÍ THEO & ESP NGƯỜI CHƠI (V17)
    SelectedPlayer = nil,
    TeleChasePlayer = false,
    FlyFollowPlayer = false,
    FollowFlySpeed = 80,
    PlayerESP = false,

    -- HỆ THỐNG TỐI ƯU & FPS BOOST (V18)
    AntiLagFarm = true,
    BoostFPS_Effects = false,
    BoostFPS_Textures = false,
    BoostFPS_HideDecor = false,
    BoostFPS_NoShadow = false,
    BoostFPS_AutoClean = false,
    BoostFPS_BlackScreen = false,

    -- DANH SÁCH CHỌN & BỘ NHỚ QUÉT
    SelectedMobs = {},
    SelectedBosses = {},
    MobListCache = {},
    BossDataCache = {},
    MobDataCache = {},

    -- DANH SÁCH LƯU CỐ ĐỊNH QUA SERVER (V20)
    SavedBosses = {}, -- { [name] = { x = 0, y = 0, z = 0 } }
    SavedMobs = {},   -- { [name] = { x = 0, y = 0, z = 0 } }

    MenuOpen = true,
    CurrentBossIndex = 1,
    LastBossCheck = tick(),

    WalkSpeedEnabled = false,
    WalkSpeed = 50,
    JumpPowerEnabled = false,
    JumpPower = 100,
    InfJump = false,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    WalkOnWater = false,

    SavedPos1 = nil,
    SavedPos2 = nil,
    SavedPos3 = nil
}

-- Danh sách các key Config được lưu vào file JSON
local SaveableConfigKeys = {
    "AutoSaveConfig",
    "AutoFarm", "AutoFarmNearby", "NearbyRange", "LockIslandOrigin",
    "SafeMode", "SafeLowHP", "SafeHighHP", "SafeHeight",
    "AutoDodge", "DodgeInterval", "DodgeDuration", "DodgeDistance",
    "AutoTransform", "TransformKey",
    "AutoStoreAll", "AutoStoreDelay",
    "AutoBoss", "FarmAllBosses", "AutoEgg", "EggESP", "SelectedEggRarity",
    "FruitESP", "AutoAttack", "FastAttack", "AutoFishing",
    "AutoSkillZ", "AutoSkillX", "AutoSkillC", "AutoSkillV", "AutoSkillB",
    "AutoSkillN", "AutoSkillE", "AutoSkillF", "AutoSkillT", "AutoSkillJ",
    "MovementMode", "FarmPosition", "Distance", "TweenDuration", "BossWaitTime",
    "AutoSwapWeapons",
    "WeaponSlot1", "Delay1", "WeaponSlot2", "Delay2", "WeaponSlot3", "Delay3",
    "WeaponSlot4", "Delay4", "WeaponSlot5", "Delay5",
    "EquipMultipleWeapons", "MultiSelectedWeapons",
    "FollowFlySpeed", "PlayerESP",
    "AntiLagFarm", "BoostFPS_Effects", "BoostFPS_Textures", "BoostFPS_HideDecor",
    "BoostFPS_NoShadow", "BoostFPS_AutoClean",
    "SelectedMobs", "SelectedBosses",
    "WalkSpeedEnabled", "WalkSpeed", "JumpPowerEnabled", "JumpPower",
    "InfJump", "FlySpeed", "Noclip", "WalkOnWater"
}

-- [ TRẠNG THÁI VẬN HÀNH & BỘ NHỚ ĐỆM CHỐNG LAG (V18/V19/V20) ]
local State = {
    isTweening = false,
    currentTween = nil,
    activelyFarming = false,
    activelyChasing = false,
    isHealing = false,
    safeAnchorPos = nil,
    currentTargetName = "Đang nghỉ",

    -- Trạng thái Auto Né Hitbox (V20)
    isDodging = false,
    lastDodgeTime = tick(),
    dodgeEndTime = 0,
    dodgeAnchorPos = nil,

    flyBv = nil,
    flyBg = nil,
    followBv = nil,
    followBg = nil,
    EspFolder = nil,
    waterPlatform = nil,
    BlackScreenFrame = nil,

    -- Cache chống lag khi quét Workspace
    CachedEnemies = {},
    CachedEggs = {},
    CachedCharParts = {},
    LastCharRef = nil,
    LastEquipCheck = 0,
    LastEspUpdate = 0,
    LastFishScan = 0,
    CachedIsCast = false
}

-- Bảng lưu hàm đồng bộ UI khi Auto Load Config
local UIRefreshers = {}

-- =====================================================================
-- [ HỆ THỐNG LƯU & NẠP FILE JSON (CONFIG + SAVED BOSSES/MOBS) ]
-- =====================================================================
local function SaveEntitiesToFile()
    if not hasFileAPI then
        return false
    end
    local payload = {
        SavedBosses = Config.SavedBosses,
        SavedMobs = Config.SavedMobs
    }
    local ok = pcall(function()
        writefile(ENTITIES_FILE, HttpService:JSONEncode(payload))
    end)
    return ok
end

local function LoadEntitiesFromFile()
    if not hasFileAPI or not isfile(ENTITIES_FILE) then
        return 0, 0
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(ENTITIES_FILE))
    end)
    if ok and type(data) == "table" then
        if type(data.SavedBosses) == "table" then
            Config.SavedBosses = data.SavedBosses
        end
        if type(data.SavedMobs) == "table" then
            Config.SavedMobs = data.SavedMobs
        end
    end

    local bCount, mCount = 0, 0
    for name, coord in pairs(Config.SavedBosses) do
        bCount = bCount + 1
        if type(coord) == "table" and coord.x and coord.y and coord.z then
            Config.BossDataCache[name] = Vector3.new(coord.x, coord.y, coord.z)
        end
    end
    for name, coord in pairs(Config.SavedMobs) do
        mCount = mCount + 1
        if type(coord) == "table" and coord.x and coord.y and coord.z then
            Config.MobDataCache[name] = Vector3.new(coord.x, coord.y, coord.z)
            Config.MobListCache[name] = true
        end
    end
    return bCount, mCount
end

local function SaveConfigToFile()
    if not hasFileAPI then
        return false
    end
    local dataToSave = {}
    for _, key in ipairs(SaveableConfigKeys) do
        dataToSave[key] = Config[key]
    end

    -- Chuyển đổi CFrame Tọa Độ 1, 2, 3 sang bảng số để lưu JSON
    for i = 1, 3 do
        local cf = Config["SavedPos" .. i]
        if typeof(cf) == "CFrame" then
            dataToSave["SavedPos" .. i] = {x = cf.Position.X, y = cf.Position.Y, z = cf.Position.Z}
        else
            dataToSave["SavedPos" .. i] = nil
        end
    end

    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(dataToSave))
    end)
    return ok
end

local function LoadConfigFromFile()
    if not hasFileAPI or not isfile(CONFIG_FILE) then
        return false
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if not ok or type(data) ~= "table" then
        return false
    end

    for _, key in ipairs(SaveableConfigKeys) do
        if data[key] ~= nil then
            Config[key] = data[key]
        end
    end

    for i = 1, 3 do
        local posTbl = data["SavedPos" .. i]
        if type(posTbl) == "table" and posTbl.x and posTbl.y and posTbl.z then
            Config["SavedPos" .. i] = CFrame.new(posTbl.x, posTbl.y, posTbl.z)
        end
    end

    return true
end

local function AutoSaveTrigger()
    if Config.AutoSaveConfig and hasFileAPI then
        task.defer(SaveConfigToFile)
    end
end

-- Auto Load ngay trước khi dựng UI để mọi công tắc/slider hiển thị đúng cấu hình cũ
local configLoadedOnStart = LoadConfigFromFile()
local loadedBossCount, loadedMobCount = LoadEntitiesFromFile()

-- =====================================================================
-- [ UI LIBRARY: YUIHUB MOBILE OPTIMIZED V20 (MARU STYLE + ICONS/ANIM) ]
-- =====================================================================
local UI_NAME = "YuiHuB_Mobile_FullSource_V20"
local targetParent = nil

pcall(function()
    if get_hidden_gui or gethui then
        local hiddenUI = get_hidden_gui or gethui
        targetParent = hiddenUI()
    elseif game:GetService("CoreGui") then
        targetParent = game:GetService("CoreGui")
    end
end)

if not targetParent then
    targetParent = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
end

-- Dọn UI cũ (kể cả bản V17, V18, V19)
for _, oldName in ipairs({
    "YuiHuB_Mobile_FullSource_V17",
    "YuiHuB_Mobile_FullSource_V18",
    "YuiHuB_Mobile_FullSource_V19",
    UI_NAME,
    "YuiHuB_ESP_Folder"
}) do
    if targetParent:FindFirstChild(oldName) then
        targetParent:FindFirstChild(oldName):Destroy()
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = targetParent

-- Màn hình đen AFK (nằm dưới Menu chính để vẫn bấm Menu được)
local BlackScreen = Instance.new("Frame")
BlackScreen.Name = "AFKBlackScreen"
BlackScreen.Size = UDim2.new(1, 0, 1, 0)
BlackScreen.BackgroundColor3 = Color3.fromRGB(6, 7, 10)
BlackScreen.BorderSizePixel = 0
BlackScreen.Visible = false
BlackScreen.ZIndex = 1
BlackScreen.Parent = ScreenGui
State.BlackScreenFrame = BlackScreen

local BlackScreenTitle = Instance.new("TextLabel")
BlackScreenTitle.Size = UDim2.new(1, 0, 0, 40)
BlackScreenTitle.Position = UDim2.new(0, 0, 0.45, 0)
BlackScreenTitle.BackgroundTransparency = 1
BlackScreenTitle.Text = "⚡ YUIHUB V20 - CHẾ ĐỘ AFK TIẾT KIỆM GPU"
BlackScreenTitle.TextColor3 = Color3.fromRGB(95, 165, 255)
BlackScreenTitle.Font = Enum.Font.GothamBold
BlackScreenTitle.TextSize = 18
BlackScreenTitle.ZIndex = 2
BlackScreenTitle.Parent = BlackScreen

local BlackScreenSub = Instance.new("TextLabel")
BlackScreenSub.Size = UDim2.new(1, 0, 0, 26)
BlackScreenSub.Position = UDim2.new(0, 0, 0.45, 38)
BlackScreenSub.BackgroundTransparency = 1
BlackScreenSub.Text = "Tắt 'Màn Hình Đen AFK' trong Tab FPS Boost để khôi phục hiển thị 3D"
BlackScreenSub.TextColor3 = Color3.fromRGB(140, 150, 170)
BlackScreenSub.Font = Enum.Font.Gotham
BlackScreenSub.TextSize = 12
BlackScreenSub.ZIndex = 2
BlackScreenSub.Parent = BlackScreen

-- [ HỆ THỐNG THÔNG BÁO NỔI (TOAST NOTIFICATIONS) ]
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Name = "NotifyHolder"
NotifyHolder.Size = UDim2.new(0, 235, 1, -20)
NotifyHolder.Position = UDim2.new(1, -245, 0, 10)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.ZIndex = 20
NotifyHolder.Parent = ScreenGui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.Padding = UDim.new(0, 6)
NotifyLayout.Parent = NotifyHolder

local function Notify(title, message, icon)
    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(1, 0, 0, 46)
    toast.BackgroundColor3 = Color3.fromRGB(16, 19, 28)
    toast.BackgroundTransparency = 1
    toast.ClipsDescendants = true
    toast.ZIndex = 21
    toast.Parent = NotifyHolder

    local toastCorner = Instance.new("UICorner")
    toastCorner.CornerRadius = UDim.new(0, 8)
    toastCorner.Parent = toast

    local toastStroke = Instance.new("UIStroke")
    toastStroke.Color = Color3.fromRGB(70, 135, 235)
    toastStroke.Transparency = 1
    toastStroke.Parent = toast

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 3, 1, -10)
    accent.Position = UDim2.new(0, 4, 0, 5)
    accent.BackgroundColor3 = Color3.fromRGB(80, 160, 255)
    accent.BorderSizePixel = 0
    accent.ZIndex = 22
    accent.Parent = toast

    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(1, 0)
    accentCorner.Parent = accent

    local tTitle = Instance.new("TextLabel")
    tTitle.Size = UDim2.new(1, -18, 0, 18)
    tTitle.Position = UDim2.new(0, 14, 0, 5)
    tTitle.BackgroundTransparency = 1
    tTitle.Text = (icon or "⚡") .. "  " .. tostring(title)
    tTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
    tTitle.Font = Enum.Font.GothamBold
    tTitle.TextSize = 11
    tTitle.TextXAlignment = Enum.TextXAlignment.Left
    tTitle.ZIndex = 22
    tTitle.Parent = toast

    local tDesc = Instance.new("TextLabel")
    tDesc.Size = UDim2.new(1, -18, 0, 18)
    tDesc.Position = UDim2.new(0, 14, 0, 23)
    tDesc.BackgroundTransparency = 1
    tDesc.Text = tostring(message)
    tDesc.TextColor3 = Color3.fromRGB(165, 175, 195)
    tDesc.Font = Enum.Font.Gotham
    tDesc.TextSize = 10
    tDesc.TextXAlignment = Enum.TextXAlignment.Left
    tDesc.TextTruncate = Enum.TextTruncate.AtEnd
    tDesc.ZIndex = 22
    tDesc.Parent = toast

    TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.1
    }):Play()
    TweenService:Create(toastStroke, TweenInfo.new(0.25), {
        Transparency = 0.25
    }):Play()

    task.delay(2.6, function()
        if toast and toast.Parent then
            local fadeOut = TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0)
            })
            TweenService:Create(toastStroke, TweenInfo.new(0.25), {Transparency = 1}):Play()
            fadeOut:Play()
            fadeOut.Completed:Connect(function()
                if toast and toast.Parent then
                    toast:Destroy()
                end
            end)
        end
    end)
end

-- Nút Mở/Đóng (Toggle) có hiệu ứng Gradient & Hover
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Position = UDim2.new(0, 12, 0.5, -25)
ToggleButton.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
ToggleButton.BackgroundTransparency = 0.1
ToggleButton.Text = "⚡\nYUI"
ToggleButton.TextColor3 = Color3.fromRGB(115, 185, 255)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 12
ToggleButton.ZIndex = 10
ToggleButton.AutoButtonColor = false
ToggleButton.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 12)
ToggleCorner.Parent = ToggleButton

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(70, 130, 230)
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = ToggleButton

local ToggleGradient = Instance.new("UIGradient")
ToggleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 34, 52)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 16, 24))
})
ToggleGradient.Rotation = 45
ToggleGradient.Parent = ToggleButton

ToggleButton.MouseEnter:Connect(function()
    TweenService:Create(ToggleButton, TweenInfo.new(0.18, Enum.EasingStyle.Back), {
        Size = UDim2.new(0, 54, 0, 54)
    }):Play()
    TweenService:Create(ToggleStroke, TweenInfo.new(0.18), {
        Color = Color3.fromRGB(120, 200, 255)
    }):Play()
end)

ToggleButton.MouseLeave:Connect(function()
    TweenService:Create(ToggleButton, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 50, 0, 50)
    }):Play()
    TweenService:Create(ToggleStroke, TweenInfo.new(0.18), {
        Color = Color3.fromRGB(70, 130, 230)
    }):Play()
end)

-- Khung Menu Chính (Mobile Size 600x380)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 600, 0, 380)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
MainFrame.BackgroundTransparency = 0.08
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 5
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(58, 72, 102)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 21, 32)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 12, 18))
})
MainGradient.Rotation = 135
MainGradient.Parent = MainFrame

-- Dải sáng mỏng trang trí trên mép đầu Menu
local TopAccentLine = Instance.new("Frame")
TopAccentLine.Size = UDim2.new(1, 0, 0, 2)
TopAccentLine.Position = UDim2.new(0, 0, 0, 0)
TopAccentLine.BackgroundColor3 = Color3.fromRGB(80, 155, 255)
TopAccentLine.BorderSizePixel = 0
TopAccentLine.ZIndex = 7
TopAccentLine.Parent = MainFrame

local TopAccentGrad = Instance.new("UIGradient")
TopAccentGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 120, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 210, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 90, 255))
})
TopAccentGrad.Parent = TopAccentLine

-- Cột chức năng bên trái (Sidebar)
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 155, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(16, 19, 27)
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 6
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
SidebarDivider.Position = UDim2.new(1, -1, 0, 0)
SidebarDivider.BackgroundColor3 = Color3.fromRGB(45, 52, 72)
SidebarDivider.BorderSizePixel = 0
SidebarDivider.ZIndex = 7
SidebarDivider.Parent = Sidebar

-- Brand Header trong Sidebar
local BrandBox = Instance.new("Frame")
BrandBox.Size = UDim2.new(1, 0, 0, 56)
BrandBox.BackgroundTransparency = 1
BrandBox.ZIndex = 7
BrandBox.Parent = Sidebar

local BrandIcon = Instance.new("TextLabel")
BrandIcon.Size = UDim2.new(0, 30, 0, 30)
BrandIcon.Position = UDim2.new(0, 12, 0, 13)
BrandIcon.BackgroundColor3 = Color3.fromRGB(40, 95, 200)
BrandIcon.Text = "⚡"
BrandIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
BrandIcon.Font = Enum.Font.GothamBold
BrandIcon.TextSize = 15
BrandIcon.ZIndex = 8
BrandIcon.Parent = BrandBox

local BrandIconCorner = Instance.new("UICorner")
BrandIconCorner.CornerRadius = UDim.new(0, 8)
BrandIconCorner.Parent = BrandIcon

local BrandIconGrad = Instance.new("UIGradient")
BrandIconGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 150, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 75, 220))
})
BrandIconGrad.Rotation = 45
BrandIconGrad.Parent = BrandIcon

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 0, 20)
TitleLabel.Position = UDim2.new(0, 48, 0, 10)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "YuiHuB"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 8
TitleLabel.Parent = BrandBox

local VersionBadge = Instance.new("TextLabel")
VersionBadge.Size = UDim2.new(0, 56, 0, 14)
VersionBadge.Position = UDim2.new(0, 48, 0, 31)
VersionBadge.BackgroundColor3 = Color3.fromRGB(35, 65, 120)
VersionBadge.Text = "V20 FULL"
VersionBadge.TextColor3 = Color3.fromRGB(140, 205, 255)
VersionBadge.Font = Enum.Font.GothamBold
VersionBadge.TextSize = 8
VersionBadge.ZIndex = 8
VersionBadge.Parent = BrandBox

local VersionCorner = Instance.new("UICorner")
VersionCorner.CornerRadius = UDim.new(0, 4)
VersionCorner.Parent = VersionBadge

local BrandDivider = Instance.new("Frame")
BrandDivider.Size = UDim2.new(1, -20, 0, 1)
BrandDivider.Position = UDim2.new(0, 10, 1, -1)
BrandDivider.BackgroundColor3 = Color3.fromRGB(40, 46, 65)
BrandDivider.BorderSizePixel = 0
BrandDivider.ZIndex = 8
BrandDivider.Parent = BrandBox

-- Khung cuộn danh sách Tab (chừa 46px đáy cho Thanh FPS/Ping)
local SidebarScroll = Instance.new("ScrollingFrame")
SidebarScroll.Size = UDim2.new(1, 0, 1, -104)
SidebarScroll.Position = UDim2.new(0, 0, 0, 58)
SidebarScroll.BackgroundTransparency = 1
SidebarScroll.ScrollBarThickness = 2
SidebarScroll.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 220)
SidebarScroll.ZIndex = 7
SidebarScroll.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 3)
SidebarLayout.Parent = SidebarScroll

SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y + 14)
end)

-- Thanh hiển thị FPS & Ping ở đáy Sidebar
local PerfFooter = Instance.new("Frame")
PerfFooter.Size = UDim2.new(1, -14, 0, 38)
PerfFooter.Position = UDim2.new(0, 7, 1, -43)
PerfFooter.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
PerfFooter.BackgroundTransparency = 0.15
PerfFooter.ZIndex = 7
PerfFooter.Parent = Sidebar

local PerfCorner = Instance.new("UICorner")
PerfCorner.CornerRadius = UDim.new(0, 7)
PerfCorner.Parent = PerfFooter

local PerfStroke = Instance.new("UIStroke")
PerfStroke.Color = Color3.fromRGB(48, 56, 78)
PerfStroke.Parent = PerfFooter

local FpsPingLabel = Instance.new("TextLabel")
FpsPingLabel.Size = UDim2.new(1, -10, 0, 16)
FpsPingLabel.Position = UDim2.new(0, 6, 0, 3)
FpsPingLabel.BackgroundTransparency = 1
FpsPingLabel.Text = "⚡ FPS: 60  |  📶 --ms"
FpsPingLabel.TextColor3 = Color3.fromRGB(130, 235, 160)
FpsPingLabel.Font = Enum.Font.GothamBold
FpsPingLabel.TextSize = 9
FpsPingLabel.TextXAlignment = Enum.TextXAlignment.Left
FpsPingLabel.ZIndex = 8
FpsPingLabel.Parent = PerfFooter

local PlayerMiniLabel = Instance.new("TextLabel")
PlayerMiniLabel.Size = UDim2.new(1, -10, 0, 14)
PlayerMiniLabel.Position = UDim2.new(0, 6, 0, 20)
PlayerMiniLabel.BackgroundTransparency = 1
PlayerMiniLabel.Text = "👤 " .. LocalPlayer.Name
PlayerMiniLabel.TextColor3 = Color3.fromRGB(150, 160, 185)
PlayerMiniLabel.Font = Enum.Font.Gotham
PlayerMiniLabel.TextSize = 9
PlayerMiniLabel.TextXAlignment = Enum.TextXAlignment.Left
PlayerMiniLabel.TextTruncate = Enum.TextTruncate.AtEnd
PlayerMiniLabel.ZIndex = 8
PlayerMiniLabel.Parent = PerfFooter

-- Khu vực nội dung bên phải (Content Area)
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -155, 1, 0)
ContentArea.Position = UDim2.new(0, 155, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 6
ContentArea.Parent = MainFrame

local Topbar = Instance.new("Frame")
Topbar.Size = UDim2.new(1, 0, 0, 42)
Topbar.BackgroundTransparency = 1
Topbar.ZIndex = 7
Topbar.Parent = ContentArea

local TopbarDivider = Instance.new("Frame")
TopbarDivider.Size = UDim2.new(1, 0, 0, 1)
TopbarDivider.Position = UDim2.new(0, 0, 1, -1)
TopbarDivider.BackgroundColor3 = Color3.fromRGB(45, 52, 72)
TopbarDivider.BorderSizePixel = 0
TopbarDivider.ZIndex = 7
TopbarDivider.Parent = Topbar

local CurrentTabTitle = Instance.new("TextLabel")
CurrentTabTitle.Size = UDim2.new(0, 180, 1, 0)
CurrentTabTitle.Position = UDim2.new(0, 14, 0, 0)
CurrentTabTitle.BackgroundTransparency = 1
CurrentTabTitle.Text = "🏠 Overview"
CurrentTabTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
CurrentTabTitle.Font = Enum.Font.GothamBold
CurrentTabTitle.TextSize = 14
CurrentTabTitle.TextXAlignment = Enum.TextXAlignment.Left
CurrentTabTitle.ZIndex = 8
CurrentTabTitle.Parent = Topbar

-- Nhãn trạng thái Farm trực tiếp trên Topbar
local StatusPill = Instance.new("Frame")
StatusPill.Size = UDim2.new(0, 140, 0, 22)
StatusPill.Position = UDim2.new(1, -242, 0.5, -11)
StatusPill.BackgroundColor3 = Color3.fromRGB(24, 29, 42)
StatusPill.ZIndex = 8
StatusPill.Parent = Topbar

local StatusPillCorner = Instance.new("UICorner")
StatusPillCorner.CornerRadius = UDim.new(1, 0)
StatusPillCorner.Parent = StatusPill

local StatusPillStroke = Instance.new("UIStroke")
StatusPillStroke.Color = Color3.fromRGB(50, 60, 82)
StatusPillStroke.Parent = StatusPill

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 7, 0, 7)
StatusDot.Position = UDim2.new(0, 8, 0.5, -3.5)
StatusDot.BackgroundColor3 = Color3.fromRGB(120, 130, 150)
StatusDot.BorderSizePixel = 0
StatusDot.ZIndex = 9
StatusDot.Parent = StatusPill

local StatusDotCorner = Instance.new("UICorner")
StatusDotCorner.CornerRadius = UDim.new(1, 0)
StatusDotCorner.Parent = StatusDot

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -22, 1, 0)
StatusText.Position = UDim2.new(0, 19, 0, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "Đang nghỉ"
StatusText.TextColor3 = Color3.fromRGB(180, 190, 210)
StatusText.Font = Enum.Font.GothamSemibold
StatusText.TextSize = 9
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.TextTruncate = Enum.TextTruncate.AtEnd
StatusText.ZIndex = 9
StatusText.Parent = StatusPill

-- Helper tạo nút điều khiển Topbar có hover mượt
local function StyleTopBtn(btn, baseCol, hoverCol)
    btn.AutoButtonColor = false
    btn.ZIndex = 9
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = hoverCol}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = baseCol}):Play()
    end)
end

-- NÚT ĐÓNG (✕)
local CloseMenuBtn = Instance.new("TextButton")
CloseMenuBtn.Size = UDim2.new(0, 26, 0, 26)
CloseMenuBtn.Position = UDim2.new(1, -33, 0, 8)
CloseMenuBtn.BackgroundColor3 = Color3.fromRGB(185, 52, 62)
CloseMenuBtn.Text = "✕"
CloseMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseMenuBtn.Font = Enum.Font.GothamBold
CloseMenuBtn.TextSize = 12
CloseMenuBtn.Parent = Topbar
StyleTopBtn(CloseMenuBtn, Color3.fromRGB(185, 52, 62), Color3.fromRGB(230, 68, 78))

CloseMenuBtn.MouseButton1Click:Connect(function()
    if Config.AutoSaveConfig then
        SaveConfigToFile()
    end
    DisconnectAll()
    pcall(function()
        RunService:Set3dRenderingEnabled(true)
    end)
    if State.currentTween then
        State.currentTween:Cancel()
        State.currentTween = nil
    end
    if State.flyBv then
        State.flyBv:Destroy()
        State.flyBv = nil
    end
    if State.flyBg then
        State.flyBg:Destroy()
        State.flyBg = nil
    end
    if State.followBv then
        State.followBv:Destroy()
        State.followBv = nil
    end
    if State.followBg then
        State.followBg:Destroy()
        State.followBg = nil
    end
    if State.waterPlatform then
        State.waterPlatform:Destroy()
        State.waterPlatform = nil
    end
    if State.EspFolder then
        State.EspFolder:Destroy()
        State.EspFolder = nil
    end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.PlatformStand = false
        end
    end
    ScreenGui:Destroy()
end)

-- NÚT THU NHỎ (—)
local isMinimized = false
local MinMenuBtn = Instance.new("TextButton")
MinMenuBtn.Size = UDim2.new(0, 26, 0, 26)
MinMenuBtn.Position = UDim2.new(1, -63, 0, 8)
MinMenuBtn.BackgroundColor3 = Color3.fromRGB(195, 140, 45)
MinMenuBtn.Text = "—"
MinMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinMenuBtn.Font = Enum.Font.GothamBold
MinMenuBtn.TextSize = 12
MinMenuBtn.Parent = Topbar
StyleTopBtn(MinMenuBtn, Color3.fromRGB(195, 140, 45), Color3.fromRGB(230, 170, 60))

MinMenuBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 600, 0, 42)
        }):Play()
        Sidebar.Visible = false
        for _, child in pairs(ContentArea:GetChildren()) do
            if child ~= Topbar then
                child.Visible = false
            end
        end
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 600, 0, 380)
        }):Play()
        Sidebar.Visible = true
        for _, child in pairs(ContentArea:GetChildren()) do
            if child ~= Topbar then
                child.Visible = true
            end
        end
    end
end)

-- NÚT GHIM (📌)
local isPinned = false
local PinMenuBtn = Instance.new("TextButton")
PinMenuBtn.Size = UDim2.new(0, 26, 0, 26)
PinMenuBtn.Position = UDim2.new(1, -93, 0, 8)
PinMenuBtn.BackgroundColor3 = Color3.fromRGB(70, 78, 98)
PinMenuBtn.Text = "📌"
PinMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PinMenuBtn.Font = Enum.Font.GothamBold
PinMenuBtn.TextSize = 11
PinMenuBtn.AutoButtonColor = false
PinMenuBtn.ZIndex = 9
PinMenuBtn.Parent = Topbar

local PinCorner = Instance.new("UICorner")
PinCorner.CornerRadius = UDim.new(0, 6)
PinCorner.Parent = PinMenuBtn

PinMenuBtn.MouseButton1Click:Connect(function()
    isPinned = not isPinned
    MainFrame.Draggable = not isPinned
    if isPinned then
        TweenService:Create(PinMenuBtn, TweenInfo.new(0.18), {BackgroundColor3 = Color3.fromRGB(45, 165, 95)}):Play()
        Notify("Đã Ghim Menu", "Khóa kéo thả khung giao diện", "📌")
    else
        TweenService:Create(PinMenuBtn, TweenInfo.new(0.18), {BackgroundColor3 = Color3.fromRGB(70, 78, 98)}):Play()
        Notify("Bỏ Ghim Menu", "Đã mở lại chế độ kéo thả", "📌")
    end
end)

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, 0, 1, -42)
ContentContainer.Position = UDim2.new(0, 0, 0, 42)
ContentContainer.BackgroundTransparency = 1
ContentContainer.ZIndex = 6
ContentContainer.Parent = ContentArea

-- Hệ thống Tab kèm Icon & Indicator động
local Tabs = {}
local TabContents = {}
local TabDisplayNames = {}
local ActiveTabName = nil

local function CreateCategory(name)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 20)
    holder.BackgroundTransparency = 1
    holder.ZIndex = 7
    holder.Parent = SidebarScroll

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -18, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = name:upper()
    lbl.TextColor3 = Color3.fromRGB(105, 118, 145)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 8
    lbl.Parent = holder
end

local function SwitchTab(tabName)
    ActiveTabName = tabName
    CurrentTabTitle.Text = TabDisplayNames[tabName] or tabName

    for name, content in pairs(TabContents) do
        if name == tabName then
            content.Visible = true
            content.Position = UDim2.new(0, 0, 0, 8)
            TweenService:Create(content, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        else
            content.Visible = false
        end
    end

    for name, tabData in pairs(Tabs) do
        local btn = tabData.Button
        local indicator = tabData.Indicator
        if name == tabName then
            TweenService:Create(btn, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(34, 45, 70),
                TextColor3 = Color3.fromRGB(255, 255, 255)
            }):Play()
            TweenService:Create(indicator, TweenInfo.new(0.22, Enum.EasingStyle.Back), {
                Size = UDim2.new(0, 3, 0, 18),
                BackgroundTransparency = 0
            }):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(18, 21, 30),
                TextColor3 = Color3.fromRGB(150, 160, 182)
            }):Play()
            TweenService:Create(indicator, TweenInfo.new(0.18), {
                Size = UDim2.new(0, 3, 0, 0),
                BackgroundTransparency = 1
            }):Play()
        end
    end
end

local function CreateTabButton(name, icon)
    local displayName = (icon and (icon .. "  " .. name)) or name
    TabDisplayNames[name] = displayName

    local btnFrame = Instance.new("Frame")
    btnFrame.Size = UDim2.new(1, 0, 0, 30)
    btnFrame.BackgroundTransparency = 1
    btnFrame.ZIndex = 7
    btnFrame.Parent = SidebarScroll

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 1, -2)
    btn.Position = UDim2.new(0, 8, 0, 1)
    btn.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
    btn.Text = "   " .. displayName
    btn.TextColor3 = Color3.fromRGB(150, 160, 182)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.ZIndex = 8
    btn.Parent = btnFrame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 0)
    indicator.Position = UDim2.new(0, 2, 0.5, 0)
    indicator.AnchorPoint = Vector2.new(0, 0.5)
    indicator.BackgroundColor3 = Color3.fromRGB(85, 165, 255)
    indicator.BackgroundTransparency = 1
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 9
    indicator.Parent = btn

    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(1, 0)
    indCorner.Parent = indicator

    btn.MouseEnter:Connect(function()
        if ActiveTabName ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(26, 32, 48),
                TextColor3 = Color3.fromRGB(220, 230, 248)
            }):Play()
        end
    end)

    btn.MouseLeave:Connect(function()
        if ActiveTabName ~= name then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(18, 21, 30),
                TextColor3 = Color3.fromRGB(150, 160, 182)
            }):Play()
        end
    end)

    local scrollContent = Instance.new("ScrollingFrame")
    scrollContent.Size = UDim2.new(1, 0, 1, 0)
    scrollContent.BackgroundTransparency = 1
    scrollContent.ScrollBarThickness = 3
    scrollContent.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 225)
    scrollContent.Visible = false
    scrollContent.ZIndex = 6
    scrollContent.Parent = ContentContainer

    -- Bố cục 2 Cột
    local LeftCol = Instance.new("Frame")
    LeftCol.Size = UDim2.new(0.5, -14, 1, 0)
    LeftCol.Position = UDim2.new(0, 10, 0, 10)
    LeftCol.BackgroundTransparency = 1
    LeftCol.ZIndex = 7
    LeftCol.Parent = scrollContent

    local LeftLayout = Instance.new("UIListLayout")
    LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
    LeftLayout.Padding = UDim.new(0, 8)
    LeftLayout.Parent = LeftCol

    local RightCol = Instance.new("Frame")
    RightCol.Size = UDim2.new(0.5, -14, 1, 0)
    RightCol.Position = UDim2.new(0.5, 4, 0, 10)
    RightCol.BackgroundTransparency = 1
    RightCol.ZIndex = 7
    RightCol.Parent = scrollContent

    local RightLayout = Instance.new("UIListLayout")
    RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
    RightLayout.Padding = UDim.new(0, 8)
    RightLayout.Parent = RightCol

    Tabs[name] = {Button = btn, Indicator = indicator}
    TabContents[name] = scrollContent

    btn.MouseButton1Click:Connect(function()
        SwitchTab(name)
    end)

    local function UpdateCanvas()
        local maxVal = math.max(LeftLayout.AbsoluteContentSize.Y, RightLayout.AbsoluteContentSize.Y)
        scrollContent.CanvasSize = UDim2.new(0, 0, 0, maxVal + 36)
    end

    LeftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateCanvas)
    RightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateCanvas)

    return LeftCol, RightCol
end

-- =====================================================================
-- [ UI COMPONENTS ĐẦY ĐỦ CÓ ICON, HIỆU ỨNG ĐỘNG & KHUNG ĐÓNG/MỞ (V20) ]
-- =====================================================================
local function CreateCard(parent, title, icon)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 32)
    card.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
    card.BackgroundTransparency = 0.15
    card.ZIndex = 7
    card.Parent = parent

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(48, 56, 78)
    cardStroke.Thickness = 1
    cardStroke.Parent = card

    local headerBg = Instance.new("Frame")
    headerBg.Size = UDim2.new(1, 0, 0, 28)
    headerBg.BackgroundColor3 = Color3.fromRGB(28, 34, 49)
    headerBg.BackgroundTransparency = 0.3
    headerBg.BorderSizePixel = 0
    headerBg.ZIndex = 8
    headerBg.Parent = card

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 8)
    headerCorner.Parent = headerBg

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -16, 0, 28)
    titleLbl.Position = UDim2.new(0, 10, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = (icon and (icon .. "  " .. title)) or title
    titleLbl.TextColor3 = Color3.fromRGB(228, 236, 250)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 11
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 9
    titleLbl.Parent = card

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 0, 28)
    divider.BackgroundColor3 = Color3.fromRGB(48, 56, 78)
    divider.BorderSizePixel = 0
    divider.ZIndex = 9
    divider.Parent = card

    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, 0, 1, -30)
    contentFrame.Position = UDim2.new(0, 0, 0, 30)
    contentFrame.BackgroundTransparency = 1
    contentFrame.ZIndex = 8
    contentFrame.Parent = card

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, 2)
    contentLayout.Parent = contentFrame

    contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        card.Size = UDim2.new(1, 0, 0, contentLayout.AbsoluteContentSize.Y + 36)
    end)

    return contentFrame
end

-- V20: Khung Đóng/Mở (Collapsible Card) cho các mục dài như 5 Slot Vũ Khí
local function CreateCollapsibleCard(parent, title, icon, defaultOpen)
    local isOpen = defaultOpen == true

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 30)
    card.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
    card.BackgroundTransparency = 0.15
    card.ClipsDescendants = true
    card.ZIndex = 7
    card.Parent = parent

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(48, 56, 78)
    cardStroke.Thickness = 1
    cardStroke.Parent = card

    local headerBtn = Instance.new("TextButton")
    headerBtn.Size = UDim2.new(1, 0, 0, 30)
    headerBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 49)
    headerBtn.BackgroundTransparency = 0.25
    headerBtn.BorderSizePixel = 0
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.ZIndex = 8
    headerBtn.Parent = card

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 8)
    headerCorner.Parent = headerBtn

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -34, 1, 0)
    titleLbl.Position = UDim2.new(0, 10, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = (icon and (icon .. "  " .. title)) or title
    titleLbl.TextColor3 = Color3.fromRGB(228, 236, 250)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 11
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 9
    titleLbl.Parent = headerBtn

    local arrowLbl = Instance.new("TextLabel")
    arrowLbl.Size = UDim2.new(0, 24, 1, 0)
    arrowLbl.Position = UDim2.new(1, -26, 0, 0)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Text = isOpen and "▲" or "▼"
    arrowLbl.TextColor3 = Color3.fromRGB(130, 185, 255)
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.TextSize = 10
    arrowLbl.ZIndex = 9
    arrowLbl.Parent = headerBtn

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 0, 30)
    divider.BackgroundColor3 = Color3.fromRGB(48, 56, 78)
    divider.BorderSizePixel = 0
    divider.Visible = isOpen
    divider.ZIndex = 9
    divider.Parent = card

    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, 0, 1, -32)
    contentFrame.Position = UDim2.new(0, 0, 0, 32)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Visible = isOpen
    contentFrame.ZIndex = 8
    contentFrame.Parent = card

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, 2)
    contentLayout.Parent = contentFrame

    local function UpdateSize(animate)
        local targetH = isOpen and (contentLayout.AbsoluteContentSize.Y + 38) or 30
        if animate then
            TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, targetH)
            }):Play()
        else
            card.Size = UDim2.new(1, 0, 0, targetH)
        end
    end

    contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if isOpen then
            UpdateSize(false)
        end
    end)

    headerBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        arrowLbl.Text = isOpen and "▲" or "▼"
        divider.Visible = isOpen
        if isOpen then
            contentFrame.Visible = true
            UpdateSize(true)
        else
            local tw = TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, 30)
            })
            tw:Play()
            tw.Completed:Connect(function()
                if not isOpen then
                    contentFrame.Visible = false
                end
            end)
        end
    end)

    UpdateSize(false)
    return contentFrame
end

local function CreateToggle(parent, text, configKey, onToggleCallback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 32)
    frame.BackgroundTransparency = 1
    frame.ZIndex = 8
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(198, 206, 222)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.ZIndex = 9
    label.Parent = frame

    local switchBg = Instance.new("TextButton")
    switchBg.Size = UDim2.new(0, 34, 0, 18)
    switchBg.Position = UDim2.new(1, -42, 0.5, -9)
    switchBg.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
    switchBg.Text = ""
    switchBg.AutoButtonColor = false
    switchBg.ZIndex = 9
    switchBg.Parent = frame

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switchBg

    local switchStroke = Instance.new("UIStroke")
    switchStroke.Color = Color3.fromRGB(58, 66, 86)
    switchStroke.Parent = switchBg

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 12, 0, 12)
    circle.Position = UDim2.new(0, 3, 0.5, -6)
    circle.BackgroundColor3 = Color3.fromRGB(155, 165, 182)
    circle.ZIndex = 10
    circle.Parent = switchBg

    local circleCorner = Instance.new("UICorner")
    circleCorner.CornerRadius = UDim.new(1, 0)
    circleCorner.Parent = circle

    local function UpdateUI()
        local toggled = Config[configKey]
        local goalPos = UDim2.new(0, 3, 0.5, -6)
        local goalCol = Color3.fromRGB(155, 165, 182)
        local bgCol = Color3.fromRGB(36, 42, 56)
        local strokeCol = Color3.fromRGB(58, 66, 86)
        local txtCol = Color3.fromRGB(198, 206, 222)

        if toggled then
            goalPos = UDim2.new(1, -15, 0.5, -6)
            goalCol = Color3.fromRGB(255, 255, 255)
            bgCol = Color3.fromRGB(58, 138, 240)
            strokeCol = Color3.fromRGB(115, 185, 255)
            txtCol = Color3.fromRGB(240, 246, 255)
        end

        TweenService:Create(circle, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = goalPos,
            BackgroundColor3 = goalCol
        }):Play()
        TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = bgCol}):Play()
        TweenService:Create(switchStroke, TweenInfo.new(0.2), {Color = strokeCol}):Play()
        TweenService:Create(label, TweenInfo.new(0.2), {TextColor3 = txtCol}):Play()
    end

    switchBg.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        UpdateUI()
        AutoSaveTrigger()
        if onToggleCallback then
            onToggleCallback(Config[configKey])
        end
    end)

    UpdateUI()
    table.insert(UIRefreshers, UpdateUI)

    return frame, UpdateUI
end

local function CreateButton(parent, text, callback, accentColor)
    local baseCol = accentColor or Color3.fromRGB(48, 96, 195)
    local hoverCol = Color3.fromRGB(
        math.min(255, math.floor(baseCol.R * 255) + 22),
        math.min(255, math.floor(baseCol.G * 255) + 22),
        math.min(255, math.floor(baseCol.B * 255) + 25)
    )

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 34)
    frame.BackgroundTransparency = 1
    frame.ZIndex = 8
    frame.Parent = parent

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 26)
    btn.Position = UDim2.new(0, 8, 0.5, -13)
    btn.BackgroundColor3 = baseCol
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.AutoButtonColor = false
    btn.ZIndex = 9
    btn.Parent = frame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local btnStroke = Instance.new("UIStroke")
    btnStroke.Color = Color3.fromRGB(105, 160, 255)
    btnStroke.Transparency = 0.65
    btnStroke.Parent = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = hoverCol}):Play()
        TweenService:Create(btnStroke, TweenInfo.new(0.15), {Transparency = 0.25}):Play()
    end)

    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = baseCol}):Play()
        TweenService:Create(btnStroke, TweenInfo.new(0.15), {Transparency = 0.65}):Play()
    end)

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), {Size = UDim2.new(1, -22, 0, 23), Position = UDim2.new(0, 11, 0.5, -11.5)}):Play()
        task.delay(0.09, function()
            if btn and btn.Parent then
                TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Back), {Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0.5, -13)}):Play()
            end
        end)
        callback(btn)
    end)

    return btn
end

local function CreateSlider(parent, text, min, max, default, configKey, isDecimal)
    local currentVal = Config[configKey]
    if type(currentVal) ~= "number" then
        currentVal = default
        Config[configKey] = default
    end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 42)
    frame.BackgroundTransparency = 1
    frame.ZIndex = 8
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 0, 16)
    label.Position = UDim2.new(0, 10, 0, 4)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(198, 206, 222)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 9
    label.Parent = frame

    local valPill = Instance.new("TextLabel")
    valPill.Size = UDim2.new(0, 44, 0, 15)
    valPill.Position = UDim2.new(1, -52, 0, 4)
    valPill.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
    valPill.Text = tostring(currentVal)
    valPill.TextColor3 = Color3.fromRGB(130, 195, 255)
    valPill.Font = Enum.Font.GothamBold
    valPill.TextSize = 9
    valPill.ZIndex = 9
    valPill.Parent = frame

    local valCorner = Instance.new("UICorner")
    valCorner.CornerRadius = UDim.new(0, 4)
    valCorner.Parent = valPill

    local sliderBg = Instance.new("TextButton")
    sliderBg.Size = UDim2.new(1, -20, 0, 6)
    sliderBg.Position = UDim2.new(0, 10, 0, 26)
    sliderBg.BackgroundColor3 = Color3.fromRGB(34, 40, 54)
    sliderBg.Text = ""
    sliderBg.AutoButtonColor = false
    sliderBg.ZIndex = 9
    sliderBg.Parent = frame

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = sliderBg

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new(math.clamp((currentVal - min) / (max - min), 0, 1), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(68, 148, 245)
    sliderFill.ZIndex = 10
    sliderFill.Parent = sliderBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = sliderFill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = UDim2.new(1, -6, 0.5, -6)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.ZIndex = 11
    knob.Parent = sliderFill

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local function RefreshSliderUI()
        local v = tonumber(Config[configKey]) or default
        local ratio = math.clamp((v - min) / (max - min), 0, 1)
        sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
        valPill.Text = tostring(v)
    end
    table.insert(UIRefreshers, RefreshSliderUI)

    local dragging = false

    local function updateSlider(input)
        local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        local value = min + (max - min) * pos

        if not isDecimal then
            value = math.floor(value)
        else
            value = math.floor(value * 10) / 10
        end

        sliderFill.Size = UDim2.new(pos, 0, 1, 0)
        valPill.Text = tostring(value)
        Config[configKey] = value
    end

    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input)
        end
    end)

    SafeConnect(UserInputService.InputEnded, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            AutoSaveTrigger()
        end
    end)

    SafeConnect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)

    return frame
end

local function CreateDropdown(parent, titleText, openHeight)
    local dropH = openHeight or 180

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 32)
    container.BackgroundColor3 = Color3.fromRGB(27, 32, 45)
    container.BackgroundTransparency = 0.15
    container.ClipsDescendants = true
    container.ZIndex = 8
    container.Parent = parent

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, 6)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = Color3.fromRGB(48, 56, 78)
    containerStroke.Parent = container

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 0, 32)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Text = "  " .. titleText .. "  ▼"
    toggleBtn.TextColor3 = Color3.fromRGB(224, 232, 248)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 10
    toggleBtn.TextXAlignment = Enum.TextXAlignment.Left
    toggleBtn.ZIndex = 9
    toggleBtn.Parent = container

    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -6, 1, -36)
    scrollFrame.Position = UDim2.new(0, 3, 0, 32)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 2
    scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 225)
    scrollFrame.Visible = false
    scrollFrame.ZIndex = 9
    scrollFrame.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 2)
    layout.Parent = scrollFrame

    local isOpen = false
    toggleBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        if isOpen then
            scrollFrame.Visible = true
            toggleBtn.Text = toggleBtn.Text:gsub("▼", "▲")
            TweenService:Create(container, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, dropH)
            }):Play()
        else
            toggleBtn.Text = toggleBtn.Text:gsub("▲", "▼")
            local closeTw = TweenService:Create(container, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, 32)
            })
            closeTw:Play()
            closeTw.Completed:Connect(function()
                if not isOpen then
                    scrollFrame.Visible = false
                end
            end)
        end
    end)

    return scrollFrame, layout, container
end

-- =====================================================================
-- [ HỆ THỐNG STORE ALL (V20 REMOTE CHÍNH XÁC) & NHẬN DIỆN BIẾN HÌNH ]
-- =====================================================================
local function TriggerStoreAll()
    -- Ưu tiên 1: Gọi thẳng RemoteFunctions.Inventory ("StoreAll")
    local net = ReplicatedStorage:FindFirstChild("Network")
    local rfs = net and net:FindFirstChild("RemoteFunctions")
    local invRemote = rfs and rfs:FindFirstChild("Inventory")

    if invRemote and invRemote:IsA("RemoteFunction") then
        local ok = pcall(function()
            invRemote:InvokeServer("StoreAll")
        end)
        if ok then
            return true
        end
    end

    -- Fallback: Kích hoạt nút StoreAll trong UI nếu game thay đổi đường dẫn Remote
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local menuUi = pgui and pgui:FindFirstChild("MenuUi")
    local inv = menuUi and menuUi:FindFirstChild("Inventory")
    local itemsFrame = inv and inv:FindFirstChild("ItemsFrame")
    if not itemsFrame then
        return false
    end

    local mainSub = itemsFrame:FindFirstChild("Main")
    local storeBtn = (mainSub and mainSub:FindFirstChild("StoreAll")) or itemsFrame:FindFirstChild("StoreAll")
    if not storeBtn then
        return false
    end

    local fired = false
    for _, sig in ipairs({storeBtn.MouseButton1Down, storeBtn.MouseButton1Click, storeBtn.Activated}) do
        if firesignal then
            pcall(function()
                firesignal(sig)
                fired = true
            end)
        end
        if not fired and getconnections then
            pcall(function()
                for _, conn in ipairs(getconnections(sig)) do
                    if conn.Fire then
                        conn:Fire()
                    elseif conn.Function then
                        conn.Function()
                    end
                    fired = true
                end
            end)
        end
    end

    return fired
end

local function IsCharacterTransformed(char)
    if not char then
        return false
    end
    local attr = char:GetAttribute("Transform")
    if attr ~= nil and attr ~= false and tostring(attr) ~= "" then
        return true
    end
    return false
end

local function PressKeyClean(keyCode)
    if not keyCode then
        return
    end
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
    end)
    task.wait(0.08)
    pcall(function()
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
    end)
end

-- =====================================================================
-- [ BỘ LỌC THÔNG MINH & HỆ THỐNG CACHE CHỐNG LAG (V18/V20) ]
-- =====================================================================
local function TeleportToPos(pos)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(pos)
    end
end

local function IsAlive(mob)
    if mob and mob.Parent then
        local hum = mob:FindFirstChild("Humanoid")
        if hum and hum.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            return true
        end
    end
    return false
end

local function GetSelectedPlayerTarget()
    if not Config.SelectedPlayer or Config.SelectedPlayer == "None" then
        return nil, nil
    end

    local targetPlr = Players:FindFirstChild(Config.SelectedPlayer)
    if not targetPlr or targetPlr == LocalPlayer then
        return nil, nil
    end

    local targetChar = targetPlr.Character
    if not targetChar then
        return nil, nil
    end

    local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
    local targetHum = targetChar:FindFirstChild("Humanoid")
    if targetHrp and targetHum and targetHum.Health > 0 then
        return targetPlr, targetHrp
    end

    return nil, nil
end

local function IsValidEnemyModel(obj)
    if not obj or not obj:IsA("Model") or obj == LocalPlayer.Character then
        return false
    end

    local hum = obj:FindFirstChild("Humanoid")
    local hrp = obj:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then
        return false
    end

    local lowerName = obj.Name:lower()
    if string.match(lowerName, "^spawnner") or string.match(lowerName, "^spawner") then
        return false
    end

    if Players:GetPlayerFromCharacter(obj) then
        return false
    end

    if lowerName:match("npc") or lowerName:match("shop") or lowerName:match("quest") or lowerName:match("dealer") or lowerName:match("vendor") or lowerName:match("seller") or lowerName:match("gacha") or lowerName:match("weapon") or lowerName:match("fruit") or lowerName:match("blox") or lowerName:match("safe") or lowerName:match("zone") then
        return false
    end

    if obj:FindFirstChildWhichIsA("ProximityPrompt", true) or obj:FindFirstChildWhichIsA("ClickDetector", true) then
        return false
    end

    if obj:FindFirstChildWhichIsA("Dialog", true) then
        return false
    end

    return true
end

local function ScanObj(obj)
    if IsValidEnemyModel(obj) then
        local hrp = obj:FindFirstChild("HumanoidRootPart")
        if hrp then
            Config.BossDataCache[obj.Name] = hrp.Position
            Config.MobListCache[obj.Name] = true
            Config.MobDataCache[obj.Name] = hrp.Position
        end
    end
end

local function RefreshEntityCaches()
    local newEnemies = {}
    local newEggs = {}

    local allDescendants = Workspace:GetDescendants()
    for i = 1, #allDescendants do
        local obj = allDescendants[i]
        if obj:IsA("Model") then
            if IsValidEnemyModel(obj) then
                table.insert(newEnemies, obj)
            elseif (Config.EggESP or Config.AutoEgg) and obj.Name:lower():match("egg") then
                table.insert(newEggs, obj)
            end
        elseif (Config.EggESP or Config.AutoEgg) and obj:IsA("BasePart") and obj.Name:lower():match("egg") then
            table.insert(newEggs, obj)
        end
    end

    State.CachedEnemies = newEnemies
    State.CachedEggs = newEggs
end

task.spawn(function()
    while ScriptRunning do
        local needsEnemyScan = Config.AutoFarm or Config.AutoFarmNearby or Config.AutoBoss or Config.FarmAllBosses
        local needsEggScan = Config.EggESP or Config.AutoEgg
        if needsEnemyScan or needsEggScan then
            pcall(RefreshEntityCaches)
        end
        task.wait(0.75)
    end
end)

-- =====================================================================
-- [ HỆ THỐNG FPS BOOST & XÓA MAP / HIỆU ỨNG (V18) ]
-- =====================================================================
local function IsProtectedObject(obj)
    local curr = obj
    while curr and curr ~= Workspace do
        if curr == LocalPlayer.Character then
            return true
        end
        if curr:IsA("Tool") or curr:IsA("SpawnLocation") then
            return true
        end
        if curr:IsA("Model") and curr:FindFirstChild("Humanoid") then
            return true
        end
        local lname = curr.Name:lower()
        if lname:match("fruit") or lname:match("egg") or lname:match("chest") then
            return true
        end
        curr = curr.Parent
    end
    return false
end

local function ApplyBoostToObject(obj)
    if not obj or not obj.Parent then
        return
    end

    if Config.BoostFPS_Effects then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            pcall(function()
                obj.Enabled = false
            end)
        elseif obj:IsA("Explosion") then
            pcall(function()
                obj.Visible = false
                obj.BlastPressure = 0
            end)
        end
    end

    if Config.BoostFPS_Textures then
        if obj:IsA("Decal") or obj:IsA("Texture") then
            if not IsProtectedObject(obj) then
                pcall(function()
                    obj.Transparency = 1
                end)
            end
        elseif obj:IsA("SurfaceAppearance") then
            if not IsProtectedObject(obj) then
                pcall(function()
                    obj:Destroy()
                end)
            end
        elseif obj:IsA("BasePart") and not obj:IsA("Terrain") then
            if not IsProtectedObject(obj) then
                pcall(function()
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                    obj.CastShadow = false
                end)
            end
        end
    end

    if Config.BoostFPS_HideDecor then
        if obj:IsA("BasePart") and not obj:IsA("Terrain") and not IsProtectedObject(obj) then
            local lname = obj.Name:lower()
            local isDecorName = lname:match("tree") or lname:match("leaf") or lname:match("leaves") or lname:match("bush") or lname:match("grass") or lname:match("flower") or lname:match("cloud") or lname:match("foliage") or lname:match("decor") or lname:match("plant") or lname:match("vine") or lname:match("shrub") or lname:match("weed")
            if isDecorName or (obj.CanCollide == false and obj.Size.Magnitude < 35) then
                pcall(function()
                    obj.Transparency = 1
                    obj.CastShadow = false
                end)
            end
        end
    end
end

local function ApplyLightingBoost()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 2
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    end)

    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("PostEffect") or effect:IsA("BloomEffect") or effect:IsA("BlurEffect") or effect:IsA("SunRaysEffect") or effect:IsA("ColorCorrectionEffect") or effect:IsA("DepthOfFieldEffect") or effect:IsA("Atmosphere") or effect:IsA("Clouds") then
            pcall(function()
                if effect:IsA("PostEffect") then
                    effect.Enabled = false
                elseif effect:IsA("Clouds") then
                    effect.Enabled = false
                elseif effect:IsA("Atmosphere") then
                    effect.Density = 0
                end
            end)
        end
    end

    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
            terrain.Decoration = false
        end
    end)
end

local function RunFullFPSBoostScan()
    if Config.BoostFPS_NoShadow then
        ApplyLightingBoost()
    end

    local descendants = Workspace:GetDescendants()
    for i = 1, #descendants do
        ApplyBoostToObject(descendants[i])
        if i % 300 == 0 then
            task.wait()
        end
    end

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
end

SafeConnect(Workspace.DescendantAdded, function(obj)
    if Config.BoostFPS_AutoClean then
        task.defer(function()
            ApplyBoostToObject(obj)
        end)
    end
end)

-- =====================================================================
-- [ KHỞI TẠO TABS VÀ CÁC THẺ CARD ]
-- =====================================================================
CreateCategory("Workspace")
local OverviewLeft, OverviewRight = CreateTabButton("Overview", "🏠")
local FarmLeft, FarmRight = CreateTabButton("Farming", "⚔️")
local SettingsLeft, SettingsRight = CreateTabButton("Settings", "⚙️")

CreateCategory("Combat")
local BossLeft, BossRight = CreateTabButton("Bosses", "💀")
local PlayersLeft, PlayersRight = CreateTabButton("Players", "🎯")

CreateCategory("World")
local TravelLeft, TravelRight = CreateTabButton("Islands & NPCs", "🗺️")
local ItemLeft, ItemRight = CreateTabButton("Eggs & Fruits", "🥚")

CreateCategory("Activities")
local PlayerLeft, PlayerRight = CreateTabButton("Player Mods", "🏃")
local BoostLeft, BoostRight = CreateTabButton("FPS Boost", "🚀")

-- Khai báo trước hàm cập nhật danh sách Quái & Boss (để gọi chéo giữa các Tab)
local UpdateMobUIList, UpdateSavedMobsUIList
local UpdateBossUIList, UpdateSavedBossesUIList

-- =========================================================
-- [ TAB: OVERVIEW ]
-- =========================================================
do
    local InfoCard = CreateCard(OverviewLeft, "Thông Tin YuiHuB V20", "✨")

    local InfoLbl = Instance.new("TextLabel")
    InfoLbl.Size = UDim2.new(1, -16, 0, 158)
    InfoLbl.Position = UDim2.new(0, 8, 0, 2)
    InfoLbl.BackgroundTransparency = 1
    InfoLbl.Text = "• FULL SOURCE CODE V20 - HOÀN CHỈNH KHÔNG RÚT GỌN.\n• MỚI V20: Lưu & Auto Load JSON tự nạp lại khi đổi Server.\n• MỚI V20: Danh sách Boss & Quái Đã Lưu riêng (đổi SV không mất, chỉ mất khi bấm Xóa).\n• MỚI V20: Auto Store All gọi trực tiếp Remote Inventory.\n• MỚI V20: Auto Né Hitbox tự né ra xa theo chu kỳ giây rồi quay lại đánh.\n• MỚI V20: Gộp quản lý vũ khí 5 Slot vào khung đóng/mở gọn gàng."
    InfoLbl.TextColor3 = Color3.fromRGB(185, 195, 215)
    InfoLbl.Font = Enum.Font.Gotham
    InfoLbl.TextSize = 10
    InfoLbl.TextWrapped = true
    InfoLbl.TextXAlignment = Enum.TextXAlignment.Left
    InfoLbl.TextYAlignment = Enum.TextYAlignment.Top
    InfoLbl.ZIndex = 9
    InfoLbl.Parent = InfoCard

    local QuickCard = CreateCard(OverviewRight, "Thao Tác Nhanh & Lưu Cấu Hình", "⚡")
    CreateToggle(QuickCard, "Tự Động Lưu Config (Auto Save)", "AutoSaveConfig")

    CreateButton(QuickCard, "💾 Lưu Toàn Bộ Cấu Hình Ngay", function()
        local ok1 = SaveConfigToFile()
        local ok2 = SaveEntitiesToFile()
        if ok1 and ok2 then
            Notify("Đã Lưu JSON", "Lưu Config & Danh sách Boss/Quái thành công!", "💾")
        else
            Notify("Lỗi Lưu File", "Executor không hỗ trợ writefile/readfile!", "⚠️")
        end
    end, Color3.fromRGB(40, 145, 90))

    CreateButton(QuickCard, "📦 Bấm Store All Ngay (Remote)", function()
        local ok = TriggerStoreAll()
        if ok then
            Notify("Store All", "Đã gửi lệnh cất toàn bộ vật phẩm vào kho!", "📦")
        else
            Notify("Store All", "Không tìm thấy Remote Inventory hoặc nút StoreAll", "⚠️")
        end
    end, Color3.fromRGB(65, 125, 210))

    CreateButton(QuickCard, "🚀 Boost FPS Nhanh (1 Chạm)", function()
        Config.BoostFPS_Effects = true
        Config.BoostFPS_Textures = true
        Config.BoostFPS_NoShadow = true
        Config.BoostFPS_AutoClean = true
        AutoSaveTrigger()
        Notify("Đang Boost FPS", "Đang dọn hiệu ứng, bóng & texture...", "🚀")
        task.spawn(function()
            RunFullFPSBoostScan()
            Notify("Hoàn Tất Boost FPS", "Đã tối ưu hiệu năng tối đa!", "✅")
        end)
    end, Color3.fromRGB(190, 95, 45))

    CreateButton(QuickCard, "🔄 Làm Mới Bộ Nhớ Đệm Quái", function()
        task.spawn(function()
            RefreshEntityCaches()
            Notify("Cache Đã Cập Nhật", "Tìm thấy " .. tostring(#State.CachedEnemies) .. " mục tiêu hợp lệ", "🔄")
        end)
    end)
end

-- =========================================================
-- [ TAB: FARMING (QUANH ĐẢO, QUÁI LƯU CỐ ĐỊNH, SAFE MODE, NÉ HITBOX, BIẾN HÌNH, SKILL) ]
-- =========================================================
local MobListContainer, MobListLayout, MobWrap
local SavedMobContainer, SavedMobLayout, SavedMobWrap

do
    -- Cột Trái 1: Farm Quanh Đảo
    local NearbyCard = CreateCard(FarmLeft, "Farm Quanh Đảo (V18)", "🏝️")
    CreateToggle(NearbyCard, "Đánh Tất Cả Quái & Boss Quanh Đảo", "AutoFarmNearby", function(isOn)
        if isOn then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                Config.IslandOriginPos = hrp.Position
            end
            task.spawn(RefreshEntityCaches)
            Notify("Bật Farm Quanh Đảo", "Giới hạn trong phạm vi " .. tostring(Config.NearbyRange) .. " studs", "🏝️")
        else
            Config.IslandOriginPos = nil
            Notify("Tắt Farm Quanh Đảo", "Đã dừng quét quái xung quanh", "⏹️")
        end
    end)

    CreateSlider(NearbyCard, "Bán Kính Quét Đảo (Studs)", 50, 1500, 350, "NearbyRange", false)
    CreateToggle(NearbyCard, "Khóa Tâm Đảo (Chống Bay Xa)", "LockIslandOrigin")

    CreateButton(NearbyCard, "📍 Đặt Tâm Đảo Tại Vị Trí Hiện Tại", function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            Config.IslandOriginPos = hrp.Position
            Notify("Đã Lưu Tâm Đảo", "Phạm vi khóa: " .. tostring(Config.NearbyRange) .. " studs", "📍")
        end
    end, Color3.fromRGB(55, 115, 200))

    -- Cột Trái 2: Farm Theo Quái Chọn + Quét & Lưu Quái (V20)
    local FarmCard = CreateCard(FarmLeft, "Đánh Quái Chọn & Lưu Quái", "⚔️")
    CreateToggle(FarmCard, "Bật Auto Farm (Theo Quái Chọn)", "AutoFarm")

    CreateButton(FarmCard, "🔍 Quét Bản Đồ (Quái & Boss)", function()
        table.clear(Config.MobListCache)

        local allDescendants = Workspace:GetDescendants()
        for _, obj in ipairs(allDescendants) do
            ScanObj(obj)
        end

        RefreshEntityCaches()
        if UpdateMobUIList then UpdateMobUIList() end
        if UpdateBossUIList then UpdateBossUIList() end
        Notify("Quét Bản Đồ Xong", "Đã cập nhật danh sách Quái & Boss hiện tại", "🔍")
    end)

    CreateButton(FarmCard, "💾 Lưu Tất Cả Quái Vừa Quét", function()
        local added = 0
        for mobName, _ in pairs(Config.MobListCache) do
            local pos = Config.MobDataCache[mobName]
            if pos then
                Config.SavedMobs[mobName] = {x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z)}
                added = added + 1
            end
        end
        SaveEntitiesToFile()
        if UpdateMobUIList then UpdateMobUIList() end
        if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
        Notify("Đã Lưu Quái", "Đã lưu " .. tostring(added) .. " loại quái (đổi SV không mất)", "💾")
    end, Color3.fromRGB(40, 145, 85))

    MobListContainer, MobListLayout, MobWrap = CreateDropdown(FarmCard, "Quái Vừa Quét (Bấm Lưu)")

    -- Cột Trái 3: Danh Sách Quái Đã Lưu (Cố Định Qua Server)
    local SavedMobCard = CreateCard(FarmLeft, "Quái Đã Lưu (Đổi SV Không Mất)", "📌")
    SavedMobContainer, SavedMobLayout, SavedMobWrap = CreateDropdown(SavedMobCard, "Danh Sách Quái Đã Lưu")

    CreateButton(SavedMobCard, "🗑️ Xóa Toàn Bộ Quái Đã Lưu", function()
        table.clear(Config.SavedMobs)
        table.clear(Config.SelectedMobs)
        SaveEntitiesToFile()
        AutoSaveTrigger()
        if UpdateMobUIList then UpdateMobUIList() end
        if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
        Notify("Đã Xóa", "Đã xóa sạch danh sách Quái đã lưu", "🗑️")
    end, Color3.fromRGB(175, 55, 65))

    function UpdateMobUIList()
        for _, child in pairs(MobListContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        for mobName, _ in pairs(Config.MobListCache) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 24)
            row.BackgroundColor3 = Config.SelectedMobs[mobName] and Color3.fromRGB(35, 115, 68) or Color3.fromRGB(22, 25, 32)
            row.ZIndex = 10
            row.Parent = MobListContainer

            local rowCorner = Instance.new("UICorner")
            rowCorner.CornerRadius = UDim.new(0, 4)
            rowCorner.Parent = row

            local pickBtn = Instance.new("TextButton")
            pickBtn.Size = UDim2.new(1, -44, 1, 0)
            pickBtn.Position = UDim2.new(0, 4, 0, 0)
            pickBtn.BackgroundTransparency = 1
            pickBtn.Text = mobName
            pickBtn.TextColor3 = Color3.fromRGB(220, 228, 242)
            pickBtn.Font = Enum.Font.Gotham
            pickBtn.TextSize = 10
            pickBtn.TextXAlignment = Enum.TextXAlignment.Left
            pickBtn.TextTruncate = Enum.TextTruncate.AtEnd
            pickBtn.ZIndex = 11
            pickBtn.Parent = row

            pickBtn.MouseButton1Click:Connect(function()
                if Config.SelectedMobs[mobName] then
                    Config.SelectedMobs[mobName] = nil
                else
                    Config.SelectedMobs[mobName] = true
                end
                AutoSaveTrigger()
                UpdateMobUIList()
                if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
            end)

            local saveBtn = Instance.new("TextButton")
            saveBtn.Size = UDim2.new(0, 36, 0, 18)
            saveBtn.Position = UDim2.new(1, -39, 0.5, -9)
            saveBtn.BackgroundColor3 = Config.SavedMobs[mobName] and Color3.fromRGB(65, 75, 95) or Color3.fromRGB(40, 150, 85)
            saveBtn.Text = Config.SavedMobs[mobName] and "Đã lưu" or "Lưu"
            saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            saveBtn.Font = Enum.Font.GothamBold
            saveBtn.TextSize = 8
            saveBtn.ZIndex = 11
            saveBtn.Parent = row

            local sc = Instance.new("UICorner")
            sc.CornerRadius = UDim.new(0, 4)
            sc.Parent = saveBtn

            saveBtn.MouseButton1Click:Connect(function()
                local pos = Config.MobDataCache[mobName]
                if pos then
                    Config.SavedMobs[mobName] = {x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z)}
                    SaveEntitiesToFile()
                    Notify("Đã Lưu Quái", mobName, "💾")
                    UpdateMobUIList()
                    if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
                end
            end)
        end

        MobListContainer.CanvasSize = UDim2.new(0, 0, 0, MobListLayout.AbsoluteContentSize.Y)
    end

    function UpdateSavedMobsUIList()
        for _, child in pairs(SavedMobContainer:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        local count = 0
        for mobName, coord in pairs(Config.SavedMobs) do
            count = count + 1
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 26)
            row.BackgroundColor3 = Config.SelectedMobs[mobName] and Color3.fromRGB(40, 140, 80) or Color3.fromRGB(26, 30, 42)
            row.ZIndex = 10
            row.Parent = SavedMobContainer

            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 4)
            rc.Parent = row

            local pickBtn = Instance.new("TextButton")
            pickBtn.Size = UDim2.new(1, -68, 1, 0)
            pickBtn.Position = UDim2.new(0, 4, 0, 0)
            pickBtn.BackgroundTransparency = 1
            pickBtn.Text = mobName
            pickBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
            pickBtn.Font = Enum.Font.GothamBold
            pickBtn.TextSize = 10
            pickBtn.TextXAlignment = Enum.TextXAlignment.Left
            pickBtn.TextTruncate = Enum.TextTruncate.AtEnd
            pickBtn.ZIndex = 11
            pickBtn.Parent = row

            pickBtn.MouseButton1Click:Connect(function()
                if Config.SelectedMobs[mobName] then
                    Config.SelectedMobs[mobName] = nil
                else
                    Config.SelectedMobs[mobName] = true
                    if type(coord) == "table" and coord.x then
                        Config.MobDataCache[mobName] = Vector3.new(coord.x, coord.y, coord.z)
                    end
                end
                AutoSaveTrigger()
                UpdateSavedMobsUIList()
                if UpdateMobUIList then UpdateMobUIList() end
            end)

            local teleBtn = Instance.new("TextButton")
            teleBtn.Size = UDim2.new(0, 30, 0, 18)
            teleBtn.Position = UDim2.new(1, -64, 0.5, -9)
            teleBtn.BackgroundColor3 = Color3.fromRGB(45, 100, 200)
            teleBtn.Text = "Tele"
            teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            teleBtn.Font = Enum.Font.GothamBold
            teleBtn.TextSize = 8
            teleBtn.ZIndex = 11
            teleBtn.Parent = row
            Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

            teleBtn.MouseButton1Click:Connect(function()
                if type(coord) == "table" and coord.x then
                    TeleportToPos(Vector3.new(coord.x, coord.y + 5, coord.z))
                    Notify("Teleport Quái", "Đã tới tọa độ lưu của " .. mobName, "⚡")
                end
            end)

            local delBtn = Instance.new("TextButton")
            delBtn.Size = UDim2.new(0, 28, 0, 18)
            delBtn.Position = UDim2.new(1, -31, 0.5, -9)
            delBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
            delBtn.Text = "Xóa"
            delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 8
            delBtn.ZIndex = 11
            delBtn.Parent = row
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)

            delBtn.MouseButton1Click:Connect(function()
                Config.SavedMobs[mobName] = nil
                Config.SelectedMobs[mobName] = nil
                SaveEntitiesToFile()
                AutoSaveTrigger()
                UpdateSavedMobsUIList()
                if UpdateMobUIList then UpdateMobUIList() end
                Notify("Đã Xóa Quái", mobName, "🗑️")
            end)
        end

        if count == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, -4, 0, 24)
            empty.BackgroundTransparency = 1
            empty.Text = "  Chưa có quái nào được lưu."
            empty.TextColor3 = Color3.fromRGB(150, 160, 180)
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 10
            empty.TextXAlignment = Enum.TextXAlignment.Left
            empty.ZIndex = 10
            empty.Parent = SavedMobContainer
        end

        SavedMobContainer.CanvasSize = UDim2.new(0, 0, 0, SavedMobLayout.AbsoluteContentSize.Y)
    end

    -- Cột Phải 1 (V20): Auto Né Hitbox Quái/Boss
    local DodgeCard = CreateCard(FarmRight, "Auto Né Hitbox (V20)", "💨")
    CreateToggle(DodgeCard, "Bật Né Hitbox Theo Chu Kỳ", "AutoDodge", function(on)
        State.isDodging = false
        State.lastDodgeTime = tick()
        State.dodgeAnchorPos = nil
        Notify("Auto Né Hitbox", on and ("Né ra xa mỗi " .. tostring(Config.DodgeInterval) .. "s") or "Đã tắt Auto Né Hitbox", "💨")
    end)
    CreateSlider(DodgeCard, "Chu Kỳ Né (Mỗi X Giây)", 1, 30, 5, "DodgeInterval", false)
    CreateSlider(DodgeCard, "Thời Gian Né (Giây)", 0.2, 5.0, 1.0, "DodgeDuration", true)
    CreateSlider(DodgeCard, "Khoảng Cách Né Xa (Studs)", 15, 200, 45, "DodgeDistance", false)

    -- Cột Phải 2 (V19): Safe Mode Hồi Máu (Gập gọn mặc định cho đỡ dài)
    local SafeCard = CreateCollapsibleCard(FarmRight, "Safe Mode Hồi Máu (V19)", "🛡️", false)
    CreateToggle(SafeCard, "Bật Né Khi Yếu Máu (Safe Mode)", "SafeMode", function(on)
        if not on then
            State.isHealing = false
            State.safeAnchorPos = nil
        end
        Notify("Safe Mode", on and "Tự bay lên cao khi máu thấp!" or "Đã tắt Safe Mode", "🛡️")
    end)
    CreateSlider(SafeCard, "Máu Bắt Đầu Chạy (%)", 5, 80, 30, "SafeLowHP", false)
    CreateSlider(SafeCard, "Máu Quay Lại Đánh (%)", 20, 100, 80, "SafeHighHP", false)
    CreateSlider(SafeCard, "Độ Cao Bay Trốn (Studs)", 50, 600, 250, "SafeHeight", false)

    -- Cột Phải 3 (V19): Auto Biến Hình
    local TransformCard = CreateCard(FarmRight, "Auto Biến Hình (V19)", "🔥")
    CreateToggle(TransformCard, "Tự Biến Hình (Chống Spam)", "AutoTransform", function(on)
        Notify("Auto Biến Hình", on and ("Tự bấm phím " .. Config.TransformKey .. " khi chưa biến hình") or "Đã tắt Auto Biến Hình", "🔥")
    end)

    local TransKeyContainer, TransKeyLayout, TransKeyWrap = CreateDropdown(TransformCard, "Phím Biến Hình: " .. Config.TransformKey)
    local TransKeys = {"V", "T", "F", "B", "G", "Z", "X", "C", "J"}
    for _, keyStr in ipairs(TransKeys) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, 22)
        btn.BackgroundColor3 = (Config.TransformKey == keyStr) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
        btn.Text = "  Phím " .. keyStr
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 10
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.ZIndex = 10
        btn.Parent = TransKeyContainer
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        btn.MouseButton1Click:Connect(function()
            Config.TransformKey = keyStr
            AutoSaveTrigger()
            local headerBtn = TransKeyWrap:FindFirstChildWhichIsA("TextButton")
            if headerBtn then
                headerBtn.Text = "  Phím Biến Hình: " .. keyStr .. "  ▲"
            end
            for _, b in pairs(TransKeyContainer:GetChildren()) do
                if b:IsA("TextButton") then
                    b.BackgroundColor3 = (b.Text == "  Phím " .. keyStr) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                end
            end
        end)
    end
    TransKeyContainer.CanvasSize = UDim2.new(0, 0, 0, TransKeyLayout.AbsoluteContentSize.Y)

    -- Cột Phải 4: Kỹ năng tự động
    local SkillCard = CreateCard(FarmRight, "Kỹ Năng Tự Động", "⚡")
    local SkillContainer, SkillLayout, SkillWrap = CreateDropdown(SkillCard, "Danh Sách Skills")

    CreateToggle(SkillContainer, "Auto Skill Z", "AutoSkillZ")
    CreateToggle(SkillContainer, "Auto Skill X", "AutoSkillX")
    CreateToggle(SkillContainer, "Auto Skill C", "AutoSkillC")
    CreateToggle(SkillContainer, "Auto Skill V", "AutoSkillV")
    CreateToggle(SkillContainer, "Auto Skill B", "AutoSkillB")
    CreateToggle(SkillContainer, "Auto Skill N", "AutoSkillN")
    CreateToggle(SkillContainer, "Auto Skill E", "AutoSkillE")
    CreateToggle(SkillContainer, "Auto Skill F", "AutoSkillF")
    CreateToggle(SkillContainer, "Auto Skill T", "AutoSkillT")
    CreateToggle(SkillContainer, "Auto Skill J", "AutoSkillJ")

    SkillContainer.CanvasSize = UDim2.new(0, 0, 0, 340)
end

-- =========================================================
-- [ TAB: SETTINGS (GỌN GÀNG - 5 SLOT VŨ KHÍ NẰM TRONG KHUNG ĐÓNG/MỞ) ]
-- =========================================================
do
    local SettingCard = CreateCard(SettingsLeft, "Cài Đặt Đánh Chung", "⚙️")
    CreateButton(SettingCard, "⚡ Đổi Mode: " .. Config.MovementMode, function(btn)
        if Config.MovementMode == "Tween" then
            Config.MovementMode = "Teleport"
        else
            Config.MovementMode = "Tween"
        end
        btn.Text = "⚡ Đổi Mode: " .. Config.MovementMode
        AutoSaveTrigger()
        Notify("Chế Độ Di Chuyển", "Đã chuyển sang: " .. Config.MovementMode, "⚡")
    end)

    CreateSlider(SettingCard, "Khoảng Cách", 0, 50, 5, "Distance", false)
    CreateSlider(SettingCard, "Tốc Độ Tween", 0.1, 10, 0.5, "TweenDuration", true)
    CreateToggle(SettingCard, "Auto Click", "AutoAttack")
    CreateToggle(SettingCard, "FAST ATTACK MAX", "FastAttack")

    local PosContainer, PosLayout, PosWrap = CreateDropdown(SettingCard, "Vị Trí: " .. Config.FarmPosition)
    local PositionsList = {"Trên đầu", "Đằng sau", "Đằng trước", "Dưới chân"}

    for _, posName in ipairs(PositionsList) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, 22)
        btn.BackgroundColor3 = (Config.FarmPosition == posName) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
        btn.Text = "  " .. posName
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 10
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.ZIndex = 10
        btn.Parent = PosContainer
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        btn.MouseButton1Click:Connect(function()
            Config.FarmPosition = posName
            AutoSaveTrigger()
            local headerBtn = PosWrap:FindFirstChildWhichIsA("TextButton")
            if headerBtn then
                headerBtn.Text = "  Vị Trí: " .. posName .. "  ▲"
            end
            for _, b in pairs(PosContainer:GetChildren()) do
                if b:IsA("TextButton") then
                    b.BackgroundColor3 = b.Text:match(posName) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                end
            end
        end)
    end
    PosContainer.CanvasSize = UDim2.new(0, 0, 0, PosLayout.AbsoluteContentSize.Y)

    -- Thẻ Quản Lý Lưu / Tải Config (JSON)
    local SaveCfgCard = CreateCard(SettingsLeft, "Quản Lý File Lưu (JSON)", "💾")
    CreateButton(SaveCfgCard, "💾 Lưu Cấu Hình Hiện Tại", function()
        if SaveConfigToFile() and SaveEntitiesToFile() then
            Notify("Lưu Thành Công", "Đã ghi file JSON lên máy!", "💾")
        else
            Notify("Lỗi Lưu", "Executor không hỗ trợ writefile!", "⚠️")
        end
    end, Color3.fromRGB(40, 145, 85))

    CreateButton(SaveCfgCard, "📂 Nạp Lại Bản Lưu (Reload)", function()
        local ok = LoadConfigFromFile()
        LoadEntitiesFromFile()
        for _, fn in ipairs(UIRefreshers) do
            pcall(fn)
        end
        if UpdateSavedBossesUIList then UpdateSavedBossesUIList() end
        if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
        Notify("Nạp Cấu Hình", ok and "Đã tải lại cấu hình đã lưu!" or "Chưa có file lưu nào.", "📂")
    end, Color3.fromRGB(55, 110, 200))

    -- V20: GỘP QUẢN LÝ 5 SLOT VŨ KHÍ VÀO KHUNG ĐÓNG/MỞ (MẶC ĐỊNH ĐÓNG GỌN)
    local WeaponCard = CreateCollapsibleCard(SettingsRight, "Quản Lý Vũ Khí Balo (5 Slot)", "🗡️", false)
    CreateToggle(WeaponCard, "Bật Auto Đổi Vũ Khí", "AutoSwapWeapons")

    local SlotDropdowns = {}
    local SlotLayouts = {}
    local SlotWraps = {}

    for i = 1, 5 do
        local dpContainer, dpLayout, dpWrap = CreateDropdown(WeaponCard, "Slot " .. i .. ": " .. Config["WeaponSlot" .. i], 130)
        CreateSlider(WeaponCard, "Thời gian giữ Slot " .. i .. " (s)", 1, 60, Config["Delay" .. i], "Delay" .. i, false)

        SlotDropdowns[i] = dpContainer
        SlotLayouts[i] = dpLayout
        SlotWraps[i] = dpWrap
    end

    CreateButton(WeaponCard, "🎒 Quét Làm Mới Balo (5 Slot)", function()
        for i = 1, 5 do
            for _, child in pairs(SlotDropdowns[i]:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
        end

        local tools = {}
        local backpack = LocalPlayer.Backpack
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    tools[tool.Name] = tool
                end
            end
        end

        local char = LocalPlayer.Character
        if char then
            for _, tool in ipairs(char:GetChildren()) do
                if tool:IsA("Tool") then
                    tools[tool.Name] = tool
                end
            end
        end

        for i = 1, 5 do
            local btnNone = Instance.new("TextButton")
            btnNone.Size = UDim2.new(1, -4, 0, 22)
            btnNone.BackgroundColor3 = (Config["WeaponSlot" .. i] == "None") and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
            btnNone.Text = "  [Bỏ Trống]"
            btnNone.TextColor3 = Color3.fromRGB(255, 255, 255)
            btnNone.Font = Enum.Font.Gotham
            btnNone.TextSize = 10
            btnNone.TextXAlignment = Enum.TextXAlignment.Left
            btnNone.ZIndex = 10
            btnNone.Parent = SlotDropdowns[i]
            Instance.new("UICorner", btnNone).CornerRadius = UDim.new(0, 4)

            btnNone.MouseButton1Click:Connect(function()
                Config["WeaponSlot" .. i] = "None"
                AutoSaveTrigger()
                local headerBtn = SlotWraps[i]:FindFirstChildWhichIsA("TextButton")
                if headerBtn then
                    headerBtn.Text = "  Slot " .. i .. ": None  ▲"
                end
                for _, b in pairs(SlotDropdowns[i]:GetChildren()) do
                    if b:IsA("TextButton") then
                        b.BackgroundColor3 = b.Text:match("%[Bỏ Trống%]") and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                    end
                end
            end)

            for toolName, _ in pairs(tools) do
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, -4, 0, 22)
                btn.BackgroundColor3 = (Config["WeaponSlot" .. i] == toolName) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                btn.Text = "  " .. toolName
                btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                btn.Font = Enum.Font.Gotham
                btn.TextSize = 10
                btn.TextXAlignment = Enum.TextXAlignment.Left
                btn.ZIndex = 10
                btn.Parent = SlotDropdowns[i]
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

                btn.MouseButton1Click:Connect(function()
                    Config["WeaponSlot" .. i] = toolName
                    AutoSaveTrigger()
                    local headerBtn = SlotWraps[i]:FindFirstChildWhichIsA("TextButton")
                    if headerBtn then
                        headerBtn.Text = "  Slot " .. i .. ": " .. toolName .. "  ▲"
                    end
                    for _, b in pairs(SlotDropdowns[i]:GetChildren()) do
                        if b:IsA("TextButton") then
                            b.BackgroundColor3 = (b.Text == "  " .. toolName) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                        end
                    end
                end)
            end

            SlotDropdowns[i].CanvasSize = UDim2.new(0, 0, 0, SlotLayouts[i].AbsoluteContentSize.Y)
        end
        Notify("Quét Balo Xong", "Đã tải vũ khí vào 5 Slot", "🎒")
    end)

    -- TÍNH NĂNG (V16): CẦM ĐỒNG THỜI ĐA VŨ KHÍ CÙNG LÚC
    local MultiWepCard = CreateCard(SettingsRight, "Cầm Cùng Lúc Đa Vũ Khí", "⚔️")
    CreateToggle(MultiWepCard, "Bật Cầm Nhiều Vũ Khí Cùng Lúc", "EquipMultipleWeapons")

    local MultiWepContainer, MultiWepLayout, MultiWepWrap = CreateDropdown(MultiWepCard, "Chọn Các Vũ Khí Muốn Cầm Chung")

    CreateButton(MultiWepCard, "🎒 Quét Balo Cầm Đa Vũ Khí", function()
        for _, child in pairs(MultiWepContainer:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local tools = {}
        local backpack = LocalPlayer.Backpack
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    tools[tool.Name] = tool
                end
            end
        end

        local char = LocalPlayer.Character
        if char then
            for _, tool in ipairs(char:GetChildren()) do
                if tool:IsA("Tool") then
                    tools[tool.Name] = tool
                end
            end
        end

        for toolName, _ in pairs(tools) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 22)
            btn.BackgroundColor3 = Config.MultiSelectedWeapons[toolName] and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
            btn.Text = "  " .. toolName
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 10
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.ZIndex = 10
            btn.Parent = MultiWepContainer
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

            btn.MouseButton1Click:Connect(function()
                if Config.MultiSelectedWeapons[toolName] then
                    Config.MultiSelectedWeapons[toolName] = nil
                    btn.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
                else
                    Config.MultiSelectedWeapons[toolName] = true
                    btn.BackgroundColor3 = Color3.fromRGB(40, 150, 80)
                end
                AutoSaveTrigger()
            end)
        end

        MultiWepContainer.CanvasSize = UDim2.new(0, 0, 0, MultiWepLayout.AbsoluteContentSize.Y)
        Notify("Quét Đa Vũ Khí", "Đã làm mới danh sách balo", "⚔️")
    end)
end

-- =========================================================
-- [ TAB: BOSSES (QUÉT MAP + DANH SÁCH BOSS ĐÃ LƯU CỐ ĐỊNH V20) ]
-- =========================================================
local BossListContainer, BossListLayout, BossWrap
local SavedBossContainer, SavedBossLayout, SavedBossWrap

do
    local BossCard = CreateCard(BossLeft, "Cài Đặt Đánh Boss", "💀")
    CreateToggle(BossCard, "Bật Auto Boss", "AutoBoss")
    CreateToggle(BossCard, "Farm Tất Cả Boss", "FarmAllBosses")
    CreateSlider(BossCard, "Thời gian chờ Boss", 0.1, 60, 0.5, "BossWaitTime", true)

    CreateButton(BossCard, "🔍 Quét Tìm Boss Trên Map", function()
        table.clear(Config.BossDataCache)

        local allDescendants = Workspace:GetDescendants()
        for _, obj in ipairs(allDescendants) do
            ScanObj(obj)
        end

        RefreshEntityCaches()
        UpdateBossUIList()
        if UpdateMobUIList then UpdateMobUIList() end
        Notify("Quét Boss Xong", "Đã cập nhật danh sách Boss hiện tại", "💀")
    end)

    CreateButton(BossCard, "💾 Lưu Tất Cả Boss Vừa Quét", function()
        local added = 0
        for bossName, pos in pairs(Config.BossDataCache) do
            if typeof(pos) == "Vector3" then
                Config.SavedBosses[bossName] = {x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z)}
                added = added + 1
            end
        end
        SaveEntitiesToFile()
        UpdateBossUIList()
        UpdateSavedBossesUIList()
        Notify("Đã Lưu Boss", "Đã lưu " .. tostring(added) .. " Boss vào danh sách cố định!", "💾")
    end, Color3.fromRGB(40, 145, 85))

    local BossScanCard = CreateCard(BossLeft, "Boss Vừa Quét (Map Hiện Tại)", "📋")
    BossListContainer, BossListLayout, BossWrap = CreateDropdown(BossScanCard, "Chọn hoặc Lưu Boss", 170)

    local SavedBossCard = CreateCard(BossRight, "Boss Đã Lưu (Đổi SV Không Mất)", "⭐")
    SavedBossContainer, SavedBossLayout, SavedBossWrap = CreateDropdown(SavedBossCard, "Danh Sách Boss Đã Lưu", 220)

    CreateButton(SavedBossCard, "🗑️ Xóa Toàn Bộ Boss Đã Lưu", function()
        table.clear(Config.SavedBosses)
        table.clear(Config.SelectedBosses)
        SaveEntitiesToFile()
        AutoSaveTrigger()
        UpdateBossUIList()
        UpdateSavedBossesUIList()
        Notify("Đã Xóa", "Đã xóa sạch danh sách Boss đã lưu", "🗑️")
    end, Color3.fromRGB(175, 55, 65))

    function UpdateBossUIList()
        for _, child in pairs(BossListContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        for bossName, pos in pairs(Config.BossDataCache) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 24)
            row.BackgroundColor3 = Config.SelectedBosses[bossName] and Color3.fromRGB(185, 55, 55) or Color3.fromRGB(22, 25, 32)
            row.ZIndex = 10
            row.Parent = BossListContainer
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

            local pickBtn = Instance.new("TextButton")
            pickBtn.Size = UDim2.new(1, -44, 1, 0)
            pickBtn.Position = UDim2.new(0, 4, 0, 0)
            pickBtn.BackgroundTransparency = 1
            pickBtn.Text = "[BOSS] " .. bossName
            pickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            pickBtn.Font = Enum.Font.GothamBold
            pickBtn.TextSize = 10
            pickBtn.TextXAlignment = Enum.TextXAlignment.Left
            pickBtn.TextTruncate = Enum.TextTruncate.AtEnd
            pickBtn.ZIndex = 11
            pickBtn.Parent = row

            pickBtn.MouseButton1Click:Connect(function()
                if Config.SelectedBosses[bossName] then
                    Config.SelectedBosses[bossName] = nil
                else
                    Config.SelectedBosses[bossName] = true
                end
                AutoSaveTrigger()
                UpdateBossUIList()
                UpdateSavedBossesUIList()
            end)

            local saveBtn = Instance.new("TextButton")
            saveBtn.Size = UDim2.new(0, 36, 0, 18)
            saveBtn.Position = UDim2.new(1, -39, 0.5, -9)
            saveBtn.BackgroundColor3 = Config.SavedBosses[bossName] and Color3.fromRGB(65, 75, 95) or Color3.fromRGB(40, 150, 85)
            saveBtn.Text = Config.SavedBosses[bossName] and "Đã lưu" or "Lưu"
            saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            saveBtn.Font = Enum.Font.GothamBold
            saveBtn.TextSize = 8
            saveBtn.ZIndex = 11
            saveBtn.Parent = row
            Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 4)

            saveBtn.MouseButton1Click:Connect(function()
                if typeof(pos) == "Vector3" then
                    Config.SavedBosses[bossName] = {x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z)}
                    SaveEntitiesToFile()
                    Notify("Đã Lưu Boss", bossName, "💾")
                    UpdateBossUIList()
                    UpdateSavedBossesUIList()
                end
            end)
        end

        BossListContainer.CanvasSize = UDim2.new(0, 0, 0, BossListLayout.AbsoluteContentSize.Y)
    end

    function UpdateSavedBossesUIList()
        for _, child in pairs(SavedBossContainer:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        local count = 0
        for bossName, coord in pairs(Config.SavedBosses) do
            count = count + 1
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 26)
            row.BackgroundColor3 = Config.SelectedBosses[bossName] and Color3.fromRGB(190, 60, 60) or Color3.fromRGB(26, 30, 42)
            row.ZIndex = 10
            row.Parent = SavedBossContainer
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

            local pickBtn = Instance.new("TextButton")
            pickBtn.Size = UDim2.new(1, -68, 1, 0)
            pickBtn.Position = UDim2.new(0, 4, 0, 0)
            pickBtn.BackgroundTransparency = 1
            pickBtn.Text = bossName
            pickBtn.TextColor3 = Color3.fromRGB(255, 240, 240)
            pickBtn.Font = Enum.Font.GothamBold
            pickBtn.TextSize = 10
            pickBtn.TextXAlignment = Enum.TextXAlignment.Left
            pickBtn.TextTruncate = Enum.TextTruncate.AtEnd
            pickBtn.ZIndex = 11
            pickBtn.Parent = row

            pickBtn.MouseButton1Click:Connect(function()
                if Config.SelectedBosses[bossName] then
                    Config.SelectedBosses[bossName] = nil
                else
                    Config.SelectedBosses[bossName] = true
                    if type(coord) == "table" and coord.x then
                        Config.BossDataCache[bossName] = Vector3.new(coord.x, coord.y, coord.z)
                    end
                end
                AutoSaveTrigger()
                UpdateSavedBossesUIList()
                UpdateBossUIList()
            end)

            local teleBtn = Instance.new("TextButton")
            teleBtn.Size = UDim2.new(0, 30, 0, 18)
            teleBtn.Position = UDim2.new(1, -64, 0.5, -9)
            teleBtn.BackgroundColor3 = Color3.fromRGB(45, 100, 200)
            teleBtn.Text = "Tele"
            teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            teleBtn.Font = Enum.Font.GothamBold
            teleBtn.TextSize = 8
            teleBtn.ZIndex = 11
            teleBtn.Parent = row
            Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

            teleBtn.MouseButton1Click:Connect(function()
                if type(coord) == "table" and coord.x then
                    TeleportToPos(Vector3.new(coord.x, coord.y + 5, coord.z))
                    Notify("Teleport Boss", "Đã tới tọa độ lưu của " .. bossName, "⚡")
                end
            end)

            local delBtn = Instance.new("TextButton")
            delBtn.Size = UDim2.new(0, 28, 0, 18)
            delBtn.Position = UDim2.new(1, -31, 0.5, -9)
            delBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
            delBtn.Text = "Xóa"
            delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 8
            delBtn.ZIndex = 11
            delBtn.Parent = row
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)

            delBtn.MouseButton1Click:Connect(function()
                Config.SavedBosses[bossName] = nil
                Config.SelectedBosses[bossName] = nil
                SaveEntitiesToFile()
                AutoSaveTrigger()
                UpdateSavedBossesUIList()
                UpdateBossUIList()
                Notify("Đã Xóa Boss", bossName, "🗑️")
            end)
        end

        if count == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, -4, 0, 24)
            empty.BackgroundTransparency = 1
            empty.Text = "  Chưa có Boss nào được lưu."
            empty.TextColor3 = Color3.fromRGB(150, 160, 180)
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 10
            empty.TextXAlignment = Enum.TextXAlignment.Left
            empty.ZIndex = 10
            empty.Parent = SavedBossContainer
        end

        SavedBossContainer.CanvasSize = UDim2.new(0, 0, 0, SavedBossLayout.AbsoluteContentSize.Y)
    end
end

-- =========================================================
-- [ TAB (V17): PLAYERS - QUÉT, TELE, BAY THEO, DÍ THEO & ESP ]
-- =========================================================
local UpdatePlayerUIList
do
    local PlayerScanCard = CreateCard(PlayersLeft, "Quét & Chọn Người Chơi", "🎯")
    local PlayerListContainer, PlayerListLayout, PlayerWrap = CreateDropdown(PlayerScanCard, "Người Chơi: Chưa Chọn")

    function UpdatePlayerUIList()
        for _, child in pairs(PlayerListContainer:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end

        local allPlayers = Players:GetPlayers()
        local otherCount = 0

        for _, plr in ipairs(allPlayers) do
            if plr ~= LocalPlayer then
                otherCount = otherCount + 1
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, -4, 0, 24)
                btn.BackgroundColor3 = (Config.SelectedPlayer == plr.Name) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)

                local displayText = plr.Name
                if plr.DisplayName and plr.DisplayName ~= plr.Name then
                    displayText = plr.DisplayName .. " (@" .. plr.Name .. ")"
                end

                btn.Text = "  👤 " .. displayText
                btn.TextColor3 = Color3.fromRGB(230, 240, 255)
                btn.Font = Enum.Font.GothamSemibold
                btn.TextSize = 10
                btn.TextXAlignment = Enum.TextXAlignment.Left
                btn.ZIndex = 10
                btn.Parent = PlayerListContainer
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

                btn.MouseButton1Click:Connect(function()
                    if Config.SelectedPlayer == plr.Name then
                        Config.SelectedPlayer = nil
                        btn.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
                        local headerBtn = PlayerWrap:FindFirstChildWhichIsA("TextButton")
                        if headerBtn then
                            headerBtn.Text = "  Người Chơi: Chưa Chọn  ▲"
                        end
                    else
                        Config.SelectedPlayer = plr.Name
                        local headerBtn = PlayerWrap:FindFirstChildWhichIsA("TextButton")
                        if headerBtn then
                            headerBtn.Text = "  Người Chơi: " .. plr.Name .. "  ▲"
                        end
                        for _, b in pairs(PlayerListContainer:GetChildren()) do
                            if b:IsA("TextButton") then
                                b.BackgroundColor3 = (b == btn) and Color3.fromRGB(40, 150, 80) or Color3.fromRGB(22, 25, 32)
                            end
                        end
                    end
                end)
            end
        end

        if otherCount == 0 then
            local emptyLbl = Instance.new("TextLabel")
            emptyLbl.Size = UDim2.new(1, -4, 0, 24)
            emptyLbl.BackgroundTransparency = 1
            emptyLbl.Text = "  Không có người chơi khác."
            emptyLbl.TextColor3 = Color3.fromRGB(200, 100, 100)
            emptyLbl.Font = Enum.Font.Gotham
            emptyLbl.TextSize = 10
            emptyLbl.TextXAlignment = Enum.TextXAlignment.Left
            emptyLbl.ZIndex = 10
            emptyLbl.Parent = PlayerListContainer
        end

        PlayerListContainer.CanvasSize = UDim2.new(0, 0, 0, PlayerListLayout.AbsoluteContentSize.Y)
    end

    CreateButton(PlayerScanCard, "🔍 Quét Danh Sách Người Chơi", function()
        UpdatePlayerUIList()
        Notify("Quét Người Chơi", "Đã làm mới danh sách server", "🎯")
    end)

    CreateButton(PlayerScanCard, "⚡ Teleport Đến Người Chơi", function()
        local targetPlr, targetHrp = GetSelectedPlayerTarget()
        if targetPlr and targetHrp then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = targetHrp.CFrame * CFrame.new(0, 3, 0)
                Notify("Teleport Thành Công", "Đã dịch chuyển tới " .. targetPlr.Name, "⚡")
            end
        end
    end)

    local PlayerActionCard = CreateCard(PlayersRight, "Dí Theo & ESP Người Chơi", "👁️")
    CreateToggle(PlayerActionCard, "Tele Dí Theo Người Chơi", "TeleChasePlayer")
    CreateToggle(PlayerActionCard, "Bay Theo Người Chơi (Fly)", "FlyFollowPlayer")
    CreateSlider(PlayerActionCard, "Tốc Độ Bay Theo", 16, 500, 80, "FollowFlySpeed", false)
    CreateToggle(PlayerActionCard, "Bật ESP Người Chơi (Tên & Mét)", "PlayerESP")

    SafeConnect(Players.PlayerAdded, function()
        UpdatePlayerUIList()
    end)

    SafeConnect(Players.PlayerRemoving, function(leavingPlr)
        if Config.SelectedPlayer == leavingPlr.Name then
            Config.SelectedPlayer = nil
            local headerBtn = PlayerWrap:FindFirstChildWhichIsA("TextButton")
            if headerBtn then
                headerBtn.Text = "  Người Chơi: Chưa Chọn  ▼"
            end
        end
        task.defer(UpdatePlayerUIList)
    end)
end

-- =========================================================
-- [ TAB: WORLD TRAVEL (ĐẢO, TỌA ĐỘ, NPC) ]
-- =========================================================
do
    local IslandCard = CreateCard(TravelLeft, "Teleport Đảo (Islands)", "🏝️")
    local IslandContainer, IslandLayout, IslandWrap = CreateDropdown(IslandCard, "Chọn Đảo")

    CreateButton(IslandCard, "🔍 Quét Tìm Đảo/Spawn", function()
        for _, child in pairs(IslandContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        local foundIslands = {}
        local allDescendants = Workspace:GetDescendants()
        for _, obj in ipairs(allDescendants) do
            if obj:IsA("SpawnLocation") then
                local displayName = "Spawn: " .. obj.Name
                if obj.Name == "SpawnLocation" and obj.Parent then
                    displayName = "Spawn: " .. obj.Parent.Name
                end
                table.insert(foundIslands, {Name = displayName, Pos = obj.Position})
            elseif obj:IsA("Model") then
                local lower = obj.Name:lower()
                if lower:match("island") or lower:match("town") or lower:match("sea") or lower:match("village") then
                    local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if p then
                        table.insert(foundIslands, {Name = obj.Name, Pos = p.Position})
                    end
                end
            end
        end

        for _, data in ipairs(foundIslands) do
            local itemFrame = Instance.new("Frame")
            itemFrame.Size = UDim2.new(1, -4, 0, 25)
            itemFrame.BackgroundTransparency = 1
            itemFrame.ZIndex = 10
            itemFrame.Parent = IslandContainer

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(0.65, 0, 1, 0)
            nameLabel.Position = UDim2.new(0, 5, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = data.Name
            nameLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
            nameLabel.Font = Enum.Font.Gotham
            nameLabel.TextSize = 10
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.ZIndex = 10
            nameLabel.Parent = itemFrame

            local teleBtn = Instance.new("TextButton")
            teleBtn.Size = UDim2.new(0, 40, 0, 20)
            teleBtn.Position = UDim2.new(1, -45, 0.5, -10)
            teleBtn.BackgroundColor3 = Color3.fromRGB(45, 90, 180)
            teleBtn.Text = "Tele"
            teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            teleBtn.Font = Enum.Font.GothamBold
            teleBtn.TextSize = 9
            teleBtn.ZIndex = 10
            teleBtn.Parent = itemFrame
            Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

            teleBtn.MouseButton1Click:Connect(function()
                TeleportToPos(data.Pos)
            end)
        end

        IslandContainer.CanvasSize = UDim2.new(0, 0, 0, IslandLayout.AbsoluteContentSize.Y)
        Notify("Quét Đảo Xong", "Tìm thấy " .. tostring(#foundIslands) .. " khu vực", "🏝️")
    end)

    local CoordCard = CreateCard(TravelLeft, "Lưu Tọa Độ (Đổi SV Không Mất)", "📍")

    local function CreateCoordRow(parent, title, configKey)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 28)
        frame.BackgroundTransparency = 1
        frame.ZIndex = 8
        frame.Parent = parent

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(0.5, 0, 1, 0)
        status.Position = UDim2.new(0, 8, 0, 0)
        status.BackgroundTransparency = 1
        status.Font = Enum.Font.GothamSemibold
        status.TextSize = 10
        status.TextXAlignment = Enum.TextXAlignment.Left
        status.ZIndex = 9
        status.Parent = frame

        local function RefreshCoordStatus()
            if Config[configKey] then
                status.Text = title .. ": Đã Lưu"
                status.TextColor3 = Color3.fromRGB(100, 255, 100)
            else
                status.Text = title .. ": Trống"
                status.TextColor3 = Color3.fromRGB(180, 180, 190)
            end
        end
        RefreshCoordStatus()
        table.insert(UIRefreshers, RefreshCoordStatus)

        local saveBtn = Instance.new("TextButton")
        saveBtn.Size = UDim2.new(0, 35, 0, 18)
        saveBtn.Position = UDim2.new(1, -85, 0.5, -9)
        saveBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 80)
        saveBtn.Text = "Lưu"
        saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.TextSize = 9
        saveBtn.ZIndex = 9
        saveBtn.Parent = frame
        Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 4)

        local teleBtn = Instance.new("TextButton")
        teleBtn.Size = UDim2.new(0, 35, 0, 18)
        teleBtn.Position = UDim2.new(1, -45, 0.5, -9)
        teleBtn.BackgroundColor3 = Color3.fromRGB(45, 90, 180)
        teleBtn.Text = "Tele"
        teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        teleBtn.Font = Enum.Font.GothamBold
        teleBtn.TextSize = 9
        teleBtn.ZIndex = 9
        teleBtn.Parent = frame
        Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

        saveBtn.MouseButton1Click:Connect(function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                Config[configKey] = char.HumanoidRootPart.CFrame
                RefreshCoordStatus()
                AutoSaveTrigger()
                Notify("Lưu Tọa Độ", "Đã lưu " .. title, "📍")
            end
        end)

        teleBtn.MouseButton1Click:Connect(function()
            if Config[configKey] then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = Config[configKey]
                end
            end
        end)
    end

    CreateCoordRow(CoordCard, "Tọa Độ 1", "SavedPos1")
    CreateCoordRow(CoordCard, "Tọa Độ 2", "SavedPos2")
    CreateCoordRow(CoordCard, "Tọa Độ 3", "SavedPos3")

    local NpcCard = CreateCard(TravelRight, "Dịch Chuyển NPC", "🧑‍💼")
    local NpcListContainer, NpcListLayout, NpcWrap = CreateDropdown(NpcCard, "Danh Sách NPC")

    CreateButton(NpcCard, "🔍 Quét Đầy Đủ NPC", function()
        for _, child in pairs(NpcListContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        local foundNPCs = {}
        local allDescendants = Workspace:GetDescendants()
        for _, obj in ipairs(allDescendants) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and obj:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(obj) then
                local ln = obj.Name:lower()
                local hasPrompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if ln:match("npc") or ln:match("shop") or ln:match("quest") or ln:match("dealer") or ln:match("vendor") or hasPrompt then
                    table.insert(foundNPCs, {Name = obj.Name, Pos = obj.HumanoidRootPart.Position})
                end
            end
        end

        for _, data in ipairs(foundNPCs) do
            local itemFrame = Instance.new("Frame")
            itemFrame.Size = UDim2.new(1, -4, 0, 25)
            itemFrame.BackgroundTransparency = 1
            itemFrame.ZIndex = 10
            itemFrame.Parent = NpcListContainer

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(0.7, 0, 1, 0)
            nameLabel.Position = UDim2.new(0, 8, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = data.Name
            nameLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
            nameLabel.Font = Enum.Font.Gotham
            nameLabel.TextSize = 10
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.ZIndex = 10
            nameLabel.Parent = itemFrame

            local teleBtn = Instance.new("TextButton")
            teleBtn.Size = UDim2.new(0, 40, 0, 20)
            teleBtn.Position = UDim2.new(1, -45, 0.5, -10)
            teleBtn.BackgroundColor3 = Color3.fromRGB(45, 90, 180)
            teleBtn.Text = "Tele"
            teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            teleBtn.Font = Enum.Font.GothamBold
            teleBtn.TextSize = 9
            teleBtn.ZIndex = 10
            teleBtn.Parent = itemFrame
            Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

            teleBtn.MouseButton1Click:Connect(function()
                TeleportToPos(data.Pos)
            end)
        end

        NpcListContainer.CanvasSize = UDim2.new(0, 0, 0, NpcListLayout.AbsoluteContentSize.Y)
        Notify("Quét NPC Xong", "Tìm thấy " .. tostring(#foundNPCs) .. " NPC", "🧑‍💼")
    end)
end

-- =========================================================
-- [ TAB: EGGS & FRUITS (WITH ESP + AUTO STORE ALL V20 REMOTE) ]
-- =========================================================
local function GetFruits()
    local fruits = {}
    local children = Workspace:GetChildren()
    for _, obj in ipairs(children) do
        if (obj:IsA("Tool") or obj:IsA("Model")) and string.match(obj.Name:lower(), "fruit") then
            local part = nil
            if obj:IsA("Model") then
                part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            else
                part = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
            end

            if part then
                table.insert(fruits, {Obj = obj, Name = obj.Name, Part = part})
            end
        end
    end
    return fruits
end

local function GetEggs()
    if Config.AntiLagFarm and #State.CachedEggs > 0 then
        return State.CachedEggs
    end
    local eggs = {}
    local allDescendants = Workspace:GetDescendants()
    for _, obj in ipairs(allDescendants) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) and obj.Name:lower():match("egg") then
            table.insert(eggs, obj)
        end
    end
    return eggs
end

do
    local StoreCard = CreateCard(ItemLeft, "Auto Store Vật Phẩm (V20 Remote)", "📦")
    CreateToggle(StoreCard, "Tự Động Store All Vật Phẩm", "AutoStoreAll", function(on)
        Notify("Auto Store All", on and ("Tự cất đồ mỗi " .. tostring(Config.AutoStoreDelay) .. "s") or "Đã tắt Auto Store All", "📦")
    end)
    CreateSlider(StoreCard, "Chu Kỳ Store All (Giây)", 1, 60, 5, "AutoStoreDelay", false)
    CreateButton(StoreCard, "📦 Bấm Store All Ngay Lập Tức", function()
        local ok = TriggerStoreAll()
        if ok then
            Notify("Store All", "Đã gửi lệnh cất đồ vào kho!", "✅")
        else
            Notify("Store All", "Không tìm thấy Remote Inventory", "⚠️")
        end
    end, Color3.fromRGB(45, 145, 95))

    local EggCard = CreateCard(ItemLeft, "Cài Đặt Trứng", "🥚")
    CreateToggle(EggCard, "ESP Trứng (Nhìn Xuyên)", "EggESP")
    CreateToggle(EggCard, "Auto Teleport Tới Trứng", "AutoEgg")

    local FruitCard = CreateCard(ItemRight, "Trái Ác Quỷ (Fruits)", "🍎")
    CreateToggle(FruitCard, "Bật ESP Trái Ác Quỷ", "FruitESP")

    local FruitListContainer, FruitListLayout, FruitWrap = CreateDropdown(FruitCard, "Trái Đang Rơi")

    CreateButton(FruitCard, "🔍 Quét Tìm Trái Ác Quỷ", function()
        for _, child in pairs(FruitListContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        local foundFruits = GetFruits()
        if #foundFruits > 0 then
            for _, data in ipairs(foundFruits) do
                local itemFrame = Instance.new("Frame")
                itemFrame.Size = UDim2.new(1, -4, 0, 25)
                itemFrame.BackgroundTransparency = 1
                itemFrame.ZIndex = 10
                itemFrame.Parent = FruitListContainer

                local nameLabel = Instance.new("TextLabel")
                nameLabel.Size = UDim2.new(0.7, 0, 1, 0)
                nameLabel.Position = UDim2.new(0, 8, 0, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Text = data.Name
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
                nameLabel.Font = Enum.Font.GothamSemibold
                nameLabel.TextSize = 10
                nameLabel.TextXAlignment = Enum.TextXAlignment.Left
                nameLabel.ZIndex = 10
                nameLabel.Parent = itemFrame

                local teleBtn = Instance.new("TextButton")
                teleBtn.Size = UDim2.new(0, 40, 0, 20)
                teleBtn.Position = UDim2.new(1, -45, 0.5, -10)
                teleBtn.BackgroundColor3 = Color3.fromRGB(45, 90, 180)
                teleBtn.Text = "Tele"
                teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                teleBtn.Font = Enum.Font.GothamBold
                teleBtn.TextSize = 9
                teleBtn.ZIndex = 10
                teleBtn.Parent = itemFrame
                Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

                teleBtn.MouseButton1Click:Connect(function()
                    TeleportToPos(data.Part.Position)
                end)
            end
        end

        FruitListContainer.CanvasSize = UDim2.new(0, 0, 0, FruitListLayout.AbsoluteContentSize.Y)
        Notify("Quét Trái Ác Quỷ", "Tìm thấy " .. tostring(#foundFruits) .. " trái trên map", "🍎")
    end)
end

-- =========================================================
-- [ TAB: PLAYER MODS ]
-- =========================================================
do
    local PlayerCard = CreateCard(PlayerLeft, "Nhân Vật", "🏃")
    CreateToggle(PlayerCard, "Bật Tốc Độ Chạy", "WalkSpeedEnabled")
    CreateSlider(PlayerCard, "Tốc Độ", 16, 300, 50, "WalkSpeed", false)
    CreateToggle(PlayerCard, "Bật Sức Bật (Nhảy)", "JumpPowerEnabled")
    CreateSlider(PlayerCard, "Sức Bật", 50, 500, 100, "JumpPower", false)
    CreateToggle(PlayerCard, "Nhảy Vô Hạn", "InfJump")
    CreateToggle(PlayerCard, "Đi Trên Mặt Nước", "WalkOnWater")

    local MoveCard = CreateCard(PlayerRight, "Bay & Noclip", "🕊️")
    CreateToggle(MoveCard, "Xuyên Tường (Noclip)", "Noclip")
    CreateToggle(MoveCard, "Bay Tự Do (Fly)", "Fly")
    CreateSlider(MoveCard, "Tốc Độ Bay", 16, 500, 50, "FlySpeed", false)

    local FishCard = CreateCard(PlayerRight, "Câu Cá Tự Động", "🎣")
    CreateToggle(FishCard, "Bật Auto Câu Cá", "AutoFishing")
end

-- =========================================================
-- [ TAB: FPS BOOST - XÓA MAP, HIỆU ỨNG & FIX LAG ]
-- =========================================================
do
    local BoostMainCard = CreateCard(BoostLeft, "Tối Ưu Hiệu Năng (FPS Boost)", "🚀")

    local _, updEff = CreateToggle(BoostMainCard, "Xóa Hiệu Ứng (Lửa, Khói, Hạt, Trail)", "BoostFPS_Effects", function(on)
        if on then
            task.spawn(RunFullFPSBoostScan)
            Notify("Đã Tắt Hiệu Ứng", "Loại bỏ Particle, Fire, Smoke, Trail", "✨")
        end
    end)

    local _, updTex = CreateToggle(BoostMainCard, "Xóa Texture & Decal (SmoothPlastic)", "BoostFPS_Textures", function(on)
        if on then
            task.spawn(RunFullFPSBoostScan)
            Notify("Xóa Texture Xong", "Đã đưa bề mặt map về nhựa trơn", "🧱")
        end
    end)

    local _, updDec = CreateToggle(BoostMainCard, "Ẩn Chi Tiết Map (Cây, Lá, Cỏ, Mây)", "BoostFPS_HideDecor", function(on)
        if on then
            task.spawn(RunFullFPSBoostScan)
            Notify("Ẩn Chi Tiết Map", "Đã ẩn cây cối & trang trí giữ nguyên sàn", "🌳")
        end
    end)

    local _, updShd = CreateToggle(BoostMainCard, "Tắt Đổ Bóng & Hiệu Ứng Ánh Sáng", "BoostFPS_NoShadow", function(on)
        if on then
            ApplyLightingBoost()
            Notify("Tắt Đổ Bóng", "Đã hạ ánh sáng & nước về mức nhẹ nhất", "☀️")
        end
    end)

    local _, updAuto = CreateToggle(BoostMainCard, "Tự Dọn Hiệu Ứng Mới Sinh Ra", "BoostFPS_AutoClean")

    CreateButton(BoostMainCard, "🔥 KÍCH HOẠT SIÊU BOOST FPS (ALL)", function()
        Config.BoostFPS_Effects = true
        Config.BoostFPS_Textures = true
        Config.BoostFPS_HideDecor = true
        Config.BoostFPS_NoShadow = true
        Config.BoostFPS_AutoClean = true
        updEff()
        updTex()
        updDec()
        updShd()
        updAuto()
        AutoSaveTrigger()
        Notify("Siêu Boost FPS", "Đang dọn toàn bộ map & hiệu ứng...", "🔥")
        task.spawn(function()
            RunFullFPSBoostScan()
            Notify("Hoàn Tất Siêu Boost", "Đã xóa hiệu ứng, texture & chi tiết map!", "✅")
        end)
    end, Color3.fromRGB(200, 75, 55))

    local AfkCard = CreateCard(BoostRight, "Chống Lag Farm & AFK", "🛡️")
    CreateToggle(AfkCard, "Chống Lag Khi Farm (Cache Thông Minh)", "AntiLagFarm")

    CreateToggle(AfkCard, "Màn Hình Đen AFK (Giảm 90% GPU)", "BoostFPS_BlackScreen", function(on)
        BlackScreen.Visible = on
        pcall(function()
            RunService:Set3dRenderingEnabled(not on)
        end)
        if on then
            Notify("Màn Hình Đen AFK", "Đã tạm tắt render 3D để mát máy", "🌙")
        else
            Notify("Khôi Phục Hiển Thị", "Đã bật lại đồ họa 3D", "☀️")
        end
    end)

    CreateButton(AfkCard, "🧹 Dọn Rác Bộ Nhớ & Quét Lại Boost", function()
        task.spawn(function()
            RunFullFPSBoostScan()
            pcall(function()
                collectgarbage("collect")
            end)
            Notify("Đã Dọn Bộ Nhớ", "Hoàn tất làm sạch hiệu ứng & RAM", "🧹")
        end)
    end, Color3.fromRGB(45, 130, 175))
end

-- =========================================================
-- [ LOGIC HIỂN THỊ ESP TRỨNG, TRÁI ÁC QUỶ & NGƯỜI CHƠI ]
-- =========================================================
State.EspFolder = Instance.new("Folder")
State.EspFolder.Name = "YuiHuB_ESP_Folder"
State.EspFolder.Parent = targetParent

local espCache = {}

SafeConnect(RunService.Heartbeat, function()
    local now = tick()
    if Config.AntiLagFarm and (now - State.LastEspUpdate < 0.15) then
        return
    end
    State.LastEspUpdate = now

    if not (Config.EggESP or Config.FruitESP or Config.PlayerESP) then
        for obj, cache in pairs(espCache) do
            cache.Gui:Destroy()
            espCache[obj] = nil
        end
        return
    end

    local currentTargets = {}
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if hrp then
        if Config.EggESP then
            local allEggs = GetEggs()
            for _, egg in ipairs(allEggs) do
                if egg and egg.Parent then
                    local part = egg:IsA("Model") and (egg.PrimaryPart or egg:FindFirstChildWhichIsA("BasePart")) or egg
                    if part then
                        currentTargets[egg] = {
                            Part = part,
                            Name = "🥚 " .. egg.Name,
                            Color = Color3.fromRGB(255, 200, 50)
                        }
                    end
                end
            end
        end

        if Config.FruitESP then
            local allFruits = GetFruits()
            for _, data in ipairs(allFruits) do
                currentTargets[data.Obj] = {
                    Part = data.Part,
                    Name = "🍎 " .. data.Name,
                    Color = Color3.fromRGB(100, 255, 100)
                }
            end
        end

        if Config.PlayerESP then
            local allPlayers = Players:GetPlayers()
            for _, plr in ipairs(allPlayers) do
                if plr ~= LocalPlayer then
                    local plrChar = plr.Character
                    if plrChar then
                        local plrHrp = plrChar:FindFirstChild("HumanoidRootPart")
                        local plrHum = plrChar:FindFirstChild("Humanoid")
                        if plrHrp and plrHum and plrHum.Health > 0 then
                            local espColor = (Config.SelectedPlayer == plr.Name) and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(0, 220, 255)
                            currentTargets[plrHrp] = {
                                Part = plrHrp,
                                Name = "🎯 " .. plr.Name,
                                Color = espColor,
                                StudsOffset = Vector3.new(0, 3.5, 0)
                            }
                        end
                    end
                end
            end
        end

        for obj, data in pairs(currentTargets) do
            local dist = (hrp.Position - data.Part.Position).Magnitude

            if not espCache[obj] then
                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 180, 0, 40)
                bb.AlwaysOnTop = true
                bb.Adornee = data.Part
                if data.StudsOffset then
                    bb.StudsOffset = data.StudsOffset
                end

                local txt = Instance.new("TextLabel")
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.TextColor3 = data.Color
                txt.TextStrokeTransparency = 0
                txt.Font = Enum.Font.GothamBold
                txt.TextSize = 11
                txt.Parent = bb

                bb.Parent = State.EspFolder
                espCache[obj] = {Gui = bb, Text = txt}
            else
                espCache[obj].Text.TextColor3 = data.Color
            end

            espCache[obj].Text.Text = string.format("%s [%d m]", data.Name, math.floor(dist))
        end
    end

    for obj, cache in pairs(espCache) do
        if not currentTargets[obj] or not obj.Parent then
            cache.Gui:Destroy()
            espCache[obj] = nil
        end
    end
end)

-- =========================================================
-- [ CẬP NHẬT FPS / PING & TRẠNG THÁI TRÊN UI ]
-- =========================================================
do
    local frameCounter = 0
    local lastFpsTime = tick()

    SafeConnect(RunService.RenderStepped, function()
        frameCounter = frameCounter + 1
        local now = tick()
        if now - lastFpsTime >= 0.5 then
            local fps = math.floor(frameCounter / (now - lastFpsTime))
            frameCounter = 0
            lastFpsTime = now

            local pingVal = 0
            pcall(function()
                pingVal = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)

            FpsPingLabel.Text = string.format("⚡ FPS: %d  |  📶 %dms", fps, pingVal)
            if fps >= 45 then
                FpsPingLabel.TextColor3 = Color3.fromRGB(115, 235, 155)
            elseif fps >= 25 then
                FpsPingLabel.TextColor3 = Color3.fromRGB(250, 210, 95)
            else
                FpsPingLabel.TextColor3 = Color3.fromRGB(255, 105, 105)
            end

            if State.isHealing then
                StatusDot.BackgroundColor3 = Color3.fromRGB(255, 190, 60)
                StatusText.Text = State.currentTargetName
                StatusText.TextColor3 = Color3.fromRGB(255, 230, 150)
            elseif State.isDodging then
                StatusDot.BackgroundColor3 = Color3.fromRGB(90, 200, 255)
                StatusText.Text = "Né Hitbox..."
                StatusText.TextColor3 = Color3.fromRGB(170, 230, 255)
            elseif State.activelyFarming or State.activelyChasing then
                StatusDot.BackgroundColor3 = Color3.fromRGB(70, 235, 130)
                StatusText.Text = State.currentTargetName
                StatusText.TextColor3 = Color3.fromRGB(220, 255, 230)
            else
                StatusDot.BackgroundColor3 = Color3.fromRGB(120, 130, 150)
                StatusText.Text = "Đang nghỉ"
                StatusText.TextColor3 = Color3.fromRGB(175, 185, 205)
            end
        end
    end)
end

-- Khởi tạo danh sách UI từ dữ liệu đã Auto Load
UpdatePlayerUIList()
if UpdateSavedBossesUIList then UpdateSavedBossesUIList() end
if UpdateSavedMobsUIList then UpdateSavedMobsUIList() end
if UpdateBossUIList then UpdateBossUIList() end
if UpdateMobUIList then UpdateMobUIList() end
SwitchTab("Overview")

-- Tự động chạy FPS Boost nếu đã bật trong file lưu cũ
if Config.BoostFPS_Effects or Config.BoostFPS_Textures or Config.BoostFPS_HideDecor or Config.BoostFPS_NoShadow then
    task.spawn(RunFullFPSBoostScan)
end

-- Logic Mở/Đóng Giao Diện
ToggleButton.MouseButton1Click:Connect(function()
    Config.MenuOpen = not Config.MenuOpen
    if Config.MenuOpen then
        MainFrame.Visible = true
        local targetH = isMinimized and 42 or 380
        MainFrame.Size = UDim2.new(0, 560, 0, math.max(36, targetH - 30))
        TweenService:Create(MainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 600, 0, targetH)
        }):Play()
    else
        local closeTw = TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 560, 0, 20)
        })
        closeTw:Play()
        closeTw.Completed:Connect(function()
            if not Config.MenuOpen then
                MainFrame.Visible = false
            end
        end)
    end
end)

-- =========================================================
-- [ LUỒNG V20: AUTO STORE ALL (REMOTE) & AUTO BIẾN HÌNH ]
-- =========================================================
task.spawn(function()
    while ScriptRunning do
        if Config.AutoStoreAll then
            pcall(TriggerStoreAll)
            task.wait(math.max(1, Config.AutoStoreDelay))
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    while ScriptRunning do
        if Config.AutoTransform and not State.isHealing then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if char and hum and hum.Health > 0 then
                if not IsCharacterTransformed(char) then
                    local keyEnum = Enum.KeyCode[Config.TransformKey]
                    if keyEnum then
                        PressKeyClean(keyEnum)
                        task.wait(2.0)
                    else
                        task.wait(0.5)
                    end
                else
                    task.wait(0.5)
                end
            else
                task.wait(0.5)
            end
        else
            task.wait(0.4)
        end
    end
end)

-- =========================================================
-- [ HỆ THỐNG AUTO ĐỔI VŨ KHÍ TỰ ĐỘNG - 5 SLOT ]
-- =========================================================
local lastSwapTime = tick()
local currentWeaponSlot = 1

SafeConnect(RunService.Heartbeat, function()
    if not Config.AutoSwapWeapons then
        return
    end
    if Config.EquipMultipleWeapons then
        return
    end

    local currentTime = tick()
    local currentDelay = Config["Delay" .. currentWeaponSlot]

    if currentTime - lastSwapTime >= currentDelay then
        lastSwapTime = currentTime

        local startingSlot = currentWeaponSlot
        repeat
            currentWeaponSlot = currentWeaponSlot + 1
            if currentWeaponSlot > 5 then
                currentWeaponSlot = 1
            end

            local wName = Config["WeaponSlot" .. currentWeaponSlot]
            if wName ~= "" and wName ~= "None" then
                break
            end
        until currentWeaponSlot == startingSlot

        local nextWeapon = Config["WeaponSlot" .. currentWeaponSlot]
        if nextWeapon ~= "" and nextWeapon ~= "None" then
            local char = LocalPlayer.Character
            local backpack = LocalPlayer:FindFirstChild("Backpack")

            if char and backpack then
                for _, tool in ipairs(char:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name ~= nextWeapon then
                        tool.Parent = backpack
                    end
                end

                local newTool = backpack:FindFirstChild(nextWeapon)
                if newTool then
                    newTool.Parent = char
                end
            end
        end
    end
end)

-- =========================================================
-- [ CORE FARMING LOGIC + AUTO NÉ HITBOX (V20) ]
-- =========================================================
local function GetOffsetCFrame(baseCFrame)
    local dist = Config.Distance

    if Config.FarmPosition == "Trên đầu" then
        return baseCFrame * CFrame.new(0, dist, 0) * CFrame.Angles(math.rad(-90), 0, 0)
    elseif Config.FarmPosition == "Đằng sau" then
        return baseCFrame * CFrame.new(0, 0, dist)
    elseif Config.FarmPosition == "Đằng trước" then
        return baseCFrame * CFrame.new(0, 0, -dist)
    elseif Config.FarmPosition == "Dưới chân" then
        return baseCFrame * CFrame.new(0, -dist, 0) * CFrame.Angles(math.rad(90), 0, 0)
    end

    return baseCFrame * CFrame.new(0, dist, 0)
end

-- V20: Tính toán vị trí đánh hoặc né hitbox theo chu kỳ
local function ApplyDodgeIfActive(enemyCFrame)
    if not Config.AutoDodge then
        State.isDodging = false
        return GetOffsetCFrame(enemyCFrame)
    end

    local now = tick()
    if State.isDodging then
        if now >= State.dodgeEndTime then
            State.isDodging = false
            State.lastDodgeTime = now
            return GetOffsetCFrame(enemyCFrame)
        end
        -- Né lên cao + lùi ra xa khỏi hitbox quái/boss
        local d = Config.DodgeDistance
        return CFrame.new(enemyCFrame.Position + Vector3.new(d * 0.5, d * 0.75, d * 0.5))
    else
        if now - State.lastDodgeTime >= Config.DodgeInterval then
            State.isDodging = true
            State.dodgeEndTime = now + Config.DodgeDuration
            local d = Config.DodgeDistance
            return CFrame.new(enemyCFrame.Position + Vector3.new(d * 0.5, d * 0.75, d * 0.5))
        end
        return GetOffsetCFrame(enemyCFrame)
    end
end

local function GetEnemySourceList()
    if Config.AntiLagFarm then
        return State.CachedEnemies
    end
    return Workspace:GetDescendants()
end

local function GetNearbyIslandTarget()
    local char = LocalPlayer.Character
    if not char then
        return nil
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return nil
    end

    local myPos = hrp.Position
    local originPos = myPos

    if Config.LockIslandOrigin then
        if not Config.IslandOriginPos then
            Config.IslandOriginPos = myPos
        end
        originPos = Config.IslandOriginPos
    end

    local maxRange = Config.NearbyRange
    local bestTarget = nil
    local shortestDist = math.huge

    local sourceList = GetEnemySourceList()
    for i = 1, #sourceList do
        local obj = sourceList[i]
        if obj and obj.Parent and obj ~= char and IsAlive(obj) then
            local valid = Config.AntiLagFarm or IsValidEnemyModel(obj)
            if valid then
                local root = obj:FindFirstChild("HumanoidRootPart")
                if root then
                    local distFromOrigin = (root.Position - originPos).Magnitude
                    if distFromOrigin <= maxRange then
                        local distFromMe = (root.Position - myPos).Magnitude
                        if distFromMe < shortestDist then
                            shortestDist = distFromMe
                            bestTarget = obj
                        end
                    end
                end
            end
        end
    end

    return bestTarget
end

local function GetBestMobTarget()
    local bestTarget = nil
    local highestLevel = -1
    local shortestDist = math.huge

    local char = LocalPlayer.Character
    local myPos = Vector3.new(0, 0, 0)

    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            myPos = hrp.Position
        end
    end

    local sourceList = GetEnemySourceList()
    for i = 1, #sourceList do
        local obj = sourceList[i]
        if obj and obj:IsA("Model") and IsAlive(obj) and obj ~= char then
            if Config.SelectedMobs[obj.Name] then
                if not string.match(obj.Name:lower(), "boss$") then
                    local levelString = obj.Name:match("%d+")
                    local level = levelString and tonumber(levelString) or 1

                    local root = obj:FindFirstChild("HumanoidRootPart")
                    if root then
                        local dist = (root.Position - myPos).Magnitude
                        if level > highestLevel then
                            highestLevel = level
                            shortestDist = dist
                            bestTarget = obj
                        elseif level == highestLevel and dist < shortestDist then
                            shortestDist = dist
                            bestTarget = obj
                        end
                    end
                end
            end
        end
    end

    return bestTarget
end

local function GetSavedOrCachedBossPos(bossName)
    if Config.BossDataCache[bossName] then
        return Config.BossDataCache[bossName]
    end
    local saved = Config.SavedBosses[bossName]
    if type(saved) == "table" and saved.x and saved.y and saved.z then
        return Vector3.new(saved.x, saved.y, saved.z)
    end
    return nil
end

local function GetSavedOrCachedMobPos(mobName)
    if Config.MobDataCache[mobName] then
        return Config.MobDataCache[mobName]
    end
    local saved = Config.SavedMobs[mobName]
    if type(saved) == "table" and saved.x and saved.y and saved.z then
        return Vector3.new(saved.x, saved.y, saved.z)
    end
    return nil
end

local function TeleportTo(targetCFrame)
    local char = LocalPlayer.Character
    if not char then
        return
    end

    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return
    end

    local hum = char:FindFirstChild("Humanoid")
    if hum and hum.Health <= 0 then
        return
    end

    if Config.MovementMode == "Teleport" or State.isDodging then
        if State.currentTween then
            State.currentTween:Cancel()
            State.currentTween = nil
            State.isTweening = false
        end
        rootPart.CFrame = targetCFrame
    else
        local dist = (rootPart.Position - targetCFrame.Position).Magnitude
        if dist > 15 then
            if not State.isTweening then
                State.isTweening = true
                if State.currentTween then
                    State.currentTween:Cancel()
                end

                local tweenInfo = TweenInfo.new(Config.TweenDuration, Enum.EasingStyle.Linear)
                State.currentTween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetCFrame})
                State.currentTween:Play()

                State.currentTween.Completed:Connect(function()
                    State.isTweening = false
                end)
            end
        else
            State.isTweening = false
            if State.currentTween then
                State.currentTween:Cancel()
                State.currentTween = nil
            end
            rootPart.CFrame = targetCFrame
        end
    end
end

-- =========================================================
-- [ CƠ CHẾ EQUIP WEAPONS ĐA VŨ KHÍ (V16) ]
-- =========================================================
local function EquipWeaponsFast()
    local now = tick()
    if Config.AntiLagFarm and (now - State.LastEquipCheck < 0.15) then
        return
    end
    State.LastEquipCheck = now

    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then
        return
    end

    if Config.EquipMultipleWeapons then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and not Config.MultiSelectedWeapons[tool.Name] then
                tool.Parent = backpack
            end
        end
        for wName, isSelected in pairs(Config.MultiSelectedWeapons) do
            if isSelected then
                local tBp = backpack:FindFirstChild(wName)
                if tBp then
                    tBp.Parent = char
                end
            end
        end
        return
    end

    if Config.AutoSwapWeapons then
        return
    end

    local primaryWeapon = Config.WeaponSlot1
    if primaryWeapon ~= "" and primaryWeapon ~= "None" then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name ~= primaryWeapon then
                tool.Parent = backpack
            end
        end

        local toolInBp = backpack:FindFirstChild(primaryWeapon)
        if toolInBp then
            toolInBp.Parent = char
        end
    end
end

-- =========================================================
-- [ FAST ATTACK SIÊU TỐC - ĐÁNH MAX SPEED KO DELAY ]
-- =========================================================
SafeConnect(RunService.RenderStepped, function()
    if State.isHealing or State.isDodging then
        return
    end
    if not (Config.FastAttack or Config.AutoAttack) then
        return
    end

    local char = LocalPlayer.Character
    if not char then
        return
    end

    EquipWeaponsFast()

    local children = char:GetChildren()
    for i = 1, #children do
        local tool = children[i]
        if tool:IsA("Tool") then
            if Config.FastAttack then
                for j = 1, 5 do
                    tool:Activate()
                end
            else
                tool:Activate()
            end
        end
    end
end)

-- =========================================================
-- [ AUTO SKILL V19/V20: BẤM TUẦN TỰ CHỐNG KẸT PHÍM ]
-- =========================================================
task.spawn(function()
    local skillOrder = {
        {"AutoSkillZ", Enum.KeyCode.Z},
        {"AutoSkillX", Enum.KeyCode.X},
        {"AutoSkillC", Enum.KeyCode.C},
        {"AutoSkillV", Enum.KeyCode.V},
        {"AutoSkillB", Enum.KeyCode.B},
        {"AutoSkillN", Enum.KeyCode.N},
        {"AutoSkillE", Enum.KeyCode.E},
        {"AutoSkillF", Enum.KeyCode.F},
        {"AutoSkillT", Enum.KeyCode.T},
        {"AutoSkillJ", Enum.KeyCode.J}
    }

    while ScriptRunning do
        local canUseSkill = (not State.isHealing)
            and (not State.isDodging)
            and (State.activelyFarming or State.activelyChasing)
            and (Config.AutoFarm or Config.AutoFarmNearby or Config.AutoBoss or Config.FarmAllBosses or Config.TeleChasePlayer or Config.FlyFollowPlayer)

        if canUseSkill then
            local usedAny = false
            for _, info in ipairs(skillOrder) do
                if not ScriptRunning or State.isHealing or State.isDodging then
                    break
                end
                if Config[info[1]] then
                    local skipTransformKey = Config.AutoTransform
                        and (info[2] == Enum.KeyCode[Config.TransformKey])
                        and IsCharacterTransformed(LocalPlayer.Character)

                    if not skipTransformKey then
                        PressKeyClean(info[2])
                        usedAny = true
                        task.wait(0.15)
                    end
                end
            end
            if not usedAny then
                task.wait(0.2)
            end
        else
            task.wait(0.2)
        end
    end
end)

-- =========================================================
-- [ VÒNG LẶP DI CHUYỂN CHÍNH: SAFE MODE / DÍ PLAYER / QUANH ĐẢO / BOSS / EGG / MOB ]
-- =========================================================
SafeConnect(RunService.Heartbeat, function()
    local char = LocalPlayer.Character
    if not char then
        State.activelyFarming = false
        State.activelyChasing = false
        State.isHealing = false
        State.isDodging = false
        State.safeAnchorPos = nil
        State.currentTargetName = "Đang nghỉ"
        return
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        State.activelyFarming = false
        State.activelyChasing = false
        State.isHealing = false
        State.isDodging = false
        State.safeAnchorPos = nil
        State.currentTargetName = "Đang nghỉ"
        return
    end

    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid and humanoid.Health <= 0 then
        State.activelyFarming = false
        State.activelyChasing = false
        State.isHealing = false
        State.isDodging = false
        State.safeAnchorPos = nil
        State.currentTargetName = "Đang hồi sinh..."
        if State.isTweening and State.currentTween then
            State.currentTween:Cancel()
            State.currentTween = nil
            State.isTweening = false
        end
        if State.followBv then
            State.followBv:Destroy()
            State.followBv = nil
        end
        if State.followBg then
            State.followBg:Destroy()
            State.followBg = nil
        end
        return
    end

    -- ƯU TIÊN SỐ 1: SAFE MODE (BAY LÊN CAO HỒI MÁU KHI YẾU)
    if Config.SafeMode and humanoid and humanoid.MaxHealth > 0 then
        local hpPercent = (humanoid.Health / humanoid.MaxHealth) * 100
        if not State.isHealing and hpPercent <= Config.SafeLowHP then
            State.isHealing = true
            State.isDodging = false
            State.safeAnchorPos = Vector3.new(hrp.Position.X, hrp.Position.Y + Config.SafeHeight, hrp.Position.Z)
            Notify("Safe Mode Kích Hoạt", string.format("Máu còn %d%% - Bay lên cao hồi máu!", math.floor(hpPercent)), "🛡️")
        elseif State.isHealing and hpPercent >= Config.SafeHighHP then
            State.isHealing = false
            State.safeAnchorPos = nil
            Notify("Hồi Máu Xong", string.format("Đạt %d%% HP - Quay lại chiến đấu!", math.floor(hpPercent)), "⚔️")
        end

        if State.isHealing then
            State.activelyFarming = false
            State.activelyChasing = false
            State.currentTargetName = string.format("Hồi máu: %d%%/%d%%", math.floor(hpPercent), Config.SafeHighHP)
            if State.currentTween then
                State.currentTween:Cancel()
                State.currentTween = nil
                State.isTweening = false
            end
            if State.followBv then
                State.followBv:Destroy()
                State.followBv = nil
            end
            if State.followBg then
                State.followBg:Destroy()
                State.followBg = nil
            end
            if humanoid then
                humanoid:ChangeState(11)
            end
            if not State.safeAnchorPos then
                State.safeAnchorPos = Vector3.new(hrp.Position.X, hrp.Position.Y + Config.SafeHeight, hrp.Position.Z)
            end
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.CFrame = CFrame.new(State.safeAnchorPos)
            return
        end
    else
        State.isHealing = false
        State.safeAnchorPos = nil
    end

    -- ƯU TIÊN TELE DÍ THEO NGƯỜI CHƠI
    if Config.TeleChasePlayer then
        local targetPlr, targetHrp = GetSelectedPlayerTarget()
        if targetPlr and targetHrp then
            State.activelyChasing = true
            State.activelyFarming = false
            State.isDodging = false
            State.currentTargetName = "Dí: " .. targetPlr.Name
            if State.followBv then
                State.followBv:Destroy()
                State.followBv = nil
            end
            if State.followBg then
                State.followBg:Destroy()
                State.followBg = nil
            end
            if humanoid then
                humanoid:ChangeState(11)
            end
            local chaseCFrame = GetOffsetCFrame(targetHrp.CFrame)
            TeleportTo(chaseCFrame)
            return
        end
    end

    -- BAY THEO NGƯỜI CHƠI (FLY FOLLOW)
    if Config.FlyFollowPlayer then
        local targetPlr, targetHrp = GetSelectedPlayerTarget()
        if targetPlr and targetHrp then
            State.activelyChasing = true
            State.activelyFarming = false
            State.isDodging = false
            State.currentTargetName = "Bay theo: " .. targetPlr.Name
            if State.currentTween then
                State.currentTween:Cancel()
                State.currentTween = nil
                State.isTweening = false
            end
            if not State.followBv or not State.followBv.Parent then
                State.followBv = Instance.new("BodyVelocity")
                State.followBv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                State.followBv.Parent = hrp

                State.followBg = Instance.new("BodyGyro")
                State.followBg.P = 9e4
                State.followBg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                State.followBg.Parent = hrp
            end

            if humanoid then
                humanoid.PlatformStand = true
            end

            local desiredCFrame = GetOffsetCFrame(targetHrp.CFrame)
            local diff = desiredCFrame.Position - hrp.Position
            local dist = diff.Magnitude

            if dist > 2 then
                local moveSpeed = math.min(Config.FollowFlySpeed, dist * 12)
                State.followBv.Velocity = diff.Unit * moveSpeed
            else
                State.followBv.Velocity = Vector3.new(0, 0, 0)
            end

            State.followBg.CFrame = CFrame.new(hrp.Position, targetHrp.Position)
            return
        end
    end

    State.activelyChasing = false
    if State.followBv then
        State.followBv:Destroy()
        State.followBv = nil
    end
    if State.followBg then
        State.followBg:Destroy()
        State.followBg = nil
    end

    -- FARM TẤT CẢ QUÁI & BOSS XUNG QUANH ĐẢO (GIỚI HẠN BÁN KÍNH)
    if Config.AutoFarmNearby then
        local nearbyEnemy = GetNearbyIslandTarget()
        if nearbyEnemy and IsAlive(nearbyEnemy) then
            State.activelyFarming = true
            State.currentTargetName = "Đảo: " .. nearbyEnemy.Name
            if humanoid then
                humanoid:ChangeState(11)
            end

            local enemyRoot = nearbyEnemy:FindFirstChild("HumanoidRootPart")
            if enemyRoot then
                local targetPos = ApplyDodgeIfActive(enemyRoot.CFrame)
                TeleportTo(targetPos)
            end
            return
        else
            State.isDodging = false
            if Config.LockIslandOrigin and Config.IslandOriginPos then
                local distHome = (hrp.Position - Config.IslandOriginPos).Magnitude
                if distHome > 25 then
                    State.activelyFarming = true
                    State.currentTargetName = "Chờ quái đảo..."
                    if humanoid then
                        humanoid:ChangeState(11)
                    end
                    TeleportTo(CFrame.new(Config.IslandOriginPos + Vector3.new(0, 5, 0)))
                    return
                end
            end
        end
    end

    -- FARM BOSS (HỖ TRỢ CẢ BOSS VỪA QUÉT & BOSS ĐÃ LƯU QUA SERVER)
    local activeBosses = {}
    for name, _ in pairs(Config.SelectedBosses) do
        table.insert(activeBosses, name)
    end

    local bossToFight = nil
    if (Config.AutoBoss or Config.FarmAllBosses) and #activeBosses > 0 then
        local sourceList = GetEnemySourceList()
        for _, bossName in ipairs(activeBosses) do
            local bInst = nil
            for i = 1, #sourceList do
                local obj = sourceList[i]
                if obj and obj:IsA("Model") and obj.Name == bossName and IsAlive(obj) then
                    bInst = obj
                    break
                end
            end

            if bInst then
                bossToFight = bInst
                local index = table.find(activeBosses, bossName)
                Config.CurrentBossIndex = index or 1
                break
            end
        end
    end

    if bossToFight then
        State.activelyFarming = true
        State.currentTargetName = "Boss: " .. bossToFight.Name
        if humanoid then
            humanoid:ChangeState(11)
        end

        Config.LastBossCheck = tick()
        local bossRoot = bossToFight:FindFirstChild("HumanoidRootPart")
        if bossRoot then
            local targetPos = ApplyDodgeIfActive(bossRoot.CFrame)
            TeleportTo(targetPos)
        end
        return
    end

    -- AUTO EGG
    if Config.AutoEgg then
        local eggs = GetEggs()
        local targetEgg = nil

        for _, egg in ipairs(eggs) do
            if egg and egg.Parent then
                if Config.SelectedEggRarity == "Tất cả" then
                    targetEgg = egg
                    break
                else
                    if string.match(egg.Name:lower(), Config.SelectedEggRarity:lower()) then
                        targetEgg = egg
                        break
                    end
                end
            end
        end

        if targetEgg then
            local part = targetEgg:IsA("Model") and (targetEgg.PrimaryPart or targetEgg:FindFirstChildWhichIsA("BasePart")) or targetEgg
            if part then
                State.activelyFarming = true
                State.isDodging = false
                State.currentTargetName = "Trứng: " .. targetEgg.Name
                if humanoid then
                    humanoid:ChangeState(11)
                end

                local targetCFrame = part.CFrame * CFrame.new(0, 3, 0)
                TeleportTo(targetCFrame)
                return
            end
        end
    end

    -- AUTO FARM QUÁI CHỌN (DÙNG ĐƯỢC CẢ TỌA ĐỘ QUÁI ĐÃ LƯU)
    if Config.AutoFarm then
        local targetMob = GetBestMobTarget()

        if targetMob and IsAlive(targetMob) then
            State.activelyFarming = true
            State.currentTargetName = "Quái: " .. targetMob.Name
            if humanoid then
                humanoid:ChangeState(11)
            end

            local mobRoot = targetMob:FindFirstChild("HumanoidRootPart")
            if mobRoot then
                local targetPos = ApplyDodgeIfActive(mobRoot.CFrame)
                TeleportTo(targetPos)
            end
            return
        else
            State.isDodging = false
            local roamingTargetPos = nil

            for selectedMob, _ in pairs(Config.SelectedMobs) do
                local pos = GetSavedOrCachedMobPos(selectedMob)
                if pos then
                    roamingTargetPos = pos
                    break
                end
            end

            if roamingTargetPos then
                State.activelyFarming = true
                State.currentTargetName = "Chờ quái hồi..."
                if humanoid then
                    humanoid:ChangeState(11)
                end

                local waitCFrame = GetOffsetCFrame(CFrame.new(roamingTargetPos))
                TeleportTo(waitCFrame)
                return
            end
        end
    end

    -- CHỜ BOSS HỒI SINH (TỰ LẤY TỌA ĐỘ TỪ DANH SÁCH LƯU CỐ ĐỊNH NẾU CHƯA QUÉT)
    if (Config.AutoBoss or Config.FarmAllBosses) and #activeBosses > 0 then
        State.activelyFarming = true
        State.isDodging = false
        State.currentTargetName = "Chờ Boss..."
        if humanoid then
            humanoid:ChangeState(11)
        end

        if Config.CurrentBossIndex > #activeBosses then
            Config.CurrentBossIndex = 1
        end

        local targetBossName = activeBosses[Config.CurrentBossIndex]
        local savedPos = GetSavedOrCachedBossPos(targetBossName)

        if savedPos then
            local waitCFrame = GetOffsetCFrame(CFrame.new(savedPos))
            TeleportTo(waitCFrame)

            local timeDiff = tick() - Config.LastBossCheck
            if timeDiff >= Config.BossWaitTime then
                Config.LastBossCheck = tick()
                Config.CurrentBossIndex = Config.CurrentBossIndex + 1
            end
        else
            Config.CurrentBossIndex = Config.CurrentBossIndex + 1
        end
        return
    end

    State.activelyFarming = false
    State.isDodging = false
    State.currentTargetName = "Đang nghỉ"
end)

-- =========================================================
-- [ PLAYER MODS LOGIC (TỐI ƯU CACHE NOCLIP CHỐNG LAG) ]
-- =========================================================
State.waterPlatform = Instance.new("Part")
State.waterPlatform.Size = Vector3.new(8, 1, 8)
State.waterPlatform.Transparency = 1
State.waterPlatform.Anchored = true
State.waterPlatform.CanCollide = true
State.waterPlatform.Name = "AutoWaterPlatform"

local function RefreshCharPartsCache(char)
    table.clear(State.CachedCharParts)
    State.LastCharRef = char
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(State.CachedCharParts, part)
            end
        end
    end
end

SafeConnect(RunService.Stepped, function()
    local char = LocalPlayer.Character
    if not char then
        return
    end

    if char ~= State.LastCharRef then
        RefreshCharPartsCache(char)
    end

    local hum = char:FindFirstChild("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if hum and hum.Health > 0 then
        if Config.WalkSpeedEnabled then
            hum.WalkSpeed = Config.WalkSpeed
        end

        if Config.JumpPowerEnabled then
            hum.JumpPower = Config.JumpPower
        end

        if Config.Fly and hrp and not State.activelyFarming and not State.activelyChasing and not State.isHealing then
            if not State.flyBv or not State.flyBv.Parent then
                State.flyBv = Instance.new("BodyVelocity")
                State.flyBv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                State.flyBv.Parent = hrp

                State.flyBg = Instance.new("BodyGyro")
                State.flyBg.P = 9e4
                State.flyBg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                State.flyBg.Parent = hrp
            end

            hum.PlatformStand = true
            local moveDir = Vector3.new(0, 0, 0)

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end

            State.flyBv.Velocity = moveDir * Config.FlySpeed
            State.flyBg.CFrame = CFrame.new(hrp.Position, hrp.Position + Camera.CFrame.LookVector)
        else
            if State.flyBv then
                State.flyBv:Destroy()
                State.flyBv = nil
            end
            if State.flyBg then
                State.flyBg:Destroy()
                State.flyBg = nil
            end

            if hum.PlatformStand and not State.activelyFarming and not State.activelyChasing and not State.isHealing then
                hum.PlatformStand = false
            end
        end

        if (Config.Noclip and not State.activelyFarming) or (Config.FlyFollowPlayer and State.activelyChasing) then
            for i = 1, #State.CachedCharParts do
                local part = State.CachedCharParts[i]
                if part and part.Parent and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end

        if Config.WalkOnWater and hrp then
            hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)

            local ray = Ray.new(hrp.Position, Vector3.new(0, -6, 0))
            local hit, pos, norm, mat = workspace:FindPartOnRay(ray, char)

            if mat == Enum.Material.Water then
                State.waterPlatform.Position = Vector3.new(hrp.Position.X, pos.Y - 0.5, hrp.Position.Z)
                State.waterPlatform.Parent = workspace
            else
                State.waterPlatform.Parent = nil
            end
        else
            State.waterPlatform.Parent = nil
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
            end
        end
    end
end)

SafeConnect(UserInputService.JumpRequest, function()
    if Config.InfJump then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChild("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

local lastFishingCast = tick()
SafeConnect(RunService.Heartbeat, function()
    if not Config.AutoFishing then
        return
    end

    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not char then
        return
    end

    local rod = nil
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():match("rod$") then
            rod = tool
            break
        end
    end

    if not rod and bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():match("rod$") then
                rod = tool
                break
            end
        end
    end

    if rod then
        if rod.Parent ~= char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") then
                    t.Parent = bp
                end
            end
            rod.Parent = char
        end

        local now = tick()
        if now - State.LastFishScan >= 0.3 then
            State.LastFishScan = now
            State.CachedIsCast = false
            local tip = rod:FindFirstChild("Tip")

            if tip then
                local att = tip:FindFirstChild("TipAttachment") or tip:FindFirstChildWhichIsA("Attachment")
                if att then
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Constraint") or obj:IsA("Beam") or obj:IsA("RopeConstraint") then
                            if obj.Attachment0 == att or obj.Attachment1 == att then
                                State.CachedIsCast = true
                                break
                            end
                        end
                    end
                end
            end
        end

        if not State.CachedIsCast then
            if tick() - lastFishingCast > 3 then
                lastFishingCast = tick()
                rod:Activate()
                pcall(function()
                    local center = Camera.ViewportSize / 2
                    VirtualInputManager:SendMouseButtonEvent(center.X, center.Y + 50, 0, true, game, 0)
                    task.wait(0.05)
                    VirtualInputManager:SendMouseButtonEvent(center.X, center.Y + 50, 0, false, game, 0)
                end)
            end
        end
    end
end)

SafeConnect(LocalPlayer.Idled, function()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    task.wait(1)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end)

-- Thông báo khởi động kèm trạng thái Auto Load
if configLoadedOnStart then
    Notify("YuiHuB V20 Auto Load", string.format("Đã nạp Config | %d Boss & %d Quái lưu", loadedBossCount, loadedMobCount), "📂")
else
    Notify("YuiHuB V20 Full", "Khởi động thành công! Sẵn sàng chiến đấu.", "⚡")
end
print("YuiHuB Mobile V20 Loaded - 100% FULL SOURCE - AUTO SAVE/LOAD, SAVED BOSS/MOB LIST, REMOTE STORE ALL & AUTO DODGE HITBOX!")
