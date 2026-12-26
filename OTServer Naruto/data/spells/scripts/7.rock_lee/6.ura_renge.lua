local SOUL_COST = 25
local MAX_DASH_STEPS = 5
local DASH_REFERENCE_SPEED = 250
local DASH_REFERENCE_DELAY = 50
local MIN_DASH_STEP_DELAY = 20
local MAX_DASH_STEP_DELAY = 200
local DAMAGE_MULTIPLIER = 2
local EFFECT_100_OFFSET = {x = 0, y = 0, z = 0} -- X/Y in SQM, Z in floors; relative to the target upstairs.
local EFFECT_POSITION_OFFSETS = {
    effect20 = {x = 1, y = 0, z = 0}, -- Relative to the target's ground position.
    effect62 = {x = 4, y = 0, z = 0}  -- Relative to the target's ground position.
}
local GATE_STORAGES = {
    STORAGE_ROCK_LEE_KAIMON,
    STORAGE_ROCK_LEE_KYUMON,
    STORAGE_ROCK_LEE_SEIMON,
    STORAGE_ROCK_LEE_SHOMON,
    STORAGE_ROCK_LEE_TOMON,
    STORAGE_ROCK_LEE_KEIMON,
    STORAGE_ROCK_LEE_KYOMON,
    STORAGE_ROCK_LEE_SHIMON
}

local DIRECTIONS = {
    [NORTH] = {x = 0, y = -1},
    [EAST] = {x = 1, y = 0},
    [SOUTH] = {x = 0, y = 1},
    [WEST] = {x = -1, y = 0}
}

local function copyPosition(position, z)
    return {x = position.x, y = position.y, z = z or position.z}
end

local function getEffectPosition(position, offset)
    return {
        x = position.x + offset.x,
        y = position.y + offset.y,
        z = position.z + offset.z
    }
end

local function samePosition(first, second)
    return first.x == second.x and first.y == second.y and first.z == second.z
end

local function hasOpenGate(cid)
    for _, storage in ipairs(GATE_STORAGES) do
        if getPlayerStorageValue(cid, storage) == 1 then
            return true
        end
    end
    return false
end

local function canRiseAt(position, createMissingTile)
    local tileInfo = getTileInfo(position)
    if not tileInfo then
        if createMissingTile then
            return doCreateEmptyTile(position)
        end
        return true
    end

    if tileInfo.itemid and tileInfo.itemid > 0 then
        return false
    end

    return (tileInfo.items or 0) == 0 and (tileInfo.creatures or 0) == 0
end

local function getNextPosition(position, direction)
    local offset = DIRECTIONS[direction]
    return {
        x = position.x + offset.x,
        y = position.y + offset.y,
        z = position.z
    }
end

local function getDashStepDelay(cid)
    local playerSpeed = math.max(1, getCreatureSpeed(cid))
    local delay = math.floor(DASH_REFERENCE_DELAY * DASH_REFERENCE_SPEED / playerSpeed)
    return math.max(MIN_DASH_STEP_DELAY, math.min(MAX_DASH_STEP_DELAY, delay))
end

local function dealUraRengeDamage(cid, target, targetPosition, minDamage, maxDamage)
    doSendMagicEffect(
        getEffectPosition(targetPosition, EFFECT_POSITION_OFFSETS.effect20),
        20
    )
    if isCreature(cid) and isCreature(target)
        and samePosition(getCreaturePosition(target), targetPosition) then
        doTargetCombatHealth(
            cid,
            target,
            COMBAT_DEATHDAMAGE,
            -minDamage,
            -maxDamage,
            CONST_ME_NONE
        )
    end

    addEvent(
        function(position)
            doSendMagicEffect(position, 62)
        end,
        100,
        getEffectPosition(targetPosition, EFFECT_POSITION_OFFSETS.effect62)
    )
end

local function descendAfterUraRenge(cid, target, positions, minDamage, maxDamage)
    local casterExists = isCreature(cid)
    local targetExists = isCreature(target)
    if not casterExists or not targetExists then
        if casterExists and samePosition(getCreaturePosition(cid), positions.casterUpper) then
            doTeleportThing(cid, positions.casterGround, true)
        end
        if targetExists and samePosition(getCreaturePosition(target), positions.targetUpper) then
            doTeleportThing(target, positions.targetGround, true)
        end
        return
    end

    if not samePosition(getCreaturePosition(cid), positions.casterUpper)
        or not samePosition(getCreaturePosition(target), positions.targetUpper) then
        return
    end

    if not doTeleportThing(cid, positions.casterGround, true) then
        return
    end
    if not doTeleportThing(target, positions.targetGround, true) then
        doTeleportThing(cid, positions.casterUpper, true)
        return
    end

    --doSendMagicEffect(positions.targetGround, 41)
    addEvent(
        dealUraRengeDamage,
        150,
        cid,
        target,
        positions.targetGround,
        minDamage,
        maxDamage
    )
end

