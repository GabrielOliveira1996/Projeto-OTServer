local MAX_RANGE = 6
local SHURIKEN_PROJECTILE = CONST_SHURIKEN_THROW
local SHURIKEN_HIT_EFFECT = 65
local PROJECTILE_STEP_DELAY = 50

local DIRECTION_OFFSETS = {
    [0] = {x = 0, y = -1},
    [1] = {x = 1, y = 0},
    [2] = {x = 0, y = 1},
    [3] = {x = -1, y = 0}
}

local ADJACENT_OFFSETS = {
    {x = 0, y = -1},
    {x = 1, y = -1},
    {x = 1, y = 0},
    {x = 1, y = 1},
    {x = 0, y = 1},
    {x = -1, y = 1},
    {x = -1, y = 0},
    {x = -1, y = -1}
}

local function getPositionInDirection(position, offset, distance)
    return {
        x = position.x + offset.x * distance,
        y = position.y + offset.y * distance,
        z = position.z
    }
end

local function tryPullTargetToPosition(target, destination, targetPosition)
    if destination.x <= 0 or destination.y <= 0
        or (destination.x == targetPosition.x and destination.y == targetPosition.y) then
        return false
    end

    local tileInfo = getTileInfo(destination)
    return tileInfo and not tileInfo.protection and not tileInfo.nopvp
        and doTileQueryAdd(target, destination) == RETURNVALUE_NOERROR
        and doTeleportThing(target, destination, true)
end

local function pullTargetToCaster(cid, target, direction)
    if not isCreature(cid) or not isCreature(target) then return end

    local casterPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if targetPosition.z ~= casterPosition.z
        or math.max(math.abs(targetPosition.x - casterPosition.x), math.abs(targetPosition.y - casterPosition.y)) <= 1 then
        return
    end

    local targetTileInfo = getTileInfo(targetPosition)
    if not targetTileInfo or targetTileInfo.protection or targetTileInfo.nopvp then return end

    local preferredOffset = DIRECTION_OFFSETS[direction]
    if preferredOffset then
        local preferredPosition = getPositionInDirection(casterPosition, preferredOffset, 1)
        if tryPullTargetToPosition(target, preferredPosition, targetPosition) then return end

        for _, offset in ipairs(ADJACENT_OFFSETS) do
            local destination = getPositionInDirection(casterPosition, offset, 1)
            if (destination.x ~= preferredPosition.x or destination.y ~= preferredPosition.y)
                and tryPullTargetToPosition(target, destination, targetPosition) then
                return
            end
        end
    end
end

local function animateShuriken(cid, origin, direction, distance)
    local directionOffset = DIRECTION_OFFSETS[direction]
    if not isCreature(cid) or not directionOffset or distance > MAX_RANGE then return end

    local position = getPositionInDirection(origin, directionOffset, distance)
    if position.x <= 0 or position.y <= 0 then return end

    doSendDistanceShoot(
        getPositionInDirection(origin, directionOffset, distance - 1),
        position,
        SHURIKEN_PROJECTILE
    )
    doSendMagicEffect(position, SHURIKEN_HIT_EFFECT)

    local target = getTopCreature(position).uid
    if isCreature(target) and target ~= cid and not isNpc(target)
        and getCreatureMaster(target) ~= cid then
        local damage = math.max(1, getPlayerLevel(cid) + getPlayerSkillLevel(cid, SKILL_DISTANCE))
        doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -damage, -damage, SHURIKEN_HIT_EFFECT)
        pullTargetToCaster(cid, target, direction)
        return
    end

    if doTileQueryAdd(cid, position) ~= RETURNVALUE_NOERROR then
        return
    end

    if distance < MAX_RANGE then
        addEvent(animateShuriken, PROJECTILE_STEP_DELAY, cid, origin, direction, distance + 1)
    end
end

function onCastSpell(cid, var)
    local origin = getThingPos(cid)
    local direction = getCreatureLookDirection(cid)
    doSendMagicEffect(origin, SHURIKEN_HIT_EFFECT)
    animateShuriken(cid, origin, direction, 1)

    return true
end
