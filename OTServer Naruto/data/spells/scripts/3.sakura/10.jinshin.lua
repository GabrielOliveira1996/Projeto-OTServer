local EFFECT_NEAR = 20
local EFFECT_FAR = 62
local EFFECT_DELAY = 150 -- ms

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)

local area = createCombatArea({
    {1, 1, 1, 1, 1, 1, 1},
    {1, 1, 1, 3, 1, 1, 1},
    {1, 1, 1, 1, 1, 1, 1},
})
setCombatArea(combat, area)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

function onGetFormulaValues(cid, level, maglevel)
    local taijutsu = getTaijutsuSkill(cid)
    local min = (taijutsu * 10.0) + (level * 2.0)
    local max = (taijutsu * 12.0) + (level * 3.0)
    return -min, -max
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local function getDirectionalPos(origin, lookDir, distance)
    local pos = {x = origin.x, y = origin.y, z = origin.z}
    if lookDir == 0 then
        pos.y = pos.y - distance
    elseif lookDir == 1 then
        pos.x = pos.x + distance
    elseif lookDir == 2 then
        pos.y = pos.y + distance
    elseif lookDir == 3 then
        pos.x = pos.x - distance
    end
    return pos
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local pos = getThingPos(cid)
    local lookDir = getCreatureLookDirection(cid)
    local nearPos = getDirectionalPos(pos, lookDir, 1)
    local farPos = getDirectionalPos(pos, lookDir, 4)

    doSendMagicEffect(nearPos, EFFECT_NEAR)

    addEvent(function(casterId, targetPos, effectId)
        if isCreature(casterId) then
            doSendMagicEffect(targetPos, effectId)
        end
    end, EFFECT_DELAY, cid, farPos, EFFECT_FAR)

    return doCombat(cid, combat, var)
end