local SPEED_ADDITION = 50
local KYUUBI_VOCATIONS = {5, 6, 7, 8, 9}

function onCastSpell(cid, var)
    local playerLevel = getPlayerLevel(cid)
    local control = getPlayerSkillLevel(cid, SKILL_CONTROL)
    local vocation = getPlayerVocation(cid)

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Kyuubi Form while meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    -- Transformações da fase Classic (Vocation 1)
    if vocation == NARUTO_CLASSIC_VOCATION then
        if playerLevel >= 30 and playerLevel <= 59 then
            local req = 15
            if control < req then
                doPlayerSendCancel(cid, "You do not have enough Chakra Control (" .. control .. "/" .. req .. ") to use Kyuubi Form.")
                doSendMagicEffect(getThingPos(cid), 2)
                return false
            end
            kyuubiTransform(cid, 354, 5, req, control)
            return true
        elseif playerLevel >= 60 and playerLevel <= 89 then
            local req = 20
            if control < req then
                doPlayerSendCancel(cid, "You do not have enough Chakra Control (" .. control .. "/" .. req .. ") to use 1st Tail Form.")
                doSendMagicEffect(getThingPos(cid), 2)
                return false
            end
            kyuubiTransform(cid, 355, 6, req, control)
            return true
        end

    -- Transformações da fase Shippuden / War (Vocations 2 e 3)
    elseif vocation == NARUTO_SHIPPUDEN_VOCATION or vocation == NARUTO_WAR_VOCATION then
        if playerLevel >= 100 and playerLevel <= 139 then
            local req = 25
            if control < req then
                doPlayerSendCancel(cid, "You do not have enough Chakra Control (" .. control .. "/" .. req .. ") to use 3rd Tail Form.")
                doSendMagicEffect(getThingPos(cid), 2)
                return false
            end
            kyuubiTransform(cid, 357, 7, req, control)
            return true
        elseif playerLevel >= 140 and playerLevel <= 199 then
            local req = 30
            if control < req then
                doPlayerSendCancel(cid, "You do not have enough Chakra Control (" .. control .. "/" .. req .. ") to use 4th Tail Form.")
                doSendMagicEffect(getThingPos(cid), 2)
                return false
            end
            kyuubiTransform(cid, 351, 8, req, control)
            return true
        elseif playerLevel >= 200 then
            local req = 0
            kyuubiTransform(cid, 383, 9, req, control)
            return true
        end

    -- Toggle para destransformar se estiver em alguma forma da Kyuubi (5..9)
    elseif isInArray(KYUUBI_VOCATIONS, vocation) then
        if playerLevel < 90 then
            kyuubiRevert(cid, NARUTO_CLASSIC_OUTFIT, NARUTO_CLASSIC_VOCATION)
        elseif playerLevel >= 90 and playerLevel < 180 then
            kyuubiRevert(cid, NARUTO_SHIPPUDEN_OUTFIT, NARUTO_SHIPPUDEN_VOCATION)
        elseif playerLevel >= 180 and playerLevel < 250 then
            kyuubiRevert(cid, NARUTO_WAR_OUTFIT or NARUTO_SHIPPUDEN_OUTFIT, NARUTO_WAR_VOCATION)
        else
            kyuubiRevert(cid, NARUTO_HOKAGE_OUTFIT or 349, NARUTO_HOKAGE_VOCATION or 4)
        end
        return true
    end

    doPlayerSendCancel(cid, "You cannot transform into the Kyuubi right now.")
    doSendMagicEffect(getThingPos(cid), 2)
    return false
end

function kyuubiTransform(cid, lookType, vocation, reqControl, currentControl)
    doSetCreatureOutfit(cid, {lookType = lookType}, -1)
    doPlayerSetVocation(cid, vocation)
    doSendMagicEffect(getCreaturePosition(cid), 73)
    doChangeSpeed(cid, SPEED_ADDITION)
    setPlayerStorageValue(cid, STORAGE_KYUUBI_FORM, 1)

    if currentControl < reqControl then
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Your Chakra Control is below " .. reqControl .. ". Kyuubi's chakra will harm you!")

        local summons = getCreatureSummons(cid)
        local playerName = getCreatureName(cid):lower()

        if summons and #summons > 0 then
            for _, summon in pairs(summons) do
                if isCreature(summon) and getCreatureName(summon):lower() == playerName then
                    doSendMagicEffect(getThingPos(summon), 73)
                    doRemoveCreature(summon)
                    doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, "The unstable chakra destroyed your clones.")
                end
            end
        end
    end
end

function kyuubiRevert(cid, lookType, vocation)
    doSetCreatureOutfit(cid, {lookType = lookType}, -1)
    doPlayerSetVocation(cid, vocation)
    doSendMagicEffect(getCreaturePosition(cid), 73)
    doChangeSpeed(cid, -SPEED_ADDITION)
    setPlayerStorageValue(cid, STORAGE_KYUUBI_FORM, -1)
end