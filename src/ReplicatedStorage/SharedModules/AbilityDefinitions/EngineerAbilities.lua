return {
    -- M1: Twin Pistols
    {
        Name = "TwinPistols",
        Slot = 1,
        Type = "Ranged",
        Damage = 17,
        DamageScaling = 0.50,
        ManaCost = 0,
        Cooldown = 0,
        AttackSpeed = 0.8,
    },
    -- M2: Elemental Conduit
    {
        Name = "ElementalConduit",
        Slot = 2,
        Type = "Beam",
        ChannelStartDelay = 0.8,
        DamageInterval = 0.8,
        RestartDelay = 0.5,
        Damage = 0,
        DamageScaling = 0.60,
        ManaCost = 50,
        Cooldown = 20,
    },
    -- Passive: Elemental Overclock
    {
        Name = "ElementalOverclock",
        Slot = 0,
        Type = "Passive",
    },
    -- Deploy Turret
    {
        Name = "DeployTurret",
        Slot = 3,
        Type = "Deployable",
        Damage = 15,
        DamageScaling = 0.50,
        ManaCost = 20,
        Cooldown = 15,
    },
    -- Elemental Field
    {
        Name = "ElementalField",
        Slot = 4,
        Type = "Zone",
        Damage = 0,
        ManaCost = 45,
        Cooldown = 25,
    },
    -- Elemental Overdrive
    {
        Name = "ElementalOverdrive",
        Slot = 5,
        Type = "Buff",
        Damage = 0,
        ManaCost = 80,
        Cooldown = 40,
    },
}
