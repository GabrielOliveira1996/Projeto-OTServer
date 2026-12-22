local MAX_DASH_STEPS = 5
local TRAIL_EFFECT = 2

local combatNormal = createCombatObject()
setCombatParam(combatNormal, COMBAT_PARAM_TYPE, COMBAT_RAITON_DAMAGE)
setCombatParam(combatNormal, COMBAT_PARAM_EFFECT, 11)

local combatCursed = createCombatObject()
setCombatParam(combatCursed, COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
setCombatParam(combatCursed, COMBAT_PARAM_EFFECT, 88)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

function onGetFormulaChidoriNormal(cid, level, maglevel)
    local taijutsu = getTaijutsuSkill(cid)
    local min = (level * 2.5) + (maglevel * 15.0) + (taijutsu * 1.5) + 50
    local max = (level * 4.0) + (maglevel * 20.5) + (taijutsu * 2.5) + 100
    return -min, -max
end

function onGetFormulaChidoriCursed(cid, level, maglevel)
    local taijutsu = getTaijutsuSkill(cid)
    local min = (level * 2.5) + (maglevel * 15.0) + (taijutsu * 1.5) + 100
    local max = (level * 4.0) + (maglevel * 20.5) + (taijutsu * 2.5) + 200
    return -min, -max
end

setCombatCallback(combatNormal, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaChidoriNormal")
setCombatCallback(combatCursed, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaChidoriCursed")

local function executeDash(cid, currentStep, maxSteps, combatObj)
    if not isCreature(cid) then return false end

    local lookDir = getCreatureLookDirection(cid)
    local myPos = getCreaturePosition(cid)

    local nextPos = {x = myPos.x, y = myPos.y, z = myPos.z}
    if lookDir == 0 then nextPos.y = myPos.y - 1
    elseif lookDir == 1 then nextPos.x = myPos.x + 1
    elseif lookDir == 2 then nextPos.y = myPos.y + 1
    elseif lookDir == 3 then nextPos.x = myPos.x - 1
    end

    local target = getTopCreature(nextPos).uid

    -- Stop and strike if an enemy or non-summon creature is directly ahead
    if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
        doCombat(cid, combatObj, numberToVariant(target))
        return true
    elseif queryTileAddThing(cid, nextPos) ~= 1 then
        doCombat(cid, combatObj, positionToVariant(nextPos))
        return true
    end

    doTeleportThing(cid, nextPos, true)
    doSendMagicEffect(myPos, TRAIL_EFFECT)

    if currentStep < maxSteps then
        local playerSpeed = math.max(1, getCreatureSpeed(cid))
        local dynamicDelay = math.max(20, math.floor(30000 / playerSpeed))
        addEvent(executeDash, dynamicDelay, cid, currentStep + 1, maxSteps, combatObj)
    else
        doCombat(cid, combatObj, positionToVariant(nextPos))
    end
end

function onCastSpell(cid, var)
    local vocation = getPlayerVocation(cid)
    local combatTarget = combatNormal

    if vocation >= 19 and vocation <= 22 then
        combatTarget = combatCursed
    end

    executeDash(cid, 1, MAX_DASH_STEPS, combatTarget)
    return true
end