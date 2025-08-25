return {
    -- M1: Elemental Strike
    {
        Name = "ElementalStrike",
        Slot = 1,
        Type = "Melee",
        Damage = 28,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
    },
    -- M2: Elemental Flux
    {
        Name = "ElementalFlux",
        Slot = 2,
        Type = "Charge",
        Damage = 60,
        DamageScaling = 0.80,
        ManaCost = 50,
        Cooldown = 6,
    },
    -- Passive: Elemental Harmony
    {
        Name = "ElementalHarmony",
        Slot = 0,
        Type = "Passive",
    },
    -- Elemental Strikes
    {
        Name = "ElementalStrikes",
        Slot = 3,
        Type = "Combo",
        Damage = 0,
        DamageScaling = 1.00,
        ManaCost = 50,
        Cooldown = 12,
    },
    -- Elemental Flow
    {
        Name = "ElementalFlow",
        Slot = 4,
        Type = "Dash",
        Damage = 0,
        ManaCost = 40,
        Cooldown = 14,
    },
    -- Elemental Domain
    {
        Name = "ElementalDomain",
        Slot = 5,
        Type = "Zone",
        Damage = 0,
        ManaCost = 70,
        Cooldown = 30,
    },
}
