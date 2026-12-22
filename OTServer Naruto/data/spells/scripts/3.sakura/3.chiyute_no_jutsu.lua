local HEAL_EFFECT = 12

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_HEALING)
setCombatParam(combat, COMBAT_PARAM_EFFECT, HEAL_EFFECT)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(cid, level, maglevel)
    local min = (level * 1.5) + (maglevel * 3)
    local max = (level * 2.0) + (maglevel * 5)
    return min, max
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    if type(var) == "string" and var ~= "" then
        local target = getCreatureByName(var)
        if not isCreature(target) then
            doPlayerSendCancel(cid, "Target not found.")
            doSendMagicEffect(getThingPos(cid), 2)
            return false
        end
        return doCombat(cid, combat, numberToVariant(target))
    end

    return doCombat(cid, combat, var)
end