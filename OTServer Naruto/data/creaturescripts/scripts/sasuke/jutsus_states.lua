-- condição de paralyze para reflect
local paralyzeCondition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(paralyzeCondition, CONDITION_PARAM_TICKS, 1500) -- Duração de 1.5 segundos
setConditionParam(paralyzeCondition, CONDITION_PARAM_SPEED, -400) -- Redução de velocidade

function onStatsChange(cid, attacker, type, combat, value)
    -- Verifica se quem recebe o dano é um jogador e se é perda de vida
    if isPlayer(cid) and (type == STATSCHANGE_HEALTHLOSS) then
        
        ---------------------------------------------------------------------------
        -- LOGICA DO SHARINGAN
        ---------------------------------------------------------------------------
        -- Verifica se o Sharingan está engatilhado (Storage 312345)
        if getPlayerStorageValue(cid, STORAGE_SHARINGAN) > 0 then
            
            -- Dodge 100% garantido
            doSendMagicEffect(getCreaturePosition(cid), 26) -- Efeito visual do dodge
            doSendAnimatedText(getCreaturePosition(cid), "DODGE!", 180)
            
            -- DESATIVA o storage para o próximo ataque não ter dodge
            setPlayerStorageValue(cid, STORAGE_SHARINGAN, -1)
            
            return false -- Cancela 100% deste dano atual
        end

        ---------------------------------------------------------------------------
        -- LOGICA DO CHIDORI NAGASHI
        ---------------------------------------------------------------------------
        -- Usa STATSCHANGE_HEALTHLOSS para precisão absoluta em qualquer perda de vida do Sasuke
        if value > 0 and isCreature(attacker) and attacker ~= cid then
            
            -- Verifica se o Chidori Nagashi está ativo no Sasuke
            if getPlayerStorageValue(cid, STORAGE_CHIDORI_NAGASHI) == 1 then
                
                local pos_sasuke = getCreaturePosition(cid)
                local pos_atacante = getCreaturePosition(attacker)
                
                -- Verifica se o atacante está colado no Sasuke (Distância menor ou igual a 1 sqm)
                if getDistanceBetween(pos_sasuke, pos_atacante) <= 1 then
                    
                    -- Utiliza o sistema nativo de exaustão do TFS 0.3.6
                    if not exhaustion.check(attacker, STORAGE_CHIDORI_NAGASHI_COOLDOWN_REFLECT) then
                        
                        -- Pega os atributos atuais do Sasuke para calcular a SUA FÓRMULA
                        local level = getPlayerLevel(cid)
                        local maglevel = getPlayerMagLevel(cid)
                        
                        -- Sua fórmula exata aplicada aqui:
                        local minDamage = (level * 1.5) + (maglevel * 3.5) + 250
                        local maxDamage = (level * 2.0) + (maglevel * 5.5) + 300
                        
                        -- Sorteia o valor entre o Mínimo e Máximo e arredonda para número INTEIRO
                        local damage = math.floor(math.random(minDamage, maxDamage))
                        
                        -- Remove a vida do atacante diretamente
                        doCreatureAddHealth(attacker, -damage)
                        doSendMagicEffect(pos_atacante, 81) 
                        doSendAnimatedText(pos_atacante, tostring(damage), TEXTCOLOR_PURPLE)
                        
                        -- Aplica a condição de paralisia no alvo
                        doAddCondition(attacker, paralyzeCondition)
                        
                        -- Define 1 segundo de exaustão para o atacante para segurança do motor do jogo
                        exhaustion.set(attacker, STORAGE_CHIDORI_NAGASHI_COOLDOWN_REFLECT, 1)
                        
                        -- Envia texto animado no Sasuke para dar feedback visual do reflexo ativo
                        doSendAnimatedText(pos_sasuke, "REFLECT!", TEXTCOLOR_LIGHTBLUE)
                    end
                end
            end
        end
    end

    return true
end