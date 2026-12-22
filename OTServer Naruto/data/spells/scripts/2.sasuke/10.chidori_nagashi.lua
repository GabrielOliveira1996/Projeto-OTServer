local DURATION = 3 -- seconds
local PULSE_INTERVAL = 500 -- ms
local SHIELD_EFFECT = 81

local function removeShield(cid)
    if not isCreature(cid) then return end
    if STORAGE_CHIDORI_NAGASHI and getPlayerStorageValue(cid, STORAGE_CHIDORI_NAGASHI) > 0 then
        setPlayerStorageValue(cid, STORAGE_CHIDORI_NAGASHI, 0)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Chidori Nagashi dissipated.")
    end
end

local function doShieldEffect(cid, count)
    if not isCreature(cid) then return false end
    if count <= 0 then return false end
    if STORAGE_CHIDORI_NAGASHI and getPlayerStorageValue(cid, STORAGE_CHIDORI_NAGASHI) <= 0 then return false end

    doSendMagicEffect(getCreaturePosition(cid), SHIELD_EFFECT)
    addEvent(doShieldEffect, PULSE_INTERVAL, cid, count - 1)
    return true
end

function onCastSpell(cid, var)
    if STORAGE_CHIDORI_NAGASHI then
        setPlayerStorageValue(cid, STORAGE_CHIDORI_NAGASHI, 1)
    end

    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Chidori Nagashi activated! Raiton barrier active.")
    doShieldEffect(cid, DURATION * 2)
    addEvent(removeShield, DURATION * 1000, cid)
    return true
end