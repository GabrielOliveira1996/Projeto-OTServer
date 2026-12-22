local RANGE = 6
local STEP_DELAY = 80
local FIRE_EFFECT = 15

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_KATON_DAMAGE)
setCombatParam(combat, COMBAT_PARAM_EFFECT, FIRE_EFFECT)

local condition = createConditionObject(CONDITION_FIRE)
setConditionParam(condition, CONDITION_PARAM_TICKS, 5000)
setConditionParam(condition, CONDITION_PARAM_TICKINTERVAL, 1000)
setConditionParam(condition, CONDITION_PARAM_MINVALUE, -45)
setConditionParam(condition, CONDITION_PARAM_MAXVALUE, -85)
setCombatCondition(combat, condition)

local area = createCombatArea({{1}})
setCombatArea(combat, area)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

function onGetFormulaValues(cid, level, maglevel)
    local taijutsu = getTaijutsuSkill(cid)
    local min = (level * 1.8) + (maglevel * 4.5) + (taijutsu * 1.0) + 140
    local max = (level * 2.6) + (maglevel * 6.5) + (taijutsu * 1.5) + 210
    return -min, -max
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local function stepFlameStream(cid, startPos, look, step, info)
    if not isCreature(cid) or info.stopped then return end

    local nextPos = {x = startPos.x, y = startPos.y, z = startPos.z}
    if look == 0 then nextPos.y = startPos.y - step
    elseif look == 1 then nextPos.x = startPos.x + step
    elseif look == 2 then nextPos.y = startPos.y + step
    elseif look == 3 then nextPos.x = startPos.x - step
    end

    local topCreature = getTopCreature(nextPos).uid
    if doTileQueryAdd(cid, nextPos) ~= RETURNVALUE_NOERROR then
        if not isCreature(topCreature) then
            info.stopped = true
            return
        end
    end

    doSendMagicEffect(nextPos, FIRE_EFFECT)

    if isCreature(topCreature) and topCreature ~= cid and getCreatureMaster(topCreature) ~= cid then
        doCombat(cid, combat, positionToVariant(nextPos))
    end
end

function onCastSpell(cid, var)
    local pos = getCreaturePosition(cid)
    local look = getCreatureLookDirection(cid)
    local info = {stopped = false}

    for i = 1, RANGE do
        addEvent(stepFlameStream, i * STEP_DELAY, cid, pos, look, i, info)
    end

    return true
end