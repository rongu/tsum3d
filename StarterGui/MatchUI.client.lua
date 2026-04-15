local StarterGui = game:GetService("StarterGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- Wait for PlayerGui
local playerGui = player:WaitForChild("PlayerGui")

-- Create UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MatchUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,220,0,90)
frame.Position = UDim2.new(0,10,0,10)
frame.BackgroundTransparency = 0.4
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -10, 0, 24)
title.Position = UDim2.new(0,5,0,5)
title.BackgroundTransparency = 1
title.Text = "Selections"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = frame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -10, 0, 20)
label.Position = UDim2.new(0,5,0,30)
label.BackgroundTransparency = 1
label.Text = "Selected: 0"
label.TextColor3 = Color3.fromRGB(255,255,255)
label.Font = Enum.Font.SourceSans
label.TextSize = 16
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = frame

local confirmBtn = Instance.new("TextButton")
confirmBtn.Size = UDim2.new(0.48, -6, 0, 26)
confirmBtn.Position = UDim2.new(0,5,0,56)
confirmBtn.Text = "Confirm"
confirmBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
confirmBtn.TextColor3 = Color3.fromRGB(255,255,255)
confirmBtn.Parent = frame

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0.48, -6, 0, 26)
clearBtn.Position = UDim2.new(0.52, 1, 0, 56)
clearBtn.Text = "Clear"
clearBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
clearBtn.TextColor3 = Color3.fromRGB(255,255,255)
clearBtn.Parent = frame

local getSelectionRF = ReplicatedStorage:WaitForChild("GetSelection")
local confirmRE = ReplicatedStorage:WaitForChild("ConfirmDelete")
local clearRE = ReplicatedStorage:FindFirstChild("ClearSelection")

local function update()
    local ok, res = pcall(function()
        return getSelectionRF:InvokeServer()
    end)
    local count = 0
    if ok and res then
        count = #res
    end
    label.Text = "Selected: " .. tostring(count)
end

confirmBtn.MouseButton1Click:Connect(function()
    confirmRE:FireServer()
end)

clearBtn.MouseButton1Click:Connect(function()
    if clearRE then
        clearRE:FireServer()
    else
        print("ClearSelection not available on server")
    end
end)

-- Update loop
while true do
    update()
    wait(0.5)
end