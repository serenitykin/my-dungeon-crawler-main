return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local components = {
        "ValidateCostComponent",
        "CostComponent",
        "EvolutionComponent",
        "TeleportComponent",
        "GrappleComponent",
        "ChannelComponent",
        "BeamComponent",
        "ConeComponent",
        "RaySweepComponent",
        "DebuffComponent",
        "ShieldComponent",
        "PassiveComponent",
        "ResourceRegenComponent",
        "StackComponent",
        "ProcComponent",
        "SummonComponent",
        "DeployableComponent",
        "TetherComponent",
        "ProjectileComponent",
        "CloneComponent",
        "PullComponent",
        "KnockbackComponent",
        "HealComponent",
        "ExecuteComponent",
    }

    describe("AbilityComponents", function()
        for _, name in ipairs(components) do
            it(name .. " loads", function()
                local module = require(ReplicatedStorage.SharedModules.AbilityComponents[name])
                expect(module.Execute).to.be.ok()
                expect(function()
                    module.Execute({}, {}, {})
                end).never.to.throw()
            end)
        end
    end)
end
