local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorConfig = require(ReplicatedStorage.Config.ColorConfig)
local BoardConfig = require(ReplicatedStorage.Config.BoardConfig)

local Workspace = game:GetService("Workspace")

-- Tạo model chứa board
local boardModel = Instance.new("Model")
boardModel.Name = "BoardModel"
boardModel.Parent = Workspace

local rows = BoardConfig.Rows
local cols = BoardConfig.Columns
local cellSize = BoardConfig.CellSize
local startPos = BoardConfig.StartPosition
local colors = ColorConfig.Colors

for row = 1, rows do
    for col = 1, cols do
        local part = Instance.new("Part")
        part.Anchored = true
        part.Size = Vector3.new(cellSize - 0.2, 1, cellSize - 0.2)
        part.Name = string.format("Cell_%d_%d", row, col)

        -- tính vị trí
        local offsetX = (col - (cols / 2 + 0.5)) * cellSize
        local offsetZ = (row - (rows / 2 + 0.5)) * cellSize
        part.CFrame = CFrame.new(startPos + Vector3.new(offsetX, 0, offsetZ))

        -- chọn màu ngẫu nhiên trong 6 màu
        local colorIndex = math.random(1, #colors)
        part.BrickColor = colors[colorIndex]

        part.Parent = boardModel
    end
end
