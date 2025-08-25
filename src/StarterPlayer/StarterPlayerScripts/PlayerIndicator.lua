-- PlayerIndicator.lua
-- Highlights allies and shows a pointer on the screen edge when they are out of view

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit.Knit)
local Janitor = require(ReplicatedStorage.Knit.Util.Janitor)

local PlayerIndicator = Knit.CreateController { Name = "PlayerIndicator" }

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local screenGui

PlayerIndicator.Indicators = {}
PlayerIndicator.Colors = {}
PlayerIndicator.PlayerJanitors = {}
local HIGHLIGHT_DISTANCE = 60

-- remove pointer/highlight when a player leaves
local function cleanupPlayer(player)
    local jan = PlayerIndicator.PlayerJanitors[player]
    if jan then
        jan:Destroy()
        PlayerIndicator.PlayerJanitors[player] = nil
    end
    PlayerIndicator.Indicators[player] = nil
    PlayerIndicator.Colors[player] = nil
end

-- Helper to create indicator on character
local function setupCharacter(player)
    if player == localPlayer then
        return
    end
    local char = player.Character or player.CharacterAdded:Wait()
    local head = char:WaitForChild("Head", 5)
    if not head then
        return
    end

    cleanupPlayer(player)
    local janitor = Janitor.new()
    PlayerIndicator.PlayerJanitors[player] = janitor

    -- assign or create a random color for this ally
    local color = PlayerIndicator.Colors[player]
    if not color then
        color = Color3.fromHSV(math.random(), 1, 1)
        PlayerIndicator.Colors[player] = color
    end

    -- Highlight to mark nearby allies (disabled by default)
    local highlight = Instance.new("Highlight")
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.Enabled = false
    highlight.Parent = char
    janitor:Add(highlight)

    -- Screen pointer with avatar and arrow (billboard-like)
    local pointer = Instance.new("Frame")
    pointer.Name = "Pointer"
    pointer.Size = UDim2.fromOffset(36, 36)
    pointer.AnchorPoint = Vector2.new(0.5, 0.5)
    pointer.BackgroundTransparency = 1
    pointer.Visible = false
    pointer.ZIndex = 10
    pointer.Parent = screenGui
    janitor:Add(pointer)

    local content, _ = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)

    local avatarFrame = Instance.new("Frame")
    avatarFrame.Name = "AvatarFrame"
    avatarFrame.Size = UDim2.fromOffset(22, 22)
    avatarFrame.Position = UDim2.new(0.5, 0, 0, 0)
    avatarFrame.AnchorPoint = Vector2.new(0.5, 1)
    avatarFrame.BackgroundTransparency = 1
    avatarFrame.ZIndex = 11
    avatarFrame.Parent = pointer

    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = 2
    stroke.Parent = avatarFrame

    local avatar = Instance.new("ImageLabel")
    avatar.Name = "Avatar"
    avatar.Size = UDim2.fromScale(1, 1)
    avatar.BackgroundTransparency = 1
    avatar.Image = content
    avatar.ZIndex = 12
    avatar.Parent = avatarFrame

    local arrow = Instance.new("ImageLabel")
    arrow.Name = "Arrow"
    arrow.Size = UDim2.fromOffset(16, 16)
    arrow.Position = UDim2.new(0.5, 0, 1, -14)
    arrow.AnchorPoint = Vector2.new(0.5, 0)
    arrow.BackgroundTransparency = 1
    arrow.Image = "rbxassetid://6031090991" -- up arrow
    arrow.ImageColor3 = color
    arrow.ZIndex = 11
    arrow.Parent = pointer

    PlayerIndicator.Indicators[player] = {
        Pointer = pointer,
        Arrow = arrow,
        Highlight = highlight,
    }
end

function PlayerIndicator:KnitStart()
    self._janitor = Janitor.new()
    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PlayerPointers"
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 2
    screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
    self._janitor:Add(screenGui, "Destroy")

    for _, plr in ipairs(Players:GetPlayers()) do
        local jan = PlayerIndicator.PlayerJanitors[plr]
        if not jan then
            jan = Janitor.new()
            PlayerIndicator.PlayerJanitors[plr] = jan
        end
        setupCharacter(plr)
        jan:Add(plr.CharacterAdded:Connect(function()
            setupCharacter(plr)
        end), "Disconnect")
    end

    self._janitor:Add(Players.PlayerAdded:Connect(function(plr)
        local jan = Janitor.new()
        PlayerIndicator.PlayerJanitors[plr] = jan
        jan:Add(plr.CharacterAdded:Connect(function()
            setupCharacter(plr)
        end), "Disconnect")
        if plr.Character then
            setupCharacter(plr)
        end
    end), "Disconnect")

    self._janitor:Add(Players.PlayerRemoving:Connect(function(plr)
        cleanupPlayer(plr)
    end), "Disconnect")

    self._janitor:Add(RunService.RenderStepped:Connect(function()
        local localChar = localPlayer.Character
        local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
        for player, data in pairs(PlayerIndicator.Indicators) do
            local char = player.Character
            local pointer = data.Pointer
            local arrow = data.Arrow
            local highlight = data.Highlight
            if char and char:FindFirstChild("Head") and pointer and highlight and localRoot then
                local head = char.Head
                local distance = (localRoot.Position - head.Position).Magnitude
                local pos, onScreen = camera:WorldToViewportPoint(head.Position)
                if distance <= HIGHLIGHT_DISTANCE and onScreen and pos.Z > 0 then
                    highlight.Enabled = true
                    pointer.Visible = false
                else
                    highlight.Enabled = false
                    if not onScreen or pos.Z <= 0 then
                        local vp = camera.ViewportSize
                        local x = math.clamp(pos.X, 40, vp.X - 40)
                        local y = math.clamp(pos.Y, 40, vp.Y - 40)
                        pointer.Position = UDim2.fromOffset(x, y)
                        local dir = Vector2.new(pos.X - x, pos.Y - y)
                        if dir.Magnitude > 0 then
                            arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90
                        end
                        pointer.Visible = true
                    else
                        pointer.Visible = false
                    end
                end
            end
        end
    end), "Disconnect")
end

return PlayerIndicator
