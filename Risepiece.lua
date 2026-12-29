-- =========================================================
-- [TEST] QUÉT & LƯU DANH SÁCH BOSS/QUÁI (KHÔNG MẤT KHI ĐỔI SV)
-- =========================================================
local Players = game:GetService("Players")c
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local SAVE_FILE = "YuiHuB_SavedBosses_Test.json"
local hasFileAPI = (writefile ~= nil and readfile ~= nil and isfile ~= nil)

-- Dữ liệu test
local ScannedList = {}   -- { [name] = Vector3 }
local SavedList = {}     -- { [name] = { x = 0, y = 0, z = 0 } }
local SelectedSaved = {} -- { [name] = true }

-- [ LƯU & ĐỌC FILE JSON ]
local function SaveToFile()
    if not hasFileAPI then return false end
    local ok = pcall(function()
        writefile(SAVE_FILE, HttpService:JSONEncode(SavedList))
    end)
    return ok
end

local function LoadFromFile()
    if not hasFileAPI or not isfile(SAVE_FILE) then return 0 end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(SAVE_FILE))
    end)
    if ok and type(data) == "table" then
        SavedList = data
        local count = 0
        for _ in pairs(SavedList) do count = count + 1 end
        return count
    end
    return 0
end

-- [ BỘ LỌC QUÁI / BOSS ]
local function IsValidEnemy(obj)
    if not obj or not obj:IsA("Model") or obj == LP.Character then return false end
    local hum = obj:FindFirstChild("Humanoid")
    local hrp = obj:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return false end
    if Players:GetPlayerFromCharacter(obj) then return false end

    local ln = obj.Name:lower()
    if ln:match("^spawnner") or ln:match("^spawner") then return false end
    if ln:match("npc") or ln:match("shop") or ln:match("quest") or ln:match("dealer")
        or ln:match("vendor") or ln:match("seller") or ln:match("gacha")
        or ln:match("weapon") or ln:match("fruit") or ln:match("safe") or ln:match("zone") then
        return false
    end
    if obj:FindFirstChildWhichIsA("ProximityPrompt", true)
        or obj:FindFirstChildWhichIsA("ClickDetector", true)
        or obj:FindFirstChildWhichIsA("Dialog", true) then
        return false
    end
    return true
end

-- [ TẠO UI TEST NHỎ GỌN ]
local parent = (gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("BossSaveTestUI") then parent.BossSaveTestUI:Destroy() end

local gui = Instance.new("ScreenGui", parent)
gui.Name = "BossSaveTestUI"
gui.ResetOnSpawn = false

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 460, 0, 290)
main.Position = UDim2.new(0.5, -230, 0.5, -145)
main.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(65, 115, 210)

