local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local rf = RS:WaitForChild("Network"):WaitForChild("RemoteFunctions"):WaitForChild("Inventory")

local parent = (gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
if parent:FindFirstChild("StoreTestA") then parent.StoreTestA:Destroy() end

local gui = Instance.new("ScreenGui", parent)
gui.Name = "StoreTestA"
local box = Instance.new("TextLabel", gui)
box.Size = UDim2.new(0, 420, 0, 220)
box.Position = UDim2.new(0.5, -210, 0.5, -110)
box.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
box.TextColor3 = Color3.fromRGB(230, 240, 255)
box.TextSize = 11
box.Font = Enum.Font.Code
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.TextWrapped = true

local closeBtn = Instance.new("TextButton", box)
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -28, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local lines = {"=== TEST GỌI REMOTE INVENTORY ==="}
local function log(m)
    table.insert(lines, tostring(m))
    box.Text = table.concat(lines, "\n")
end

local tests = {
    {"StoreAll"},
    {"Store"},
    {"StoreAllItems"},
    {"StoreItems"},
    {"Store", "All"},
    {"Action", "StoreAll"}
}

for _, args in ipairs(tests) do
    local ok, res = pcall(function()
        return rf:InvokeServer(unpack(args))
    end)
    log(table.concat(args, ", ") .. " -> ok:" .. tostring(ok) .. " | res:" .. tostring(res))
    task.wait(0.2)
end
log("=== XONG TEST 1 (Kiểm tra xem đồ đã vào kho chưa) ===")
