return {
    -- M1: Thunderclap
    {
        Name = "Thunderclap",
        Slot = 1,
        Type = "AoE",
        Damage = 30,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 1.7,
    },
    -- M2: Lightning Lash
    {
        Name = "LightningLash",
        Slot = 2,
        Type = "Grapple",
        Damage = 80,
        DamageScaling = 0.80,
        ManaCost = 30,
        Cooldown = 12,
    },
    -- Passive: Static Overload
    {
        Name = "StaticOverload",
        Slot = 0,
        Type = "Passive",
        MaxCharge = 100,
    },
    -- Storm Bulwark
    {
        Name = "StormBulwark",
        Slot = 3,
        Type = "Shield",
        Damage = 0,
        ManaCost = 45,
        Cooldown = 13,
    },
    -- Thunderous Pull
    {
        Name = "ThunderousPull",
        Slot = 4,
        Type = "AoE",
        Damage = 55,
        DamageScaling = 0.60,
        ManaCost = 50,
        Cooldown = 22,
    },
    -- Capacitor Surge
    {
        Name = "CapacitorSurge",
        Slot = 5,
        Type = "Buff",
        Damage = 0,
        ManaCost = 60,
        Cooldown = 40,
    },
}
