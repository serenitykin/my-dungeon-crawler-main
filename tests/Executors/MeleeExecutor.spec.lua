return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local executor = require(ReplicatedStorage.ServerScriptService.Knit.Executors.MeleeExecutor)
    describe("MeleeExecutor", function()
        it("executes without error", function()
            local fakePlayer = { Character = Instance.new("Model") }
            fakePlayer.Character.Name = "Dummy"
            local hrp = Instance.new("Part")
            hrp.Name = "HumanoidRootPart"
            hrp.Parent = fakePlayer.Character
            expect(function()
                executor:Execute(fakePlayer, {Type="Melee", Damage=10}, {})
            end).never.to.throw()
        end)
    end)
end
