local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local parent = (gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("StoreTest1") then parent.StoreTest1:Destroy() end

local gui = Instance.new("ScreenGui", parent)
gui.Name = "StoreTest1"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 420, 0, 240)
frame.Position = UDim2.new(0.5, -210, 0.5, -120)
frame.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
frame.Active = true
frame.Draggable = true

local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(1, -16, 1, -46)
scroll.Position = UDim2.new(0, 8, 0, 38)
scroll.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local box = Instance.new("TextBox", scroll)
box.Size = UDim2.new(1, -8, 0, 200)
box.AutomaticSize = Enum.AutomaticSize.Y
box.BackgroundTransparency = 1
box.TextColor3 = Color3.fromRGB(230, 240, 255)
box.TextSize = 11
box.Font = Enum.Font.Code
box.MultiLine = true
box.TextEditable = false
box.ClearTextOnFocus = false
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.TextWrapped = true
box.Text = ""

local lines = {}
local function log(m)
    table.insert(lines, tostring(m))
    box.Text = table.concat(lines, "\n")
end

local copyBtn = Instance.new("TextButton", frame)
copyBtn.Size = UDim2.new(0, 90, 0, 26)
copyBtn.Position = UDim2.new(0, 8, 0, 6)
copyBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 90)
copyBtn.Text = "Copy Log"
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then setclipboard(box.Text) copyBtn.Text = "Đã Copy!" end
end)

local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 28, 0, 26)
closeBtn.Position = UDim2.new(1, -36, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

log("=== TÌM NÚT STORE (NHỚ MỞ TÚI TRƯỚC) ===")
local foundBtn = 0
for _, obj in ipairs(LP.PlayerGui:GetDescendants()) do
    local isMatch = obj.Name:lower():match("store")
    if not isMatch and (obj:IsA("TextButton") or obj:IsA("TextLabel")) then
        if tostring(obj.Text):lower():match("store") then
            isMatch = true
        end
    end
    if isMatch then
        foundBtn = foundBtn + 1
        local info = obj:GetFullName() .. " [" .. obj.ClassName .. "]"
        if getconnections and obj:IsA("GuiButton") then
            local c1 = #getconnections(obj.MouseButton1Click)
            local c2 = #getconnections(obj.MouseButton1Down)
            local c3 = #getconnections(obj.Activated)
            local c4 = #getconnections(obj.InputBegan)
            info = info .. string.format(" | Click:%d Down:%d Act:%d Inp:%d", c1, c2, c3, c4)
        end
        log(info)
    end
end
if foundBtn == 0 then log("Không tìm thấy nút nào có chữ Store!") end

log("=== 25 REMOTE ĐẦU TIÊN TRONG RS ===")
local count = 0
for _, obj in ipairs(RS:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        count = count + 1
        if count <= 25 then
            log(count .. ". " .. obj:GetFullName() .. " [" .. obj.ClassName .. "]")
        end
    end
end
log("Tổng số Remote trong RS: " .. count)
