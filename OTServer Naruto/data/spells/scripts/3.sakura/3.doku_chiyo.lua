local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, false)
setCombatParam(combat, COMBAT_PARAM_DISPEL, CONDITION_POISON)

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