return {
    -- M1: Shield Bash
    {
        Name = "ShieldBash",
        Slot = 1,
        Type = "Melee",
        Damage = 30,
        DamageScaling = 0.80,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
    },
    -- M2: Bastion Leap
    {
        Name = "BastionLeap",
        Slot = 2,
        Type = "Leap",
        Damage = 0,
        DamageScaling = 0.70,
        ManaCost = 25,
        Cooldown = 11,
    },
    -- Passive: Bastion's Resolve
    {
        Name = "BastionsResolve",
        Slot = 0,
        Type = "Passive",
        ResolvePerDamage = 1,
    },
    -- Last Stand
    {
        Name = "LastStand",
        Slot = 3,
        Type = "Taunt",
        Damage = 0,
        ManaCost = 45,
        Cooldown = 35,
    },
    -- Shield Wall
    {
        Name = "ShieldWall",
        Slot = 4,
        Type = "Defense",
        Damage = 0,
        ManaCost = 15,
        Cooldown = 20,
    },
    -- Heroic Intervention
    {
        Name = "HeroicIntervention",
        Slot = 5,
        Type = "Charge",
        Damage = 0,
        ManaCost = 50,
        Cooldown = 30,
    },
}
