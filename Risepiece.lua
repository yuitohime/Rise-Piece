local Players = game:GetService("Players")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local inv = LP.PlayerGui.MenuUi.Inventory
local btn = inv.ItemsFrame.Main:FindFirstChild("StoreAll") or inv.ItemsFrame:FindFirstChild("StoreAll")

if not btn then
    print("[LỖI] Không tìm thấy nút StoreAll")
    return
end

-- Cách 1: Kích hoạt toàn bộ tín hiệu (Click, Down, Up, Activated)
for _, sig in ipairs({btn.MouseButton1Down, btn.MouseButton1Up, btn.MouseButton1Click, btn.Activated}) do
    if firesignal then pcall(firesignal, sig) end
    if getconnections then
        for _, c in ipairs(getconnections(sig)) do
            pcall(function() if c.Fire then c:Fire() elseif c.Function then c.Function() end end)
        end
    end
end

-- Cách 2: Giả lập chạm thẳng vào tọa độ nút StoreAll (tự mở tạm Inventory 0.1s nếu đang đóng)
local wasVisible = inv.Visible
inv.Visible = true
task.wait(0.1)

local pos = btn.AbsolutePosition + (btn.AbsoluteSize / 2)
VIM:SendMouseButtonEvent(pos.X, pos.Y + 36, 0, true, game, 0)
task.wait(0.05)
VIM:SendMouseButtonEvent(pos.X, pos.Y + 36, 0, false, game, 0)

task.wait(0.1)
inv.Visible = wasVisible
print("[TEST] Đã chạy xong cả 2 cách bấm StoreAll!")
