local CONFIG = {
    fusionEffect = 10,
    vanishEffect = 10,
    endEffect = 2,
    chakraDrain = 90,
    drainInterval = 2000, -- ms
    maxBonus = 200,
    messageType = 20
}

local SANTOUROU_CONDITIONS = {}
for bonus = 1, CONFIG.maxBonus do
    local condition = createConditionObject(CONDITION_ATTRIBUTES)
    setConditionParam(condition, CONDITION_PARAM_TICKS, -1)
    setConditionParam(condition, CONDITION_PARAM_SKILL_FIST, bonus)
    setConditionParam(condition, CONDITION_PARAM_SKILL_SHIELD, bonus)
    setConditionParam(condition, CONDITION_PARAM_SKILL_CLUB, bonus)
    SANTOUROU_CONDITIONS[bonus] = condition
end

local function isSantourouFused(cid)
    return isCreature(cid) and getPlayerStorageValue(cid, STORAGE_SANTOUROU_FUSED) > 0
end

local function endSantourouFusion(cid)
    if not isCreature(cid) then
        return
    end

    local bonusSpeed = getPlayerStorageValue(cid, STORAGE_SANTOUROU_BONUS_SPEED)
    if bonusSpeed and bonusSpeed > 0 then
        doChangeSpeed(cid, -bonusSpeed)
    end

    doRemoveCondition(cid, CONDITION_ATTRIBUTES)
    doRemoveCondition(cid, CONDITION_OUTFIT)

    setPlayerStorageValue(cid, STORAGE_SANTOUROU_FUSED, -1)
    setPlayerStorageValue(cid, STORAGE_SANTOUROU_BONUS_SPEED, 0)

    doSendMagicEffect(getCreaturePosition(cid), CONFIG.endEffect)
    doPlayerSendTextMessage(cid, CONFIG.messageType, "The fusion has ended.")
end

local function drainChakra(cid)
    if not isCreature(cid) or not isSantourouFused(cid) then
        return
    end

    if getCreatureMana(cid) < CONFIG.chakraDrain then
        endSantourouFusion(cid)
        return
    end

    doPlayerRemoveMana(cid, CONFIG.chakraDrain)
    addEvent(drainChakra, CONFIG.drainInterval, cid)
end

local function findRequiredSummons(cid)
    local summons = getCreatureSummons(cid)
    if not summons or #summons < 2 then
        return nil, nil
    end

    local casterName = getCreatureName(cid)
    local akamaru = nil
    local clone = nil

    for _, summon in ipairs(summons) do
        if isCreature(summon) then
            local summonName = getCreatureName(summon)
            if summonName == "Akamaru" and not akamaru then
                akamaru = summon
            elseif summonName == casterName and not clone then
                clone = summon
            end
        end
    end

    if not akamaru or not clone then
        return nil, nil
    end

    return akamaru, clone
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    if isSantourouFused(cid) then
        endSantourouFusion(cid)
        return true
    end

    local akamaru, clone = findRequiredSummons(cid)
    if not akamaru or not clone then
        doPlayerSendCancel(cid, "You need both Akamaru and a clone with your exact name to fuse.")
        return false
    end

    if getCreatureMana(cid) < CONFIG.chakraDrain then
        doPlayerSendCancel(cid, "You do not have enough chakra.")
        return false
    end

    local atkBonus = math.floor(getPlayerAkamaruAttack(cid))
    local speedBonus = math.floor(getPlayerAkamaruMaxSpeed(cid))
    local selectedBonus = math.max(1, math.min(CONFIG.maxBonus, atkBonus))

    doSendMagicEffect(getCreaturePosition(akamaru), CONFIG.vanishEffect)
    doSendMagicEffect(getCreaturePosition(clone), CONFIG.vanishEffect)
    doRemoveCreature(akamaru)
    doRemoveCreature(clone)

    doAddCondition(cid, SANTOUROU_CONDITIONS[selectedBonus])
    doChangeSpeed(cid, speedBonus)
    setPlayerStorageValue(cid, STORAGE_SANTOUROU_BONUS_SPEED, speedBonus)
    setPlayerStorageValue(cid, STORAGE_SANTOUROU_FUSED, 1)
    doSetCreatureOutfit(cid, {lookType = SANTOUROU_FUSION_OUTFIT}, -1)
    doSendMagicEffect(getCreaturePosition(cid), CONFIG.fusionEffect)

    drainChakra(cid)
    return true
end