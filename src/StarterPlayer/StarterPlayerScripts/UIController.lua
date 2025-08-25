local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Knit.Knit)
local VestigeDefs = require(ReplicatedStorage.VestigeDefinitions)
local Flipper = require(ReplicatedStorage.Flipper)

local UIController = Knit.CreateController { Name = "UIController" }

function UIController:KnitInit()
    -- nothing needed here
end

function UIController:KnitStart()
    local player = Players.LocalPlayer
    local StatsService = Knit.GetService("StatsService")
    local DungeonService = Knit.GetService("DungeonService")
    local VestigeService = Knit.GetService("VestigeService")
    local CombatService = Knit.GetService("CombatService")
    local AbilityService = Knit.GetService("AbilityService")

    local gui = Instance.new("ScreenGui")
    gui.Name = "StatsGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 150, 0, 160)
    frame.Position = UDim2.new(1, -160, 0.25, 0)
    frame.AnchorPoint = Vector2.new(1, 0)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.BackgroundTransparency = 0.4
    frame.BorderSizePixel = 0
    frame.Parent = gui

    -- evolution button at top center
    local evolveBtn = Instance.new("TextButton")
    evolveBtn.Size = UDim2.new(0,120,0,30)
    evolveBtn.Position = UDim2.new(0.5,-60,0,5)
    evolveBtn.Text = "Evolve"
    evolveBtn.Parent = gui
    evolveBtn.MouseButton1Click:Connect(function()
        print("[UIController] Evolve button clicked")
        AbilityService:GetAvailableEvolutions():andThen(function(options)
            print("[UIController] Available evolutions:", typeof(options) == "table" and table.concat(options, ", ") or tostring(options))
            if typeof(options) ~= "table" then return end
            if #options == 1 then
                AbilityService:ConfirmEvolution(options[1])
            elseif #options > 1 then
                showEvolutionChoice(options)
            end
        end)
    end)

    -- display active vestige bonuses bottom-right
    local bonusFrame = Instance.new("Frame")
    bonusFrame.Size = UDim2.new(0,150,0,80)
    bonusFrame.Position = UDim2.new(1,-160,1,-90)
    bonusFrame.AnchorPoint = Vector2.new(1,1)
    bonusFrame.BackgroundColor3 = Color3.new(0,0,0)
    bonusFrame.BackgroundTransparency = 0.4
    bonusFrame.BorderSizePixel = 0
    bonusFrame.Parent = gui

    local bonusLayout = Instance.new("UIListLayout", bonusFrame)
    bonusLayout.Padding = UDim.new(0,2)
    local bonusLabels = {}
    local categoryTotals = {}

    local labels = {}
    local statNames = {
        "MaxHealth",
        "Health",
        "HealthRegen",
        "Mana",
        "MaxMana",
        "ManaRegen",
        "PhysicalDamage",
        "MagicPower",
        "PhysicalResistance",
        "MagicResistance",
    }
    for i, name in ipairs(statNames) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -10, 0, 18)
        lbl.Position = UDim2.new(0, 5, 0, (i - 1) * 18)
        lbl.BackgroundTransparency = 1
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.SourceSans
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.TextScaled = false
        lbl.Parent = frame
        labels[name] = lbl
    end

    local function showUpgrade(abilityList, vestigeList)
        local gui2 = Instance.new("ScreenGui")
        gui2.Name = "UpgradeGui"
        gui2.Parent = player:WaitForChild("PlayerGui")

        local f = Instance.new("Frame", gui2)
        f.Size = UDim2.new(0, 200, 0, 30 * (#abilityList + #vestigeList))
        f.Position = UDim2.new(0.5, -100, 0.5, -f.Size.Y.Offset/2)
        f.BackgroundColor3 = Color3.new(0,0,0)
        f.BackgroundTransparency = 0.4
        f.BorderSizePixel = 0

        local y = 0
        for _, ability in ipairs(abilityList) do
            local btn = Instance.new("TextButton", f)
            btn.Size = UDim2.new(1, -10, 0, 28)
            btn.Position = UDim2.new(0,5,0,y)
            y = y + 30
            btn.Text = "Upgrade "..ability
            btn.MouseButton1Click:Connect(function()
                DungeonService:PickAbilityUpgrade(ability)
                gui2:Destroy()
            end)
        end
        for _, v in ipairs(vestigeList) do
            local btn = Instance.new("TextButton", f)
            btn.Size = UDim2.new(1, -10, 0, 28)
            btn.Position = UDim2.new(0,5,0,y)
            y = y + 30
            btn.Text = "Vestige: "..v
            btn.MouseButton1Click:Connect(function()
                DungeonService:PickVestige(v)
                gui2:Destroy()
            end)
        end
    end

    local function showEvolutionPrompt(newClass)
        local gui2 = Instance.new("ScreenGui")
        gui2.Name = "EvolutionPrompt"
        gui2.Parent = player:WaitForChild("PlayerGui")

        local f = Instance.new("Frame", gui2)
        f.Size = UDim2.new(0,180,0,90)
        f.Position = UDim2.new(0.5,-90,0.5,-45)
        f.BackgroundColor3 = Color3.fromRGB(50,50,50)
        f.BackgroundTransparency = 0.2
        f.BorderSizePixel = 0

        local label = Instance.new("TextLabel", f)
        label.Size = UDim2.new(1,0,0,30)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1,1,1)
        label.Text = "Evolve into "..newClass.."?"

        local yes = Instance.new("TextButton", f)
        yes.Size = UDim2.new(0.45,0,0,28)
        yes.Position = UDim2.new(0.05,0,1,-33)
        yes.Text = "Yes"
        yes.MouseButton1Click:Connect(function()
            AbilityService:ConfirmEvolution(newClass)
            gui2:Destroy()
        end)

        local no = Instance.new("TextButton", f)
        no.Size = UDim2.new(0.45,0,0,28)
        no.Position = UDim2.new(0.5,0,1,-33)
        no.Text = "No"
        no.MouseButton1Click:Connect(function()
            gui2:Destroy()
        end)
    end

    local function showEvolutionChoice(options)
        local gui2 = Instance.new("ScreenGui")
        gui2.Name = "EvolutionChoice"
        gui2.Parent = player:WaitForChild("PlayerGui")

        local f = Instance.new("Frame", gui2)
        f.Size = UDim2.new(0,180,0,30*#options)
        f.Position = UDim2.new(0.5,-90,0.5,-15*#options)
        f.BackgroundColor3 = Color3.fromRGB(50,50,50)
        f.BackgroundTransparency = 0.2
        f.BorderSizePixel = 0

        local y = 0
        for _, className in ipairs(options) do
            local btn = Instance.new("TextButton", f)
            btn.Size = UDim2.new(1,-10,0,28)
            btn.Position = UDim2.new(0,5,0,y)
            y = y + 30
            btn.Text = className
            btn.MouseButton1Click:Connect(function()
                AbilityService:ConfirmEvolution(className)
                gui2:Destroy()
            end)
        end
    end

    local function refresh(stats)
        for _, name in ipairs(statNames) do
            local lbl = labels[name]
            if lbl and stats then
                lbl.Text = string.format("%s: %s", name, tostring(stats[name]))
            end
        end
    end

    StatsService.StatsUpdated:Connect(function(updated)
        refresh(updated)
    end)

    StatsService:GetStats():andThen(refresh)

    DungeonService.OfferUpgrade:Connect(function(abilities, vestiges)
        showUpgrade(abilities, vestiges)
    end)

    if AbilityService.PromptEvolution then
        AbilityService.PromptEvolution:Connect(function(newClass)
            showEvolutionPrompt(newClass)
        end)
    end

    if DungeonService.PromptNextWave then
        DungeonService.PromptNextWave:Connect(function()
            local btn = Instance.new("TextButton", gui)
            btn.Size = UDim2.new(0,120,0,30)
            btn.Position = UDim2.new(0.5,-60,0.6,0)
            btn.Text = "Start Next Wave"
            btn.MouseButton1Click:Connect(function()
                DungeonService:StartNextWave()
                btn:Destroy()
            end)
            task.delay(5, function()
                if btn and btn.Parent then
                    btn:Destroy()
                end
            end)
        end)
    end

    if VestigeService.ShowVestigePicked then
        VestigeService.ShowVestigePicked:Connect(function(name, total)
            -- determine category and update display when a bonus activates
            local cat
            for c, def in pairs(VestigeDefs) do
                if def.Minor[name] or def.Major[name] then
                    cat = c
                    break
                end
            end
            if cat then
                categoryTotals[cat] = total
                local bonuses = VestigeDefs[cat].Bonuses
                if bonuses[total] then
                    local lbl = bonusLabels[cat]
                    if not lbl then
                        lbl = Instance.new("TextLabel")
                        lbl.Size = UDim2.new(1,-10,0,18)
                        lbl.BackgroundTransparency = 1
                        lbl.TextColor3 = Color3.new(1,1,1)
                        lbl.TextXAlignment = Enum.TextXAlignment.Right
                        lbl.Parent = bonusFrame
                        bonusLabels[cat] = lbl
                    end
                    lbl.Text = cat..": "..tostring(total)
                end
            end
        end)
    end

    if VestigeService.RequestReplacement then
        VestigeService.RequestReplacement:Connect(function(newVestige, current)
            local gui2 = Instance.new("ScreenGui")
            gui2.Name = "ReplaceVestigeGui"
            gui2.Parent = player:WaitForChild("PlayerGui")

            local f = Instance.new("Frame", gui2)
            f.Size = UDim2.new(0,200,0,30*(#current+1))
            f.Position = UDim2.new(0.5,-100,0.5,-f.Size.Y.Offset/2)
            f.BackgroundColor3 = Color3.new(0,0,0)
            f.BackgroundTransparency = 0.4
            f.BorderSizePixel = 0

            local title = Instance.new("TextLabel", f)
            title.Size = UDim2.new(1,0,0,24)
            title.BackgroundTransparency = 1
            title.TextColor3 = Color3.new(1,1,1)
            title.Text = "Replace with "..newVestige

            local y = 24
            for _, v in ipairs(current) do
                local btn = Instance.new("TextButton", f)
                btn.Size = UDim2.new(1,-10,0,28)
                btn.Position = UDim2.new(0,5,0,y)
                y = y + 30
                btn.Text = "Replace "..v
                btn.MouseButton1Click:Connect(function()
                    VestigeService:ReplaceVestige(v, newVestige)
                    gui2:Destroy()
                end)
            end
        end)
    end

    if CombatService.ShowDamageNumber then
        CombatService.ShowDamageNumber:Connect(function(target, amount, isCrit)
            if typeof(target) ~= "Instance" then return end
            local root = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Torso")
            if not root then return end
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0,100,0,50)
            bb.Adornee = root
            bb.AlwaysOnTop = true
            bb.Parent = gui

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1,0,1,0)
            lbl.BackgroundTransparency = 1
            lbl.TextColor3 = isCrit and Color3.new(1,0.2,0.2) or Color3.new(1,1,1)
            lbl.Text = tostring(amount)
            lbl.Font = Enum.Font.SourceSansBold
            lbl.TextScaled = true
            lbl.Parent = bb
            lbl.TextTransparency = 0

            local motor = Flipper.SingleMotor.new(0)
            motor:onStep(function(value)
                bb.StudsOffset = Vector3.new(0, value * 1.5, 0)
                lbl.TextTransparency = value
            end)
            motor:onComplete(function()
                bb:Destroy()
            end)
            motor:setGoal(Flipper.Spring.new(1))
        end)
    end

    if CombatService.HitEffect then
        CombatService.HitEffect:Connect(function(target)
            if typeof(target) ~= "Instance" then return end
            local root = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Torso")
            if not root then return end
            local p = Instance.new("ParticleEmitter")
            p.Texture = "rbxasset://textures/particles/flame_main.dds"
            p.Lifetime = NumberRange.new(0.2)
            p.Rate = 0
            p.Speed = NumberRange.new(0)
            p.Parent = root
            p:Emit(10)
            task.delay(0.5, function()
                p:Destroy()
            end)
            local snd = Instance.new("Sound")
            snd.SoundId = "rbxassetid://12222225"
            snd.Volume = 0.5
            snd.Parent = root
            snd:Play()
            game.Debris:AddItem(snd,1)
        end)
    end
end

return UIController
