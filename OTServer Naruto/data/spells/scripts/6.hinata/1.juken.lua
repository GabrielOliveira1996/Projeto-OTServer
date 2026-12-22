local BYA_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local MANA_DRAIN_RATIO = 0.50

function onCastSpell(cid, var)
    local target = getCreatureTarget(cid)
    if not target or not isCreature(target) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_NOTPOSSIBLE)
        return false
    end

    local playerPosition = getThingPos(cid)
    local targetPosition = getThingPos(target)
    if playerPosition.z ~= targetPosition.z or getDistanceBetween(playerPosition, targetPosition) > 1 then
        doPlayerSendCancel(cid, "The target is too far away.")
        return false
    end

    local level = getPlayerLevel(cid)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local minDamage = math.floor(level + taijutsu * 1.25 + ninjutsu * 1.25)
    local maxDamage = math.floor(level * 1.5 + taijutsu * 1.5 + ninjutsu * 1.5)

    if getPlayerStorageValue(cid, BYA_STORAGE) > 0 then
        local multiplier = 1 + getHinataByakuganDamageBonus(cid)
        minDamage = math.floor(minDamage * multiplier)
        maxDamage = math.floor(maxDamage * multiplier)
    end

    minDamage = math.max(1, minDamage)
    maxDamage = math.max(minDamage, maxDamage)

    doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -minDamage, -maxDamage, 24)

    local minManaDrain = math.floor(minDamage * MANA_DRAIN_RATIO)
    local maxManaDrain = math.floor(maxDamage * MANA_DRAIN_RATIO)
    if maxManaDrain > 0 then
        doTargetCombatMana(cid, target, -minManaDrain, -maxManaDrain, 12)
    end

    return true
end