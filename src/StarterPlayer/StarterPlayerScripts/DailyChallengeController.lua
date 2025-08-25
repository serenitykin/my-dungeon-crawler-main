local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DailyChallengeController = Knit.CreateController { Name = "DailyChallengeController" }

function DailyChallengeController:KnitStart()
    -- disabled
end

return DailyChallengeController
