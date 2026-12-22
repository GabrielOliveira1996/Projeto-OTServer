local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)    
setCombatParam(combat, COMBAT_PARAM_EFFECT, 7)
setCombatFormula(combat, COMBAT_FORMULA_LEVELMAGIC, -0.5, -300, -1.5, -450)
setCombatParam(combat, COMBAT_PARAM_HITCOLOR, 154)

-- LÓGICA DO POISON INTEGRADA
local condition = createConditionObject(CONDITION_POISON)
setConditionParam(condition, CONDITION_PARAM_DELAYED, 1) 
addDamageCondition(condition, 50, 2000, -60) -- 50 vezes, a cada 2 segundos (2000ms), tirando 60 de vida

setCombatCondition(combat, condition)

arr = {
{0, 0, 1, 0, 0},
{0, 1, 1, 1, 0},
{1, 1, 3, 1, 1},
{0, 1, 1, 1, 0},
{0, 0, 1, 0, 0},
}

local area = createCombatArea(arr)
setCombatArea(combat, area)

function onCastSpell(cid, var)
    return doCombat(cid, combat, var)
end