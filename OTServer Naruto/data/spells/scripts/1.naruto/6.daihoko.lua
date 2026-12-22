local damage_type = COMBAT_KATON_DAMAGE
local effect_braco = 22
local speed_braco = 100
local max_range = 6

local allowed_vocations = {5, 6, 7, 8, 9, 11, 12, 13}

-- Slow condition applied on impact
local paralyze = createConditionObject(CONDITION_PARALYZE)
setConditionParam(paralyze, CONDITION_PARAM_TICKS, 2000)
setConditionParam(paralyze, CONDITION_PARAM_SPEED, -200)
setConditionFormula(paralyze, -0.7, 0, -0.7, 0)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

-- Moves the chakra arm step by step toward the target
local function travelClaw(cid, target, lastPos)
    if not isCreature(cid) or not isCreature(target) then return end

    local pPos = getCreaturePosition(cid)
    local tPos = getCreaturePosition(target)

    local distFromUser = getDistanceBetween(pPos, lastPos)
    local distFromTarget = getDistanceBetween(tPos, lastPos)

    if distFromUser > max_range or getDistanceBetween(pPos, tPos) > max_range then
        doSendMagicEffect(lastPos, 2)
        return
    end

    if distFromTarget <= 1 then
        local level = getPlayerLevel(cid)
        local fist = getTaijutsuSkill(cid)
        local ml = getPlayerMagLevel(cid)

        local min = (level * 2.0) + (fist * 2.6) + (ml * 4.5)
        local max = (level * 3.2) + (fist * 4.0) + (ml * 7.0)

        doTargetCombatHealth(cid, target, damage_type, -min, -max, effect_braco)
        doAddCondition(target, paralyze)
        return
    end

    local nextPos = {x = lastPos.x, y = lastPos.y, z = lastPos.z}
    if lastPos.x < tPos.x then
        nextPos.x = nextPos.x + 1
    elseif lastPos.x > tPos.x then
        nextPos.x = nextPos.x - 1
    end

    if lastPos.y < tPos.y then
        nextPos.y = nextPos.y + 1
    elseif lastPos.y > tPos.y then
        nextPos.y = nextPos.y - 1
    end

    if nextPos.x ~= lastPos.x or nextPos.y ~= lastPos.y then
        doSendMagicEffect(nextPos, effect_braco)
        addEvent(travelClaw, speed_braco, cid, target, nextPos)
    end
end

function onCastSpell(cid, var)
    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Daihoko while meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    if not isInArray(allowed_vocations, getPlayerVocation(cid)) then
        doPlayerSendCancel(cid, "You must be in a Kyuubi form to use this jutsu.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local target = getCreatureTarget(cid)
    if not isCreature(target) then
        doPlayerSendCancel(cid, "You need a target.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local pPos = getCreaturePosition(cid)
    if getDistanceBetween(pPos, getCreaturePosition(target)) > max_range then
        doPlayerSendCancel(cid, "Target is out of range.")
        doSendMagicEffect(pPos, 2)
        return false
    end

    travelClaw(cid, target, pPos)
    return true
end