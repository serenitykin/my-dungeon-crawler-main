
$BaseDir = "src\ReplicatedStorage\SharedModules\AbilityDefinitions"

# Create archetype folders
$archetypes = @("Warrior","Ranger","Mage","Support","Striker")
foreach ($arch in $archetypes) {
    New-Item -ItemType Directory -Path (Join-Path $BaseDir $arch) -Force | Out-Null
}

# Index file
@"
-- AbilityDefinitions.lua
-- Automatically generated index of class ability modules
return {
    Warrior = require(script:WaitForChild("Warrior").Base),
    Ranger  = require(script:WaitForChild("Ranger").Base),
    Mage    = require(script:WaitForChild("Mage").Base),
    Support = require(script:WaitForChild("Support").Base),
    Striker = require(script:WaitForChild("Striker").Base),
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "AbilityDefinitions.lua")

# Warrior/Base.lua
@"
-- Base class: Warrior
return {
    Slash = {
        Name        = 'Slash',
        Cooldown    = 0.8333,
        Range       = 5,
        Damage      = 9,
        AnimationId = 0,
        Visual      = 'SwordArcFlash',
    },
    UnbreakableCharge = {
        Name          = 'UnbreakableCharge',
        Cooldown      = 10,
        Range         = 5,
        Damage        = 35,
        Knockdown     = \$true,
        KnockdownTime = 0.75,
        DamageReduction         = 0.20,
        DamageReductionDuration = 2,
        AnimationId   = 0,
        Visual        = 'Shockwave',
    },
    BattleHardened = {
        Name    = 'BattleHardened',
        Type    = 'Passive',
        Effects = {
            {Stat='PhysicalResistance', Value=0.02},
            {Stat='MaxHPPercent',         Value=0.02},
        },
        Trigger = {Type='HealthBelowPercent', Value=0.20},
    },
    LaceratingStrike = {
        Name                   = 'LaceratingStrike',
        Cooldown               = 8,
        Damage                 = 25,
        BleedStacks            = 2,
        BleedStackDamagePct    = 0.10,
        MaxBleedStacks         = 5,
        AnimationId            = 0,
        Visual                 = 'BleedTrail',
    },
    VoidInfusion = {
        Name          = 'VoidInfusion',
        Cooldown      = 18,
        Damage        = 40,
        ShieldPerEnemyHit = \$true,
        AnimationId   = 0,
        Visual        = 'VoidVortex',
    },
    UnyieldingGuard = {
        Name             = 'UnyieldingGuard',
        Cooldown         = 25,
        Range            = 8,
        Taunt            = \$true,
        TauntDuration    = 3,
        EnemyDRReduction = 0.05,
        ShieldPercentMaxHP = 0.15,
        AnimationId      = 0,
        Visual           = 'GoldenShield',
    },
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "Warrior\Base.lua")

# Ranger/Base.lua
@"
-- Base class: Ranger
return {
    BasicAttack = {
        Name        = 'BasicAttack',
        Cooldown    = 0.3,
        Range       = 50,
        Damage      = 12,
        AnimationId = 0,
        Visual      = 'ArrowTrail',
    },
    PiercingShot = {
        Name          = 'PiercingShot',
        Cooldown      = 10,
        ManaCost      = 35,
        Range         = 60,
        BaseDamage    = 16,
        PierceCount   = 3,
        PierceFalloff = 0.15,
        AnimationId   = 0,
        Visual        = 'RadiantArrow',
    },
    SurvivalInstinct = {
        Name    = 'SurvivalInstinct',
        Type    = 'Passive',
        Effects = {
            {Stat='DetectionRange', Value=0.05},
            {Stat='PhysicalDamage',  Value=0.05},
        },
    },
    EaglesSight = {
        Name            = 'EaglesSight',
        Cooldown        = 16,
        ManaCost        = 35,
        Duration        = 8,
        DamageBuffPct   = 0.20,
        CooldownReductionPct = 0.50,
        AnimationId     = 0,
        Visual          = 'GoldenAura',
    },
    SpiritBear = {
        Name         = 'SpiritBear',
        Toggle       = \$true,
        ManaCostPerSec = 0.04,
        ShieldPercentMaxHP = 0.60,
        MeleeDamageBuffPct = 0.20,
        RangedDamageReductionPct = 0.50,
        Cooldown     = 40,
        AnimationId  = 0,
        Visual       = 'BearSpirit',
    },
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "Ranger\Base.lua")

