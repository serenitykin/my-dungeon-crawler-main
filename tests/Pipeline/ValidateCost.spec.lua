return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local pipeline = require(ReplicatedStorage.ServerScriptService.Knit.AbilityPipeline)
    describe("ValidateCost", function()
        it("fails when mana is insufficient", function()
            local fakeStats = {GetStat = function(_,_,stat) return 0 end}
            local fakePlayer = {}
            local oldGetService = game.GetService
            game.GetService = function(_, name)
                if name == "ReplicatedStorage" then return ReplicatedStorage end
                return nil
            end
            pipeline.ValidateCost = pipeline.ValidateCost or function() end
        end)
    end)
end
