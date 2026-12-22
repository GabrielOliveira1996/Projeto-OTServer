local SPEED_ADDITION = 50
local SPEED_REDUCTION = -50

local function cursedSeal(cid, lookType, vocation, reqControl, currentControl)
    doSetCreatureOutfit(cid, {lookType = lookType}, -1)
    doPlayerSetVocation(cid, vocation)
    doSendMagicEffect(getCreaturePosition(cid), 76)
    doChangeSpeed(cid, SPEED_ADDITION)
    setPlayerStorageValue(cid, STORAGE_CURSED_FORM, 1)

    if currentControl < reqControl then
        doPlayerSendTextMessage(
            cid,
            MESSAGE_STATUS_WARNING,
            "Your Chakra Control is only " .. currentControl .. ". The Cursed Seal is consuming your body!"
        )
    end
end

local function cursedSealRevert(cid, lookType, vocation)
    doSetCreatureOutfit(cid, {lookType = lookType}, -1)
    doPlayerSetVocation(cid, vocation)
    doSendMagicEffect(getCreaturePosition(cid), 76)
    doChangeSpeed(cid, SPEED_REDUCTION)
    setPlayerStorageValue(cid, STORAGE_CURSED_FORM, -1)
end

function onCastSpell(cid, var)
    local playerLevel = getPlayerLevel(cid)
    local control = getPlayerSkillLevel(cid, SKILL_CONTROL)
    local vocation = getPlayerVocation(cid)

    if isInArray(SASUKE_LIST_OF_CURSED_VOCATIONS, vocation) then
        if playerLevel >= 90 then
            cursedSealRevert(cid, SASUKE_SHIPPUDEN_OUTFIT, SASUKE_SHIPPUDEN_VOCATION)
        else
            cursedSealRevert(cid, SASUKE_CLASSIC_OUTFIT, SASUKE_CLASSIC_VOCATION)
        end
        doPlayerSendTextMessage(cid, MESSAGE_INFO_DESCR, "You suppressed the Cursed Seal.")
        return true
    end

    if vocation == SASUKE_CLASSIC_VOCATION then
        if playerLevel >= 30 and playerLevel <= 49 then
            cursedSeal(cid, 117, 19, 10, control)
            return true
        elseif playerLevel >= 50 and playerLevel <= 69 then
            cursedSeal(cid, 118, 20, 15, control)
            return true
        elseif playerLevel >= 70 and playerLevel <= 89 then
            cursedSeal(cid, 118, 21, 20, control)
            return true
        else
            doPlayerSendCancel(cid, "You must be level 30 or higher to use the Cursed Seal.")
            return false
        end
    elseif vocation == SASUKE_SHIPPUDEN_VOCATION then
        if playerLevel >= 100 and playerLevel <= 129 then
            cursedSeal(cid, 166, 22, 20, control)
            return true
        else
            doPlayerSendCancel(cid, "You must be level 100 to use the Cursed Seal in Shippuden form.")
            return false
        end
    end

    doPlayerSendCancel(cid, "You cannot use the Cursed Seal right now.")
    return false
end