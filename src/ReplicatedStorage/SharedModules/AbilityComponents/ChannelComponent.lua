local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ChannelComponent = {}

function ChannelComponent:Execute(player, abilityData, params)
    local duration = abilityData.ChannelTime or abilityData.ChannelDuration or 0
    if duration <= 0 then return end

    print(string.format("[ChannelComponent] Channeling %s for %.2f seconds", abilityData.Name or "?", duration))

    local start = os.clock()
    while os.clock() - start < duration do
        local char = player.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.MoveDirection.Magnitude > 0 then
            break
        end
        task.wait(0.1)
    end
    print("[ChannelComponent] Channel complete")
end

return ChannelComponent
