local BYA_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local COOLDOWN_STORAGE = STORAGE_HINATA_HAKKE_KUSHO_COOLDOWN
local COOLDOWN_SECONDS = 2
local IMMUNE_MONSTER = "trainer"

local function pushTarget(cid, target, direction)
    if not isCreature(target) or not isCreature(cid) then return end
    if isMonster(target) and getCreatureName(target):lower() == IMMUNE_MONSTER then return end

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
    local frontPosition = getPosByDir(playerPosition, direction)
    doSendMagicEffect(frontPosition, 112)

    local target = getTopCreature(frontPosition).uid
    if isCreature(target) and target ~= cid and not isNpc(target) then
        local level = getPlayerLevel(cid)
        local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
        local ninjutsu = getPlayerMagLevel(cid)
        local skillTotal = taijutsu + ninjutsu

        local minDamage = math.floor(level + skillTotal * 1.5)
        local maxDamage = math.floor(level * 1.5 + skillTotal * 2)
        if getPlayerStorageValue(cid, BYA_STORAGE) > 0 then
            local multiplier = 1 + getHinataByakuganDamageBonus(cid)
            minDamage = math.floor(minDamage * multiplier)
            maxDamage = math.floor(maxDamage * multiplier)
        end

        minDamage = math.max(1, minDamage)
        maxDamage = math.max(minDamage, maxDamage)
        doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -minDamage, -maxDamage, 112)
        pushTarget(cid, target, direction)

        if getPlayerStorageValue(cid, BYA_STORAGE) > 0 then
            doSendAnimatedText(getThingPos(target), "TENKETSU!", 180)
        end
    end

    doSendMagicEffect(playerPosition, 43)
    setPlayerStorageValue(cid, COOLDOWN_STORAGE, os.time() + COOLDOWN_SECONDS)
    return true
end