local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatService = require(game.ServerScriptService.Knit.CombatService)
local SimplePath = require(ReplicatedStorage.SimplePath)
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local EnemyAI = {}

-- Initialize simple aggro AI for an enemy model. Optionally pass an enemy
-- configuration table with fields `Damage` and `Health`.
function EnemyAI.Init(model, config)
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not humanoid or not root then return end

    if config and config.Health then
        humanoid.MaxHealth = config.Health
        humanoid.Health = config.Health
    end

    local damage = (config and config.Damage) or 10

    local path = SimplePath.new(model)

    spawn(function()
        while humanoid.Health > 0 do
            local target
            local closest = math.huge
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (player.Character.HumanoidRootPart.Position - root.Position).Magnitude
                    if dist < closest then
                        closest = dist
                        target = player.Character
                    end
                end
            end

            if target then
                local targetRoot = target:FindFirstChild("HumanoidRootPart")
                if targetRoot then
                    path:Run(targetRoot)
                    if (targetRoot.Position - root.Position).Magnitude < 4 then
                        local telegraph = Instance.new("Part")
                        telegraph.Anchored = true
                        telegraph.CanCollide = false
                        telegraph.CanQuery = false
                        telegraph.Size = Vector3.new(6,0.1,6)
                        telegraph.Color = Color3.new(1,0,0)
                        telegraph.Transparency = 0.5
                        telegraph.CFrame = CFrame.new(targetRoot.Position)
                        telegraph.Parent = workspace
                        game.Debris:AddItem(telegraph,0.5)

                        task.wait(0.5)
                        CombatFramework:CreateHitbox{
                            Type         = "Sphere",
                            OriginCFrame = root.CFrame,
                            Radius       = 3,
                            Duration     = 0.1,
                            Filter       = { model },
                            OnHit        = function(hit)
                                CombatService:ApplyDamage(nil, hit, damage, "Physical")
                            end,
                        }
                        task.wait(1)
                    end
                end
            end

            RunService.Heartbeat:Wait()
        end
        path:Destroy()
    end)
end

return EnemyAI
