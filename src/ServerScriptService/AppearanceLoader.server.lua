local Players = game:GetService("Players")

local function applyAppearance(player, character)
    -- Skip if the player already has a selected class. "SelectedClass" is set
    -- by ClassService whenever a class is chosen or evolved.
    if player:GetAttribute("SelectedClass") then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end

    local ok, desc = pcall(Players.GetHumanoidDescriptionFromUserId, Players, player.UserId)
    if ok and desc then
        humanoid:ApplyDescription(desc)
    end
end

local function onCharacterAdded(player)
    return function(character)
        applyAppearance(player, character)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(onCharacterAdded(player))
    if player.Character then
        applyAppearance(player, player.Character)
    end
end)
