local EFFECT_ID = 21
local RANGE = 3
local MARK_STORAGE = STORAGE_SHIKAMARU_KAGE_MARK or 23027
local MARKED_DAMAGE_BONUS = 1.50

local function canDamageTarget(target, position)
    if not isPlayer(target) then return true end
    local tileInfo = getTileInfo(position)
    return tileInfo and tileInfo.pvp
end

local DIRECTION_OFFSETS = {
    [0] = {x = 0, y = -1},
    [1] = {x = 1, y = 0},
    [2] = {x = 0, y = 1},
    [3] = {x = -1, y = 0}
}

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local base = level + magicLevel
    local min = math.max(1, math.floor(base * 0.90))
    local max = math.max(min, math.floor(base * 1.25))
    return min, max
end

local function isMarked(target)
    if not isCreature(target) then return false end
    local markedUntil = getPlayerStorageValue(target, MARK_STORAGE)
    return markedUntil and markedUntil > os.time()
end

function onCastSpell(cid, var)
    local casterPosition = getThingPos(cid)
    local direction = getCreatureLookDirection(cid)
    local forward = DIRECTION_OFFSETS[direction]
    if not forward then return false end

    local minDamage, maxDamage = getDamage(cid)

    for distance = 1, RANGE do
        local lateralCount
        if distance == 1 then
            lateralCount = 0
        elseif distance == 2 then
            lateralCount = 1
        else
            lateralCount = 2
        end

        for lateral = -lateralCount, lateralCount do
            local position
            if direction == 0 or direction == 2 then
                position = {
                    x = casterPosition.x + lateral,
                    y = casterPosition.y + (forward.y * distance),
                    z = casterPosition.z
                }
            else
                position = {
                    x = casterPosition.x + (forward.x * distance),
                    y = casterPosition.y + lateral,
                    z = casterPosition.z
                }
            end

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

    return true
end
