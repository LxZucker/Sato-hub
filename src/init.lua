-- Loader principal: amarra config + modulos + UI
local Config     = require(script.config)
local Optimize   = require(script.functions.optimize)
local Movement   = require(script.functions.movement)
local Combat     = require(script.functions.combat)
local ESP        = require(script.functions.esp)
local Farm       = require(script.functions.farm)
local Misc       = require(script.functions.misc)
local GUI        = require(script.ui.gui)

local handlers = {
    farm           = function(on) Farm.toggle(on, Config) end,
    killAura       = Combat.toggleKillAura,
    fastAttack     = Combat.toggleFastAttack,
    esp            = ESP.toggle,
    lowGFX         = Optimize.lowGFX,
    removeParticles= Optimize.removeParticles,
    noFog          = Optimize.noFog,
    speed          = Movement.setSpeed,
    haki           = Combat.autoHaki,
}

GUI.build(Config, handlers)
