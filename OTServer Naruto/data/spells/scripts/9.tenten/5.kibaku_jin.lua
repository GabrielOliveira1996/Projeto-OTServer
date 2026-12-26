local MARKED = 1
local EXPLODING = 2
local MAX_SECONDS = 10
local TILE_DELAY = 200
local MARK_EFFECT = 65
local CENTER_EXPLOSION_EFFECT = 67
local EXPANSION_EFFECT = 15

local function clearMark(cid)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_X, -1)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Y, -1)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Z, -1)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STARTED_AT, -1)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STATE, 0)

    local token = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN, math.max(0, token) + 1)
end

local function getMark(cid)
    local x = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_X)
    local y = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Y)
    local z = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Z)
    if x < 0 or y < 0 or z < 0 then return nil end
    return {x = x, y = y, z = z}
end

local function getStageAndSide(elapsedSeconds)
    if elapsedSeconds <= 2 then
        return 1, 1
    elseif elapsedSeconds <= 4 then
        return 2, 2
    elseif elapsedSeconds <= 7 then
        return 3, 3
    end
    return 4, 4
end

local function getDamage(cid, stage)
    local base = getPlayerLevel(cid) + getPlayerSkillLevel(cid, SKILL_DISTANCE)
    local multiplier = 1.25 + (stage - 1) * 0.35
    local damage = math.max(1, math.floor(base * multiplier))
    return damage
end

local function isEventActive(cid, token)
    local state = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STATE)
    return isPlayer(cid)
        and (state == MARKED or state == EXPLODING)
        and getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN) == token
end

local function applyDiamondRing(cid, mark, ring, side, damage)
    local positions = {}
    for dx = -ring, ring do
        for dy = -ring, ring do
            if ring == 0 or math.max(math.abs(dx), math.abs(dy)) == ring then
                table.insert(positions, {x = mark.x + dx, y = mark.y + dy, z = mark.z})
            end
        end
    end

    for _, position in ipairs(positions) do
        if ring > 0 then
            doSendMagicEffect(position, EXPANSION_EFFECT)
        end

        local target = getTopCreature(position).uid
        if isCreature(target) and target ~= cid and not isNpc(target)
            and getCreatureMaster(target) ~= cid then
            doTargetCombatHealth(cid, target, COMBAT_KATON_DAMAGE, -damage, -damage, CONST_ME_NONE)
        end
    end
end

local function expandExplosion(cid, token, mark, ring, side, damage)
    if not isEventActive(cid, token) then return end

    if ring > side then
        clearMark(cid)
        return
    end

    applyDiamondRing(cid, mark, ring, side, damage)
    addEvent(expandExplosion, TILE_DELAY, cid, token, mark, ring + 1, side, damage)
end

local function countdown(cid, token, second)
    if not isEventActive(cid, token) then return end

    local mark = getMark(cid)
    if not mark then
        clearMark(cid)
        return
    end

    doSendMagicEffect(mark, MARK_EFFECT)
    doSendAnimatedText(mark, tostring(second), 210)

    if second < MAX_SECONDS then
        addEvent(countdown, 1000, cid, token, second + 1)
    else
        explodeMark(cid, token, mark, MAX_SECONDS)
    end
end

function explodeMark(cid, token, mark, elapsedSeconds)
    if not isEventActive(cid, token) then return end

    local stage, side = getStageAndSide(elapsedSeconds)
    local damage = getDamage(cid, stage)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STATE, EXPLODING)
    doSendMagicEffect(mark, CENTER_EXPLOSION_EFFECT)
    expandExplosion(cid, token, mark, 0, side, damage)
end

function onCastSpell(cid, var)
    local state = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STATE)

    if state == EXPLODING then
        doPlayerSendCancel(cid, "Kibaku Jin is already exploding.")
        return false
    end

    if state == MARKED then
        local mark = getMark(cid)
        local startedAt = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STARTED_AT)
        if not mark or startedAt < 0 then
            clearMark(cid)
            return false
        end

        local elapsedSeconds = math.min(MAX_SECONDS, math.max(1, os.time() - startedAt + 1))
        local token = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN)
        explodeMark(cid, token, mark, elapsedSeconds)
        return true
    end

    local mark = getThingPos(cid)
    local token = getPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN)
    token = math.max(0, token) + 1

    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_X, mark.x)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Y, mark.y)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_Z, mark.z)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STARTED_AT, os.time())
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_STATE, MARKED)
    setPlayerStorageValue(cid, STORAGE_TENTEN_KIBAKU_JIN_TOKEN, token)

    doSendMagicEffect(mark, MARK_EFFECT)
    doSendAnimatedText(mark, "1", 210)
    addEvent(countdown, 1000, cid, token, 2)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kibaku Jin mark created. Cast again to detonate immediately.")
    return true
end
