local EFFECT_ID = 21
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARK_OWNER_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK_OWNER or 23028
local TSUGI_MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_TSUGI_MARK or 23032
local START_RANGE = 6
local CHAIN_RANGE = 3
local MAX_TARGETS = 7
local CHAIN_DELAY = 180
local SHADOW_STEP_DELAY = 120
local SLOW_PERCENT = 0.30
local SLOW_DURATION_MS = 3000
local slowTargets = {}

local chainTokens = {}

local function removeSlowFromTarget(target, originalSpeed, token)
    if not isCreature(target) then return end
    local active = slowTargets[target]
    if not active or active.token ~= token then return end

    local currentSpeed = getCreatureSpeed(target)
    if currentSpeed then
        doChangeSpeed(target, originalSpeed - currentSpeed)
    end
    slowTargets[target] = nil
end

local function applySlowToTarget(target)
    if not isCreature(target) then return end

    if slowTargets[target] then
        doChangeSpeed(target, slowTargets[target].originalSpeed - getCreatureSpeed(target))
        slowTargets[target] = nil
    end

    local currentSpeed = getCreatureSpeed(target)
    if not currentSpeed or currentSpeed <= 0 then return end

    local slowDelta = math.floor(currentSpeed * -SLOW_PERCENT)
    local token = (os.time() * 1000) + target

    doChangeSpeed(target, slowDelta)
    slowTargets[target] = {
        originalSpeed = currentSpeed,
        slowDelta = slowDelta,
        token = token
    }
    addEvent(removeSlowFromTarget, SLOW_DURATION_MS, target, currentSpeed, token)
end

local function canTargetPosition(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function isMarkedByCaster(cid, target)
    if not isCreature(target) then return false end
    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    local owner = getPlayerStorageValue(target, MARK_OWNER_STORAGE)
    return markedUntil and markedUntil > os.time()
        and owner == cid
        and getPlayerStorageValue(target, TSUGI_MARK_STORAGE) <= 0
end

local function applyTsugiMarkOnce(cid, target)
    if not isCreature(target) then return false end

    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    if markedUntil and markedUntil > os.time() then
        return false
    end

    local expiresAt = os.time() + 8
    setPlayerStorageValue(target, MARK_STORAGE, expiresAt)
    setPlayerStorageValue(target, MARK_OWNER_STORAGE, cid)
    setPlayerStorageValue(target, TSUGI_MARK_STORAGE, 1)
    startKageMarkCountdown(target, expiresAt)
    return true
end

local animateChainStep
local runChain

animateChainStep = function(cid, sourcePosition, target, nextPosition, targetPosition, visited, targetCount, token)
    if not isCreature(cid) or chainTokens[cid] ~= token then return end
    if not isCreature(target) then return end

    doSendMagicEffect(nextPosition, EFFECT_ID)

    if getDistanceBetween(nextPosition, targetPosition) <= 0 then
        doSendMagicEffect(targetPosition, EFFECT_ID)
        applyTsugiMarkOnce(cid, target)
        applySlowToTarget(target)

        addEvent(runChain, CHAIN_DELAY, cid, target, visited, targetCount + 1, token)
        return
    end

    local dx = targetPosition.x - nextPosition.x
    local dy = targetPosition.y - nextPosition.y
    local followingPosition = {
        x = nextPosition.x + (dx == 0 and 0 or (dx > 0 and 1 or -1)),
        y = nextPosition.y + (dy == 0 and 0 or (dy > 0 and 1 or -1)),
        z = nextPosition.z
    }

    addEvent(animateChainStep, SHADOW_STEP_DELAY, cid, nextPosition,
        target, followingPosition, targetPosition, visited, targetCount, token)
end

local function findNextMarkedTarget(cid, source, visited)
    local sourcePosition = getThingPos(source)
    if not sourcePosition then return nil end

    local spectators = getSpectators(sourcePosition, START_RANGE, START_RANGE, false) or {}
    local nearestTarget = nil
    local nearestDistance = START_RANGE + 1

    for _, target in ipairs(spectators) do
        if isCreature(target) and target ~= cid and not visited[target]
            and not isNpc(target) and getCreatureMaster(target) ~= cid
            and isMarkedByCaster(cid, target) then
            local targetPosition = getThingPos(target)
            if targetPosition.z == sourcePosition.z then
                local distance = getDistanceBetween(sourcePosition, targetPosition)
                if distance > 0 and distance <= START_RANGE and distance < nearestDistance
                    and canTargetPosition(target, targetPosition) then
                    nearestTarget = target
                    nearestDistance = distance
                end
            end
        end
    end

    return nearestTarget
end

local function findNextMarkedTargetFromSource(cid, source, visited)
    local sourcePosition = getThingPos(source)
    if not sourcePosition then return nil end

    local spectators = getSpectators(sourcePosition, CHAIN_RANGE, CHAIN_RANGE, false) or {}
    local nearestTarget = nil
    local nearestDistance = CHAIN_RANGE + 1

    for _, target in ipairs(spectators) do
        if isCreature(target) and target ~= cid and not visited[target]
            and not isNpc(target) and getCreatureMaster(target) ~= cid then
            local targetPosition = getThingPos(target)
            if targetPosition.z == sourcePosition.z then
                local distance = getDistanceBetween(sourcePosition, targetPosition)
                if distance > 0 and distance <= CHAIN_RANGE and distance < nearestDistance
                    and canTargetPosition(target, targetPosition) then
                    nearestTarget = target
                    nearestDistance = distance
                end
            end
        end
    end

    return nearestTarget
end

runChain = function(cid, source, visited, targetCount, token)
    if not isCreature(cid) or chainTokens[cid] ~= token then return end
    if not isCreature(source) or targetCount >= MAX_TARGETS then
        chainTokens[cid] = nil
        return
    end

    local target = findNextMarkedTargetFromSource(cid, source, visited)
    if not target then
        chainTokens[cid] = nil
        return
    end

    local sourcePosition = getThingPos(source)
    local targetPosition = getThingPos(target)
    if sourcePosition.z ~= targetPosition.z then
        chainTokens[cid] = nil
        return
    end

    visited[target] = true
    local dx = targetPosition.x - sourcePosition.x
    local dy = targetPosition.y - sourcePosition.y
    local firstPosition = {
        x = sourcePosition.x + (dx == 0 and 0 or (dx > 0 and 1 or -1)),
        y = sourcePosition.y + (dy == 0 and 0 or (dy > 0 and 1 or -1)),
        z = sourcePosition.z
    }

    animateChainStep(cid, sourcePosition, target, firstPosition,
        targetPosition, visited, targetCount, token)
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end
    if chainTokens[cid] then
        doPlayerSendCancel(cid, "Kage Tsugi ja esta em expansao.")
        return false
    end

    local casterPosition = getThingPos(cid)
    local target = findNextMarkedTarget(cid, cid, {})
    if not target then
        doPlayerSendCancel(cid, "Nao ha marcas Nara proximas para expandir.")
        return false
    end

    local sourcePosition = getThingPos(target)
    local visited = {[target] = true}
    chainTokens[cid] = (chainTokens[cid] or 0) + 1
    local token = chainTokens[cid]

    doSendMagicEffect(sourcePosition, EFFECT_ID)
    addEvent(runChain, CHAIN_DELAY, cid, target, visited, 1, token)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kage Tsugi iniciou a expansao da marca.")
    return true
end
