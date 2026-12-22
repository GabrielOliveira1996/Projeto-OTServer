local storage_status = 301
local storage_drain = 302
local health_loss_interval = 2000 -- ms
local health_loss_amount = 150

function onLossTick(cid)
    if not isCreature(cid) then return end
    if getPlayerStorageValue(cid, storage_status) <= 0 then return end

    local currentHp = getCreatureHealth(cid)
    local maxHp = math.max(1, getCreatureMaxHealth(cid))
    local currentHpPercent = currentHp / maxHp

    if currentHpPercent <= 0.20 then
        setPlayerStorageValue(cid, storage_status, -1)
        setPlayerStorageValue(cid, storage_drain, -1)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Your Susano'o has dissipated!")
        doSendMagicEffect(getThingPos(cid), 2)
        return
    end

    local safeLoss = math.min(health_loss_amount, math.max(0, currentHp - 1))
    if safeLoss > 0 then
        setPlayerStorageValue(cid, storage_drain, 1)
        doCreatureAddHealth(cid, -safeLoss)
        setPlayerStorageValue(cid, storage_drain, -1)
    end

    doSendMagicEffect(getThingPos(cid), 40)
    addEvent(onLossTick, health_loss_interval, cid)
end

function onCastSpell(cid, var)
    if getPlayerStorageValue(cid, storage_status) > 0 then
        setPlayerStorageValue(cid, storage_status, -1)
        setPlayerStorageValue(cid, storage_drain, -1)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Susano'o Deactivated.")
        return true
    end

    local currentHpPercent = getCreatureHealth(cid) / math.max(1, getCreatureMaxHealth(cid))
    if currentHpPercent <= 0.20 then
        doPlayerSendCancel(cid, "You are too weak to summon Susano'o.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    setPlayerStorageValue(cid, storage_status, 1)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Susano'o Activated!")
    doCreatureSay(cid, "SUSANOO!", TALKTYPE_MONSTER)
    doSendMagicEffect(getThingPos(cid), 40)
    addEvent(onLossTick, health_loss_interval, cid)
    return true
end