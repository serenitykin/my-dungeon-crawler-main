-- AbilityDefinitions.lua
return {
    Warrior = require(script.Parent.Warrior.Base),
    Ranger  = require(script.Parent.Ranger.Base),
    Mage    = require(script.Parent.Mage.Base),
    Support = require(script.Parent.Support.Base),
    Striker = require(script.Parent.Striker.Base),

    -- Evolved classes
    Ronin         = require(script.Parent.RoninAbilities),
    VoidKnight    = require(script.Parent.VoidKnightAbilities),
    Vanguard      = require(script.Parent.VanguardAbilities),
    Beastmaster   = require(script.Parent.BeastmasterAbilities),
    Hunter        = require(script.Parent.HunterAbilities),
    Engineer      = require(script.Parent.EngineerAbilities),
    Warlock       = require(script.Parent.WarlockAbilities),
    Voidcaller    = require(script.Parent.VoidcallerAbilities),
    Necromancer   = require(script.Parent.NecromancerAbilities),
    Bioengineer   = require(script.Parent.BioengineerAbilities),
    Sentinel      = require(script.Parent.SentinelAbilities),
    Puppeteer     = require(script.Parent.PuppeteerAbilities),
    Frostfang     = require(script.Parent.FrostfangAbilities),
    Voidwarden    = require(script.Parent.VoidwardenAbilities),
    Monk          = require(script.Parent.MonkAbilities),
}
