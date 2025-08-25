-- Striker Base Abilities
return {
    -- M1: Brutal Punch
    {
        Name = "BrutalPunch",
        Type = "Melee",
        Damage = 18,
        DamageScaling = 0.70,    -- 70% Physical Vestige
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8
    },
    -- M2: Lunging Strike
    {
        Name = "LungingStrike",
        Type = "Dash",
        Damage = 15,
        DamageScaling = 0.80,    -- 80% Physical Vestige
        ManaCost = 25,
        Cooldown = 8,
        DashDistance = 6,
        SlowAmount = 0.10,
        SlowDuration = 1
    },
    -- Passive: Blood Fury (Mana Regen based on missing HP)
    {
        Name = "BloodFury",
        Type = "Passive"
        -- Implementation detail: regen formula based on missing HP
    },
    -- Base Ability: Glacial Claw
    {
        Name = "GlacialClaw",
        Type = "Projectile",
        ProjectileType = "Shard",
        Damage = 12,
        DamageScaling = 0.70,    -- 70% Magic Vestige
        ManaCost = 25,
        Cooldown = 6,
        Projectiles = 3,
        ConeAngle = 45,
        ChillAmount = 0.15,
        ChillDuration = 2,
        EvolvesInto = "Frostfang"
    },
    -- Base Ability: Void Absorption
    {
        Name = "VoidAbsorption",
        Type = "Buff",
        DamageReduction = 0.30,
        ManaCost = 35,
        Cooldown = 8,
        Duration = 2,
        EvolvesInto = "Voidwarden"
    },
    -- Base Ability: Crimson Domain
    {
        Name = "CrimsonDomain",
        Type = "ZoneBuff",
        DamageIncreasePercent = 0.10,
        ManaCost = 20,
        Cooldown = 20,
        Duration = 4,
        EvolvesInto = "Monk"
    }
}