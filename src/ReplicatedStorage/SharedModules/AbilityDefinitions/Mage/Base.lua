-- Mage Base Abilities
return {
    -- M1: Arcane Bolt
    {
        Name = "ArcaneBolt",
        Type = "Ranged",
        Damage = 7,
        DamageScaling = 1.00,    -- 100% Magic Vestige
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8
    },
    -- M2: Arcane Pulse
    {
        Name = "ArcanePulse",
        Type = "AoE",
        Damage = 16,
        DamageScaling = 0.80,    -- 80% Magic Vestige
        ManaCost = 25,
        Cooldown = 10,
        KnockbackDistance = 4
    },
    -- Passive: Mana Wellspring
    {
        Name = "ManaWellspring",
        Type = "Passive",
        ManaRegenPercentPerSecond = 0.02
    },
    -- Base Ability: Hex of the Withering
    {
        Name = "HexOfTheWithering",
        Type = "Curse",
        HPPercentSacrificeMin = 0.15,
        HPPercentSacrificeMax = 0.45,
        Duration = 9,
        TargetDamageReductionMin = 0.05,
        TargetDamageReductionMax = 0.15,
        AdditionalMagicDamageTakenMin = 0.05,
        AdditionalMagicDamageTakenMax = 0.15,
        HexShieldPercent = 0.004,    -- 0.4% of damage dealt
        HexShieldCapPercent = 0.10,
        ManaCost = 40,
        Cooldown = 20,
        EvolvesInto = "Warlock"
    },
    -- Base Ability: Death's Shroud
    {
        Name = "DeathsShroud",
        Type = "Dash",
        DamagePerSecond = 20,
        DamageScaling = 0.60,    -- 60% Magic Vestige
        ManaCost = 30,
        Cooldown = 8,
        DashDistance = 8,
        TrailDuration = 3,
        SlowAmount = 0.30,
        EvolvesInto = "Necromancer"
    },
    -- Base Ability: Arcane Overload
    {
        Name = "ArcaneOverload",
        Type = "Buff",
        DamageIncreasePercent = 0.20,
        DamageScaling = 1.00,    -- 100% Magic Vestige on buffed attacks
        ManaCost = 15,
        Cooldown = 6,
        Duration = 4,
        BacklashPercentHP = 0.02,
        EvolvesInto = "Voidcaller"
    }
}