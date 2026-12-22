local MARKED = 1
local CHASING = 2
local EXPLODING = 3
local MAX_DISTANCE = 50
local TRIGGER_DISTANCE = 5
local THINKS_PER_SECOND = 2
local EXPLOSION_PULSE_INTERVAL = 100

local slow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(slow, CONDITION_PARAM_TICKS, 2000)
setConditionParam(slow, CONDITION_PARAM_SPEED, -150)
setConditionFormula(slow, -0.5, 0, -0.5, 0)

local function clearKousaku(cid)
    unregisterCreatureEvent(cid, "MushiKousakuThink")
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)
    local token = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN, math.max(0, token) + 1)
end

local function getMarkPosition(cid)
    local x = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X)
    local y = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y)
    local z = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z)
    if x < 0 or y < 0 or z < 0 then
        return nil
    end
    return {x = x, y = y, z = z}
end

local function setChasePosition(cid, position)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X, position.x)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y, position.y)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z, position.z)
end

local function getChasePosition(cid, mark)
    local x = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X)
    local y = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y)
    local z = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z)
    if x < 0 or y < 0 or z < 0 then
        return {x = mark.x, y = mark.y, z = mark.z}
    end
    return {x = x, y = y, z = z}
end

local function resumeMark(cid, mark)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, MARKED)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setChasePosition(cid, mark)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
end

local function findTarget(cid, mark)
    local spectators = getSpectators(mark, TRIGGER_DISTANCE, TRIGGER_DISTANCE, false)
    for _, target in ipairs(spectators or {}) do
        if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
            local position = getThingPos(target)
            if position.z == mark.z and getDistanceBetween(position, mark) <= TRIGGER_DISTANCE then
                return target
            end
        end
    end
    return nil
end

local executeExplosionPulse

local function catchTarget(cid, targetPosition)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, EXPLODING)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setChasePosition(cid, targetPosition)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)
    local token = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN)
    token = math.max(0, token) + 1
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN, token)
    doSendMagicEffect(targetPosition, 10)
    addEvent(executeExplosionPulse, EXPLOSION_PULSE_INTERVAL, cid, token)
end

local function dealExplosionPulse(cid, center, pulse)
    local radius = pulse
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local minDamage = ((level * 1.0) + (magicLevel * 2.5) + 150) * pulse
    local maxDamage = ((level * 1.5) + (magicLevel * 3.5) + 250) * pulse
    local manaDrain = ((magicLevel * 0.5) + 30) * pulse

    doSendMagicEffect(center, 10)
    for x = -radius, radius do
        for y = -radius, radius do
            if math.max(math.abs(x), math.abs(y)) == radius then
                doSendMagicEffect({x = center.x + x, y = center.y + y, z = center.z}, 14)
            end
        end
    end

    local spectators = getSpectators(center, radius, radius, false)
    for _, victim in ipairs(spectators or {}) do
        if isCreature(victim) and victim ~= cid and getCreatureMaster(victim) ~= cid then
            local position = getThingPos(victim)
            if position.z == center.z and getDistanceBetween(position, center) <= radius then
                doTargetCombatHealth(cid, victim, COMBAT_DEATHDAMAGE, -minDamage, -maxDamage, 0)
                doTargetCombatMana(cid, victim, -manaDrain, -manaDrain, 2)
                doAddCondition(victim, slow)
            end
        end
    end
end

executeExplosionPulse = function(cid, token)
    if not isPlayer(cid)
        or getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE) ~= EXPLODING
        or getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN) ~= token then
        return
    end

    local mark = getMarkPosition(cid)
    if not mark then
        clearKousaku(cid)
        return
    end

    if getDistanceBetween(getThingPos(cid), mark) > MAX_DISTANCE then
        clearKousaku(cid)
        doSendMagicEffect(mark, 10)
        doPlayerSendCancel(cid, "Kikaichu Kousaku mark was broken because you moved more than 50 sqm away.")
        return
    end

    local pulse = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE) + 1
    if pulse > 3 then
        clearKousaku(cid)
        return
    end

    local center = getChasePosition(cid, mark)
    dealExplosionPulse(cid, center, pulse)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, pulse)

    if pulse >= 3 then
        clearKousaku(cid)
    else
        addEvent(executeExplosionPulse, EXPLOSION_PULSE_INTERVAL, cid, token)
    end
end

function onThink(cid, interval)
    if not isPlayer(cid) then
        return true
    end

    local state = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE)
    if state <= 0 then
        unregisterCreatureEvent(cid, "MushiKousakuThink")
        return true
    end

    local mark = getMarkPosition(cid)
    if not mark then
        clearKousaku(cid)
        return true
    end

    if getDistanceBetween(getThingPos(cid), mark) > MAX_DISTANCE then
        clearKousaku(cid)
        doSendMagicEffect(mark, 10)
        doPlayerSendCancel(cid, "Kikaichu Kousaku mark was broken because you moved more than 50 sqm away.")
        return true
    end

    if state == MARKED then
        local timerTicks = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS) + 1
        if timerTicks >= THINKS_PER_SECOND then
            timerTicks = 0
            doSendMagicEffect(mark, 14)
        end
        setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, timerTicks)

        local target = findTarget(cid, mark)
        if target then
            setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, CHASING)
            setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, target)
            setChasePosition(cid, mark)
            doSendMagicEffect(mark, 14)
        end
        return true
    end

    if state == CHASING then
        local target = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET)
        if target < 0 or not isCreature(target) then
            resumeMark(cid, mark)
            return true
        end

        local targetPosition = getThingPos(target)
        if targetPosition.z ~= mark.z then
            resumeMark(cid, mark)
            return true
        end

        local chasePosition = getChasePosition(cid, mark)
        for step = 1, 2 do
            if getDistanceBetween(chasePosition, targetPosition) <= 1 then
                catchTarget(cid, targetPosition)
                return true
            end

            local direction = getDirectionTo(chasePosition, targetPosition)
            chasePosition = getPosByDir(chasePosition, direction)
            doSendMagicEffect(chasePosition, 14)
        end

        setChasePosition(cid, chasePosition)
        return true
    end

    if state == EXPLODING then
        return true
    end

    clearKousaku(cid)
    return true
end
