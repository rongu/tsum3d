local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera

camera.CameraType = Enum.CameraType.Scriptable

-- vị trí camera ban đầu
local camPos = Vector3.new(0, 40, -40)
local lookAt = Vector3.new(0, 0, 0)

camera.CFrame = CFrame.new(camPos, lookAt)

local ui = script.Parent
local speed = 2

local function updateCamera()
    camera.CFrame = CFrame.new(camPos, lookAt)
end

ui.UpButton.MouseButton1Down:Connect(function()
    camPos = camPos + Vector3.new(0, speed, 0)
    updateCamera()
end)

ui.DownButton.MouseButton1Down:Connect(function()
    camPos = camPos - Vector3.new(0, speed, 0)
    updateCamera()
end)

ui.LeftButton.MouseButton1Down:Connect(function()
    camPos = camPos + Vector3.new(-speed, 0, 0)
    updateCamera()
end)

ui.RightButton.MouseButton1Down:Connect(function()
    camPos = camPos + Vector3.new(speed, 0, 0)
    updateCamera()
end)
