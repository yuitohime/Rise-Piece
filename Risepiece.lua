local LP = game:GetService("Players").LocalPlayer
local char = LP.Character or LP.CharacterAdded:Wait()
local logs = {}

char.AttributeChanged:Connect(function(a)
    local s = "[ATTR] " .. a .. " = " .. tostring(char:GetAttribute(a))
    print(s); table.insert(logs, s)
end)
char.ChildAdded:Connect(function(c)
    local s = "[ADD] " .. c.Name .. " (" .. c.ClassName .. ")"
    print(s); table.insert(logs, s)
end)

task.delay(8, function()
    if setclipboard then setclipboard(table.concat(logs, "\n")) end
    print("=== ĐÃ COPY LOG BIẾN HÌNH ===")
end)
 
