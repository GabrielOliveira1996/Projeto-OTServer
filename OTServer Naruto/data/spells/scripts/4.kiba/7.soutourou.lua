local CONFIG = {
    fusionEffect = 10,
    vanishEffect = 10,
    endEffect = 2,
    chakraDrain = 30,
    drainInterval = 2000, -- ms
    maxBonus = 200,
    messageType = 20
}

local FUSION_CONDITIONS = {}
for bonus = 1, CONFIG.maxBonus do
    local condition = createConditionObject(CONDITION_ATTRIBUTES)
    setConditionParam(condition, CONDITION_PARAM_TICKS, -1)
    setConditionParam(condition, CONDITION_PARAM_SKILL_FIST, bonus)
    setConditionParam(condition, CONDITION_PARAM_SKILL_SHIELD, bonus)
    setConditionParam(condition, CONDITION_PARAM_SKILL_CLUB, bonus)
    FUSION_CONDITIONS[bonus] = condition
end

local function isFused(cid)
    return isCreature(cid) and getPlayerStorageValue(cid, STORAGE_IS_FUSED) > 0
end

local function endFusion(cid)
    if not isCreature(cid) then
        return
    end

    local bonusSpeed = getPlayerStorageValue(cid, STORAGE_BONUS_SPEED)
    if bonusSpeed and bonusSpeed > 0 then
        doChangeSpeed(cid, -bonusSpeed)
    end

    doRemoveCondition(cid, CONDITION_ATTRIBUTES)
    doRemoveCondition(cid, CONDITION_OUTFIT)

    setPlayerStorageValue(cid, STORAGE_IS_FUSED, -1)
    setPlayerStorageValue(cid, STORAGE_BONUS_SPEED, 0)

    doSendMagicEffect(getCreaturePosition(cid), CONFIG.endEffect)
    doPlayerSendTextMessage(cid, CONFIG.messageType, "The fusion has ended.")
end

local function drainChakra(cid)
    if not isCreature(cid) or not isFused(cid) then
        return
    end

    if getCreatureMana(cid) < CONFIG.chakraDrain then
        endFusion(cid)
        return
    end

    doPlayerRemoveMana(cid, CONFIG.chakraDrain)
    addEvent(drainChakra, CONFIG.drainInterval, cid)
end

local function findFusionSummon(cid)
    local summons = getCreatureSummons(cid)
    if not summons or #summons == 0 then
        return nil
    end

    local casterName = getCreatureName(cid)
    for _, summon in ipairs(summons) do
        if isCreature(summon) then
            local summonName = getCreatureName(summon)
            if summonName == "Akamaru" or summonName == casterName then
                return summon
            end
        end
    end

    return nil
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    if isFused(cid) then
        endFusion(cid)
        return true
    end

    local targetSummon = findFusionSummon(cid)
    if not targetSummon then
        doPlayerSendCancel(cid, "You need Akamaru or a clone to fuse.")
        return false
    end

    if getCreatureMana(cid) < CONFIG.chakraDrain then
        doPlayerSendCancel(cid, "You do not have enough chakra.")
        return false
    end

    local atkBonus = math.floor(getPlayerAkamaruAttack(cid) / 2)
    local speedBonus = math.floor(getPlayerAkamaruMaxSpeed(cid) / 2)
    local selectedBonus = math.max(1, math.min(CONFIG.maxBonus, atkBonus))

    doSendMagicEffect(getCreaturePosition(targetSummon), CONFIG.vanishEffect)
    doRemoveCreature(targetSummon)

    doAddCondition(cid, FUSION_CONDITIONS[selectedBonus])
    doChangeSpeed(cid, speedBonus)
    setPlayerStorageValue(cid, STORAGE_BONUS_SPEED, speedBonus)
    setPlayerStorageValue(cid, STORAGE_IS_FUSED, 1)
    doSetCreatureOutfit(cid, {lookType = SOUTOUROU_FUSION_OUTFIT}, -1)
    doSendMagicEffect(getCreaturePosition(cid), CONFIG.fusionEffect)

    drainChakra(cid)
    return true
end