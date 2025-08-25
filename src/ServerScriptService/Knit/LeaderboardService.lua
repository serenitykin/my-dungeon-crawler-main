local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local LeaderboardService = Knit.CreateService {
    Name = "LeaderboardService",
}

function LeaderboardService:KnitStart()
    Players.PlayerAdded:Connect(function(player)
        local ls = Instance.new("Folder")
        ls.Name = "leaderstats"
        ls.Parent = player

        local fastest = Instance.new("IntValue")
        fastest.Name = "FastestClear"
        fastest.Value = 0
        fastest.Parent = ls

        local wave = Instance.new("IntValue")
        wave.Name = "HighestWave"
        wave.Value = 0
        wave.Parent = ls
    end)
end

function LeaderboardService:SetRunResults(player, clearTime, highestWave)
    local ls = player:FindFirstChild("leaderstats")
    if not ls then return end
    local fastest = ls:FindFirstChild("FastestClear")
    local wave = ls:FindFirstChild("HighestWave")
    if fastest and (fastest.Value == 0 or clearTime < fastest.Value) then
        fastest.Value = clearTime
    end
    if wave and highestWave > wave.Value then
        wave.Value = highestWave
    end
end

return LeaderboardService
