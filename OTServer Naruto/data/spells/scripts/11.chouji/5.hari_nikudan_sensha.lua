local EFFECT_ID = 55
local STEP_DELAY = 60
local DAMAGE_MULTIPLIER = 1.25

local function getDashDistance(level)
    if level >= 120 then return 5 end
    if level >= 60 then return 4 end
    return 3
end

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function canWalk(position)
    local tile = getTileInfo(position)
    if not tile or tile.thingID == 0 then return false end

    local ground = getThingFromPos({
        x = position.x,
        y = position.y,
        z = position.z,
        stackpos = 0
    })
    if ground and ground.uid > 0 and hasProperty(ground.uid, CONST_PROP_BLOCKSOLID) then
        return false
    end
    return true
end

local function getLateralPositions(position, direction)
    local left = {x = position.x, y = position.y, z = position.z}
    local right = {x = position.x, y = position.y, z = position.z}
    if direction == 0 or direction == 2 then
        left.x = position.x - 1
        right.x = position.x + 1
    else
        left.y = position.y - 1
        right.y = position.y + 1
    end
    return left, right
end

local function isFriendly(cid, target)
    if target == cid then return true end
    local targetMaster = getCreatureMaster(target)
    if targetMaster == cid then return true end
    local casterMaster = getCreatureMaster(cid)
    return casterMaster == target
end

local function damagePosition(cid, position, minDamage, maxDamage)
    local tile = getTileInfo(position)
    if not tile or tile.creatures <= 0 then return end

    local hitCreatures = {}
    for stackpos = 0, 255 do
        local thing = getThingfromPos({
            x = position.x,
            y = position.y,
            z = position.z,
            stackpos = stackpos
        })
        local target = thing.uid
        if isCreature(target) and not isInArray(hitCreatures, target)
            and not isFriendly(cid, target) then
            doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE,
                minDamage, maxDamage, EFFECT_ID)
            hitCreatures[#hitCreatures + 1] = target
        end
    end
end

local function restoreState(cid, originalOutfit)
    if not isCreature(cid) then return end
    doCreatureSetNoMove(cid, false)
    doSetCreatureOutfit(cid, originalOutfit, 0)
end

local function runDashStep(cid, direction, step, expectedPosition, originalOutfit,
    distance, minDamage, maxDamage)
    if not isCreature(cid) then return end

    local currentPosition = getCreaturePosition(cid)
    if currentPosition.x ~= expectedPosition.x
        or currentPosition.y ~= expectedPosition.y
        or currentPosition.z ~= expectedPosition.z then
        restoreState(cid, originalOutfit)
        return
    end

    local nextPosition = getPosByDir(currentPosition, direction)
    if not canWalk(nextPosition) then
        restoreState(cid, originalOutfit)
        return
    end

    damagePosition(cid, nextPosition, minDamage, maxDamage)
    local leftPosition, rightPosition = getLateralPositions(nextPosition, direction)
    damagePosition(cid, leftPosition, minDamage, maxDamage)
    damagePosition(cid, rightPosition, minDamage, maxDamage)

    if not doTeleportThing(cid, nextPosition, true) then
        restoreState(cid, originalOutfit)
        return
    end
    doSendMagicEffect(nextPosition, EFFECT_ID)

    if step >= distance then
        restoreState(cid, originalOutfit)
        return
    end

    addEvent(runDashStep, STEP_DELAY, cid, direction, step + 1,
        nextPosition, originalOutfit, distance, minDamage, maxDamage)
end

function onCastSpell(cid, var)
    if not isPlayer(cid) then return false end

    local direction = getCreatureLookDirection(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local minDamage = -math.floor(((taijutsu * 3.0) + (level * 1.5)) * DAMAGE_MULTIPLIER)
    local maxDamage = -math.floor(((taijutsu * 4.5) + (level * 3.0)) * DAMAGE_MULTIPLIER)
    local originalOutfit = getCreatureOutfit(cid)
    local startPosition = getCreaturePosition(cid)
    local distance = getDashDistance(level)

    doSetCreatureOutfit(cid, {lookType = 0}, -1)
    doCreatureSetNoMove(cid, true)
    addEvent(runDashStep, STEP_DELAY, cid, direction, 1, startPosition,
        originalOutfit, distance, minDamage, maxDamage)
    return true
end
