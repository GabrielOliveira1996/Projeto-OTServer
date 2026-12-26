local SHADOW_EFFECT = 21
local SHADOW_PROJECTILE = 7
local TRAP_DURATION_MS = 60000
local TRIGGER_RANGE = 3
local CHASE_RANGE = 8
local SCAN_INTERVAL = 500
local MARK_DURATION_MS = 8000
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARK_OWNER_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK_OWNER or 23028
local TSUGI_MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_TSUGI_MARK or 23032
local trapTokens = {}
local slowTargets = {}

local function canTargetPosition(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function getShadowStepDelay(cid)
    local ninjutsu = getPlayerMagLevel(cid)
    local delay = 600 - (ninjutsu * 5)
    if delay < 100 then delay = 100 end
    if delay > 600 then delay = 600 end
    return delay
end

local function getSlowDuration(cid)
    local ninjutsu = getPlayerMagLevel(cid)
    local durationMs = 1000 + (ninjutsu * 50)
    if durationMs < 1000 then durationMs = 1000 end
    return durationMs
end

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

local function applySlowToTarget(cid, target)
    if not isCreature(target) then return end

    if slowTargets[target] then
        doChangeSpeed(target, slowTargets[target].originalSpeed - getCreatureSpeed(target))
        slowTargets[target] = nil
    end

    local currentSpeed = getCreatureSpeed(target)
    if not currentSpeed or currentSpeed <= 0 then return end

    local slowDelta = math.floor(currentSpeed * -0.70)
    local token = (os.time() * 1000) + target
    local duration = getSlowDuration(cid)

    doChangeSpeed(target, slowDelta)
    slowTargets[target] = {originalSpeed = currentSpeed, slowDelta = slowDelta, token = token}
    addEvent(removeSlowFromTarget, duration, target, currentSpeed, token)
end

local function captureTarget(cid, target, token)
    if not isCreature(cid) or not isCreature(target) or target == cid then return end
    if trapTokens[cid] ~= token then return end

    applySlowToTarget(cid, target)
    local expiresAt = os.time() + math.floor(MARK_DURATION_MS / 1000)
    setPlayerStorageValue(target, MARK_STORAGE, expiresAt)
    setPlayerStorageValue(target, MARK_OWNER_STORAGE, cid)
    setPlayerStorageValue(target, TSUGI_MARK_STORAGE, -1)
    startKageMarkCountdown(target, expiresAt)
    doSendMagicEffect(getThingPos(target), SHADOW_EFFECT)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kagefumi marcou o alvo por " .. (MARK_DURATION_MS / 1000) .. " segundos.")
    trapTokens[cid] = nil
end

local animateTrapShadow

animateTrapShadow = function(cid, target, shadowPosition, token)
    if not isCreature(cid) or not isCreature(target) or trapTokens[cid] ~= token then return end

    local targetPosition = getThingPos(target)
    if targetPosition.z ~= shadowPosition.z then
        trapTokens[cid] = nil
        doPlayerSendCancel(cid, "O alvo saiu do alcance da armadilha.")
        return
    end

    if getDistanceBetween(shadowPosition, targetPosition) == 0 then
        captureTarget(cid, target, token)
        return
    end

    if getDistanceBetween(shadowPosition, targetPosition) > CHASE_RANGE then
        trapTokens[cid] = nil
        doPlayerSendCancel(cid, "O alvo saiu do alcance da armadilha.")
        return
    end

    local direction = getDirectionTo(shadowPosition, targetPosition)
    if direction == nil then
        captureTarget(cid, target, token)
        return
    end

    local nextPosition = getPosByDir(shadowPosition, direction)
    if not nextPosition then
        captureTarget(cid, target, token)
        return
    end

    nextPosition.z = shadowPosition.z
    doSendDistanceShoot(shadowPosition, nextPosition, SHADOW_PROJECTILE)
    doSendMagicEffect(nextPosition, SHADOW_EFFECT)

    if getDistanceBetween(nextPosition, targetPosition) == 0 then
        captureTarget(cid, target, token)
        return
    end

    addEvent(animateTrapShadow, getShadowStepDelay(cid), cid, target, nextPosition, token)
end

local function expireTrap(cid, markPosition, token)
    if trapTokens[cid] ~= token then return end
    trapTokens[cid] = nil
    doSendMagicEffect(markPosition, SHADOW_EFFECT)
end

local scanTrap

scanTrap = function(cid, markPosition, expiresAt, token)
    if not isCreature(cid) or trapTokens[cid] ~= token then return end
    if os.time() >= expiresAt then
        expireTrap(cid, markPosition, token)
        return
    end

    local spectators = getSpectators(markPosition, TRIGGER_RANGE, TRIGGER_RANGE, false) or {}
    for _, target in ipairs(spectators) do
        if isCreature(target) and target ~= cid and not isNpc(target)
            and getCreatureMaster(target) ~= cid then
            local targetPosition = getThingPos(target)
            if targetPosition.z == markPosition.z
                and getDistanceBetween(markPosition, targetPosition) <= TRIGGER_RANGE
                and canTargetPosition(target, targetPosition) then
                doSendMagicEffect(markPosition, SHADOW_EFFECT)
                animateTrapShadow(cid, target, markPosition, token)
                return
            end
        end
    end

    doSendMagicEffect(markPosition, 10)
    addEvent(scanTrap, SCAN_INTERVAL, cid, markPosition, expiresAt, token)
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local markPosition = getThingPos(cid)
    trapTokens[cid] = (trapTokens[cid] or 0) + 1
    local token = trapTokens[cid]
    local expiresAt = os.time() + math.floor(TRAP_DURATION_MS / 1000)

    doSendMagicEffect(markPosition, SHADOW_EFFECT)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kagefumi foi ativado por " .. (TRAP_DURATION_MS / 1000) .. " segundos.")

    addEvent(expireTrap, TRAP_DURATION_MS, cid, markPosition, token)
    scanTrap(cid, markPosition, expiresAt, token)
    return true
end
