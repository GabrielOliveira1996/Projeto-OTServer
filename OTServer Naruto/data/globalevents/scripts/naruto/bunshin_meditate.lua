function onThink(interval)
    for _, cid in ipairs(getPlayersOnline()) do
        
        -- verificação de Vocação (Apenas 2, 3, 4, 11, 12 ou 13 podem ganhar)
        local voc = getPlayerVocation(cid)
        local canGainSoul = (voc == NARUTO_SHIPPUDEN_VOCATION or voc == NARUTO_WAR_VOCATION or voc == NARUTO_HOKAGE_VOCATION or voc == NARUTO_SANIN_VOCATION or voc == NARUTO_KYUUBI_SANIN_VOCATION or voc == NARUTO_KYUUBI_SANIN_KAGE_VOCATION)

        -- se não for uma das vocações permitidas, pula pro próximo player
        if canGainSoul then
            local current_energy = tonumber(getPlayerStorageValue(cid, STORAGE_CURRENT_NATURE_ENERGY)) or 0
            local is_sennin = (getPlayerStorageValue(cid, STORAGE_SANIN_MODE_ACTIVE) == 1)
            local is_meditating = (getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1)

            -- Cálculo de Bônus de Meditação
            local bonus = 0
            if is_meditating then 
                bonus = bonus + 1 
            end
            
            -- Bônus de Clones meditando (Soma no bônus geral)
            local summons = getCreatureSummons(cid)
            if getPlayerStorageValue(cid, STORAGE_CLONE_MEDITATING) == 1 then
                for _, bunshin in ipairs(summons) do
                    if getCreatureNoMove(bunshin) then
                        bonus = bonus + 1
                    end
                end
            end

            -- Ganho Automático (Sennin Mode)
            local nature_chakra_gain = 0
            if is_sennin and (voc == NARUTO_KYUUBI_SANIN_VOCATION or voc == NARUTO_KYUUBI_SANIN_KAGE_VOCATION) then
                nature_chakra_gain = 4
            end

            -- APLICAÇÃO DOS VALORES
            if (bonus > 0 or nature_chakra_gain > 0) then
                -- Energia (Storage) atualiza normalmente
                local nova_energia = math.min(100, current_energy + bonus + (nature_chakra_gain * 2))
                setPlayerStorageValue(cid, STORAGE_CURRENT_NATURE_ENERGY, nova_energia)
                
                -- diretamente, mais o ganho do sennin mode.
                local total_soul_gain = bonus + nature_chakra_gain
                
                if total_soul_gain > 0 and getPlayerSoul(cid) < 100 then 
                    doPlayerAddSoul(cid, total_soul_gain) 
                    doSendMagicEffect(getCreaturePosition(cid), 13)
                    doSendAnimatedText(getCreaturePosition(cid), "+" .. total_soul_gain, TEXTCOLOR_ORANGE)
                end
            end
        end -- Fim do if canGainSoul
    end
    return true
end