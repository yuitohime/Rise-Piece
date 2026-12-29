-- =====================================================================
-- YUI SCANNER V3: QUÉT CHỮ TRONG NÚT (IMAGEBUTTON/TEXTLABEL) + ALL REMOTES
-- =====================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local targetParent = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
if targetParent:FindFirstChild("YuiScannerV3") then
    targetParent.YuiScannerV3:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "YuiScannerV3"
Gui.ResetOnSpawn = false
Gui.Parent = targetParent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 250)
Frame.Position = UDim2.new(0.5, -190, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = Gui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -150, 0, 28)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🔎 Yui Scanner V3 (Deep Scan)"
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
LogBox.Text = "-- Mở túi đồ rồi bấm [Quét] nhé!\n"
LogBox.Parent = Frame

local function RunDeepScan()
    local lines = {}

    -- 1. Quét mọi TextLabel/TextButton đang hiển thị có chữ Store, All, + hoặc tên chiêu Z/X/C/V
    table.insert(lines, "=== 1. NÚT / CHỮ STORE & SKILL TRONG GUI ===")
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local countGui = 0
    if pgui then
        for _, obj in ipairs(pgui:GetDescendants()) do
            if obj:IsA("TextButton") or obj:IsA("TextLabel") then
                local txt = (obj.Text or ""):lower()
                if txt:match("store") or txt == "+" or txt == "z" or txt == "x" or txt == "c" or txt == "v" or txt == "b" then
                    countGui = countGui + 1
                    local parentInfo = obj.Parent and (obj.Parent.Name .. " [" .. obj.Parent.ClassName .. "]") or "nil"
                    table.insert(lines, string.format("[%d] Text=\"%s\" | %s | Parent=%s", countGui, obj.Text, obj:GetFullName(), parentInfo))
                    if countGui >= 25 then break end
                end
            end
        end
    end
    if countGui == 0 then
        table.insert(lines, "(Không thấy Text nào khớp trong PlayerGui)")
    end

    -- 2. Liệt kê toàn bộ Remote trong ReplicatedStorage (tối đa 35 cái)
    table.insert(lines, "\n=== 2. DANH SÁCH REMOTE TRONG REPLICATEDSTORAGE ===")
    local countRem = 0
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            countRem = countRem + 1
            table.insert(lines, string.format("[%d] %s (%s)", countRem, obj:GetFullName(), obj.ClassName))
            if countRem >= 35 then
                table.insert(lines, "... (còn nữa)")
                break
            end
        end
    end
    if countRem == 0 then
        table.insert(lines, "(Không có Remote nào trong ReplicatedStorage)")
    end

    local res = table.concat(lines, "\n")
    LogBox.Text = res
    print(res)
end

local function MakeBtn(text, posX, col, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 44, 0, 22)
    b.Position = UDim2.new(1, posX, 0, 3)
    b.BackgroundColor3 = col
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Parent = Frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(cb)
end

MakeBtn("Quét", -142, Color3.fromRGB(45, 160, 90), RunDeepScan)
MakeBtn("Copy", -94, Color3.fromRGB(50, 110, 200), function()
    if setclipboard then
        setclipboard(LogBox.Text)
    end
end)
MakeBtn("Đóng", -46, Color3.fromRGB(170, 60, 60), function()
    Gui:Destroy()
end)
