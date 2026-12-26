local buff = createConditionObject(CONDITION_ATTRIBUTES)
setConditionParam(buff, CONDITION_PARAM_TICKS, 60 * 1000) 
setConditionParam(buff, CONDITION_PARAM_SKILL_FIST, 10)  
setConditionParam(buff, CONDITION_PARAM_SUBID, CONDITION_ROCK_LEE_GAIDEN_SUBID)
setConditionParam(buff, CONDITION_PARAM_BUFF, true)      

function onCastSpell(cid, var)
    local energy = 10
    if getPlayerSoul(cid) < energy then
        doPlayerSendCancel(cid, "You need " .. energy .. " Soul points.")
        return false
    end

    doPlayerAddSoul(cid, -energy) 
    doRemoveCondition(cid, CONDITION_ATTRIBUTES, CONDITION_ROCK_LEE_GAIDEN_SUBID)

    doSendMagicEffect(getCreaturePosition(cid), 10)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "You gained a Taijutsu bonus!")
    return doAddCondition(cid, buff)
end