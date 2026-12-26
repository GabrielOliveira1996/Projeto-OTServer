local COOLDOWN_STORAGE = STORAGE_NEJI_ROKUJUYON_SHO_COOLDOWN
local COOLDOWN_SECONDS = 4
local HIT_WEIGHTS = {2, 4, 8, 16, 32, 2}
local TOTAL_HIT_WEIGHT = 64
local PALM_DAMAGE_MULTIPLIER = 1.25
local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local EFFECT_TRIGRAM = 58

local t_slow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(t_slow, CONDITION_PARAM_TICKS, 3000)
setConditionParam(t_slow, CONDITION_PARAM_SPEED, -50)

local function isValidTarget(cid, target)
    if not isCreature(cid) or not isCreature(target) or target == cid or isNpc(target) then
        return false
    end

    local casterPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    return casterPosition.z == targetPosition.z
        and getDistanceBetween(casterPosition, targetPosition) <= 1
end

local function applyPalmStrike(cid, target, minDamage, maxDamage, hitWeight, index)
    if not isValidTarget(cid, target) then return end

    local targetPosition = getThingPos(target)
    local casterPosition = getThingPos(cid)
    local effectPosition = {x = casterPosition.x + 1, y = casterPosition.y + 1, z = casterPosition.z}
    local hitMin = math.max(1, math.floor(minDamage * hitWeight / TOTAL_HIT_WEIGHT))
    local hitMax = math.max(hitMin, math.floor(maxDamage * hitWeight / TOTAL_HIT_WEIGHT))

    doSendMagicEffect(effectPosition, EFFECT_TRIGRAM)
    for dx = -1, 1 do
        for dy = -1, 1 do
            local position = {x = targetPosition.x + dx, y = targetPosition.y + dy, z = targetPosition.z}
            local creature = getTopCreature(position).uid
            if isCreature(creature) and creature ~= cid and not isNpc(creature)
                and getCreatureMaster(creature) ~= cid then
                doTargetCombatHealth(cid, creature, COMBAT_PHYSICALDAMAGE, -hitMin, -hitMax, 24)
            end
        end
    end
    local palmCount = index == #HIT_WEIGHTS and TOTAL_HIT_WEIGHT or hitWeight
    doSendAnimatedText(getThingPos(cid), tostring(palmCount) .. " PALMS", 215)

    if index == #HIT_WEIGHTS then
        doAddCondition(target, t_slow)
    end
end

function onCastSpell(cid, var)
    local target = getCreatureTarget(cid)
    if not target or not isValidTarget(cid, target) then
        doPlayerSendCancel(cid, "You need to target an adjacent creature.")
        return false
    end

    if os.time() < getPlayerStorageValue(cid, COOLDOWN_STORAGE) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_YOUAREEXHAUSTED)
        return false
    end

    local level = getPlayerLevel(cid)
    local skillTotal = getPlayerSkillLevel(cid, SKILL_FIST) + getPlayerMagLevel(cid)
    local multiplier = 1
    if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
        multiplier = multiplier + getHinataByakuganDamageBonus(cid)
    end

    local minDamage = (level * 1.5 + skillTotal * 2) * multiplier * PALM_DAMAGE_MULTIPLIER
    local maxDamage = (level * 2 + skillTotal * 2.5) * multiplier * PALM_DAMAGE_MULTIPLIER

    for index, hitWeight in ipairs(HIT_WEIGHTS) do
        addEvent(applyPalmStrike, index * 240, cid, target, minDamage, maxDamage, hitWeight, index)
    end

    setPlayerStorageValue(cid, COOLDOWN_STORAGE, os.time() + COOLDOWN_SECONDS)
    return true
end
