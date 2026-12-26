local EFFECT_ID = 21
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARK_OWNER_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK_OWNER or 23028
local TSUGI_MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_TSUGI_MARK or 23032
local MARKED_DAMAGE_BONUS = 1.50
local EXPANSION_STEP_DELAY = 150
local MAX_RADIUS = 2

local function canDamageTarget(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local base = level + (magicLevel * 2)
    local min = math.max(1, math.floor(base * 1.10))
    local max = math.max(min, math.floor(base * 1.45))
    return min, max
end

local function isMarked(target)
    if not isCreature(target) then return false end
    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    return markedUntil and markedUntil > os.time()
end

local damageArea

damageArea = function(cid, target, center, minDamage, maxDamage, radius)
    if not isCreature(cid) or not isCreature(target) then return end

    for dx = -radius, radius do
        for dy = -radius, radius do
            if math.abs(dx) + math.abs(dy) == radius then
                local position = {
                    x = center.x + dx,
                    y = center.y + dy,
                    z = center.z
                }

                doSendMagicEffect(position, EFFECT_ID)

                if position.x == getThingPos(target).x
                    and position.y == getThingPos(target).y
                    and position.z == getThingPos(target).z then
                    doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE,
                        -math.floor(minDamage * MARKED_DAMAGE_BONUS),
                        -math.floor(maxDamage * MARKED_DAMAGE_BONUS),
                        EFFECT_ID)
                else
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
        end
    end

    if radius < MAX_RADIUS then
        addEvent(damageArea, EXPANSION_STEP_DELAY, cid, target, center,
            minDamage, maxDamage, radius + 1)
    end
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
        doPlayerSendCancel(cid, "Selecione um alvo marcado para usar Kage Mane Rensa.")
        return false
    end

    if not isMarked(target) then
        doPlayerSendCancel(cid, "O alvo nao esta marcado pelo Kage Mane ou Kagefumi.")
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
    setPlayerStorageValue(target, MARK_STORAGE, -1)
    setPlayerStorageValue(target, MARK_OWNER_STORAGE, -1)
    setPlayerStorageValue(target, TSUGI_MARK_STORAGE, -1)

    addEvent(damageArea, EXPANSION_STEP_DELAY, cid, target, targetPosition,
        minDamage, maxDamage, 1)
    return true
end
