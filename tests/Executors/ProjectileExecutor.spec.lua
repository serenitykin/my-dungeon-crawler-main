return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local executor = require(ReplicatedStorage.ServerScriptService.Knit.Executors.ProjectileExecutor)
    describe("ProjectileExecutor", function()
        it("executes without error", function()
            local fakePlayer = { Character = Instance.new("Model") }
            fakePlayer.Character.Name = "Dummy"
            local hrp = Instance.new("Part")
            hrp.Name = "HumanoidRootPart"
            hrp.Parent = fakePlayer.Character
            expect(function()
                executor:Execute(fakePlayer, {Type="Projectile", Damage=10, ProjectileType="Arrow"}, {})
            end).never.to.throw()
        end)
    end)
end
