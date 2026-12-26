local SHADOW_EFFECT = 21
local SHADOW_PROJECTILE = 7
local MARK_DURATION_MS = 8000
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARK_OWNER_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK_OWNER or 23028
local TSUGI_MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_TSUGI_MARK or 23032
local captureTarget
local slowTargets = {}
local chaseTokens = {}

local function getShadowStepDelay(cid)
    local ninjutsu = getPlayerMagLevel(cid)
    local delay = 600 - (ninjutsu * 5)
    if delay < 100 then delay = 100 end
    if delay > 600 then delay = 600 end
    return delay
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

local function applySlowToTarget(target, duration)
    if not isCreature(target) then return end

    if slowTargets[target] then
        doChangeSpeed(target, slowTargets[target].originalSpeed - getCreatureSpeed(target))
        slowTargets[target] = nil
    end

    local currentSpeed = getCreatureSpeed(target)
    if not currentSpeed or currentSpeed <= 0 then return end

    local slowDelta = math.floor(currentSpeed * -0.70)
    local token = (os.time() * 1000) + target

    doChangeSpeed(target, slowDelta)
    slowTargets[target] = {originalSpeed = currentSpeed, slowDelta = slowDelta, token = token}
    addEvent(removeSlowFromTarget, duration, target, currentSpeed, token)
end

local function getSlowDuration(cid)
    local ninjutsu = getPlayerMagLevel(cid)
    local durationMs = 1000 + (ninjutsu * 50)
    if durationMs < 1000 then durationMs = 1000 end
    return durationMs
end

local function animateShadow(cid, target, shadowPosition, token)
    if not isCreature(cid) or not isCreature(target) or chaseTokens[cid] ~= token then
        if isCreature(cid) then chaseTokens[cid] = nil end
        return
    end
    local targetPosition = getThingPos(target)
    local casterPosition = getThingPos(cid)

    if targetPosition.z ~= shadowPosition.z then
        chaseTokens[cid] = nil
        doPlayerSendCancel(cid, "O alvo saiu do alcance da sombra.")
        return
    end

    if getDistanceBetween(shadowPosition, targetPosition) == 0 then
        captureTarget(cid, target)
        return
    end

    if getDistanceBetween(casterPosition, shadowPosition) >= 8
        or getDistanceBetween(casterPosition, targetPosition) > 8 then
        chaseTokens[cid] = nil
        doPlayerSendCancel(cid, "O alvo saiu do alcance da sombra.")
        return
    end

    local direction = getDirectionTo(shadowPosition, targetPosition)
    if direction == nil then
        captureTarget(cid, target)
        return
    end

    local nextPosition = getPosByDir(shadowPosition, direction)
    if not nextPosition then
        captureTarget(cid, target)
        return
    end

    nextPosition.z = shadowPosition.z
    doSendDistanceShoot(shadowPosition, nextPosition, SHADOW_PROJECTILE)
    doSendMagicEffect(nextPosition, SHADOW_EFFECT)

    if getDistanceBetween(nextPosition, targetPosition) == 0 then
        captureTarget(cid, target)
        return
    end

    addEvent(animateShadow, getShadowStepDelay(cid), cid, target, nextPosition, token)
end

captureTarget = function(cid, target)
    if not isCreature(cid) or not isCreature(target) or target == cid then
        doPlayerSendCancel(cid, "Selecione um alvo valido para usar Kage Mane.")
        return false
    end

    if slowTargets[target] then
        doChangeSpeed(target, slowTargets[target].slowDelta)
        slowTargets[target] = nil
    end

    local slowDurationMs = getSlowDuration(cid)
    applySlowToTarget(target, slowDurationMs)
    local expiresAt = os.time() + math.floor(MARK_DURATION_MS / 1000)
    setPlayerStorageValue(target, MARK_STORAGE, expiresAt)
    setPlayerStorageValue(target, MARK_OWNER_STORAGE, cid)
    setPlayerStorageValue(target, TSUGI_MARK_STORAGE, -1)
    startKageMarkCountdown(target, expiresAt)
    chaseTokens[cid] = nil
    doSendMagicEffect(getThingPos(target), SHADOW_EFFECT)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kage Mane marcou o alvo por " .. (MARK_DURATION_MS / 1000) .. " segundos.")
    return true
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local target = 0
    if var and variantToNumber then
        local variantTarget = variantToNumber(var)
        if variantTarget and isCreature(variantTarget) then
            target = variantTarget
        end
    end
    if not isCreature(target) or target == 0 then
        target = getCreatureTarget(cid)
    end
    if not isCreature(target) or target == cid then
        doPlayerSendCancel(cid, "Selecione um alvo valido para usar Kage Mane.")
        return false
    end

    local casterPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if targetPosition.z ~= casterPosition.z
        or getDistanceBetween(casterPosition, targetPosition) > 8 then
        doPlayerSendCancel(cid, "O alvo esta muito longe.")
        return false
    end

    doSendMagicEffect(casterPosition, SHADOW_EFFECT)
    chaseTokens[cid] = (chaseTokens[cid] or 0) + 1
    animateShadow(cid, target, casterPosition, chaseTokens[cid])
    return true
end
