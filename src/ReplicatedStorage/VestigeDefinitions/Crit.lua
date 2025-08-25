return {
    Category = "Crit",
    Minor = {
        ["Critical Edge"] = {
            Points   = 1,
            Effects  = { CritDamage = 5 },
            Downside = {},
        },
        ["Sharp Precision"] = {
            Points   = 1,
            Effects  = { CritChance = 2 },
            Downside = {},
        },
        ["Lethal Momentum"] = {
            Points   = 1,
            Effects  = {},
            Downside = {},
        },
        ["Shattering Impact"] = {
            Points   = 1,
            Effects  = {},
            Downside = {},
        },
        ["Assassin's Mark"] = {
            Points   = 1,
            Effects  = {},
            Downside = {},
        },
    },
    Major = {
        ["Deadly Chain"] = {
            Points   = 3,
            Effects  = {},
            Downside = {},
        },
        ["Executioner's Precision"] = {
            Points   = 3,
            Effects  = {},
            Downside = {},
        },
        ["Relentless Criticals"] = {
            Points   = 3,
            Effects  = {},
            Downside = {},
        },
    },
    Bonuses = {
        [3]  = { CritChance = 5 },
        [6]  = { CritChance = 10 },
        [9]  = { CritChance = 20 },
        [12] = { CritChance = 40 },
    }
}
