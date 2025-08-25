--!strict
-- Spawns stationary dummies for players to test damage numbers

local Workspace = game:GetService("Workspace")

local template = Workspace:FindFirstChild("Dummy")
if template then
    -- clone once so we have a copy for respawning after removing from Workspace
    local templateClone = template:Clone()

    local basePos
    if template.PrimaryPart then
        basePos = template.PrimaryPart.Position
    else
        basePos = template:GetPivot().Position
    end

    -- helper to spawn a dummy with optional config
    local function spawnDummy(name: string, offset: number, opts: {MaxHealth: number?, Ally: boolean?}?)
        opts = opts or {}
        local dummy = templateClone:Clone()
        dummy.Name = name
        dummy.Parent = Workspace

        local pos = basePos + Vector3.new(offset, 0, -10)
        if dummy.PrimaryPart then
            dummy:PivotTo(CFrame.new(pos))
        else
            dummy:MoveTo(pos)
        end

        for _, obj in ipairs(dummy:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Anchored = false
            end
        end

        local humanoid = dummy:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if opts.MaxHealth then
                humanoid.MaxHealth = opts.MaxHealth
            end
            humanoid.Health = humanoid.MaxHealth
            
            humanoid.Died:Connect(function()
                task.delay(2, function()
                    if dummy and dummy.Parent then
                        dummy:Destroy()
                    end
                    spawnDummy(name, offset, opts)
                end)
            end)
        end

        if opts.Ally then
            dummy:SetAttribute("IsAlly", true)
            if humanoid then
                humanoid.Health = humanoid.MaxHealth * 0.5
                task.spawn(function()
                    while dummy.Parent do
                        task.wait(10)
                        humanoid.Health = math.min(humanoid.MaxHealth * 0.5, humanoid.MaxHealth)
                    end
                end)
            end
        end
    end

    local spacing = 8
    spawnDummy("DamageDummy1", spacing * 1)
    spawnDummy("DamageDummy2", spacing * 2)
    spawnDummy("DamageDummy3", spacing * 3)
    spawnDummy("AllyDummy",   spacing * 4, {Ally = true})
    spawnDummy("TankDummy",   spacing * 5, {MaxHealth = 2000})

    -- remove the template from the Workspace
    template:Destroy()
end
