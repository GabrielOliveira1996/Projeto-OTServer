local MAX_RANGE = 5
local STEP_DELAY = 100
local EXPANDED_DELAY = 300
local FIRE_EFFECT = 15

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_KATON_DAMAGE)

local condition = createConditionObject(CONDITION_FIRE)
setConditionParam(condition, CONDITION_PARAM_TICKS, 3000)
setConditionParam(condition, CONDITION_PARAM_TICKINTERVAL, 1000)
setConditionParam(condition, CONDITION_PARAM_MINVALUE, -15)
setConditionParam(condition, CONDITION_PARAM_MAXVALUE, -35)
setCombatCondition(combat, condition)

local function getNinjutsuAndLevelDamage(cid, level, maglevel)
    local min = (level * 1.4) + (maglevel * 3.2) + 12
    local max = (level * 2.2) + (maglevel * 4.8) + 24
    return -min, -max
end

function onGetFormulaValues(cid, level, maglevel)
    return getNinjutsuAndLevelDamage(cid, level, maglevel)
end
setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local area_centro = {
    {x = 0, y = 0}
}

local area_3x3 = {
    {x = -1, y = -1}, {x = 0, y = -1}, {x = 1, y = -1},
    {x = -1, y = 0},  {x = 0, y = 0},  {x = 1, y = 0},
    {x = -1, y = 1},  {x = 0, y = 1},  {x = 1, y = 1}
}

local function applyDamage(cid, pos, area)
    if not isCreature(cid) then return end

    doSendMagicEffect(pos, FIRE_EFFECT)

    for _, offset in ipairs(area) do
        local targetPos = {x = pos.x + offset.x, y = pos.y + offset.y, z = pos.z}
        local creature = getTopCreature(targetPos).uid

        if isCreature(creature) and creature ~= cid then
            local master = getCreatureMaster(creature)
            if master ~= cid then
                doCombat(cid, combat, positionToVariant(targetPos))
            end
        else
            doSendMagicEffect(targetPos, FIRE_EFFECT)
        end
    end
end

local function executeExplosion(cid, pos)
    if not isCreature(cid) then return end

    applyDamage(cid, pos, area_centro)
    addEvent(applyDamage, EXPANDED_DELAY, cid, pos, area_3x3)
end

local function moveKaton(cid, currentPos, look, steps)
    if not isCreature(cid) then return end

    local target = getTopCreature(currentPos).uid
    if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
        executeExplosion(cid, currentPos)
        return
    end

    if steps <= 0 then
        executeExplosion(cid, currentPos)
        return
    end

    local nextPos = {x = currentPos.x, y = currentPos.y, z = currentPos.z}
    if look == 0 then nextPos.y = nextPos.y - 1
    elseif look == 1 then nextPos.x = nextPos.x + 1
    elseif look == 2 then nextPos.y = nextPos.y + 1
    elseif look == 3 then nextPos.x = nextPos.x - 1
    end

    local nextCreature = getTopCreature(nextPos).uid
    if not isCreature(nextCreature) and doTileQueryAdd(cid, nextPos) ~= RETURNVALUE_NOERROR then
        executeExplosion(cid, currentPos)
        return
    end

    doSendMagicEffect(nextPos, FIRE_EFFECT)
    addEvent(moveKaton, STEP_DELAY, cid, nextPos, look, steps - 1)
end

function onCastSpell(cid, var)
    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You cannot use Katon Goukakyu No Jutsu while meditating.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    local p = getCreaturePosition(cid)
    local look = getCreatureLookDirection(cid)
    local startPos = {x = p.x, y = p.y, z = p.z}

    moveKaton(cid, startPos, look, MAX_RANGE)
    return true
end