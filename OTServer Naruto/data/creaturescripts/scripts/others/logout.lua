function onLogout(cid)
    clearChoujiPillEffects(cid)
    setPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_ACTIVE, -1)
    setPlayerStorageValue(cid, STORAGE_HINATA_SHUGO_RESIST_UNTIL, -1)
    setPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_RESIST_UNTIL, -1)
    setPlayerStorageValue(cid, STORAGE_NEJI_KAITEN_RESIST_UNTIL, -1)
    local byakuganToken = getPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_TOKEN)
    setPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_TOKEN, math.max(0, byakuganToken) + 1)
    local explosiveTagToken = getPlayerStorageValue(cid, STORAGE_TENTEN_EXPLOSIVE_TAG_VOLLEY_TOKEN)
    setPlayerStorageValue(cid, STORAGE_TENTEN_EXPLOSIVE_TAG_VOLLEY_TOKEN, math.max(0, explosiveTagToken) + 1)
    local twinRisingDragonsToken = getPlayerStorageValue(cid, STORAGE_TENTEN_TWIN_RISING_DRAGONS_TOKEN)
    setPlayerStorageValue(cid, STORAGE_TENTEN_TWIN_RISING_DRAGONS_TOKEN, math.max(0, twinRisingDragonsToken) + 1)
    local twinRisingDragonsEvolutionToken = getPlayerStorageValue(cid, STORAGE_TENTEN_TWIN_RISING_DRAGONS_EVOLUTION_TOKEN)
    setPlayerStorageValue(cid, STORAGE_TENTEN_TWIN_RISING_DRAGONS_EVOLUTION_TOKEN, math.max(0, twinRisingDragonsEvolutionToken) + 1)
    local kaitenToken = getPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_TOKEN)
    setPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_TOKEN, math.max(0, kaitenToken) + 1)
    local daiKaitenToken = getPlayerStorageValue(cid, STORAGE_HINATA_DAI_KAITEN_TOKEN)
    setPlayerStorageValue(cid, STORAGE_HINATA_DAI_KAITEN_TOKEN, math.max(0, daiKaitenToken) + 1)
    if getPlayerStorageValue(cid, STORAGE_HINATA_DAI_KAITEN_ACTIVE) == 1 then
        doCreatureSetNoMove(cid, false)
        setPlayerStorageValue(cid, STORAGE_HINATA_DAI_KAITEN_ACTIVE, 0)
    end
    unregisterCreatureEvent(cid, "MushiShunshinMove")
    unregisterCreatureEvent(cid, "MushiKousakuThink")
    unregisterCreatureEvent(cid, "ShinoKikaichuMarkDamage")
    setPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_MARK_UNTIL, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_MARK_OWNER, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_MARK_OWNER_TOKEN, -1)
    local shinkonOwnerToken = getPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_OWNER_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_OWNER_TOKEN, math.max(0, shinkonOwnerToken) + 1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE, 0)
    local markToken = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN, math.max(0, markToken) + 1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, 0)
    local kousakuToken = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN, math.max(0, kousakuToken) + 1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)

    -- reset chakra no mesu da sakura
    if getPlayerStorageValue(cid, 99126) == 1 then
        setPlayerStorageValue(cid, 99126, -1)
        
        local playerLevel = getPlayerLevel(cid)
        local backVoc = 25 -- ID Padrão (Sakura Classic)
        local backLook = 387 -- LookType Padrão
        
        -- Define para qual vocação ela deve voltar baseado no level
        if playerLevel >= 250 then
            backVoc, backLook = 28, 343 -- Sakura shinsu
        elseif playerLevel >= 180 then
            backVoc, backLook = 27, 346 -- Sakura War
        elseif playerLevel >= 100 then
            backVoc, backLook = 26, 69  -- Sakura Shippuden
        end
        
        doPlayerSetVocation(cid, backVoc)
        doSetCreatureOutfit(cid, {lookType = backLook}, -1)
    end

    local summons = getCreatureSummons(cid)
    for _, bunshin in ipairs(summons) do
        -- Verifica se o criador (master) do monstro é o jogador que está deslogando
        if getCreatureMaster(bunshin) == cid then
            doRemoveCreature(bunshin)
        end
    end

    --- MISSÃO DE JHON LEE (ADAPTADO COM LIMPEZA) ---
    if getPlayerStorageValue(cid, 34095) == 1 then
        -- 1. Reseta as storages no banco de dados
        setPlayerStorageValue(cid, 34095, -1) -- Missão inativa
        setPlayerStorageValue(cid, 34096, 0)  -- Zera contagem
        setPlayerStorageValue(cid, 34097, 0)  -- Zera onda atual
        
        -- 2. Limpa os monstros da área que pertenciam a este player
        local center = {x = 3043, y = 3314, z = 7} -- Posição central da missão
        local spectators = getSpectators(center, 15, 15, false)
        if spectators then
            for _, spec in ipairs(spectators) do
                -- Se for monstro e a storage de dono (88888) for igual ao CID do player
                if isMonster(spec) and getCreatureStorage(spec, 88888) == cid then
                    doRemoveCreature(spec)
                end
            end
        end
    end
    -------------------------------------------------

    
    -- modo sanin
    local narutoVocs = {
        NARUTO_CLASSIC_VOCATION, 
        NARUTO_SHIPPUDEN_VOCATION, 
        NARUTO_WAR_VOCATION, 
        NARUTO_HOKAGE_VOCATION, 
        KYUUBI_CHAKRA_VOCATION,
        ONE_TAILED_KYUUBI_VOCATION,
        THREE_TAILED_KYUUBI_VOCATION,
        FOUR_TAILED_KYUUBI_VOCATION,
        KYUUBI_CHAKRA_FULL_VOCATION,
        NARUTO_SANIN_VOCATION,
        NARUTO_KYUUBI_SANIN_VOCATION,
        NARUTO_KYUUBI_SANIN_KAGE_VOCATION,
        NARUTO_BARYON_VOCATION
    }
    if isInArray(narutoVocs, getPlayerVocation(cid)) then
        setPlayerStorageValue(cid, 45007, 0) -- Reseta Status Meditando
        setPlayerStorageValue(cid, 45008, 0) -- Reseta Energia
        setPlayerStorageValue(cid, 45009, 0) -- Reseta Energia
        local currentSoul = getPlayerSoul(cid)
        if currentSoul > 0 then
            doPlayerAddSoul(cid, -currentSoul)
        end

        -- Remove estados de ghost e movimentação travada
        doCreatureSetNoMove(cid, false)
        if doSetCreatureGhostMode then 
            doSetCreatureGhostMode(cid, false) 
        end
    end

    return true
end