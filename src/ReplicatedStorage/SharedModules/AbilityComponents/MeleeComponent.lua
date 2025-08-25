local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local MeleeComponent = {}

function MeleeComponent:Execute(player, abilityData, params)
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    print(string.format("[MeleeComponent] Creating hitbox for %s", abilityData.Name or "?"))

    local combatService = Knit.GetService("CombatService")

    CombatFramework:CreateHitbox{
        Type = abilityData.HitShape or "Box",
        Size = abilityData.HitSize or Vector3.new(4,4,4),
        OriginCFrame = hrp.CFrame,
        Duration = abilityData.HitDuration or 0.1,
        Debounce = true,
        Filter = {char},
        OnHit = function(target)
            print(string.format("[MeleeComponent] Hit %s", target.Name))
            combatService:ApplyDamage(player, target, abilityData.Damage or 0, abilityData.DamageType or abilityData.Type)
        end
    }
    print("[MeleeComponent] Hitbox spawned")
end

return MeleeComponent
