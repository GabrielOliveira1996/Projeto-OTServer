local IMPACT_EFFECT = 24

local fuuinCondition = createConditionObject(
    CONDITION_ATTRIBUTES,
    10000,
    false,
    CONDITION_NEJI_TENKETSU_FUUIN_SUBID
)

function onCastSpell(cid, var)
    local target = getCreatureTarget(cid)
    if not isPlayer(target) or target == cid then
        doPlayerSendCancel(cid, "You must target another player.")
        return false
    end

    local targetPosition = getThingPos(target)
    doAddCondition(target, fuuinCondition)
    doSendMagicEffect(targetPosition, IMPACT_EFFECT)
    return true
end
