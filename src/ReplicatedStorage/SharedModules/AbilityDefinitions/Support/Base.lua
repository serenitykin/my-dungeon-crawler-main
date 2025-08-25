-- Support Base Abilities
return {
    -- M1: Laser Beam
    {
        Name = "LaserBeam",
        Type = "Beam",
        Damage = 6,
        DamageScaling = 1.00, -- 100% Magic Vestige
        ManaCost = 0,
        Cooldown = 0,
        ChannelStartDelay = 0.6,
        ChargeTime = 2,
        DamageInterval = 0.8,
        RestartDelay = 0.5,
        HoldToUse = true,
        FuelCapacity = 100,
        FuelPerSecond = 10,
        ReloadTime = 1.7,
        Duration = 0
    },
    -- M2: Repulsor Blast
    {
        Name = "RepulsorBlast",
        Type = "AoE",
        Damage = 16,
        DamageScaling = 0.60,    -- 60% Magic Vestige
        ManaCost = 25,
        Cooldown = 8,
        Knockback = true
    },
    -- Passive: Overclocked Circuits
    {
        Name = "OverclockedCircuits",
        Type = "Passive",
        AbilityHastePerAllySupported = 0.05,
        HasteDuration = 4,
        MaxStacks = 5
    },
    -- Base Ability: Nano-Mend
    {
        Name = "NanoMend",
        Type = "Heal",
        HealPercent = 0.15,
        HealOverTimeSeconds = 4,
        ManaCost = 20,
        Cooldown = 6,
        HealScaling = 0.50,    -- 50% Magic Vestige
        ShieldPercentOnFull = 0.05,
        ShieldDuration = 5,
        EvolvesInto = "Bioengineer"
    },
    -- Base Ability: Kinetic Ward
    {
        Name = "KineticWard",
        Type = "Shield",
        ShieldValue = 100,
        ManaCost = 25,
        Cooldown = 12,
        ShieldScaling = 0.50,    -- 50% Shield Vestige
        Duration = 6,
        EvolvesInto = "Sentinel"
    },
    -- Base Ability: Neural Link
    {
        Name = "NeuralLink",
        Type = "Debuff",
        DamageReduction = 0.08,
        DamageScaling = 0.50,    -- 50% Magic Vestige
        ManaCost = 35,
        Cooldown = 18,
        Duration = 6,
        JumpOnDeath = true,
        EvolvesInto = "Puppeteer"
    }
}