local WAVE_RANGE = 6
local WAVE_STEP_DELAY = 50 -- ms between tiles
local WAVE_EFFECT = 37

local condition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(condition, CONDITION_PARAM_TICKS, 2000)
setConditionParam(condition, CONDITION_PARAM_SPEED, -200)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function getStepPosition(origin, lookDir, step)
    local pos = {x = origin.x, y = origin.y, z = origin.z}
    if lookDir == 0 then
        pos.y = pos.y - step
    elseif lookDir == 1 then
        pos.x = pos.x + step
    elseif lookDir == 2 then
        pos.y = pos.y + step
    elseif lookDir == 3 then
        pos.x = pos.x - step
    end
    return pos
end

local function triggerWaveStep(casterId, origin, lookDir, step, minDmg, maxDmg)
    if not isCreature(casterId) then return end

    local targetPos = getStepPosition(origin, lookDir, step)
    doSendMagicEffect(targetPos, WAVE_EFFECT)

    local target = getTopCreature(targetPos).uid
    if isCreature(target) and target ~= casterId then
        doTargetCombatHealth(casterId, target, COMBAT_PHYSICALDAMAGE, -minDmg, -maxDmg, CONST_ME_NONE)
        doAddCondition(target, condition)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local pos = getThingPos(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local lookDir = getCreatureLookDirection(cid)

    local minDmg = (taijutsu * 6.0) + (level * 4.0) + 200
    local maxDmg = (taijutsu * 8.0) + (level * 5.0) + 350

    for step = 1, WAVE_RANGE do
        addEvent(triggerWaveStep, step * WAVE_STEP_DELAY, cid, pos, lookDir, step, minDmg, maxDmg)
    end

    return true
end