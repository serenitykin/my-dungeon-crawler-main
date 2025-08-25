local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DataService

local MetaService = Knit.CreateService {
    Name = "MetaService",
    Client = {},
}

function MetaService:KnitStart()
    DataService = Knit.GetService("DataService")
end

function MetaService:AddDust(player, amount)
    local profile = DataService.Profiles[player]
    if profile then
        profile.Data.ArcaneDust = (profile.Data.ArcaneDust or 0) + amount
    end
end

function MetaService:GetDust(player)
    local profile = DataService.Profiles[player]
    return profile and profile.Data.ArcaneDust or 0
end

MetaService.Client.GetDust = function(self, player)
    return self.Server:GetDust(player)
end

return MetaService
