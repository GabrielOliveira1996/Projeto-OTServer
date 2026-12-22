local CONFIG = {
    [5] = {manaDrain = 15}, -- Uma calda (Consome 15 de mana por ciclo)
    [6] = {manaDrain = 25}, -- Duas caldas (Consome 25 de mana por ciclo)
    [7] = {manaDrain = 30}, -- Três caldas Shippuden (Consome 40 de mana por ciclo)
    [8] = {manaDrain = 60}, -- Quatro caldas Shippuden (Consome 60 de mana por ciclo)
}

function onThink(interval)
    for _, cid in ipairs(getPlayersOnline()) do
        if getPlayerStorageValue(cid, STORAGE_KYUUBI_FORM) == 1 then
            local voc = getPlayerVocation(cid)
            local check = CONFIG[voc]
            
            if check then
                local currentMana = getCreatureMana(cid)
                
                if currentMana >= check.manaDrain then
                    doPlayerRemoveMana(cid, check.manaDrain)
                    doSendMagicEffect(getThingPos(cid), 73) 
                else
                    local playerLevel = getPlayerLevel(cid)
                    
                    if playerLevel < 90 then
                        kyuubiRevert(cid, NARUTO_CLASSIC_OUTFIT, NARUTO_CLASSIC_VOCATION)
                    elseif playerLevel >= 90 and playerLevel < 180 then
                        kyuubiRevert(cid, NARUTO_SHIPPUDEN_OUTFIT, NARUTO_SHIPPUDEN_VOCATION)
                    elseif playerLevel >= 180 and playerLevel <= 249 then
                        kyuubiRevert(cid, NARUTO_SHIPPUDEN_OUTFIT, NARUTO_WAR_VOCATION)
                    end
                    
                    doSendMagicEffect(getThingPos(cid), 2) 
                    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Seu chakra acabou e a forma da Kyuubi se desfez!")
                end
            end
        end
    end
    return true
end