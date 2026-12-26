local MAX_DASH_STEPS = 5
local DASH_REFERENCE_SPEED = 250
local DASH_REFERENCE_DELAY = 50
local MIN_DASH_STEP_DELAY = 20
local MAX_DASH_STEP_DELAY = 200
local MANA_DRAIN_RATIO = 0.25
local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local DASH_EFFECT = 58
local HIT_EFFECT = 38
local MANA_EFFECT = 12

local DIRECTIONS = {
    [NORTH] = {x = 0, y = -1},
    [EAST] = {x = 1, y = 0},
    [SOUTH] = {x = 0, y = 1},
    [WEST] = {x = -1, y = 0}
}

local targetSlow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(targetSlow, CONDITION_PARAM_TICKS, 3000)
setConditionParam(targetSlow, CONDITION_PARAM_SPEED, -100)

local function samePosition(first, second)
    return first.x == second.x and first.y == second.y and first.z == second.z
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

local function isEnemy(cid, target)
    if not isCreature(target) or target == cid or isNpc(target) then
        return false
    end

    return getCreatureMaster(target) ~= cid and getCreatureMaster(cid) ~= target
end

local function pushTarget(target, direction)
    if not isCreature(target) then return end

    local targetPosition = getThingPos(target)
    local pushPosition = getPosByDir(targetPosition, direction)
    if doTileQueryAdd(target, pushPosition) == RETURNVALUE_NOERROR then
        doTeleportThing(target, pushPosition, true)
        doSendMagicEffect(targetPosition, HIT_EFFECT)
    end
end

local function hitTarget(cid, target, direction)
    if not isCreature(cid) or not isEnemy(cid, target) then return end

    local level = getPlayerLevel(cid)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local multiplier = 1
    if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
        multiplier = multiplier + getHinataByakuganDamageBonus(cid)
    end

    local minDamage = math.max(1, math.floor((level * 2.5 + taijutsu * 3.5 + ninjutsu * 0.5) * multiplier))
    local maxDamage = math.max(minDamage, math.floor((level * 3.5 + taijutsu * 4.5 + ninjutsu * 0.75) * multiplier))

    doSendMagicEffect(getThingPos(target), DASH_EFFECT)
    doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -minDamage, -maxDamage, HIT_EFFECT)

    if isCreature(target) then
        local minManaDrain = math.max(1, math.floor(minDamage * MANA_DRAIN_RATIO))
        local maxManaDrain = math.max(minManaDrain, math.floor(maxDamage * MANA_DRAIN_RATIO))
        doTargetCombatMana(cid, target, -minManaDrain, -maxManaDrain, MANA_EFFECT)
        doAddCondition(target, targetSlow)
        pushTarget(target, direction)
    end
end

local function runDashStep(cid, direction, step, expectedPosition)
    if not isCreature(cid) then return end

    local currentPosition = getCreaturePosition(cid)
    if not samePosition(currentPosition, expectedPosition) then return end

    local nextPosition = getNextPosition(currentPosition, direction)
    local target = getTopCreature(nextPosition).uid
    if isEnemy(cid, target) then
        hitTarget(cid, target, direction)
        return
    end

    if doTileQueryAdd(cid, nextPosition) ~= RETURNVALUE_NOERROR
        or not doTeleportThing(cid, nextPosition, true) then
        return
    end

    doSendMagicEffect(nextPosition, DASH_EFFECT)
    if step < MAX_DASH_STEPS then
        addEvent(
            runDashStep,
            getDashStepDelay(cid),
            cid,
            direction,
            step + 1,
            nextPosition
        )
    end
end

function onCastSpell(cid, var)
    local direction = getCreatureLookDirection(cid)
    if not DIRECTIONS[direction] then
        doPlayerSendCancel(cid, "You must face the direction of the dash.")
        return false
    end

    local startPosition = getCreaturePosition(cid)
    runDashStep(cid, direction, 1, startPosition)
    return true
end
