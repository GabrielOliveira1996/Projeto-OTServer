local FAIL_EFFECT = 2

local function createKirinCombat(combatType, effectId, hitColor, areaObj, minA, minB, maxA, maxB)
    local combat = createCombatObject()
    setCombatParam(combat, COMBAT_PARAM_TYPE, combatType)
    setCombatParam(combat, COMBAT_PARAM_EFFECT, effectId)
    setCombatParam(combat, COMBAT_PARAM_HITCOLOR, hitColor)
    if areaObj then
        setCombatArea(combat, areaObj)
    end
    setCombatFormula(combat, COMBAT_FORMULA_LEVELMAGIC, minA, minB, maxA, maxB)
    return combat
end

-- Symmetric 5x5 matrices centered on the caster (3 = caster center in TFS 0.3.6)
local arrStrike = {
    {0, 0, 1, 0, 0},
    {0, 1, 1, 1, 0},
    {1, 1, 3, 1, 1},
    {0, 1, 1, 1, 0},
    {0, 0, 1, 0, 0}
}

local arrCharge = {
    {0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0},
    {0, 0, 3, 0, 0},
    {0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0}
}

local areaStrike = createCombatArea(arrStrike)
local areaCharge = createCombatArea(arrCharge)

-- Heavy scaling to reward landing delayed waves at high mana cost
local combatStrike = createKirinCombat(COMBAT_RAITON_DAMAGE, 38, 5, areaStrike, -4.5, -10.5, -6.5, -14.5)
local combatCharge = createKirinCombat(COMBAT_RAITON_DAMAGE, 52, 5, areaCharge, 0, 0, 0, 0)

local function castWave(parameters, combatObj)
    if parameters and isCreature(parameters.cid) and combatObj then
        doCombat(parameters.cid, combatObj, parameters.var)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        doSendMagicEffect(getThingPos(cid), FAIL_EFFECT)
        return false
    end

    local parameters = {cid = cid, var = var}

    addEvent(castWave, 100, parameters, combatCharge)
    addEvent(castWave, 1000, parameters, combatStrike)
    addEvent(castWave, 1500, parameters, combatStrike)
    addEvent(castWave, 2000, parameters, combatStrike)

    return true
end