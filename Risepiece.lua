local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local inv = LP.PlayerGui:FindFirstChild("MenuUi") and LP.PlayerGui.MenuUi:FindFirstChild("Inventory")
if inv then
    local btn = inv:FindFirstChild("StoreAll", true)
    if btn then
        print("=== STOREALL ===", btn:GetFullName(), "| Class:", btn.ClassName)
        for _, c in ipairs(btn:GetDescendants()) do
            print("  -> Con:", c.Name, "| Class:", c.ClassName)
        end
    else
        print("[LỖI] Không thấy StoreAll trong Inventory")
    end
end

print("=== REMOTE LIÊN QUAN ===")
for _, obj in ipairs(RS:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        local n = obj.Name:lower()
        if n:match("inv") or n:match("store") or n:match("item") or n:match("bag") then
            print("  ->", obj:GetFullName(), "|", obj.ClassName)
        end
    end
end
