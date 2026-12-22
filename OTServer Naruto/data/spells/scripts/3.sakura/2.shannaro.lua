local TAIJUTSU_BONUS = 10
local DURATION_MS = 60 * 1000
local BUFF_EFFECT = 10

local buff = createConditionObject(CONDITION_ATTRIBUTES)
setConditionParam(buff, CONDITION_PARAM_TICKS, DURATION_MS)
setConditionParam(buff, CONDITION_PARAM_SKILL_FIST, TAIJUTSU_BONUS)
setConditionParam(buff, CONDITION_PARAM_BUFF, true)

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    doSendMagicEffect(getCreaturePosition(cid), BUFF_EFFECT)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "You gained +" .. TAIJUTSU_BONUS .. " Taijutsu!")
    return doAddCondition(cid, buff)
end