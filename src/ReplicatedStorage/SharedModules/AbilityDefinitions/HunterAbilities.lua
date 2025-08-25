return {
    -- M1: Precise Arrow
    {
        Name = "PreciseArrow",
        Slot = 1,
        Type = "Ranged",
        ProjectileType = "Arrow",
        Damage = 18,
        DamageScaling = 1.50,
        ManaCost = 0,
        Cooldown = 0,
        ChargeTime = 0.8,
        ShotDelay = 0.3,
        MinDrawTime = 0.5,
        MaxDrawTime = 2,
    },
    -- M2: Poisoned Darts
    {
        Name = "PoisonedDarts",
        Slot = 2,
        Type = "Ranged",
        ProjectileType = "Arrow",
        Damage = 15,
        DamageScaling = 0.70,
        ManaCost = 15,
        Cooldown = 8,
    },
    -- Passive: Predator's Mark
    {
        Name = "PredatorsMark",
        Slot = 0,
        Type = "Passive",
    },
    -- Hunting Ground
    {
        Name = "HuntingGround",
        Slot = 3,
        Type = "Buff",
        Damage = 0,
        DamageScaling = 0.80,
        ManaCost = 50,
        Cooldown = 30,
        Duration = 12,
    },
    -- Arrow Rain
    {
        Name = "ArrowRain",
        Slot = 4,
        Type = "AoE",
        Damage = 15,
        DamageScaling = 0.70,
        ManaCost = 22,
        Cooldown = 11,
    },
    -- Explosive Shot
    {
        Name = "ExplosiveShot",
        Slot = 5,
        Type = "Projectile",
        ProjectileType = "Arrow",
        Damage = 75,
        DamageScaling = 1.00,
        ManaCost = 30,
        Cooldown = 18,
    },
}
