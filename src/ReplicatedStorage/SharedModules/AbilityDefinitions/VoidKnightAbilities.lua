return {
    -- M1: Void Cleave
    {
        Name = "VoidCleave",
        Slot = 1,
        Type = "Melee",
        Damage = 32,
        DamageScaling = 1.00,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 1.7,
    },
    -- M2: Abyssal Sunder
    {
        Name = "AbyssalSunder",
        Slot = 2,
        Type = "Melee",
        Damage = 60,
        DamageScaling = 0.90,
        ManaCost = 0,
        Cooldown = 8,
    },
    -- Passive: Void Symbiosis
    {
        Name = "VoidSymbiosis",
        Slot = 0,
        Type = "Passive",
        VoidDrain = 10,
    },
    -- Oblivion Strike
    {
        Name = "OblivionStrike",
        Slot = 3,
        Type = "Leap",
        Damage = 80,
        DamageScaling = 1.10,
        ManaCost = 0,
        Cooldown = 10,
    },
    -- Eclipse Barrier
    {
        Name = "EclipseBarrier",
        Slot = 4,
        Type = "Shield",
        Damage = 0,
        ManaCost = 0,
        Cooldown = 18,
        ShieldPercent = 0.20,
    },
    -- Void Surge
    {
        Name = "VoidSurge",
        Slot = 5,
        Type = "AoE",
        Damage = 100,
        DamageScaling = 1.00,
        ManaCost = 0,
        Cooldown = 25,
    }
}
