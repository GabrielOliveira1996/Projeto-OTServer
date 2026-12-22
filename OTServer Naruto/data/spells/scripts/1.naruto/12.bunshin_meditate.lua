local MEDITATE_OUTFIT = 13

function onCastSpell(cid, var)
    local summons = getCreatureSummons(cid) or {}
    local playerLevel = getPlayerLevel(cid)

    -- Exit Bunshin meditation state
    if STORAGE_CLONE_MEDITATING and getPlayerStorageValue(cid, STORAGE_CLONE_MEDITATING) == 1 then
        local bunshinNumber = math.max(1, math.min(10, math.floor(playerLevel / 10)))
        local monsterToSummon = bunshinNumber .. "bunshin"

        for _, bunshin in ipairs(summons) do
            if isCreature(bunshin) and getCreatureNoMove(bunshin) == true then
                local pos = getCreaturePosition(bunshin)
                doRemoveCreature(bunshin)

                local clone = createBunshin(monsterToSummon, pos, cid)
                if isCreature(clone) then
                    doConvinceCreature(cid, clone)
                end
            end
        end

        setPlayerStorageValue(cid, STORAGE_CLONE_MEDITATING, 0)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "Your clones stopped meditating.")
        return true
    end

    -- Start Bunshin meditation state
    if #summons == 0 then
        doPlayerSendCancel(cid, "You need to summon a Bunshin before meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local processed_count = 0
    for _, bunshin in ipairs(summons) do
        if isCreature(bunshin) and getCreatureNoMove(bunshin) == false then
            local pos = getCreaturePosition(bunshin)
            doRemoveCreature(bunshin)

            local clone = createBunshin("bunshin meditate", pos, cid)

            if isCreature(clone) then
                doConvinceCreature(cid, clone)
                doChangeSpeed(clone, -getCreatureSpeed(clone))
                doCreatureSetNoMove(clone, true)
                doSetCreatureOutfit(clone, {lookType = MEDITATE_OUTFIT}, -1)
                doSendMagicEffect(pos, 13)
                processed_count = processed_count + 1
            end
        end
    end

    if processed_count > 0 then
        if STORAGE_CLONE_MEDITATING then
            setPlayerStorageValue(cid, STORAGE_CLONE_MEDITATING, 1)
        end
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "Clones meditating: " .. processed_count)
        return true
    end

    doPlayerSendCancel(cid, "No active Bunshins available to meditate.")
    doSendMagicEffect(getThingPos(cid), 2)
    return false
end