local STORAGE_MEDITATING_LOOKTYPE = 90002
local MEDITATE_LOOKTYPE = 13

function onCastSpell(cid, var)
    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        -- Stop meditation
        setPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING, 0)
        doCreatureSetNoMove(cid, false)
        doPlayerSendTextMessage(cid, MESSAGE_INFO_DESCR, "You stopped meditating.")

        -- Restore previous lookType and clear saved outfit storage
        local oldLookType = getPlayerStorageValue(cid, STORAGE_MEDITATING_LOOKTYPE)
        if oldLookType > 0 then
            local currentOutfit = getCreatureOutfit(cid)
            currentOutfit.lookType = oldLookType
            doSetCreatureOutfit(cid, currentOutfit, -1)
            setPlayerStorageValue(cid, STORAGE_MEDITATING_LOOKTYPE, -1)
        else
            doRemoveCondition(cid, CONDITION_OUTFIT)
        end
    else
        -- Start meditation
        if STORAGE_PLAYER_MEDITATING then
            setPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING, 1)
        end
        doCreatureSetNoMove(cid, true)
        doPlayerSendTextMessage(cid, MESSAGE_INFO_DESCR, "You are meditating.")

        -- Save current lookType before changing outfit
        local myOutfit = getCreatureOutfit(cid)
        if myOutfit and myOutfit.lookType then
            setPlayerStorageValue(cid, STORAGE_MEDITATING_LOOKTYPE, myOutfit.lookType)
            myOutfit.lookType = MEDITATE_LOOKTYPE
            doSetCreatureOutfit(cid, myOutfit, -1)
        end
    end

    return true
end