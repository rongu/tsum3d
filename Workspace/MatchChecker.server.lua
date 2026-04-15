local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local BoardConfig = require(ReplicatedStorage.Config.BoardConfig)
local ColorConfig = require(ReplicatedStorage.Config.ColorConfig)
local rows = BoardConfig.Rows
local cols = BoardConfig.Columns
local cellSize = BoardConfig.CellSize
local startPos = BoardConfig.StartPosition

local BOARD_NAME = "BoardModel"

-- tránh race
local processing = {}
-- selections per player: { [userId] = { ["r,c"] = true, ... } }
local selections = {}

local function parseCellName(name)
    local r, c = string.match(name, "Cell_(%d+)_(%d+)")
    if r and c then
        return tonumber(r), tonumber(c)
    end
    return nil
end

local function getCell(row, col)
    local model = Workspace:FindFirstChild(BOARD_NAME)
    if not model then return nil end
    return model:FindFirstChild(string.format("Cell_%d_%d", row, col))
end

local function neighbors(row, col)
    return {
        {row - 1, col},
        {row + 1, col},
        {row, col - 1},
        {row, col + 1},
    }
end

-- tạo/attach leaderstats
Players.PlayerAdded:Connect(function(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    local score = Instance.new("IntValue")
    score.Name = "Score"
    score.Value = 0
    score.Parent = leaderstats
end)

-- Tạo RemoteFunction / RemoteEvent nếu chưa có
local getSelectionRF = ReplicatedStorage:FindFirstChild("GetSelection")
if not getSelectionRF then
    getSelectionRF = Instance.new("RemoteFunction")
    getSelectionRF.Name = "GetSelection"
    getSelectionRF.Parent = ReplicatedStorage
end

local confirmRE = ReplicatedStorage:FindFirstChild("ConfirmDelete")
if not confirmRE then
    confirmRE = Instance.new("RemoteEvent")
    confirmRE.Name = "ConfirmDelete"
    confirmRE.Parent = ReplicatedStorage
end

local clearRE = ReplicatedStorage:FindFirstChild("ClearSelection")
if not clearRE then
    clearRE = Instance.new("RemoteEvent")
    clearRE.Name = "ClearSelection"
    clearRE.Parent = ReplicatedStorage
end

-- add selection when player touches
local function addSelectionForPlayer(player, part)
    if not player or not part then return end
    local uid = tostring(player.UserId)
    selections[uid] = selections[uid] or {}
    local key = part.Name
    if selections[uid][key] then return end
    selections[uid][key] = true
    -- mark attribute so client can visualize if desired
    part:SetAttribute("SelectedBy_" .. uid, true)
end

local function clearSelectionForPlayer(player)
    if not player then return end
    local uid = tostring(player.UserId)
    if not selections[uid] then return end
    for name, _ in pairs(selections[uid]) do
        local r, c = parseCellName(name)
        if r then
            local p = getCell(r, c)
            if p then
                p:SetAttribute("SelectedBy_" .. uid, nil)
            end
        end
    end
    selections[uid] = nil
end

-- ClearSelection handler (RemoteEvent)
local clearRE = ReplicatedStorage:FindFirstChild("ClearSelection")
if clearRE then
    clearRE.OnServerEvent:Connect(function(player)
        clearSelectionForPlayer(player)
    end)
end

-- spawn a new cell at row,col
local function spawnCell(row, col)
    local model = Workspace:FindFirstChild(BOARD_NAME)
    if not model then return end
    local part = Instance.new("Part")
    part.Anchored = true
    part.Size = Vector3.new(cellSize - 0.2, 1, cellSize - 0.2)
    part.Name = string.format("Cell_%d_%d", row, col)

    local offsetX = (col - (cols / 2 + 0.5)) * cellSize
    local offsetZ = (row - (rows / 2 + 0.5)) * cellSize
    part.CFrame = CFrame.new(startPos + Vector3.new(offsetX, 0, offsetZ))

    local colorIndex = math.random(1, #ColorConfig.Colors)
    part.BrickColor = ColorConfig.Colors[colorIndex]
    part.Parent = model
    -- attach touch so new part is selectable
    attachTouch(part)
    return part
end

-- restricted flood-fill on a selected set
local function findConnectedInSelection(startName, selectedSet)
    local sr, sc = parseCellName(startName)
    if not sr then return {} end
    local startPart = getCell(sr, sc)
    if not startPart then return {} end
    local targetColor = startPart.BrickColor

    local stack = {{sr, sc}}
    local visited = {}
    local result = {}

    while #stack > 0 do
        local cur = table.remove(stack)
        local r, c = cur[1], cur[2]
        local key = r .. "," .. c
        local name = string.format("Cell_%d_%d", r, c)
        if not visited[name] and selectedSet[name] then
            visited[name] = true
            local part = getCell(r, c)
            if part and part.BrickColor == targetColor then
                table.insert(result, {part=part, r=r, c=c})
                for _, n in ipairs(neighbors(r, c)) do
                    local nr, nc = n[1], n[2]
                    if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
                        local nname = string.format("Cell_%d_%d", nr, nc)
                        if not visited[nname] and selectedSet[nname] then
                            table.insert(stack, {nr, nc})
                        end
                    end
                end
            end
        end
    end
    return result
end

-- Confirm delete handler
confirmRE.OnServerEvent:Connect(function(player)
    local uid = tostring(player.UserId)
    local selected = selections[uid]
    if not selected then return end

    local toDestroy = {}
    local visited = {}

    for name, _ in pairs(selected) do
        if not visited[name] then
            local comp = findConnectedInSelection(name, selected)
            -- mark visited
            for _, info in ipairs(comp) do
                visited[info.part.Name] = true
            end
            if #comp >= 3 then
                -- collect cells to destroy
                for _, info in ipairs(comp) do
                    table.insert(toDestroy, info)
                end
            end
        end
    end

    local destroyedCount = 0
    local model = Workspace:FindFirstChild(BOARD_NAME)
    if model then
        for _, info in ipairs(toDestroy) do
            if info.part and info.part.Parent then
                info.part:Destroy()
                destroyedCount = destroyedCount + 1
                -- respawn after a short delay to avoid overlap
                -- spawn immediately (can add wait if wanted)
                spawnCell(info.r, info.c)
            end
        end
    end

    -- award score
    if player and player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Score") then
        player.leaderstats.Score.Value = player.leaderstats.Score.Value + destroyedCount
    end

    -- clear selection for player
    clearSelectionForPlayer(player)
end)

-- RemoteFunction to return current selection list
getSelectionRF.OnServerInvoke = function(player)
    local uid = tostring(player.UserId)
    local selected = selections[uid]
    local list = {}
    if selected then
        for name, _ in pairs(selected) do
            table.insert(list, name)
        end
    end
    return list
end

-- Touched handler that records selection instead of instant delete
local function handleTouchRecord(cellPart, toucher)
    if not cellPart or not cellPart.Parent or not toucher or not toucher.Parent then return end
    local character = toucher.Parent
    local player = Players:GetPlayerFromCharacter(character)
    if not player then return end
    addSelectionForPlayer(player, cellPart)
end

local function attachTouch(part)
    if not part then return end
    if part:GetAttribute("TouchAttached") then return end
    part.Touched:Connect(function(hit)
        handleTouchRecord(part, hit)
    end)
    part:SetAttribute("TouchAttached", true)
end

-- attach to existing
local function attachAll()
    local model = Workspace:FindFirstChild(BOARD_NAME)
    if not model then return end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("BasePart") then
            attachTouch(child)
        end
    end
end

local model = Workspace:FindFirstChild(BOARD_NAME)
if model then
    attachAll()
else
    Workspace.ChildAdded:Connect(function(child)
        if child.Name == BOARD_NAME and child:IsA("Model") then
            attachAll()
        end
    end)
end

-- listen for new cells
model = Workspace:FindFirstChild(BOARD_NAME)
if model then
    model.ChildAdded:Connect(function(c)
        if c:IsA("BasePart") then
            attachTouch(c)
        end
    end)
end
