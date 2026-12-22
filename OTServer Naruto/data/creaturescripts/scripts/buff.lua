local CONFIG_AURA = {
    -- [ID_DA_VOCATION] = ID_DO_EFEITO
    vocationEffects = {
        [5] = 73, -- 1 kyuubi
        [6] = 73, -- 2 kyuubi
        [7] = 73, -- 3 kyuubi 
        [8] = 73, -- 4 kyuubi shippuden
    },
    
    -- [STORAGE] = ID_DO_EFEITO
    storageEffects = {
        [STORAGE_ROCK_LEE_KAIMON] = 106,
        [STORAGE_ROCK_LEE_KYUMON] = 106,
        [STORAGE_ROCK_LEE_SEIMON] = 106,
        [STORAGE_ROCK_LEE_SHOMON] = 106,
        [STORAGE_ROCK_LEE_TOMON] = 106,
        [STORAGE_ROCK_LEE_KEIMON] = 106,
        [STORAGE_ROCK_LEE_KYOMON] = 106,
        [STORAGE_ROCK_LEE_SHIMON] = 106,
    }
}

function onThink(cid)
    if not isCreature(cid) then 
        return true 
    end

    local playerVoc = getPlayerVocation(cid)
    local playerPos = getCreaturePosition(cid)
    local efeitoParaEnviar = nil

    for storage, efeito in pairs(CONFIG_AURA.storageEffects) do
        if getPlayerStorageValue(cid, storage) == 1 then
            efeitoParaEnviar = efeito
            break 
        end
    end

    if not efeitoParaEnviar then
        if CONFIG_AURA.vocationEffects[playerVoc] then
            efeitoParaEnviar = CONFIG_AURA.vocationEffects[playerVoc]
        end
    end

    if efeitoParaEnviar then
        doSendMagicEffect(playerPos, efeitoParaEnviar)
    end

    return true
end