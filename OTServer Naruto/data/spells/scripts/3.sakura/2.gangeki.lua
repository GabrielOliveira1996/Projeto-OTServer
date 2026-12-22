local RANGE = 3
local WAVE_DELAY = 150 -- ms between tiles
local EFFECT_ID = 37
local SPEED_PENALTY = -100
local PARALYZE_DURATION = 2000 -- ms

local condition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(condition, CONDITION_PARAM_TICKS, PARALYZE_DURATION)
setConditionParam(condition, CONDITION_PARAM_SPEED, SPEED_PENALTY)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function doWaveDmg(cid, targetPos, min, max, effect, paralyzeCondition)
    if not isCreature(cid) then return end

    doSendMagicEffect(targetPos, effect)

    local target = getTopCreature(targetPos).uid
    if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
        doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -min, -max, CONST_ME_NONE)
        doAddCondition(target, paralyzeCondition)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local lookDir = getCreatureLookDirection(cid)
    local pos = getThingPos(cid)

    local min = (taijutsu * 3.0) + (level * 2.0)
    local max = (taijutsu * 5.0) + (level * 3.0)

    for i = 1, RANGE do
        local targetPos = {x = pos.x, y = pos.y, z = pos.z}

        if lookDir == 0 then targetPos.y = pos.y - i
        elseif lookDir == 1 then targetPos.x = pos.x + i
        elseif lookDir == 2 then targetPos.y = pos.y + i
        elseif lookDir == 3 then targetPos.x = pos.x - i
        end

        addEvent(doWaveDmg, (i - 1) * WAVE_DELAY, cid, targetPos, min, max, EFFECT_ID, condition)
    end

    return true
end