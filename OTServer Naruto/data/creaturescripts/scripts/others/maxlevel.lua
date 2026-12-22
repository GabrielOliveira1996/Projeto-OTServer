local MAX_LEVEL = 100

function onStatsChange(cid, attacker, type, combat, value)
    -- Tipo 2 (STATSCHANGE_EXPERIENCE) representa o ganho de experiência no TFS 0.3.6
    if type == 2 and isPlayer(cid) then
        if getPlayerLevel(cid) >= MAX_LEVEL then
            -- Retorna false e zera o valor para impedir que a XP suba na barra de progresso
            return false, 0
        end
    end
    return true
end