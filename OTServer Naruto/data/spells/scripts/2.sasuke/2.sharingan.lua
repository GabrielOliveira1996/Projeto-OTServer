local ACTIVATION_EFFECT = 26
local FAIL_EFFECT = 2

function onCastSpell(cid, var)
    -- Prevent wasting mana if dodge perception is already active
    if STORAGE_SHARINGAN and getPlayerStorageValue(cid, STORAGE_SHARINGAN) > 0 then
        doPlayerSendCancel(cid, "Your Sharingan perception is already active.")
        doSendMagicEffect(getCreaturePosition(cid), FAIL_EFFECT)
        return false
    end

    if STORAGE_SHARINGAN then
        setPlayerStorageValue(cid, STORAGE_SHARINGAN, 1)
    end

    doSendMagicEffect(getCreaturePosition(cid), ACTIVATION_EFFECT)
    doPlayerSendTextMessage(cid, MESSAGE_INFO_DESCR, "Sharingan: Perception Activated!")
    return true
end