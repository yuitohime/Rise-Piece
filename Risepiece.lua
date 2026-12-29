local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local parent = (gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("StoreTest2") then parent.StoreTest2:Destroy() end

local gui = Instance.new("ScreenGui", parent)
gui.Name = "StoreTest2"
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 420, 0, 220)
frame.Position = UDim2.new(0.5, -210, 0.5, -110)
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
box.Size = UDim2.new(1, -8, 0, 180)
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
    if #lines > 40 then return end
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

if not hookfunction then
    log("[LỖI] Executor không hỗ trợ hookfunction")
    return
end

local listening = true
log("=== ĐANG NGHE 15s (hookfunction) - BẤM STORE ALL ĐI ===")
task.delay(15, function()
    listening = false
    log("=== HẾT 15s ===")
end)

local ok1, err1 = pcall(function()
    local oldFire
    oldFire = hookfunction(Instance.new("RemoteEvent").FireServer, function(self, ...)
        if listening and typeof(self) == "Instance" then
            local t = {}
            for _, v in ipairs({...}) do table.insert(t, tostring(v)) end
            task.defer(log, "[FIRE] " .. self:GetFullName() .. "(" .. table.concat(t, ", ") .. ")")
        end
        return oldFire(self, ...)
    end)
end)
if not ok1 then log("[LỖI FireServer] " .. tostring(err1)) end

local ok2, err2 = pcall(function()
    local oldInvoke
    oldInvoke = hookfunction(Instance.new("RemoteFunction").InvokeServer, function(self, ...)
        if listening and typeof(self) == "Instance" then
            local t = {}
            for _, v in ipairs({...}) do table.insert(t, tostring(v)) end
            task.defer(log, "[INVOKE] " .. self:GetFullName() .. "(" .. table.concat(t, ", ") .. ")")
        end
        return oldInvoke(self, ...)
    end)
end)
if not ok2 then log("[LỖI InvokeServer] " .. tostring(err2)) end
