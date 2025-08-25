local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DashComponent = {}

function DashComponent:Execute(player, abilityData, params)
    local movementService = Knit.GetService("MovementService")
    local distance = abilityData.Movement and abilityData.Movement.Distance or abilityData.Distance or 0
    local speed = abilityData.Movement and abilityData.Movement.Speed or abilityData.Speed

    print(string.format("[DashComponent] Dashing %s units at speed %s", tostring(distance), tostring(speed)))

    movementService:Dash(player, {
        Distance = distance,
        Speed = speed,
    })
    print("[DashComponent] Dash complete")
end

return DashComponent
