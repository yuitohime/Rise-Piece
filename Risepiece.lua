-- =====================================================================
-- MINI REMOTE SPY + TRANSFORMATION DETECTOR (CHUYÊN DÒ STORE & BIẾN HÌNH)
-- =====================================================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local SpyEnabled = true
local IgnoreList = {
    ["UpdateMouse"] = true,
    ["MousePos"] = true,
    ["Camera"] = true,
    ["Ping"] = true,
    ["Heartbeat"] = true
}

-- 1. TẠO GIAO DIỆN NHỎ ĐỂ BẬT/TẮT & COPY LOG TRÊN MOBILE
local targetParent = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
if targetParent:FindFirstChild("YuiMiniSpy") then
    targetParent.YuiMiniSpy:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "YuiMiniSpy"
Gui.ResetOnSpawn = false
Gui.Parent = targetParent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 360, 0, 220)
Frame.Position = UDim2.new(0.5, -180, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = Gui

Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -130, 0, 28)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🔍 Yui Mini Spy (Store & Transform)"
Title.TextColor3 = Color3.fromRGB(120, 195, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local LogBox = Instance.new("TextBox")
LogBox.Size = UDim2.new(1, -16, 1, -36)
LogBox.Position = UDim2.new(0, 8, 0, 30)
LogBox.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
LogBox.TextColor3 = Color3.fromRGB(220, 235, 255)
LogBox.Font = Enum.Font.Code
LogBox.TextSize = 10
LogBox.TextXAlignment = Enum.TextXAlignment.Left
LogBox.TextYAlignment = Enum.TextYAlignment.Top
LogBox.ClearTextOnFocus = false
LogBox.MultiLine = true
LogBox.TextWrapped = true
LogBox.Text = "-- Đang lắng nghe Remote & thay đổi nhân vật...\n"
LogBox.Parent = Frame

local function AddLog(text)
    print(text)
    if #LogBox.Text > 4000 then
        LogBox.Text = "-- [Tự động xóa bớt log cũ]\n"
    end
    LogBox.Text = LogBox.Text .. text .. "\n"
end

local function MakeBtn(text, posX, col, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 38, 0, 22)
    b.Position = UDim2.new(1, posX, 0, 3)
    b.BackgroundColor3 = col
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Parent = Frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function() cb(b) end)
end

MakeBtn("ON", -124, Color3.fromRGB(45, 160, 90), function(b)
    SpyEnabled = not SpyEnabled
    b.Text = SpyEnabled and "ON" or "OFF"
    b.BackgroundColor3 = SpyEnabled and Color3.fromRGB(45, 160, 90) or Color3.fromRGB(160, 60, 60)
end)

MakeBtn("Copy", -82, Color3.fromRGB(50, 110, 200), function()
    if setclipboard then
        setclipboard(LogBox.Text)
        AddLog("-- [Đã Copy toàn bộ Log vào Clipboard]")
    end
end)

MakeBtn("Xóa", -40, Color3.fromRGB(170, 70, 70), function()
    LogBox.Text = ""
end)

-- 2. HÀM FORMAT THAM SỐ REMOTE
local function FormatVal(v)
    local t = typeof(v)
    if t == "string" then
        return string.format("%q", v)
    elseif t == "Instance" then
        return "game." .. v:GetFullName()
    elseif t == "table" then
        local parts = {}
        for k, val in pairs(v) do
            table.insert(parts, tostring(k) .. "=" .. FormatVal(val))
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    else
        return tostring(v)
    end
end

-- 3. HOOK __NAMECALL BẮT FIRESERVER / INVOKESERVER
if hookmetamethod and getnamecallmethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}

        if SpyEnabled and not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
            if typeof(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                if not IgnoreList[self.Name] then
                    local argStrs = {}
                    for i = 1, #args do
                        table.insert(argStrs, FormatVal(args[i]))
                    end
                    local line = string.format("[REMOTE] %s:%s(%s)", self:GetFullName(), method, table.concat(argStrs, ", "))
                    task.defer(function()
                        AddLog(line)
                    end)
                end
            end
        end

        return oldNamecall(self, ...)
    end)
    AddLog("[OK] Đã bật Hook RemoteSpy!")
else
    AddLog("[LỖI] Executor của bạn không hỗ trợ hookmetamethod!")
end

-- 4. QUÉT DẤU HIỆU BIẾN HÌNH TRÊN NHÂN VẬT (CHARACTER)
local function WatchCharacter(char)
    if not char then return end

    -- Bắt Attribute thay đổi (ví dụ: Transformed = true, Form = "Dragon")
    char.AttributeChanged:Connect(function(attrName)
        if SpyEnabled then
            AddLog(string.format("[ATTR] Character.%s = %s", tostring(attrName), tostring(char:GetAttribute(attrName))))
        end
    end)

    -- Bắt vật thể / Value mới sinh ra trong nhân vật lúc biến hình
    char.ChildAdded:Connect(function(child)
        if SpyEnabled then
            AddLog(string.format("[ADD] Character + %s (%s)", child.Name, child.ClassName))
        end
    end)

    char.ChildRemoved:Connect(function(child)
        if SpyEnabled then
            AddLog(string.format("[REM] Character - %s (%s)", child.Name, child.ClassName))
        end
    end)
end

WatchCharacter(LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(WatchCharacter)
