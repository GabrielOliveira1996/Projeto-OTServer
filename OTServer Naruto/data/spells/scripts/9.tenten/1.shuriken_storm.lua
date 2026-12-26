local SHURIKEN_EFFECT = 65
local combat = createCombatObject()

setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
setCombatParam(combat, COMBAT_PARAM_EFFECT, SHURIKEN_EFFECT)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, 1)
setCombatArea(combat, createCombatArea({
    {1, 1, 1},
    {1, 3, 1},
    {1, 1, 1}
}))

function onGetShurikenStormFormulaValues(cid, level, magLevel)
    local damage = math.max(1, level + getPlayerSkillLevel(cid, SKILL_DISTANCE))
    return -damage, -damage
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetShurikenStormFormulaValues")

function onCastSpell(cid, var)
    return doCombat(cid, combat, var)
end