local function liftForUraRenge(cid, target, positions, minDamage, maxDamage)
    if not isCreature(cid) or not isCreature(target)
        or not samePosition(getCreaturePosition(cid), positions.casterGround)
        or not samePosition(getCreaturePosition(target), positions.targetGround) then
        return
    end

    if getPlayerSoul(cid) < SOUL_COST then
        doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Soul points to use Ura Renge.")
        return
    end

    if not canRiseAt(positions.casterUpper, true)
        or not canRiseAt(positions.targetUpper, true) then
        doPlayerSendCancel(cid, "The space above is blocked.")
        return
    end

    if not doTeleportThing(cid, positions.casterUpper, false) then
        doPlayerSendCancel(cid, "There is no accessible space above to perform Ura Renge.")
        return
    end
    if not doTeleportThing(target, positions.targetUpper, false) then
        doTeleportThing(cid, positions.casterGround, true)
        doPlayerSendCancel(cid, "There is no accessible space above to perform Ura Renge.")
        return
    end

    doPlayerAddSoul(cid, -SOUL_COST)
    doSendMagicEffect(
        getEffectPosition(positions.targetUpper, EFFECT_100_OFFSET),
        100
    )
    addEvent(
        descendAfterUraRenge,
        450,
        cid,
        target,
        positions,
        minDamage,
        maxDamage
    )
end

local function runUraRengeDashStep(cid, direction, step, expectedPosition, minDamage, maxDamage)
    if not isCreature(cid) then
        return
    end

    local currentPosition = getCreaturePosition(cid)
    if not samePosition(currentPosition, expectedPosition) then
        doPlayerSendCancel(cid, "Ura Renge was interrupted.")
        return
    end

    local nextPosition = getNextPosition(currentPosition, direction)
    local target = getTopCreature(nextPosition).uid
    if isCreature(target) and target ~= cid then
        if step == 1 then
            doPlayerSendCancel(cid, "You need at least one free sqm before the target.")
            return
        end

        if currentPosition.z <= 0 then
            doPlayerSendCancel(cid, "There is not enough room above to perform Ura Renge.")
            return
        end

        local positions = {
            casterGround = currentPosition,
            targetGround = nextPosition,
            casterUpper = copyPosition(currentPosition, currentPosition.z - 1),
            targetUpper = copyPosition(nextPosition, nextPosition.z - 1)
        }

        if not canRiseAt(positions.casterUpper, false)
            or not canRiseAt(positions.targetUpper, false) then
            doPlayerSendCancel(cid, "The space above is blocked.")
            return
        end

        if getPlayerSoul(cid) < SOUL_COST then
            doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Soul points to use Ura Renge.")
            return
        end

        doSendMagicEffect(nextPosition, 107)
        addEvent(liftForUraRenge, 100, cid, target, positions, minDamage, maxDamage)
        return
    end

    if queryTileAddThing(cid, nextPosition) ~= 1 then
        doPlayerSendCancel(cid, "The dash was blocked before reaching a target.")
        return
    end

    if not doTeleportThing(cid, nextPosition, true) then
        doPlayerSendCancel(cid, "The dash was blocked before reaching a target.")
        return
    end

    if step < MAX_DASH_STEPS then
        addEvent(
            runUraRengeDashStep,
            getDashStepDelay(cid),
            cid,
            direction,
            step + 1,
            nextPosition,
            minDamage,
            maxDamage
        )
    else
        doPlayerSendCancel(cid, "No target was caught during the dash.")
    end
end

function onCastSpell(cid, var)
    if not hasOpenGate(cid) then
        doPlayerSendCancel(cid, "You must open at least the Gate of Opening first.")
        return false
    end

    if getPlayerSoul(cid) < SOUL_COST then
        doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Soul points to use Ura Renge.")
        return false
    end

    local direction = getCreatureLookDirection(cid)
    if not DIRECTIONS[direction] then
        doPlayerSendCancel(cid, "You must face the direction of the dash.")
        return false
    end

    local startPosition = getCreaturePosition(cid)
    local firstPosition = getNextPosition(startPosition, direction)
    local firstCreature = getTopCreature(firstPosition).uid
    if (isCreature(firstCreature) and firstCreature ~= cid)
        or queryTileAddThing(cid, firstPosition) ~= 1 then
        doPlayerSendCancel(cid, "You need at least one free sqm to start the dash.")
        return false
    end

    local level = getPlayerLevel(cid)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local minDamage = math.floor((level + taijutsu) * 3.6 * DAMAGE_MULTIPLIER)
    local maxDamage = math.floor((level + taijutsu) * 4.4 * DAMAGE_MULTIPLIER)
    if maxDamage < minDamage then
        minDamage, maxDamage = maxDamage, minDamage
    end

    addEvent(
        runUraRengeDashStep,
        getDashStepDelay(cid),
        cid,
        direction,
        1,
        startPosition,
        minDamage,
        maxDamage
    )
    return true
end
