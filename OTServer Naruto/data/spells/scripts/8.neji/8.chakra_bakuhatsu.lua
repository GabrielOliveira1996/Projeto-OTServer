local BUFF_DURATION = 10000
local IMPACT_EFFECT = 24

local bakuhatsuCondition = createConditionObject(
    CONDITION_ATTRIBUTES,
    BUFF_DURATION,
    false,
    CONDITION_NEJI_CHAKRA_BAKUHATSU_SUBID
)

function onCastSpell(cid, var)
    doAddCondition(cid, bakuhatsuCondition)
    doSendMagicEffect(getThingPos(cid), IMPACT_EFFECT)
    return true
end
