local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 200)
frame.Position = UDim2.new(1, -220, 1, -220)
frame.BackgroundTransparency = 1
frame.Parent = gui

local function createButton(name, text, pos)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Text = text
    btn.Size = UDim2.new(0, 50, 0, 50)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = frame

    -- Gán script riêng cho button
    local scriptClone = script:WaitForChild(name .. "Script"):Clone()
    scriptClone.Parent = btn

    return btn
end

createButton("UpButton", "↑", UDim2.new(0.5, -25, 0, 0))
createButton("DownButton", "↓", UDim2.new(0.5, -25, 0, 100))
createButton("LeftButton", "←", UDim2.new(0, 0, 0, 50))
createButton("RightButton", "→", UDim2.new(0, 100, 0, 50))
