local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local DAMAGE_MULTIPLIER = 1.5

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

function onGetNejiSoshikenRengaFormulaValues(cid, level, magLevel)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local baseDamage = level + taijutsu + ninjutsu
    local multiplier = DAMAGE_MULTIPLIER

    if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
        multiplier = multiplier * (1 + getHinataByakuganDamageBonus(cid))
    end

    local minDamage = math.max(1, math.floor(baseDamage * 0.45 * multiplier))
    local maxDamage = math.max(minDamage, math.floor(baseDamage * 0.7 * multiplier))
    return -minDamage, -maxDamage
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetNejiSoshikenRengaFormulaValues")

function onCastSpell(cid, var)
    return doCombat(cid, combat, var)
end
