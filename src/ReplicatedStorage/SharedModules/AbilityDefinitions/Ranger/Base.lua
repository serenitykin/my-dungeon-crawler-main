-- Ranger Base Abilities
return {
    -- M1: Precise Arrow
    {
        Name = "PreciseArrow",
        Type = "Ranged",
        ProjectileType = "Arrow",
        Damage = 8,
        DamageScaling = 1.00,    -- 100% Physical Vestige
        ManaCost = 0,
        Cooldown = 0,
        ChargeTime = 0.8,
        ShotDelay = 0.3,
        MinDrawTime = 0.5,
        MaxDrawTime = 2,
    },
    -- M2: Piercing Shot
    {
        Name = "PiercingShot",
        Type = "Ranged",
        ProjectileType = "Arrow",
        Damage = 16,
        DamageScaling = 0.80,    -- 80% Physical Vestige
        ManaCost = 35,
        Cooldown = 10,
        PierceMaxTargets = 3,
        PierceDamageFalloff = 0.15
    },
    -- Passive: Survival Instinct
    {
        Name = "SurvivalInstinct",
        Type = "Passive",
        DetectionRangeBonus = 0.05,
        RangedDamageBonus = 0.05
    },
    -- Base Ability: Eagle's Sight
    {
        Name = "EaglesSight",
        Type = "Buff",
        DamageIncrease = 0.20,
        DamageScaling = 0.70,    -- 70% Physical Vestige on buffed attacks
        ManaCost = 35,
        Cooldown = 16,
        Duration = 8,
        ReduceChargeTimeFactor = 0.50,
        ReduceCooldownFactor = 0.50,
        EvolvesInto = "Hunter"
    },
    -- Base Ability: Spirit Bear (Toggle)
    {
        Name = "SpiritBear",
        Type = "Toggle",
        ShieldAbsorptionPercentage = 0.60,
        MeleeDamageBonus = 0.20,
        RangedDamageReduction = 0.50,
        ManaDrainPerSecond = 0.04,    -- 4% mana per second
        Cooldown = 50,
        EvolvesInto = "Beastmaster"
    },
    -- Base Ability: Pulse Beacon (2 Charges)
    {
        Name = "PulseBeacon",
        Type = "Deployable",
        Damage = 20,
        DamageScaling = 0.50,    -- 50% Physical Vestige per blast
        ManaCost = 25,
        Cooldown = 12,
        Charges = 2,
        BlastInterval = 1.5,
        BlastRadius = 4,
        DisorientChance = 0.20,
        DisorientDuration = 1,
        EvolvesInto = "Engineer"
    }
}