return {
    -- M1: Precise Arrow (Human) / Claw Swipe (Bear)
    {
        Name = "PreciseArrow",
        Slot = 1,
        Type = "Ranged",
        ProjectileType = "Arrow",
        Damage = 18,
        DamageScaling = 1.00,
        ManaCost = 0,
        Cooldown = 0,
        ChargeTime = 0.8,
        ShotDelay = 0.3,
        MinDrawTime = 0.5,
        MaxDrawTime = 2,
    },
    -- M2: Wild Dash / Maul
    {
        Name = "WildDash",
        Slot = 2,
        Type = "Dash",
        Damage = 0,
        ManaCost = 25,
        Cooldown = 6,
    },
    -- Passive: Bond of the Wild
    {
        Name = "BondOfTheWild",
        Slot = 0,
        Type = "Passive",
    },
    -- Call of the Wild
    {
        Name = "CallOfTheWild",
        Slot = 3,
        Type = "Summon",
        Damage = 0,
        ManaCost = 60,
        Cooldown = 10,
    },
    -- Primal Instinct
    {
        Name = "PrimalInstinct",
        Slot = 4,
        Type = "Buff",
        Damage = 0,
        ManaCost = 35,
        Cooldown = 12,
    },
    -- Survivalist's Gambit
    {
        Name = "SurvivalistsGambit",
        Slot = 5,
        Type = "Teleport",
        Damage = 0,
        ManaCost = 45,
        Cooldown = 28,
    }
}
