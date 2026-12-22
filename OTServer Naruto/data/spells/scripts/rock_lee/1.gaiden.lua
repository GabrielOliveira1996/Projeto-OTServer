local buff = createConditionObject(CONDITION_ATTRIBUTES)
setConditionParam(buff, CONDITION_PARAM_TICKS, 60 * 1000) 
setConditionParam(buff, CONDITION_PARAM_SKILL_FIST, 10)  
setConditionParam(buff, CONDITION_PARAM_BUFF, true)      

function onCastSpell(cid, var)
    -- Verifica se o player já está com o Buff ativo para não acumular infinitamente
    --if hasCondition(cid, CONDITION_ATTRIBUTES) and getCreatureCondition(cid, CONDITION_ATTRIBUTES) then
        -- Opcional: Você pode mandar uma mensagem dizendo que já está ativo, ou apenas deixar renovar o tempo.
        -- doPlayerSendCancel(cid, "Você já está com a concentração de chakra ativa.")
        -- return false
    --end
    local energy = 10
    if getPlayerSoul(cid) < energy then
        doPlayerSendCancel(cid, "Você precisa de " .. energy .. " pontos de energia necessários.")
        return false
    end

    doPlayerAddSoul(cid, -energy) 

    doSendMagicEffect(getCreaturePosition(cid), 10)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Você ganhou um bônus de Taijutsu!")
    return doAddCondition(cid, buff)
end