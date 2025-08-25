-- ReplicatedStorage/SharedModules/AbilityDefinitions/Warrior/Base.lua

return {
    -- index 1 = M1
    {
        Name       = "LongswordSlash",
        Slot       = 1,          -- Optional, but makes intention clear
        Type       = "Melee",
        Damage     = 13,
        DamageScaling = 1.00,
        ManaCost   = 0,
        Cooldown   = 0,
        AttackSpeed = 1,
    },
    -- index 2 = M2
    {
        Name       = "UnbreakableCharge",
        Slot       = 2,
        Type       = "Dash",
        Damage     = 35,
        DamageScaling = 0.80,
        ManaCost   = 30,
        Cooldown   = 10,
        KnockdownDuration = 0.75,
        DamageReduction   = 0.20,
    },
    -- index 3 = Passive
    {
        Name                   = "BattleHardened",
        Slot                   = 0,  -- we only care about M1/M2, so Slot=0 means “not bound to a button”
        Type                   = "Passive",
        PhysResistanceBonus    = 0.02,
        MaxHPBonus             = 0.02,
        TriggerHealthPercentage= 0.20,
    },
    -- index 4 = “LaceratingStrike”
    {
        Name             = "LaceratingStrike",
        Slot             = 0,
        Type             = "Melee",
        Damage           = 25,
        DamageScaling    = 0.80,
        ManaCost         = 30,
        Cooldown         = 8,
        BleedStacks      = 2,
        BleedMultiplierPerStack = 0.10,
        MaxBleedMultiplier      = 0.50,
        EvolvesInto      = "Ronin",
    },
    -- index 5 = VoidInfusion, etc.
    {
        Name          = "VoidInfusion",
        Slot          = 0,
        Type          = "AoE",
        Damage        = 40,
        DamageScaling = 0.70,
        ManaCost      = 40,
        Cooldown      = 18,
        GrantShieldPerHit = true,
        EvolvesInto   = "VoidKnight",
    },
    {
        Name                  = "UnyieldingGuard",
        Slot                  = 0,
        Type                  = "Taunt",
        Damage                = 0,
        ManaCost              = 50,
        Cooldown              = 25,
        TauntRange            = 8,
        TauntDuration         = 3,
        DamageReductionOnTaunt = 0.05,
        ShieldPercentage      = 0.15,
        EvolvesInto           = "Vanguard",
    },
}