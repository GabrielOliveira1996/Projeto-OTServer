local STORAGE_STATUS = 305
local REQUIRED_LEVEL = 150
local MIN_MANA_RATIO = 0.10
local ACTIVATE_EFFECT = 12
local DEACTIVATE_EFFECT = 2

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local pos = getThingPos(cid)

    if getPlayerStorageValue(cid, STORAGE_STATUS) > 0 then
        setPlayerStorageValue(cid, STORAGE_STATUS, -1)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "Sozo Saisei: OFF")
        doSendMagicEffect(pos, DEACTIVATE_EFFECT)
        return true
    end

    if getPlayerLevel(cid) < REQUIRED_LEVEL then
        doPlayerSendCancel(cid, "You need to be at least level " .. REQUIRED_LEVEL .. " to use Sozo Saisei.")
        doSendMagicEffect(pos, DEACTIVATE_EFFECT)
        return false
    end

    if getCreatureMana(cid) < (getCreatureMaxMana(cid) * MIN_MANA_RATIO) then
        doPlayerSendCancel(cid, "You don't have enough mana to activate Sozo Saisei.")
        doSendMagicEffect(pos, DEACTIVATE_EFFECT)
        return false
    end

    setPlayerStorageValue(cid, STORAGE_STATUS, 1)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "Sozo Saisei: ON")
    doCreatureSay(cid, "SOZO SAISEI!", TALKTYPE_MONSTER)
    doSendMagicEffect(pos, ACTIVATE_EFFECT)
    return true
end