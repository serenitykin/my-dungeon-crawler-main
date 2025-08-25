local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Knit = require(ReplicatedStorage.Knit.Knit)
local ServerProjectile = require(ServerScriptService.Components.Projectile)

local ProjectileComponent = {}

function ProjectileComponent:Execute(player, abilityData, params)
    print(string.format("[ProjectileComponent] Execute %s for %s", abilityData.Name or "?", player.Name))
    local char = player.Character
    if not char then
        print("[ProjectileComponent] No character for", player)
        return
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        print("[ProjectileComponent] No HumanoidRootPart for", player)
        return
    end

    local originCF = hrp.CFrame
    local range = abilityData.Range or 50

    local speed = abilityData.Speed or 60
    local lifetime = abilityData.Lifetime or 5

    local count = abilityData.Projectiles or 1
    local coneDeg = abilityData.ConeAngle or 0
    local coneRad = math.rad(coneDeg)

    for i = 1, count do
        local theta = 0
        if count > 1 then
            theta = -coneRad/2 + coneRad * ((i-1)/(count-1))
        end
        local dirCF = originCF * CFrame.Angles(0, theta, 0)
        local targetPos = params.TargetPosition
        if not targetPos then
            targetPos = originCF.Position + dirCF.LookVector * range
        end

        print(string.format("[ProjectileComponent] Firing %s towards %s", abilityData.Name or "?", tostring(targetPos)))

        -- Delegate actual projectile handling to the server Projectile module
        local bullet = ServerProjectile.Fire(hrp, targetPos, {
            Speed = speed,
            Lifetime = lifetime,
            Damage = abilityData.Damage or 0,
            DamageType = abilityData.DamageType,
            Attacker = player,
            ProjectileType = abilityData.ProjectileType,
        })
        print("[ProjectileComponent] Bullet spawned:", bullet)
    end

    return true
end

return ProjectileComponent
