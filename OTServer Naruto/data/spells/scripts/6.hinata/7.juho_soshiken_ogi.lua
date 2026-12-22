local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
setCombatParam(combat, COMBAT_PARAM_EFFECT, 34)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, 1)
setCombatArea(combat, createCombatArea({
    {1, 1, 1, 1, 1},
    {1, 1, 1, 1, 1},
    {1, 1, 3, 1, 1},
    {1, 1, 1, 1, 1},
    {1, 1, 1, 1, 1}
}))

function onGetOgiFormulaValues(cid, level, magLevel)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local baseDamage = level + taijutsu + ninjutsu
    local multiplier = 1

    if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
        multiplier = multiplier + getHinataByakuganDamageBonus(cid)
    end

    local minDamage = math.max(1, math.floor(baseDamage * 0.35 * multiplier))
    local maxDamage = math.max(minDamage, math.floor(baseDamage * 0.6 * multiplier))
    return -minDamage, -maxDamage
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetOgiFormulaValues")

function onCastSpell(cid, var)
    return doCombat(cid, combat, var)
end
