local EFFECT_ID = 14 -- mesmo efeito de insetos/terra das outras spells
local AREA_RANGE = 1 -- raio de 2 sqm ao redor do Shino

function onCastSpell(cid, var)
    local pPos = getThingPos(cid)
    local level = getPlayerLevel(cid)
    local ml = getPlayerMagLevel(cid)

    local min = (level * 4.5) + (ml * 3.0) + 60
    local max = (level * 6.5) + (ml * 4.5) + 120

    local spectators = getSpectators(pPos, AREA_RANGE, AREA_RANGE, false)

    -- Efeito visual em toda a área ao redor (sem poluir o tile do próprio Shino)
    for x = -AREA_RANGE, AREA_RANGE do
        for y = -AREA_RANGE, AREA_RANGE do
            if not (x == 0 and y == 0) then
                local tilePos = {x = pPos.x + x, y = pPos.y + y, z = pPos.z}
                doSendMagicEffect(tilePos, EFFECT_ID)
            end
        end
    end

    if spectators and #spectators > 0 then
        for _, victim in ipairs(spectators) do
            if isCreature(victim) and victim ~= cid and getCreatureMaster(victim) ~= cid then
                doTargetCombatHealth(cid, victim, COMBAT_DEATHDAMAGE, -min, -max, EFFECT_ID)
            end
        end
    end

    return true
end