return {
    -- M1: Lash of the Deep
    {
        Name = "LashOfTheDeep",
        Slot = 1,
        Type = "Melee",
        Damage = 34,
        DamageScaling = 0.90,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 1.7,
    },
    -- M2: Grasping Maw
    {
        Name = "GraspingMaw",
        Slot = 2,
        Type = "Control",
        Damage = 0,
        ManaCost = 0,
        Cooldown = 12,
        HPCostPercent = 0.08,
    },
    -- Passive: Abyssal Symbiosis
    {
        Name = "AbyssalSymbiosis",
        Slot = 0,
        Type = "Passive",
        MaxTentacles = 4,
    },
    -- Hex of the Withering+
    {
        Name = "HexOfTheWitheringPlus",
        Slot = 3,
        Type = "Curse",
        Damage = 0,
        DamageScaling = 0.80,
        ManaCost = 50,
        Cooldown = 15,
    },
    -- Hell's Gate
    {
        Name = "HellsGate",
        Slot = 4,
        Type = "Projectile",
        ProjectileType = "Ball",
        Damage = 200,
        DamageScaling = 0.70,
        ManaCost = 30,
        Cooldown = 15,
    },
    -- Eldritch Scream
    {
        Name = "EldritchScream",
        Slot = 5,
        Type = "Heal",
        Damage = 0,
        ManaCost = 70,
        Cooldown = 30,
        HealPercent = 0.30,
    },
}
