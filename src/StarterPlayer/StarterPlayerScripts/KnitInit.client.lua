-- KnitInit.client.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit.Knit)
print("[KnitInit] Requiring all client controllers…")

-- keep your original source of controllers:
Knit.AddControllers(script.Parent)

-- also tell Knit to pick up everything under ReplicatedStorage/Knit/Controllers:
Knit.AddControllers(ReplicatedStorage.Knit.Controllers)

Knit.Start():catch(function(err)
    warn("[KnitInit] Knit failed to start on client:", err)
end)

print("[KnitInit] Knit start() called on client.")
