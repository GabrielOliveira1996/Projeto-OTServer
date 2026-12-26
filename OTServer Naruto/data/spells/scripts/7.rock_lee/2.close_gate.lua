local CONFIG_PORTOES = {
    STORAGE_ROCK_LEE_KAIMON, STORAGE_ROCK_LEE_KYUMON, STORAGE_ROCK_LEE_SEIMON, STORAGE_ROCK_LEE_SHOMON,
    STORAGE_ROCK_LEE_TOMON, STORAGE_ROCK_LEE_KEIMON, STORAGE_ROCK_LEE_KYOMON, STORAGE_ROCK_LEE_SHIMON
}

function onCastSpell(cid, var)
    if getPlayerStorageValue(cid, STORAGE_ROCK_LEE_SHIMON) == 1 then
        doPlayerSendCancel(cid, "It is too late. The Gate of Death cannot be closed.")
        doSendMagicEffect(getCreaturePosition(cid), 3) 
        return false
    end

    local estavaTransformado = false

    for _, storage in ipairs(CONFIG_PORTOES) do
        if getPlayerStorageValue(cid, storage) == 1 then
            setPlayerStorageValue(cid, storage, 0)
            estavaTransformado = true
        end
    end

    if not estavaTransformado then
        doPlayerSendCancel(cid, "Your gates are already closed.")
        return false
    end

    doRemoveCondition(cid, CONDITION_HASTE, CONDITION_ROCK_LEE_GATE_SUBID)
    doRemoveCondition(cid, CONDITION_ATTRIBUTES, CONDITION_ROCK_LEE_GATE_SUBID)
    doRemoveCondition(cid, CONDITION_REGENERATION, CONDITION_ROCK_LEE_GATE_SUBID)
    doRemoveCondition(cid, CONDITION_OUTFIT, CONDITION_ROCK_LEE_GATE_SUBID)

    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "The gates have closed and chakra flow has normalized.")
    doSendMagicEffect(getCreaturePosition(cid), 10)

    return true
end