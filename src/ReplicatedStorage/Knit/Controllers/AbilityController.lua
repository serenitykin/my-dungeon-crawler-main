-- ReplicatedStorage/Knit/Controllers/AbilityController.lua
local Players              = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage    = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit.Knit)
local AbilityDefs = require(ReplicatedStorage.SharedModules.AbilityDefinitions.AbilityDefinitions)
local AbilityController = Knit.CreateController { Name = "AbilityController" }

function AbilityController:KnitInit()
    self.AbilityService = Knit.GetService("AbilityService")
    self.Player         = Players.LocalPlayer
end

function AbilityController:KnitStart()

    -- Bind left-click to slot 1 (M1)
    ContextActionService:BindAction(
        "MeleeAttack",
        function(_, state)
            local className = self.Player:GetAttribute("SelectedClass")
            if not className then return end
            local classAbilities = AbilityDefs[className]
            local m1 = classAbilities and classAbilities[1]
            if not m1 then return end

            if state == Enum.UserInputState.Begin then
                if m1.HoldToUse then
                    if self._laserNext and tick() < self._laserNext then return end
                    self._holdingM1 = true
                    task.spawn(function()
                        local delayTime = m1.ChargeTime or m1.ChannelStartDelay
                        if delayTime then
                            task.wait(delayTime)
                        end
                        if self._holdingM1 then
                            self.AbilityService:UseAbility(className, 1, {Holding = true})
                        end
                    end)
                elseif m1.ProjectileType == "Arrow" then
                    self._holdingM1 = true
                    self._drawStart = tick()
                else
                    self.AbilityService:UseAbility(className, 1, nil)
                end
            elseif state == Enum.UserInputState.End then
                if m1.HoldToUse then
                    self._holdingM1 = false
                    self._laserNext = tick() + (m1.RestartDelay or 0)
                    self.AbilityService:UseAbility(className, 1, {Stop = true})
                elseif m1.ProjectileType == "Arrow" then
                    if self._holdingM1 then
                        local hold = tick() - (self._drawStart or tick())
                        self._holdingM1 = false
                        if hold >= (m1.MinDrawTime or 0) then
                            local drawTime = math.min(hold, m1.MaxDrawTime or 2)
                            self.AbilityService:UseAbility(className, 1, {DrawTime = drawTime})
                        end
                    end
                else
                    self._holdingM1 = false
                end
            end
        end,
        true,
        Enum.UserInputType.MouseButton1
    )

    -- Bind right-click to slot 2 (M2)
    ContextActionService:BindAction(
        "Ability2",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                local className = self.Player:GetAttribute("SelectedClass")
                if not className then return end
                print("[AbilityController] M2 pressed for class", className)
                -- pass slot = 2
                self.AbilityService:UseAbility(className, 2, nil)
                    :andThen(function(success, reason)
                        if not success then
                            warn("[AbilityController] M2 failed:", reason)
                        else
                            print("[AbilityController] M2 succeeded")
                        end
                    end)
            end
        end,
        true,
        Enum.UserInputType.MouseButton2
    )

    -- Bind E → ability slot 4
    ContextActionService:BindAction(
        "AbilityE",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                local className = self.Player:GetAttribute("SelectedClass")
                if not className then return end
                print("[AbilityController] AbilityE pressed for class", className)
                self.AbilityService:UseAbility(className, 4, nil)
                    :andThen(function(success, reason)
                        if not success then
                            warn("[AbilityController] AbilityE failed:", reason)
                        else
                            print("[AbilityController] AbilityE succeeded")
                        end
                    end)
            end
        end,
        false,
        Enum.KeyCode.E
    )

    -- Bind R → ability slot 5
    ContextActionService:BindAction(
        "AbilityR",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                local className = self.Player:GetAttribute("SelectedClass")
                if not className then return end
                print("[AbilityController] AbilityR pressed for class", className)
                self.AbilityService:UseAbility(className, 5, nil)
                    :andThen(function(success, reason)
                        if not success then
                            warn("[AbilityController] AbilityR failed:", reason)
                        else
                            print("[AbilityController] AbilityR succeeded")
                        end
                    end)
            end
        end,
        false,
        Enum.KeyCode.R
    )

    -- Bind T → ability slot 6
    ContextActionService:BindAction(
        "AbilityT",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                local className = self.Player:GetAttribute("SelectedClass")
                if not className then return end
                print("[AbilityController] AbilityT pressed for class", className)
                self.AbilityService:UseAbility(className, 6, nil)
                    :andThen(function(success, reason)
                        if not success then
                            warn("[AbilityController] AbilityT failed:", reason)
                        else
                            print("[AbilityController] AbilityT succeeded")
                        end
                    end)
            end
        end,
        false,
        Enum.KeyCode.T
    )

    -- Bind Space → passive slot 3 (if any)
    ContextActionService:BindAction(
        "AbilityPassive",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                local className = self.Player:GetAttribute("SelectedClass")
                if not className then return end
                print("[AbilityController] Passive pressed for class", className)
                self.AbilityService:UseAbility(className, 3, nil)
                    :andThen(function(success, reason)
                        if not success then
                            warn("[AbilityController] Passive failed:", reason)
                        else
                            print("[AbilityController] Passive succeeded")
                        end
                    end)
            end
        end,
        false,
        Enum.KeyCode.Space
    )
end

return AbilityController
