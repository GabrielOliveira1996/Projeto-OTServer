local LION_STORAGE = STORAGE_HINATA_JUSHO_SOSHIKEN
local EFFECT_TRIGRAM = 58 
local cooldownStorage = STORAGE_HINATA_HAKKE_SANJUNI_SHO_COOLDOWN
local cooldownTime = 4
local HIT_WEIGHTS = {2, 4, 8, 16, 32, 2}
local TOTAL_HIT_WEIGHT = 64
local PALM_DAMAGE_MULTIPLIER = 1.25
local MAX_JUMP_DISTANCE = 3

local t_slow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(t_slow, CONDITION_PARAM_TICKS, 3000)
setConditionParam(t_slow, CONDITION_PARAM_SPEED, -100)

local function moveWithinRange(cid, target)
    local playerPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if playerPosition.z ~= targetPosition.z then return false end

    local distance = getDistanceBetween(playerPosition, targetPosition)
    if distance <= 1 then return true end
    if distance > MAX_JUMP_DISTANCE then return false end

    local jumpPosition = getClosestFreeTile(cid, targetPosition, true, true)
    if not jumpPosition or jumpPosition.x == 0 or jumpPosition.z ~= targetPosition.z
        or getDistanceBetween(jumpPosition, targetPosition) > 1 then
        return false
    end

    doTeleportThing(cid, jumpPosition, true)
    return getDistanceBetween(getThingPos(cid), getThingPos(target)) <= 1
end

function onCastSpell(cid, var)
    local target = getCreatureTarget(cid)
    if not target or not isCreature(target) then return false end

    if getThingPos(cid).z ~= getThingPos(target).z
        or getDistanceBetween(getThingPos(cid), getThingPos(target)) > 1 then
        doPlayerSendCancel(cid, "The target is too far away.")
        return false
    end

    if os.time() < getPlayerStorageValue(cid, cooldownStorage) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_YOUAREEXHAUSTED)
        return false
    end

    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local skillTotal = taijutsu + ninjutsu
    local level = getPlayerLevel(cid)
    
    -- Checagem das Storages
    local byakuganDamageBonus = getHinataByakuganDamageBonus(cid)
    local isLion = getPlayerStorageValue(cid, LION_STORAGE) > 0

    -- dano Base
    local damage_min = (skillTotal * 2.5) + (level * 2.0)
    local damage_max = (skillTotal * 3.5) + (level * 2.5)

    -- bônus para cada jutsu ativo.
    local multiplier = 1.0
    multiplier = multiplier + byakuganDamageBonus
    if isLion then multiplier = multiplier + 1.25 end     -- +125% do soshiken

    damage_min = damage_min * multiplier * PALM_DAMAGE_MULTIPLIER
    damage_max = damage_max * multiplier * PALM_DAMAGE_MULTIPLIER

    for i, hitWeight in ipairs(HIT_WEIGHTS) do
        addEvent(function()
            if not isCreature(cid) or not isCreature(target) then return end
            if not moveWithinRange(cid, target) then return end

            local playerPos = getThingPos(cid)
            local centerPos = {x = playerPos.x + 1, y = playerPos.y + 1, z = playerPos.z}
            doSendMagicEffect(centerPos, EFFECT_TRIGRAM)

            local hitMin = math.max(1, math.floor(damage_min * hitWeight / TOTAL_HIT_WEIGHT))
            local hitMax = math.max(hitMin, math.floor(damage_max * hitWeight / TOTAL_HIT_WEIGHT))
            doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -hitMin, -hitMax, 24)
            local palmCount = i == #HIT_WEIGHTS and TOTAL_HIT_WEIGHT or hitWeight
            doSendAnimatedText(getThingPos(cid), tostring(palmCount) .. " PALMS", 215)

            if i == #HIT_WEIGHTS then
                doAddCondition(target, t_slow)
            end
        end, i * 240)
    end

    setPlayerStorageValue(cid, cooldownStorage, os.time() + cooldownTime)
    return true
end