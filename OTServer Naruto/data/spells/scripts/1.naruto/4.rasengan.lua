local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_FUUTON_DAMAGE)
setCombatParam(combat, COMBAT_PARAM_EFFECT, 4)
setCombatParam(combat, COMBAT_PARAM_HITCOLOR, 16)

local combat1 = createCombatObject()
setCombatParam(combat1, COMBAT_PARAM_TYPE, COMBAT_FUUTON_DAMAGE)
setCombatParam(combat1, COMBAT_PARAM_EFFECT, 103)
setCombatParam(combat1, COMBAT_PARAM_HITCOLOR, 186)

local MAX_DASH_STEPS = 3
local SOUL_COST = 5
local KYUUBI_CHAKRA_CLOAK_VOC = 9

local function getFistSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

-- Damage formula for base vocations and Sage/Sanin forms
function onGetFormulaValues(cid, level, maglevel)
    local fist = getFistSkill(cid)
    local min = (level * 2.2) + (maglevel * 11.0) + (fist * 1.8) + 40
    local max = (level * 3.6) + (maglevel * 16.5) + (fist * 2.8) + 90
    return -min, -max
end
setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

-- Damage formula for advanced forms
function onGetFormulaValues1(cid, level, maglevel)
    local fist = getFistSkill(cid)
    local min = (level * 2.6) + (maglevel * 13.0) + (fist * 2.2) + 90
    local max = (level * 4.2) + (maglevel * 18.5) + (fist * 3.2) + 180
    return -min, -max
end
setCombatCallback(combat1, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues1")

-- Recursive dash with dynamic speed scaling
local function executeRasenganDash(cid, currentStep, maxSteps, combatObj)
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

    -- Stop and release Rasengan on creature collision or blocked tile
    if isCreature(target) and target ~= cid then
        doCombat(cid, combatObj, numberToVariant(target))
        return true
    elseif queryTileAddThing(cid, nextPos) ~= 1 then
        doCombat(cid, combatObj, positionToVariant(nextPos))
        return true
    end

    doTeleportThing(cid, nextPos, true)
    doSendMagicEffect(myPos, 2)

    if currentStep < maxSteps then
        local playerSpeed = math.max(1, getCreatureSpeed(cid))
        local dynamicDelay = math.max(20, math.floor(30000 / playerSpeed))
        addEvent(executeRasenganDash, dynamicDelay, cid, currentStep + 1, maxSteps, combatObj)
    else
        doCombat(cid, combatObj, positionToVariant(nextPos))
    end
end

function onCastSpell(cid, var)
    local vocation = getPlayerVocation(cid)
    local sanin_mode_check = (vocation == NARUTO_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_KAGE_VOCATION)

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Rasengan while meditating.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    if vocation == KYUUBI_CHAKRA_CLOAK_VOC then
        doPlayerSendCancel(cid, "This form does not allow the use of this jutsu.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    if sanin_mode_check then
        if getPlayerSoul(cid) < SOUL_COST then
            doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Nature Energy.")
            doSendMagicEffect(getCreaturePosition(cid), 2)
            return false
        end
        doPlayerAddSoul(cid, -SOUL_COST)
        doSendMagicEffect(getCreaturePosition(cid), 13)
    end

    local activeCombat = combat1
    if (vocation >= 1 and vocation <= 4) or sanin_mode_check then
        activeCombat = combat
    end

    executeRasenganDash(cid, 1, MAX_DASH_STEPS, activeCombat)
    return true
end