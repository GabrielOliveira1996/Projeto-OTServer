local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local COOLDOWN_STORAGE = STORAGE_NEJI_SHINTEN_KUSHO_COOLDOWN
local COOLDOWN_SECONDS = 2
local EFFECT_KUSHO = 112

local function pushTarget(cid, target, direction)
    if not isCreature(target) or isNpc(target) then return end

    local targetPosition = getThingPos(target)
    local pushPosition = getPosByDir(targetPosition, direction)
    if pushPosition.x == 0 or pushPosition.y == 0 then return end

    if doTileQueryAdd(target, pushPosition) == RETURNVALUE_NOERROR then
        doTeleportThing(target, pushPosition, true)
        doSendMagicEffect(targetPosition, 1)
    end
end

function onCastSpell(cid, var)
    if os.time() < getPlayerStorageValue(cid, COOLDOWN_STORAGE) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_YOUAREEXHAUSTED)
        return false
    end

    local playerPosition = getThingPos(cid)
    local direction = getCreatureLookDirection(cid)
    local targetPosition = getPosByDir(playerPosition, direction)
    doSendMagicEffect(targetPosition, EFFECT_KUSHO)

    local target = getTopCreature(targetPosition).uid
    if isCreature(target) and target ~= cid and not isNpc(target) then
        local level = getPlayerLevel(cid)
        local skillTotal = getPlayerSkillLevel(cid, SKILL_FIST) + getPlayerMagLevel(cid)
        local multiplier = 1
        if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
            multiplier = multiplier + getHinataByakuganDamageBonus(cid)
        end

        local minDamage = math.max(1, math.floor((level + skillTotal * 1.75) * multiplier))
        local maxDamage = math.max(minDamage, math.floor((level * 1.5 + skillTotal * 2.25) * multiplier))
        doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -minDamage, -maxDamage, EFFECT_KUSHO)
        pushTarget(cid, target, direction)
    end

    doSendMagicEffect(playerPosition, 43)
    setPlayerStorageValue(cid, COOLDOWN_STORAGE, os.time() + COOLDOWN_SECONDS)
    return true
end
