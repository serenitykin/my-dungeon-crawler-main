return {
    -- M1: Nano Spray
    {
        Name = "NanoSpray",
        Slot = 1,
        Type = "Heal",
        Damage = 16,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
        HealPercent = 0.10,
    },
    -- M2: Adrenaline Catalyst
    {
        Name = "AdrenalineCatalyst",
        Slot = 2,
        Type = "Buff",
        Damage = 0,
        ManaCost = 30,
        Cooldown = 12,
    },
    -- Passive: Adaptive Nanites
    {
        Name = "AdaptiveNanites",
        Slot = 0,
        Type = "Passive",
        MaxStacks = 10,
    },
    -- Nano-Mend+
    {
        Name = "NanoMendPlus",
        Slot = 3,
        Type = "Heal",
        Damage = 0,
        ManaCost = 50,
        Cooldown = 20,
        HealPercent = 0.25,
    },
    -- Barrier Infusion
    {
        Name = "BarrierInfusion",
        Slot = 4,
        Type = "Shield",
        Damage = 0,
        ManaCost = 45,
        Cooldown = 25,
    },
    -- Resurrection Protocol
    {
        Name = "ResurrectionProtocol",
        Slot = 5,
        Type = "Resurrect",
        Damage = 0,
        ManaCost = 80,
        Cooldown = 120,
    },
}
