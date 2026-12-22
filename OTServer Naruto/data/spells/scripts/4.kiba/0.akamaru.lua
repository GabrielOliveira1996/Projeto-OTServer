function onCastSpell(cid, var)
    local summonName = "Akamaru"
    local summons = getCreatureSummons(cid)

    ---------------------------------------------------------
    if getPlayerStorageValue(cid, STORAGE_IS_FUSED) > 0 then
        doPlayerSendCancel(cid, "Voc no pode invocar o Akamaru enquanto estiver fundido.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end
    ---------------------------------------------------------
    for _, summon in ipairs(summons) do
        if getCreatureStorage(summon, STORAGE_AKAMARU_IDENTIFIER) == 1 then
            doSendMagicEffect(getThingPos(summon), 10) -- Solta o efeito de fumaa onde ele estava
            doRemoveCreature(summon)                   -- Remove o Akamaru do mapa
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, "Voc recolheu o Akamaru.")
            return true -- Retorna true para encerrar a spell com sucesso (gastando mana/exhaust se houver)
        end
    end

    local isDead, timeLeft, currentHp = getAkamaruState(cid)

    -- Verificao de morte/tempo de espera
    if isDead then
        if timeLeft > 0 then
            local minutes = math.floor(timeLeft / 60)
            local seconds = timeLeft % 60

            local timeStr = ""
            if minutes > 0 then
                timeStr = minutes .. "m e " .. seconds .. "s"
            else
                timeStr = seconds .. "s"
            end

            doPlayerSendCancel(cid, "Seu Akamaru esta ferido. Aguarde " .. timeStr .. ".")
            doSendMagicEffect(getThingPos(cid), 2)
            return false
        end
    end

    -- Se passou pelo loop anterior e pelas checagens, significa que ele no est no mapa: Invocao padro
    local pos = getThingPos(cid)
    local monster = doCreateMonster(summonName, pos)

    if monster then
        -- Ativa os atributos na Source via identificador
        doCreatureSetStorage(monster, STORAGE_AKAMARU_IDENTIFIER, 1)
        doConvinceCreature(cid, monster)

        -- LGICA DE OUTFIT/ADDON
        local baseOutfit = getAkamaruOutfit(cid)
        if baseOutfit and baseOutfit > 0 then
            doSetCreatureOutfit(monster, {lookType = baseOutfit}, -1)
        end

        -- Sincronizao de HP (Essencial para no nascer sempre Full HP)
        if currentHp and currentHp > 0 then
            local maxHP = getCreatureMaxHealth(monster)
            if currentHp < maxHP then
                doCreatureAddHealth(monster, -(maxHP - currentHp))
            end
        end

        doSendMagicEffect(getThingPos(monster), 10)
        return true
    end

    return false
end