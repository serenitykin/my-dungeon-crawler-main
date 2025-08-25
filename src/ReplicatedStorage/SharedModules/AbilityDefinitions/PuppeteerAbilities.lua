return {
    -- M1: Wirelash
    {
        Name = "Wirelash",
        Slot = 1,
        Type = "Melee",
        Damage = 20,
        DamageScaling = 0.70,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
    },
    -- M2: Puppet Strings
    {
        Name = "PuppetStrings",
        Slot = 2,
        Type = "Tether",
        Damage = 0,
        ManaCost = 15,
        Cooldown = 8,
    },
    -- Passive: Strings of Fate
    {
        Name = "StringsOfFate",
        Slot = 0,
        Type = "Passive",
    },
    -- Neural Link+
    {
        Name = "NeuralLinkPlus",
        Slot = 3,
        Type = "Activate",
        Damage = 65,
        DamageScaling = 0.60,
        ManaCost = 40,
        Cooldown = 15,
    },
    -- Ego Surge
    {
        Name = "EgoSurge",
        Slot = 4,
        Type = "Buff",
        Damage = 0,
        ManaCost = 50,
        Cooldown = 30,
    },
    -- Chaos Protocol
    {
        Name = "ChaosProtocol",
        Slot = 5,
        Type = "AoE",
        Damage = 100,
        ManaCost = 60,
        Cooldown = 45,
    },
}
