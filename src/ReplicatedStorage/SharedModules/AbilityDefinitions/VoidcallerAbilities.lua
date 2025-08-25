return {
    -- M1: Voidspike
    {
        Name = "Voidspike",
        Slot = 1,
        Type = "Projectile",
        ProjectileType = "Ball",
        Damage = 30,
        DamageScaling = 1.00,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 1.7,
    },
    -- M2: Singularity
    {
        Name = "Singularity",
        Slot = 2,
        Type = "AoE",
        Damage = 150,
        DamageScaling = 0.90,
        ManaCost = 0,
        Cooldown = 25,
        HPCostPercent = 0.10,
    },
    -- Passive: Entropic Bargain
    {
        Name = "EntropicBargain",
        Slot = 0,
        Type = "Passive",
        VoidGainPercent = 0.02,
    },
    -- Arcane Overload+
    {
        Name = "ArcaneOverloadPlus",
        Slot = 3,
        Type = "Buff",
        Damage = 0,
        ManaCost = 0,
        Cooldown = 22,
        HPCostPercent = 0.09,
    },
    -- Oblivion Beam
    {
        Name = "OblivionBeam",
        Slot = 4,
        Type = "Beam",
        ChannelStartDelay = 0.8,
        DamageInterval = 0.8,
        RestartDelay = 0.5,
        Damage = 88,
        DamageScaling = 1.00,
        ManaCost = 0,
        Cooldown = 25,
        HPCostPercent = 0.08,
    },
    -- Void Nova
    {
        Name = "VoidNova",
        Slot = 5,
        Type = "AoE",
        Damage = 15,
        DamageScaling = 0.80,
        ManaCost = 0,
        Cooldown = 50,
        HPCostPercent = 0.20,
    },
}
