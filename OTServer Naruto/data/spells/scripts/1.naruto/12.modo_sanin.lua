local SOUL_CONSUMPTION_AMOUNT = 1
local SOUL_CONSUMPTION_INTERVAL = 2 -- seconds
local REQUIRED_NATURE_ENERGY = 100

local function getRevertOutfitForLevel(level)
    if level >= 250 then
        return NARUTO_HOKAGE_OUTFIT or NARUTO_SHIPPUDEN_OUTFIT
    elseif level >= 180 then
        return NARUTO_WAR_OUTFIT or NARUTO_SHIPPUDEN_OUTFIT
    end
    return NARUTO_SHIPPUDEN_OUTFIT
end

local function deactivateSaninMode(cid, reasonMessage, messageType)
    if not isCreature(cid) then return end

    if STORAGE_SANIN_MODE_ACTIVE then
        setPlayerStorageValue(cid, STORAGE_SANIN_MODE_ACTIVE, 0)
    end

    local level = getPlayerLevel(cid)
    local revertOutfit = getRevertOutfitForLevel(level)

    if level >= 250 and NARUTO_HOKAGE_VOCATION then
        doPlayerSetVocation(cid, NARUTO_HOKAGE_VOCATION)
    elseif level >= 180 and NARUTO_WAR_VOCATION then
        doPlayerSetVocation(cid, NARUTO_WAR_VOCATION)
    else
        doPlayerSetVocation(cid, NARUTO_SHIPPUDEN_VOCATION)
    end

    if revertOutfit then
        doSetCreatureOutfit(cid, {lookType = revertOutfit}, -1)
    else
        doRemoveCondition(cid, CONDITION_OUTFIT)
    end

    doSendMagicEffect(getCreaturePosition(cid), 10)
    if reasonMessage then
        doPlayerSendTextMessage(cid, messageType or MESSAGE_STATUS_CONSOLE_BLUE, reasonMessage)
    end
end

local function consumeSenninMode(cid)
    if not isCreature(cid) then return end
    if not STORAGE_SANIN_MODE_ACTIVE or getPlayerStorageValue(cid, STORAGE_SANIN_MODE_ACTIVE) <= 0 then return end

    if getPlayerSoul(cid) >= SOUL_CONSUMPTION_AMOUNT then
        doPlayerAddSoul(cid, -SOUL_CONSUMPTION_AMOUNT)
        addEvent(consumeSenninMode, SOUL_CONSUMPTION_INTERVAL * 1000, cid)
    else
        deactivateSaninMode(cid, "Sage Mode ended! Insufficient Nature Chakra.", MESSAGE_INFO_DESCR)
    end
end

function onCastSpell(cid, var)
    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You cannot activate Sage Mode while meditating.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    local currentVoc = getPlayerVocation(cid)

    -- Deactivate if currently active
    if STORAGE_SANIN_MODE_ACTIVE and getPlayerStorageValue(cid, STORAGE_SANIN_MODE_ACTIVE) == 1 then
        if currentVoc == NARUTO_KYUUBI_SANIN_KAGE_VOCATION
            or currentVoc == NARUTO_KYUUBI_SANIN_VOCATION
            or currentVoc == NARUTO_SANIN_VOCATION then
            deactivateSaninMode(cid, "Sage Mode deactivated.", MESSAGE_STATUS_CONSOLE_BLUE)
            return true
        end
    end

    -- Attempt activation
    local natureEnergy = STORAGE_CURRENT_NATURE_ENERGY and getPlayerStorageValue(cid, STORAGE_CURRENT_NATURE_ENERGY) or 0
    if natureEnergy >= REQUIRED_NATURE_ENERGY then
        if getPlayerSoul(cid) < SOUL_CONSUMPTION_AMOUNT then
            doPlayerSendCancel(cid, "You need at least " .. SOUL_CONSUMPTION_AMOUNT .. " Nature Chakra.")
            doSendMagicEffect(getCreaturePosition(cid), 2)
            return false
        end

        local target_voc = NARUTO_SANIN_VOCATION
        local target_look = NARUTO_SANIN_OUTFIT

        if getPlayerLevel(cid) >= 200 then
            if currentVoc == NARUTO_WAR_VOCATION then
                target_voc = NARUTO_KYUUBI_SANIN_VOCATION
                target_look = NARUTO_KYUUBI_SANIN_OUTFIT
            elseif currentVoc == NARUTO_HOKAGE_VOCATION then
                target_voc = NARUTO_KYUUBI_SANIN_KAGE_VOCATION
                target_look = NARUTO_KYUUBI_SANIN_KAGE_OUTFIT
            end
        end

        setPlayerStorageValue(cid, STORAGE_SANIN_MODE_ACTIVE, 1)
        doPlayerSetVocation(cid, target_voc)
        if target_look then
            doSetCreatureOutfit(cid, {lookType = target_look}, -1)
        end
        doPlayerSendTextMessage(cid, MESSAGE_INFO_DESCR, "Sage Mode activated!")
        doSendMagicEffect(getCreaturePosition(cid), 10)
        consumeSenninMode(cid)
        return true
    end

    doPlayerSendCancel(cid, "You need more Nature Energy to activate Sage Mode.")
    doSendMagicEffect(getCreaturePosition(cid), 2)
    return false
end