-- Topbar
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -40, 0, 30)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "💀 TEST QUÉT & LƯU BOSS/QUÁI (JSON)"
title.TextColor3 = Color3.fromRGB(235, 242, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", main)
closeBtn.Size = UDim2.new(0, 26, 0, 24)
closeBtn.Position = UDim2.new(1, -32, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local statusLbl = Instance.new("TextLabel", main)
statusLbl.Size = UDim2.new(1, -20, 0, 18)
statusLbl.Position = UDim2.new(0, 10, 1, -22)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(140, 220, 165)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Cột Trái: Quét Hiện Tại
local leftTitle = Instance.new("TextLabel", main)
leftTitle.Size = UDim2.new(0.5, -14, 0, 20)
leftTitle.Position = UDim2.new(0, 10, 0, 36)
leftTitle.BackgroundTransparency = 1
leftTitle.Text = "1. Quét Trên Map Hiện Tại"
leftTitle.TextColor3 = Color3.fromRGB(170, 195, 235)
leftTitle.Font = Enum.Font.GothamBold
leftTitle.TextSize = 10
leftTitle.TextXAlignment = Enum.TextXAlignment.Left

local scanBtn = Instance.new("TextButton", main)
scanBtn.Size = UDim2.new(0.24, -6, 0, 24)
scanBtn.Position = UDim2.new(0, 10, 0, 58)
scanBtn.BackgroundColor3 = Color3.fromRGB(48, 105, 205)
scanBtn.Text = "🔍 Quét Map"
scanBtn.TextColor3 = Color3.new(1, 1, 1)
scanBtn.Font = Enum.Font.GothamBold
scanBtn.TextSize = 10
Instance.new("UICorner", scanBtn).CornerRadius = UDim.new(0, 5)

local saveAllBtn = Instance.new("TextButton", main)
saveAllBtn.Size = UDim2.new(0.24, -6, 0, 24)
saveAllBtn.Position = UDim2.new(0.25, 2, 0, 58)
saveAllBtn.BackgroundColor3 = Color3.fromRGB(40, 145, 85)
saveAllBtn.Text = "💾 Lưu Hết"
saveAllBtn.TextColor3 = Color3.new(1, 1, 1)
saveAllBtn.Font = Enum.Font.GothamBold
saveAllBtn.TextSize = 10
Instance.new("UICorner", saveAllBtn).CornerRadius = UDim.new(0, 5)

local leftScroll = Instance.new("ScrollingFrame", main)
leftScroll.Size = UDim2.new(0.5, -14, 1, -114)
leftScroll.Position = UDim2.new(0, 10, 0, 88)
leftScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
leftScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
leftScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
leftScroll.ScrollBarThickness = 3
Instance.new("UICorner", leftScroll).CornerRadius = UDim.new(0, 6)
local leftLayout = Instance.new("UIListLayout", leftScroll)
leftLayout.Padding = UDim.new(0, 3)

-- Cột Phải: Danh Sách Đã Lưu (Cố Định)
local rightTitle = Instance.new("TextLabel", main)
rightTitle.Size = UDim2.new(0.5, -14, 0, 20)
rightTitle.Position = UDim2.new(0.5, 4, 0, 36)
rightTitle.BackgroundTransparency = 1
rightTitle.Text = "2. Đã Lưu (Đổi SV Không Mất)"
rightTitle.TextColor3 = Color3.fromRGB(255, 205, 110)
rightTitle.Font = Enum.Font.GothamBold
rightTitle.TextSize = 10
rightTitle.TextXAlignment = Enum.TextXAlignment.Left

local clearAllBtn = Instance.new("TextButton", main)
clearAllBtn.Size = UDim2.new(0.5, -14, 0, 24)
clearAllBtn.Position = UDim2.new(0.5, 4, 0, 58)
clearAllBtn.BackgroundColor3 = Color3.fromRGB(165, 55, 65)
clearAllBtn.Text = "🗑️ Xóa Toàn Bộ Danh Sách Lưu"
clearAllBtn.TextColor3 = Color3.new(1, 1, 1)
clearAllBtn.Font = Enum.Font.GothamBold
clearAllBtn.TextSize = 10
Instance.new("UICorner", clearAllBtn).CornerRadius = UDim.new(0, 5)

local rightScroll = Instance.new("ScrollingFrame", main)
rightScroll.Size = UDim2.new(0.5, -14, 1, -114)
rightScroll.Position = UDim2.new(0.5, 4, 0, 88)
rightScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
rightScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
rightScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
rightScroll.ScrollBarThickness = 3
Instance.new("UICorner", rightScroll).CornerRadius = UDim.new(0, 6)
local rightLayout = Instance.new("UIListLayout", rightScroll)
rightLayout.Padding = UDim.new(0, 3)

-- [ HÀM CẬP NHẬT GIAO DIỆN 2 CỘT ]
local RefreshSavedUI

local function RefreshScannedUI()
    for _, c in ipairs(leftScroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for name, pos in pairs(ScannedList) do
        local row = Instance.new("Frame", leftScroll)
        row.Size = UDim2.new(1, -6, 0, 24)
        row.BackgroundColor3 = Color3.fromRGB(30, 35, 48)
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -46, 1, 0)
        lbl.Position = UDim2.new(0, 6, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = name
        lbl.TextColor3 = Color3.fromRGB(225, 232, 245)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd

        local saveBtn = Instance.new("TextButton", row)
        saveBtn.Size = UDim2.new(0, 38, 0, 18)
        saveBtn.Position = UDim2.new(1, -41, 0.5, -9)
        saveBtn.BackgroundColor3 = SavedList[name] and Color3.fromRGB(70, 80, 100) or Color3.fromRGB(40, 150, 85)
        saveBtn.Text = SavedList[name] and "Đã lưu" or "Lưu"
        saveBtn.TextColor3 = Color3.new(1, 1, 1)
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.TextSize = 9
        Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 4)

        saveBtn.MouseButton1Click:Connect(function()
            SavedList[name] = { x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z) }
            SaveToFile()
            statusLbl.Text = "✅ Đã lưu: " .. name .. " (" .. SavedList[name].x .. ", " .. SavedList[name].y .. ", " .. SavedList[name].z .. ")"
            RefreshScannedUI()
            RefreshSavedUI()
        end)
    end
end

RefreshSavedUI = function()
    for _, c in ipairs(rightScroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for name, coord in pairs(SavedList) do
        local row = Instance.new("Frame", rightScroll)
        row.Size = UDim2.new(1, -6, 0, 26)
        row.BackgroundColor3 = SelectedSaved[name] and Color3.fromRGB(40, 130, 75) or Color3.fromRGB(30, 35, 48)
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

        -- Bấm vào tên để chọn/bỏ chọn (hoặc Tele test tới tọa độ đã lưu)
        local pickBtn = Instance.new("TextButton", row)
        pickBtn.Size = UDim2.new(1, -72, 1, 0)
        pickBtn.Position = UDim2.new(0, 4, 0, 0)
        pickBtn.BackgroundTransparency = 1
        pickBtn.Text = name
        pickBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
        pickBtn.Font = Enum.Font.GothamBold
        pickBtn.TextSize = 10
        pickBtn.TextXAlignment = Enum.TextXAlignment.Left
        pickBtn.TextTruncate = Enum.TextTruncate.AtEnd

        pickBtn.MouseButton1Click:Connect(function()
            SelectedSaved[name] = not SelectedSaved[name] or nil
            statusLbl.Text = SelectedSaved[name] and ("🎯 Đã chọn: " .. name) or ("⬜ Bỏ chọn: " .. name)
            RefreshSavedUI()
        end)

        -- Nút Tele thử tới tọa độ đã lưu
        local teleBtn = Instance.new("TextButton", row)
        teleBtn.Size = UDim2.new(0, 32, 0, 18)
        teleBtn.Position = UDim2.new(1, -68, 0.5, -9)
        teleBtn.BackgroundColor3 = Color3.fromRGB(45, 100, 200)
        teleBtn.Text = "Tele"
        teleBtn.TextColor3 = Color3.new(1, 1, 1)
        teleBtn.Font = Enum.Font.GothamBold
        teleBtn.TextSize = 9
        Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 4)

        teleBtn.MouseButton1Click:Connect(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = CFrame.new(coord.x, coord.y + 5, coord.z)
                statusLbl.Text = "⚡ Tele tới tọa độ đã lưu của: " .. name
            end
        end)

        -- Nút Xóa vĩnh viễn khỏi danh sách lưu
        local delBtn = Instance.new("TextButton", row)
        delBtn.Size = UDim2.new(0, 30, 0, 18)
        delBtn.Position = UDim2.new(1, -33, 0.5, -9)
        delBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
        delBtn.Text = "Xóa"
        delBtn.TextColor3 = Color3.new(1, 1, 1)
        delBtn.Font = Enum.Font.GothamBold
        delBtn.TextSize = 9
        Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)

        delBtn.MouseButton1Click:Connect(function()
            SavedList[name] = nil
            SelectedSaved[name] = nil
            SaveToFile()
            statusLbl.Text = "🗑️ Đã xóa khỏi danh sách lưu: " .. name
            RefreshScannedUI()
            RefreshSavedUI()
        end)
    end