# Mage/Base.lua
@"
-- Base class: Mage
return {
    ArcaneBolt = {
        Name        = 'ArcaneBolt',
        Cooldown    = 0.5,
        ManaCost    = 0,
        Range       = 40,
        Damage      = 9,
        Type        = 'Magic',
        AnimationId = 0,
        Visual      = 'BlueProjectile',
    },
    ArcanePulse = {
        Name        = 'ArcanePulse',
        Cooldown    = 15,
        ManaCost    = 25,
        Radius      = 8,
        Damage      = 16,
        Knockback   = 4,
        AnimationId = 0,
        Visual      = 'Shockwave',
    },
    ManaWellspring = {
        Name    = 'ManaWellspring',
        Type    = 'Passive',
        Effects = {
            {Stat='ManaRegenPercent', Value=0.02},
        },
    },
    HexOfWithering = {
        Name            = 'HexOfWithering',
        Cooldown        = 20,
        ManaCost        = 40,
        Duration        = 9,
        DamageReductionPct = 0.05,
        DamageTakenPct  = 0.05,
        BackHealPct     = 0.004,
        AnimationId     = 0,
        Visual          = 'DarkSigil',
    },
    DeathsShroud = {
        Name         = 'DeathsShroud',
        Cooldown     = 8,
        ManaCost     = 30,
        DashRange    = 8,
        TrailDuration= 3,
        TrailDamage  = 20,
        TrailSlowPct = 0.30,
        AnimationId  = 0,
        Visual       = 'PoisonTrail',
    },
    ArcaneOverload = {
        Name         = 'ArcaneOverload',
        Cooldown     = 6,
        ManaCost     = 15,
        Duration     = 4,
        DamageBuffPct= 0.20,
        BacklashHPpct= 0.02,
        AnimationId  = 0,
        Visual       = 'OverloadGlow',
    },
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "Mage\Base.lua")

# Support/Base.lua
@"
-- Base class: Support
return {
    LaserBeam = {
        Name        = 'LaserBeam',
        Cooldown    = 0.3,
        ManaCost    = 0,
        Range       = 40,
        Damage      = 8,
        Type        = 'Magic',
        AnimationId = 0,
        Visual      = 'Laser',
    },
    RepulsorBlast = {
        Name        = 'RepulsorBlast',
        Cooldown    = 8,
        ManaCost    = 25,
        Radius      = 6,
        Knockback   = \$true,
        AnimationId = 0,
        Visual      = 'ConcussivePulse',
    },
    OverclockedCircuits = {
        Name    = 'OverclockedCircuits',
        Type    = 'Passive',
        Effects = {
            {Stat='CooldownReductionPercentPerSupport', Value=0.05},
        },
        Duration = 4,
        StackCap = 5,
    },
    NanoMend = {
        Name         = 'NanoMend',
        Cooldown     = 6,
        ManaCost     = 20,
        Duration     = 4,
        HealPercentPerSec = 0.0375,
        ShieldPercentOnOverheal = 0.05,
        AnimationId  = 0,
        Visual       = 'Nanobots',
    },
    KineticWard = {
        Name         = 'KineticWard',
        Cooldown     = 12,
        ManaCost     = 25,
        Duration     = 6,
        ShieldAmount = 100,
        AnimationId  = 0,
        Visual       = 'HexShield',
    },
    NeuralLink = {
        Name         = 'NeuralLink',
        Cooldown     = 18,
        ManaCost     = 35,
        Duration     = 6,
        DamageReductionPct = 0.08,
        JumpOnKill   = \$true,
        AnimationId  = 0,
        Visual       = 'EnergyTether',
    },
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "Support\Base.lua")

# Striker/Base.lua
@"
-- Base class: Striker
return {
    BrutalUppercut = {
        Name        = 'BrutalUppercut',
        Cooldown    = 0.7692,
        Damage      = 10,
        AnimationId = 0,
        Visual      = 'UppercutShock',
    },
    LungingStrike = {
        Name        = 'LungingStrike',
        Cooldown    = 8,
        ManaCost    = 25,
        Range       = 6,
        Damage      = 15,
        SlowPct     = 0.10,
        AnimationId = 0,
        Visual      = 'DashSlash',
    },
    GlacialClaw = {
        Name        = 'GlacialClaw',
        Cooldown    = 6,
        Damage      = 12,
        Projectiles = 3,
        ConeAngle   = 60,
        AppliesChillPct = 0.15,
        ChillDuration= 2,
        Type        = 'Magic',
        AnimationId = 0,
        Visual      = 'IceClaw',
    },
    VoidAbsorption = {
        Name            = 'VoidAbsorption',
        Cooldown        = 18,
        DamageReductionPct = 0.30,
        Duration        = 2,
        AnimationId     = 0,
        Visual          = 'VoidStance',
    },
    CrimsonDomain = {
        Name            = 'CrimsonDomain',
        Cooldown        = 20,
        Duration        = 4,
        DamageBuffPct   = 0.10,
        AoERadius       = 5,
        AnimationId     = 0,
        Visual          = 'RedZone',
    },
}
"@ | Out-File -Encoding UTF8 (Join-Path $BaseDir "Striker\Base.lua")
