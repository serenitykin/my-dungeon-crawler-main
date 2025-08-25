return {
    -- M1: Quickdraw Slash
    {
        Name = "QuickdrawSlash",
        Slot = 1,
        Type = "Melee",
        Damage = 24,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 1,
    },
    -- M2: Iaido Parry
    {
        Name = "IaidoParry",
        Slot = 2,
        Type = "Counter",
        Damage = 0,
        DamageScaling = 1.20,
        ManaCost = 30,
        Cooldown = 12,
        ParryWindow = 1,
    },
    -- Passive: Crimson Guillotine
    {
        Name = "CrimsonGuillotine",
        Slot = 0,
        Type = "Passive",
        BleedThreshold = 25,
        MissingHPMultiplier = 0.50,
        KillBleedMultiplier = 2,
    },
    -- Blood Moon Flurry
    {
        Name = "BloodMoonFlurry",
        Slot = 3,
        Type = "Melee",
        Damage = 0,
        DamageScaling = 1.00,
        ManaCost = 15,
        Cooldown = 8,
        Hits = 3,
    },
    -- Phantom Step
    {
        Name = "PhantomStep",
        Slot = 4,
        Type = "Dash",
        Damage = 50,
        DamageScaling = 0.90,
        ManaCost = 40,
        Cooldown = 15,
    },
    -- Finality Cut
    {
        Name = "FinalityCut",
        Slot = 5,
        Type = "Execute",
        Damage = 0,
        DamageScaling = 1.20,
        ManaCost = 60,
        Cooldown = 25,
    }
}