end

-- [ SỰ KIỆN NÚT ]
scanBtn.MouseButton1Click:Connect(function()
    table.clear(ScannedList)
    local count = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if IsValidEnemy(obj) then
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            if hrp and not ScannedList[obj.Name] then
                ScannedList[obj.Name] = hrp.Position
                count = count + 1
            end
        end
    end
    RefreshScannedUI()
    statusLbl.Text = "🔍 Quét xong: tìm thấy " .. count .. " quái/boss trên map."
end)

saveAllBtn.MouseButton1Click:Connect(function()
    local added = 0
    for name, pos in pairs(ScannedList) do
        SavedList[name] = { x = math.floor(pos.X), y = math.floor(pos.Y), z = math.floor(pos.Z) }
        added = added + 1
    end
    SaveToFile()
    RefreshScannedUI()
    RefreshSavedUI()
    statusLbl.Text = "💾 Đã lưu " .. added .. " mục vào file JSON."
end)

clearAllBtn.MouseButton1Click:Connect(function()
    table.clear(SavedList)
    table.clear(SelectedSaved)
    SaveToFile()
    RefreshScannedUI()
    RefreshSavedUI()
    statusLbl.Text = "🗑️ Đã xóa sạch danh sách lưu."
end)

-- [ AUTO LOAD KHI KHỞI ĐỘNG ]
local loadedCount = LoadFromFile()
RefreshSavedUI()
if not hasFileAPI then
    statusLbl.Text = "⚠️ Executor thiếu writefile/readfile — không lưu qua server được!"
    statusLbl.TextColor3 = Color3.fromRGB(255, 110, 110)
else
    statusLbl.Text = "📂 Auto Load thành công: đã nạp " .. loadedCount .. " mục đã lưu."
end
