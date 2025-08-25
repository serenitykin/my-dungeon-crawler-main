return {
    -- M1: Rending Swipe
    {
        Name = "RendingSwipe",
        Slot = 1,
        Type = "Melee",
        Damage = 30,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
    },
    -- M2: Ice Clone
    {
        Name = "IceClone",
        Slot = 2,
        Type = "Clone",
        Damage = 0,
        DamageScaling = 0.50,
        ManaCost = 0,
        Cooldown = 12,
    },
    -- Passive: Frost Synergy
    {
        Name = "FrostSynergy",
        Slot = 0,
        Type = "Passive",
    },
    -- Shattered Mirage
    {
        Name = "ShatteredMirage",
        Slot = 3,
        Type = "Projectile",
        ProjectileType = "Shard",
        Damage = 30,
        DamageScaling = 0.80,
        ManaCost = 50,
        Cooldown = 15,
    },
    -- Phantom Swap
    {
        Name = "PhantomSwap",
        Slot = 4,
        Type = "Teleport",
        Damage = 50,
        DamageScaling = 0.70,
        ManaCost = 40,
        Cooldown = 10,
    },
    -- Avalanche Onslaught
    {
        Name = "AvalancheOnslaught",
        Slot = 5,
        Type = "Dash",
        Damage = 80,
        DamageScaling = 0.90,
        ManaCost = 65,
        Cooldown = 20,
    },
}
