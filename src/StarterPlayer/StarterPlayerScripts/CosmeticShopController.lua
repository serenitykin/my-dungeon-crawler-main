local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Knit = require(ReplicatedStorage.Knit.Knit)

local CosmeticShopController = Knit.CreateController { Name = "CosmeticShopController" }

function CosmeticShopController:KnitStart()
    -- disabled
end

return CosmeticShopController
