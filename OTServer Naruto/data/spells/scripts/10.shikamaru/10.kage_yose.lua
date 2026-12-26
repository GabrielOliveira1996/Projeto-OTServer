local EFFECT_ID = 21
local SHADOW_PROJECTILE = 7
local PULL_RANGE = 7
local WINDOW_SECONDS = 10
local MAX_MARKS = 5
local STEP_DELAY = 150
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARK_OWNER_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK_OWNER or 23028
local PHASE_STORAGE = STORAGE_SHIKAMARU_KAGE_YOSE_PHASE or 23029
local EXPIRES_STORAGE = STORAGE_SHIKAMARU_KAGE_YOSE_EXPIRES or 23030
local COUNT_STORAGE = STORAGE_SHIKAMARU_KAGE_YOSE_COUNT or 23031

local function canDamageTarget(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function getPhaseExpires(cid)
    return getPlayerStorageValue(cid, EXPIRES_STORAGE)
end

local function clearPhase(cid)
    setPlayerStorageValue(cid, PHASE_STORAGE, 0)
    setPlayerStorageValue(cid, EXPIRES_STORAGE, -1)
    setPlayerStorageValue(cid, COUNT_STORAGE, 0)
end

local function isMarkedByCaster(cid, target)
    if not isCreature(target) then return false end
    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    local owner = getPlayerStorageValue(target, MARK_OWNER_STORAGE)
    return markedUntil and markedUntil > os.time()
        and (owner == cid or owner <= 0)
end

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local base = level + (magicLevel * 2)
    local min = math.max(1, math.floor(base * 1.20))
    local max = math.max(min, math.floor(base * 1.55))
    return min, max
end

local pullTarget

pullTarget = function(cid, target, shadowPosition, token)
    if not isCreature(cid) or not isCreature(target) then return end
    if getPlayerStorageValue(cid, PHASE_STORAGE) ~= token then return end

    local casterPosition = getThingPos(cid)
    if shadowPosition.z ~= casterPosition.z then return end

    if getDistanceBetween(shadowPosition, casterPosition) <= 1 then
        doSendMagicEffect(casterPosition, EFFECT_ID)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
            "Kage Yose absorveu uma marca.")
        return
    end

    local direction = getDirectionTo(shadowPosition, casterPosition)
    if direction == nil then return end

    local nextPosition = getPosByDir(shadowPosition, direction)
    if not nextPosition then return end
    nextPosition.z = shadowPosition.z

    doSendDistanceShoot(shadowPosition, nextPosition, SHADOW_PROJECTILE)
    doSendMagicEffect(nextPosition, EFFECT_ID)

    addEvent(pullTarget, STEP_DELAY, cid, target, nextPosition, token)
end

local executeArea

executeArea = function(cid, markCount)
    if not isCreature(cid) then return end

    local phase = getPlayerStorageValue(cid, PHASE_STORAGE)
    if phase <= 0 then return end

    if os.time() > getPhaseExpires(cid) then
        clearPhase(cid)
        doPlayerSendCancel(cid, "O tempo para usar Kage Yose novamente acabou.")
        return
    end

    local center = getThingPos(cid)
    local minDamage, maxDamage = getDamage(cid)
    local multiplier = 1 + (math.min(markCount, MAX_MARKS) * 0.30)
    local minFinal = math.floor(minDamage * multiplier)
    local maxFinal = math.floor(maxDamage * multiplier)
    local radius = math.min(markCount + 1, MAX_MARKS + 1)

    for ring = 0, radius do
        local ringDelay = ring * STEP_DELAY
        addEvent(function()
            if not isCreature(cid) then return end
            for dx = -ring, ring do
                for dy = -ring, ring do
                    if math.abs(dx) + math.abs(dy) == ring then
                        local position = {
                            x = center.x + dx,
                            y = center.y + dy,
                            z = center.z
                        }
                        doSendMagicEffect(position, EFFECT_ID)

                        local victim = getTopCreature(position).uid
                        if isCreature(victim) and victim ~= cid
                            and not isNpc(victim) and getCreatureMaster(victim) ~= cid then
                            if canDamageTarget(victim, position) then
                                doTargetCombatHealth(cid, victim, COMBAT_DEATHDAMAGE,
                                    -minFinal, -maxFinal, EFFECT_ID)
                            end
                        end
                    end
                end
            end
        end, ringDelay)
    end

    clearPhase(cid)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kage Yose liberou " .. markCount .. " marca(s).")
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local phase = getPlayerStorageValue(cid, PHASE_STORAGE)
    if phase > 0 then
        if os.time() <= getPhaseExpires(cid) then
            executeArea(cid, getPlayerStorageValue(cid, COUNT_STORAGE))
            return true
        end
        clearPhase(cid)
    end

    local casterPosition = getThingPos(cid)
    local spectators = getSpectators(casterPosition, PULL_RANGE, PULL_RANGE, false) or {}
    local targets = {}

    for _, target in ipairs(spectators) do
        if isCreature(target) and target ~= cid and not isNpc(target)
            and getCreatureMaster(target) ~= cid
            and isMarkedByCaster(cid, target) then
            local targetPosition = getThingPos(target)
            if targetPosition.z == casterPosition.z
                and getDistanceBetween(casterPosition, targetPosition) <= PULL_RANGE then
                if canDamageTarget(target, targetPosition) then
                    targets[#targets + 1] = target
                    if #targets >= MAX_MARKS then break end
                end
            end
        end
    end

    if #targets == 0 then
        doPlayerSendCancel(cid, "Nao ha marcas proximas para puxar.")
        return false
    end

    local markCount = math.min(#targets, MAX_MARKS)
    local token = os.time() + cid
    setPlayerStorageValue(cid, PHASE_STORAGE, token)
    setPlayerStorageValue(cid, EXPIRES_STORAGE, os.time() + WINDOW_SECONDS)
    setPlayerStorageValue(cid, COUNT_STORAGE, markCount)

    doSendMagicEffect(casterPosition, EFFECT_ID)
    for _, target in ipairs(targets) do
        pullTarget(cid, target, getThingPos(target), token)
    end

    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kage Yose absorveu " .. markCount .. " marca(s). Lance novamente em 10 segundos.")
    return true
end
