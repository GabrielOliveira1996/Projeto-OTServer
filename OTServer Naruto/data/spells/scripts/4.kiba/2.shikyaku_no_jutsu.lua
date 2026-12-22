local CONFIG = {
    duration = 12000, -- 12 seconds in ms
    fistBonus = 10,
    hasteMultiplier = 1.1, -- +40% movement speed
    castEffect = 14,
    pulseEffect = 3,
    pulseInterval = 2000, -- ms between visual aura pulses
    failEffect = 2,
    subId = 309,
    storageActiveUntil = 98109
}

local buffCondition = createConditionObject(CONDITION_ATTRIBUTES)
setConditionParam(buffCondition, CONDITION_PARAM_TICKS, CONFIG.duration)
setConditionParam(buffCondition, CONDITION_PARAM_SKILL_FIST, CONFIG.fistBonus)
setConditionParam(buffCondition, CONDITION_PARAM_SUBID, CONFIG.subId)
setConditionParam(buffCondition, CONDITION_PARAM_BUFF, true)

local hasteCondition = createConditionObject(CONDITION_HASTE)
setConditionParam(hasteCondition, CONDITION_PARAM_TICKS, CONFIG.duration)
setConditionParam(hasteCondition, CONDITION_PARAM_SUBID, CONFIG.subId)
setConditionFormula(hasteCondition, CONFIG.hasteMultiplier, 0, CONFIG.hasteMultiplier, 0)

local function pulseAura(cid, expiresAt)
    if not isCreature(cid) then
        return
    end

    if os.time() >= expiresAt then
        return
    end

    doSendMagicEffect(getCreaturePosition(cid), CONFIG.pulseEffect)
    addEvent(pulseAura, CONFIG.pulseInterval, cid, expiresAt)
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    local pos = getCreaturePosition(cid)
    local now = os.time()
    local activeUntil = getPlayerStorageValue(cid, CONFIG.storageActiveUntil)

    if activeUntil and activeUntil > now then
        doPlayerSendCancel(cid, "Shikyaku no Jutsu is already active.")
        doSendMagicEffect(pos, CONFIG.failEffect)
        return false
    end

    local durationSeconds = math.floor(CONFIG.duration / 1000)
    local expiresAt = now + durationSeconds

    setPlayerStorageValue(cid, CONFIG.storageActiveUntil, expiresAt)
    doAddCondition(cid, buffCondition)
    doAddCondition(cid, hasteCondition)
    doSendMagicEffect(pos, CONFIG.castEffect)

    addEvent(pulseAura, CONFIG.pulseInterval, cid, expiresAt)
    return true
end