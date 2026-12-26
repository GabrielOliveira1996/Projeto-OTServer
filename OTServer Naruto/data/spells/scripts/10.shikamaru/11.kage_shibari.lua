local EFFECT_ID = 84
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARKED_DAMAGE_BONUS = 1.50
local CROSS_RANGE = 2

local function canDamageTarget(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local base = level + magicLevel
    local min = math.max(1, math.floor(base * 1.05))
    local max = math.max(min, math.floor(base * 1.40))
    return min, max
end

local function isMarked(target)
    if not isCreature(target) then return false end
    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    return markedUntil and markedUntil > os.time()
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
        doPlayerSendCancel(cid, "Selecione um alvo marcado para usar Kage Shibari.")
        return false
    end

    if not isMarked(target) then
        doPlayerSendCancel(cid, "O alvo nao esta marcado pela marca Nara.")
        return false
    end

    local casterPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if targetPosition.z ~= casterPosition.z
        or getDistanceBetween(casterPosition, targetPosition) > 8 then
        doPlayerSendCancel(cid, "O alvo marcado esta muito longe.")
        return false
    end
    if not canDamageTarget(target, targetPosition) then
        doPlayerSendCancel(cid, "O alvo marcado nao esta em uma area PVP.")
        return false
    end

    local minDamage, maxDamage = getDamage(cid)
    doSendMagicEffect(targetPosition, EFFECT_ID)
    doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE,
        -math.floor(minDamage * MARKED_DAMAGE_BONUS),
        -math.floor(maxDamage * MARKED_DAMAGE_BONUS),
        EFFECT_ID)

    for distance = 1, CROSS_RANGE do
        local positions = {
            {x = targetPosition.x + distance, y = targetPosition.y, z = targetPosition.z},
            {x = targetPosition.x - distance, y = targetPosition.y, z = targetPosition.z},
            {x = targetPosition.x, y = targetPosition.y + distance, z = targetPosition.z},
            {x = targetPosition.x, y = targetPosition.y - distance, z = targetPosition.z}
        }

        for _, position in ipairs(positions) do
            doSendMagicEffect(position, EFFECT_ID)

            local victim = getTopCreature(position).uid
            if isCreature(victim) and victim ~= cid and victim ~= target
                and not isNpc(victim) and getCreatureMaster(victim) ~= cid then
                if canDamageTarget(victim, position) then
                    doTargetCombatHealth(cid, victim, COMBAT_DEATHDAMAGE,
                        -minDamage, -maxDamage, EFFECT_ID)
                end
            end
        end
    end

    return true
end
