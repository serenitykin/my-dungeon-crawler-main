local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DataService
local MetaService

local DailyChallengeService = Knit.CreateService {
    Name = "DailyChallengeService",
    Client = {
        ChallengeUpdated = Knit.CreateSignal(),
    }
}

function DailyChallengeService:KnitStart()
    DataService = Knit.GetService("DataService")
    MetaService = Knit.GetService("MetaService")
end

function DailyChallengeService:GetChallenge(player)
    local profile = DataService.Profiles[player]
    return profile and profile.Data.DailyChallenge
end

function DailyChallengeService:CompleteChallenge(player)
    local profile = DataService.Profiles[player]
    if profile and not profile.Data.DailyChallenge.Completed then
        profile.Data.DailyChallenge.Completed = true
        if MetaService then
            MetaService:AddDust(player, profile.Data.DailyChallenge.Reward)
        end
        if self.Client.ChallengeUpdated then
            self.Client.ChallengeUpdated:Fire(player, profile.Data.DailyChallenge)
        end
    end
end

DailyChallengeService.Client.GetChallenge = function(self, player)
    return self.Server:GetChallenge(player)
end

DailyChallengeService.Client.ClaimReward = function(self, player)
    return self.Server:CompleteChallenge(player)
end

return DailyChallengeService
