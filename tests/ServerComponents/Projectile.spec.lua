return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local ServerProjectile = require(ReplicatedStorage.ServerScriptService.Components.Projectile)

    describe("Projectile", function()
        it("fires a default projectile", function()
            local origin = Instance.new("Part")
            origin.Position = Vector3.new(0,0,0)
            local bullet = ServerProjectile.Fire(origin, Vector3.new(0,0,-10), {Speed=60, Lifetime=1})
            expect(bullet).to.be.ok()
            if bullet then bullet:Destroy() end
        end)

        it("fires an arrow projectile", function()
            local origin = Instance.new("Part")
            origin.Position = Vector3.new(0,0,0)
            local bullet = ServerProjectile.Fire(origin, Vector3.new(0,0,-10), {Speed=60, Lifetime=1, ProjectileType="Arrow"})
            expect(bullet).to.be.ok()
            if bullet then bullet:Destroy() end
        end)
    end)
end
