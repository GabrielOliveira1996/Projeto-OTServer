local EFFECT_ID = 84
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARKED_DAMAGE_BONUS = 1.50

local function canDamageTarget(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local base = level + (magicLevel * 2)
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

    local casterPosition = getThingPos(cid)
    local minDamage, maxDamage = getDamage(cid)

    for dx = -2, 2 do
        for dy = -2, 2 do
            if math.abs(dx) + math.abs(dy) <= 2 then
                local position = {
                    x = casterPosition.x + dx,
                    y = casterPosition.y + dy,
                    z = casterPosition.z
                }

                doSendMagicEffect(position, EFFECT_ID)

                local target = getTopCreature(position).uid
                if isCreature(target) and target ~= cid and not isNpc(target)
                    and getCreatureMaster(target) ~= cid then
                if canDamageTarget(target, position) then
                    local damageMultiplier = isMarked(target) and MARKED_DAMAGE_BONUS or 1
                    local markedMinDamage = math.floor(minDamage * damageMultiplier)
                    local markedMaxDamage = math.floor(maxDamage * damageMultiplier)
                    doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE, -markedMinDamage, -markedMaxDamage, EFFECT_ID)
                end
                end
            end
        end
    end

    return true
end