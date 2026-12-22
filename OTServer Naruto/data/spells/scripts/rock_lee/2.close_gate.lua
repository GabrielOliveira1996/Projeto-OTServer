local CONFIG_PORTOES = {
    STORAGE_ROCK_LEE_KAIMON, STORAGE_ROCK_LEE_KYUMON, STORAGE_ROCK_LEE_SEIMON, STORAGE_ROCK_LEE_SHOMON,
    STORAGE_ROCK_LEE_TOMON, STORAGE_ROCK_LEE_KEIMON, STORAGE_ROCK_LEE_KYOMON, STORAGE_ROCK_LEE_SHIMON
}

function onCastSpell(cid, var)
    -- trova do portão da morte
    if getPlayerStorageValue(cid, STORAGE_ROCK_LEE_SHIMON) == 1 then
        doPlayerSendCancel(cid, "É tarde demais... O Portão da Morte não pode ser fechado!")
        doSendMagicEffect(getCreaturePosition(cid), 3) 
        return false
    end

    local estavaTransformado = false

    -- limpa as storages do 1º ao 7º portão
    for _, storage in ipairs(CONFIG_PORTOES) do
        if getPlayerStorageValue(cid, storage) == 1 then
            setPlayerStorageValue(cid, storage, 0)
            estavaTransformado = true
        end
    end

    if not estavaTransformado then
        doPlayerSendCancel(cid, "Seus portões já estão fechados.")
        return false
    end

    -- remove todos os bônus aplicados pelas conditions
    doRemoveCondition(cid, CONDITION_HASTE)
    doRemoveCondition(cid, CONDITION_ATTRIBUTES)
    doRemoveCondition(cid, CONDITION_REGENERATION)
    doRemoveCondition(cid, CONDITION_OUTFIT)

    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Os portões foram fechados e seu fluxo de chakra normalizou.")
    doSendMagicEffect(getCreaturePosition(cid), 10)

    return true
end