local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

-- BeamComponent creates a continuous beam between the player and the target
-- point in the direction the character is facing.  The previous implementation
-- spawned neon parts every tick which caused a choppy visual and overlapping
-- beams.  This version uses Roblox's Beam object with attachments so the beam
-- smoothly follows the player's aim.

local BeamComponent = {}

local ACTIVE_BEAMS = {}
local LASER_STATE = {}

local Players = game:GetService("Players")

Players.PlayerRemoving:Connect(function(plr)
    ACTIVE_BEAMS[plr] = nil
    LASER_STATE[plr] = nil
end)

function BeamComponent.AbilityUsed(player)
    local state = LASER_STATE[player]
    if state and state.ReloadEnd and tick() < state.ReloadEnd then
        state.ReloadEnd = tick() + state.ReloadTime
    end
end

-- create a beam with attachments for the player's HRP and a movable target part
local function createBeam(hrp)
    local att0 = hrp:FindFirstChild("BeamAttachment")
    if not att0 then
        att0 = Instance.new("Attachment")
        att0.Name = "BeamAttachment"
        att0.Parent = hrp
    end

    local targetPart = Instance.new("Part")
    targetPart.Size = Vector3.new(0.1, 0.1, 0.1)
    targetPart.Transparency = 1
    targetPart.Anchored = true
    targetPart.CanCollide = false
    targetPart.Parent = Workspace

    local att1 = Instance.new("Attachment")
    att1.Parent = targetPart

    local beam = Instance.new("Beam")
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.Width0 = 0.35
    beam.Width1 = 0.35
    beam.LightEmission = 1
    beam.Color = ColorSequence.new(Color3.fromRGB(0, 170, 255))
    beam.Parent = Workspace

    return beam, targetPart
end

function BeamComponent:Execute(player, abilityData, params)
    params = params or {}

    local isLaser = abilityData.Name == "LaserBeam"
    local state
    if isLaser then
        state = LASER_STATE[player]
        if not state then
            state = {
                Fuel = abilityData.FuelCapacity or 100,
                MaxFuel = abilityData.FuelCapacity or 100,
                FuelPerSecond = abilityData.FuelPerSecond or 10,
                ReloadTime = abilityData.ReloadTime or 1.7,
                ReloadEnd = 0,
            }
            LASER_STATE[player] = state
        end
    end

    if params.Stop then
        local entry = ACTIVE_BEAMS[player]
        if entry and not entry.Destroyed then
            entry.Destroyed = true
            if entry.Beam then entry.Beam:Destroy() end
            if entry.Target then entry.Target:Destroy() end
            ACTIVE_BEAMS[player] = nil
        end
        return
    end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local tickRate = abilityData.DamageInterval or 0.8
    local range = abilityData.Range or 20
    local duration = abilityData.Duration or 0

    if params.Holding then
        local entry = ACTIVE_BEAMS[player]
        if entry and not entry.Destroyed then
            return
        end

        if isLaser then
            if tick() < state.ReloadEnd or state.Fuel <= 0 then
                return
            end
        end

        local beam, target = createBeam(hrp)

        entry = {
            Beam = beam,
            Target = target,
            StartTime = tick(),
            Destroyed = false,
        }
        ACTIVE_BEAMS[player] = entry

        task.spawn(function()
            local nextDamage = 0
            local last = tick()
            while not entry.Destroyed do
                local now = tick()
                local dt = now - last
                last = now

                if isLaser then
                    state.Fuel -= dt * state.FuelPerSecond
                    if state.Fuel <= 0 then
                        state.Fuel = 0
                        break
                    end
                end

                if duration > 0 and now - entry.StartTime > duration then
                    break
                end

                local origin = hrp.Position
                local direction = hrp.CFrame.LookVector * range
                local endPos = origin + direction
                local result = Workspace:Raycast(origin, direction)
                if result and result.Instance then
                    endPos = result.Position
                    if tick() >= nextDamage then
                        local model = result.Instance:FindFirstAncestorOfClass("Model")
                        if model then
                            local combatService = Knit.GetService("CombatService")
                            combatService:ApplyDamage(player, model, abilityData.Damage or 0, abilityData.DamageType)
                        end
                        nextDamage = tick() + tickRate
                    end
                end

                target.CFrame = CFrame.new(endPos)

                task.wait(0.03)
            end

            entry.Destroyed = true
            beam:Destroy()
            target:Destroy()
            ACTIVE_BEAMS[player] = nil

            if isLaser and state.Fuel <= 0 then
                state.ReloadEnd = tick() + state.ReloadTime
                state.Fuel = state.MaxFuel
            end
        end)
    else
        local beam, target = createBeam(hrp)

        local nextDamage = 0
        local elapsed = 0
        while elapsed < duration do
            local origin = hrp.Position
            local direction = hrp.CFrame.LookVector * range
            local endPos = origin + direction
            local result = Workspace:Raycast(origin, direction)
            if result and result.Instance then
                endPos = result.Position
                if tick() >= nextDamage then
                    local model = result.Instance:FindFirstAncestorOfClass("Model")
                    if model then
                        local combatService = Knit.GetService("CombatService")
                        combatService:ApplyDamage(player, model, abilityData.Damage or 0, abilityData.DamageType)
                    end
                    nextDamage = tick() + tickRate
                end
            end

            target.CFrame = CFrame.new(endPos)
            task.wait(0.03)
            elapsed += 0.03
        end

        beam:Destroy()
        target:Destroy()
    end
end

return BeamComponent
