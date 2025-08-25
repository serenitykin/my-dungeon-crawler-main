local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DataService
local Cosmetics = require(ReplicatedStorage.CosmeticDefinitions)

local CosmeticService = Knit.CreateService {
    Name = "CosmeticService",
    Client = {
        CosmeticPurchased = Knit.CreateSignal(),
    },
}

function CosmeticService:KnitStart()
    DataService = Knit.GetService("DataService")
end

function CosmeticService:Purchase(player, cosmeticName)
    local profile = DataService.Profiles[player]
    if not profile then return false end
    for _, item in ipairs(Cosmetics.Skins) do
        if item.Name == cosmeticName and profile.Data.Gold >= item.Cost then
            profile.Data.Gold -= item.Cost
            table.insert(profile.Data.Cosmetics, cosmeticName)
            if self.Client.CosmeticPurchased then
                self.Client.CosmeticPurchased:Fire(player, cosmeticName)
            end
            return true
        end
    end
    return false
end

CosmeticService.Client.Purchase = function(self, player, name)
    return self.Server:Purchase(player, name)
end

return CosmeticService
