local TOKEN_STORAGE = STORAGE_TENTEN_EXPLOSIVE_TAG_VOLLEY_TOKEN
local EXPLOSION_DELAY = 0
local EXPLOSION_EFFECT = 67

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_KATON_DAMAGE)
setCombatParam(combat, COMBAT_PARAM_EFFECT, EXPLOSION_EFFECT)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, 1)
setCombatArea(combat, createCombatArea({
    {1, 1, 1},
    {1, 3, 1},
    {1, 1, 1}
}))

function onGetExplosiveTagVolleyFormulaValues(cid, level, magLevel)
    local damage = math.max(1, level + getPlayerSkillLevel(cid, SKILL_DISTANCE))
    return -damage, -damage
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetExplosiveTagVolleyFormulaValues")

local function nextToken(cid)
    local token = getPlayerStorageValue(cid, TOKEN_STORAGE)
    if token < 0 then token = 0 end
    token = token + 1
    setPlayerStorageValue(cid, TOKEN_STORAGE, token)
    return token
end

local function detonate(cid, token, casterName, position)
    if not isPlayer(cid)
        or getCreatureName(cid) ~= casterName
        or getPlayerStorageValue(cid, TOKEN_STORAGE) ~= token then
        return
    end

    doCombat(cid, combat, positionToVariant(position))
end

function onCastSpell(cid, var)
    local token = nextToken(cid)
    local casterName = getCreatureName(cid)
    local position = getThingPos(cid)
    addEvent(detonate, EXPLOSION_DELAY, cid, token, casterName, position)
    return true
end
