local MAX_SUMMONS = 1
local LAST_BUNSHIN_LEVEL = 5
local STORAGE_IS_BUNSHIN = 98200 -- storage exclusiva para clones do Bunshin no Jutsu

function onCastSpell(cid, var)
    local playerLevel = getPlayerLevel(cid)
    local playerSpeed = getCreatureSpeed(cid)
    local summons = getCreatureSummons(cid)
    local playerPos = getThingPos(cid)

    local currentBunshinCount = 0
    if summons and #summons > 0 then
        for i = 1, #summons do
            local summon = summons[i]
            if isCreature(summon) and getCreatureStorage(summon, STORAGE_IS_BUNSHIN) > 0 then
                currentBunshinCount = currentBunshinCount + 1
            end
        end
    end

    if currentBunshinCount >= MAX_SUMMONS then
        doPlayerSendCancel(cid, "You already have an active Bunshin.")
        doSendMagicEffect(playerPos, 2)
        return false
    end

    local bunshinNumber = math.floor(playerLevel / 10)
    if bunshinNumber < 1 then
        bunshinNumber = 1
    elseif bunshinNumber > LAST_BUNSHIN_LEVEL then
        bunshinNumber = LAST_BUNSHIN_LEVEL
    end

    local monsterToSummon = bunshinNumber .. "bunshin"
    local spawnPos = getClosestFreeTile(cid, playerPos)

    if not spawnPos or getTilePzInfo(spawnPos) then
        doPlayerSendCancel(cid, "You cannot summon a Bunshin here.")
        doSendMagicEffect(playerPos, 2)
        return false
    end

    local clone = createBunshin(monsterToSummon, spawnPos, cid)

    if isCreature(clone) then
        doConvinceCreature(cid, clone)
        doCreatureSetStorage(clone, STORAGE_IS_BUNSHIN, 1) -- marca como Bunshin real
        doChangeSpeed(clone, playerSpeed - getCreatureSpeed(clone))
        doSendMagicEffect(spawnPos, 10)
        return true
    else
        doPlayerSendCancel(cid, "Summon failed: clone template " .. monsterToSummon .. " not found.")
        doSendMagicEffect(playerPos, 2)
        return false
    end
end