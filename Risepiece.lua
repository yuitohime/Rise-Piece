local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local parent = (gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("StoreDebugUI") then parent.StoreDebugUI:Destroy() end

local gui = Instance.new("ScreenGui", parent)
gui.Name = "StoreDebugUI"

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
scroll.ScrollBarThickness = 4

local box = Instance.new("TextBox", scroll)
box.Size = UDim2.new(1, -8, 0, 200)
box.AutomaticSize = Enum.AutomaticSize.Y
box.BackgroundTransparency = 1
box.TextColor3 = Color3.fromRGB(230, 240, 255)
box.TextSize = 11
box.Font = Enum.Font.Code
box.MultiLine = true
box.ClearTextOnFocus = false
box.TextEditable = false
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.TextWrapped = true
box.Text = ""

local lines = {}
local function log(msg)
    table.insert(lines, tostring(msg))
    box.Text = table.concat(lines, "\n")
end

local copyBtn = Instance.new("TextButton", frame)
copyBtn.Size = UDim2.new(0, 90, 0, 26)
copyBtn.Position = UDim2.new(0, 8, 0, 6)
copyBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 90)
copyBtn.Text = "Copy Log"
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(box.Text)
        copyBtn.Text = "Đã Copy!"
    end
end)

local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 28, 0, 26)
closeBtn.Position = UDim2.new(1, -36, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- 1. Soi StoreAll
local pgui = LP:FindFirstChild("PlayerGui")
local storeBtn = pgui and pgui:FindFirstChild("StoreAll", true)
if storeBtn then
    log("[STOREALL] " .. storeBtn:GetFullName() .. " (" .. storeBtn.ClassName .. ")")
    for _, c in ipairs(storeBtn:GetDescendants()) do
        log("  -> " .. c.Name .. " (" .. c.ClassName .. ")")
    end
else
    log("[LỖI] Không thấy StoreAll trong PlayerGui")
end

-- 2. Soi Remote liên quan
log("=== REMOTES ===")
for _, obj in ipairs(RS:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        local n = obj.Name:lower()
        if n:match("inv") or n:match("store") or n:match("item") or n:match("bag") then
            log("  " .. obj:GetFullName() .. " [" .. obj.ClassName .. "]")
        end
    end
end

-- 3. Nghe Remote 20s khi bạn tự bấm StoreAll
if hookmetamethod and getnamecallmethod then
    log("=== ĐANG NGHE 20s: HÃY TỰ BẤM STORE ALL ===")
    local listening = true
    task.delay(20, function()
        listening = false
        log("=== HẾT 20s ===")
    end)
    pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local m = getnamecallmethod()
            if listening and (m == "FireServer" or m == "InvokeServer") then
                local args = {...}
                local t = {}
                for _, v in ipairs(args) do
                    table.insert(t, tostring(v))
                end
                task.defer(function()
                    log("[GỌI] " .. self.Name .. ":" .. m .. "(" .. table.concat(t, ", ") .. ")")
                end)
            end
            return old(self, ...)
        end)
    end)
else
    log("[INFO] Executor không có hookmetamethod")
end
