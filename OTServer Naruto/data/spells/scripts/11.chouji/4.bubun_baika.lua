local EFFECT_ID = 101
local EFFECT_STEP_DELAY = 60
local PULL_STEP_DELAY = 120
local RANGE = 4

local DIRECTION_OFFSETS = {
    [0] = {x = 0, y = -1},
    [1] = {x = 1, y = 0},
    [2] = {x = 0, y = 1},
    [3] = {x = -1, y = 0}
}

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function getPositionInDirection(position, offset, distance)
    return {
        x = position.x + (offset.x * distance),
        y = position.y + (offset.y * distance),
        z = position.z
    }
end

local function isFriendly(cid, target)
    if target == cid then return true end
    local targetMaster = getCreatureMaster(target)
    if targetMaster == cid then return true end
    local casterMaster = getCreatureMaster(cid)
    if casterMaster == target then return true end
    return false
end

local function canTeleportTarget(target, destination)
    if destination.x <= 0 or destination.y <= 0 then return false end
    return doTileQueryAdd(target, destination) == RETURNVALUE_NOERROR
end

local function pullTargetStep(cid, target, expectedPosition)
    if not isCreature(cid) or not isCreature(target) then return end

    local casterPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if targetPosition.z ~= casterPosition.z
        or targetPosition.x ~= expectedPosition.x
        or targetPosition.y ~= expectedPosition.y
        or targetPosition.z ~= expectedPosition.z then
        return
    end

    local dx = math.abs(targetPosition.x - casterPosition.x)
    local dy = math.abs(targetPosition.y - casterPosition.y)
    if math.max(dx, dy) <= 1 then return end

    local direction = getDirectionTo(targetPosition, casterPosition)
    if direction == nil then return end

    local nextPosition = getPosByDir(targetPosition, direction)
    if not nextPosition then return end
    nextPosition.z = targetPosition.z

    if not canTeleportTarget(target, nextPosition)
        or not doTeleportThing(target, nextPosition, true) then
        return
    end

    doSendMagicEffect(nextPosition, EFFECT_ID)
    addEvent(pullTargetStep, PULL_STEP_DELAY, cid, target, nextPosition)
end

local function animateBubun(cid, origin, direction, distance, minDamage, maxDamage)
    if not isCreature(cid) or distance > RANGE then return end
    local casterPosition = getThingPos(cid)
    if casterPosition.x ~= origin.x or casterPosition.y ~= origin.y
        or casterPosition.z ~= origin.z then
        return
    end

    local offset = DIRECTION_OFFSETS[direction]
    if not offset then return end

    local position = getPositionInDirection(origin, offset, distance)
    if position.x <= 0 or position.y <= 0 then return end

    doSendMagicEffect(position, EFFECT_ID)

    local target = getTopCreature(position).uid
    if isCreature(target) and target ~= cid and not isNpc(target)
        and getCreatureMaster(target) ~= cid
        and not isFriendly(cid, target) then
        doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE,
            minDamage, maxDamage, EFFECT_ID)
        if isCreature(target) then
            addEvent(pullTargetStep, PULL_STEP_DELAY, cid, target, position)
        end
        return
    end

    if doTileQueryAdd(cid, position) ~= RETURNVALUE_NOERROR then
        return
    end

    if distance < RANGE then
        addEvent(animateBubun, EFFECT_STEP_DELAY, cid, origin, direction,
            distance + 1, minDamage, maxDamage)
    end
end

function onCastSpell(cid, var)
    if not isPlayer(cid) then return false end

    local origin = getThingPos(cid)
    local direction = getCreatureLookDirection(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local minDamage = -((taijutsu * 2.5) + (level * 1.25))
    local maxDamage = -((taijutsu * 3.5) + (level * 2.25))
    animateBubun(cid, origin, direction, 1, minDamage, maxDamage)
    return true
end
