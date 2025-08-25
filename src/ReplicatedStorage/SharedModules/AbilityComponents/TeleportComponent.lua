local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Knit = require(ReplicatedStorage.Knit.Knit)

local TeleportComponent = {}

function TeleportComponent:Execute(player, abilityData, params)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local newCFrame
    if params and params.TargetPosition then
        newCFrame = CFrame.new(params.TargetPosition)
    elseif abilityData.Offset then
        newCFrame = hrp.CFrame * abilityData.Offset
    else
        return
    end

    print(string.format("[TeleportComponent] Teleporting to %s", tostring(newCFrame.Position)))

    hrp.CFrame = newCFrame

    local handler
    local ok, mod = pcall(function()
        return require(ServerScriptService:FindFirstChild("ServerTurnHandler"))
    end)
    if ok then
        handler = mod
    end
    if handler and handler.Correct then
        handler:Correct(player, newCFrame.LookVector)
    end

    print("[TeleportComponent] Teleport complete")
end

return TeleportComponent
