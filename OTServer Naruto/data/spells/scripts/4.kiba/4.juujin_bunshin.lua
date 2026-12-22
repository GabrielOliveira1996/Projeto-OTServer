local DEFAULT_COMPANION_NAME = "Akamaru"
local TRANSFORM_EFFECT = 2
local FAIL_EFFECT = 2

local function getHealthRatio(creature)
    local currentHp = getCreatureHealth(creature)
    local maxHp = getCreatureMaxHealth(creature)
    if not maxHp or maxHp <= 0 then
        return 1
    end
    return math.max(0, math.min(1, currentHp / maxHp))
end

local function applyHealthRatio(creature, ratio)
    local maxHp = getCreatureMaxHealth(creature)
    if maxHp and maxHp > 0 then
        local targetHp = math.max(1, math.floor(maxHp * ratio))
        if targetHp < maxHp then
            doCreatureAddHealth(creature, -(maxHp - targetHp))
        end
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    local casterPos = getThingPos(cid)
    local playerName = getPlayerName(cid)
    local summons = getCreatureSummons(cid)

    local akamaruFound = nil
    local bunshinFound = nil
    local akamaruName = DEFAULT_COMPANION_NAME

    for _, summon in ipairs(summons) do
        if isCreature(summon) and getCreatureStorage(summon, STORAGE_AKAMARU_IDENTIFIER) == 1 then
            if getCreatureName(summon) == playerName then
                bunshinFound = summon
            else
                akamaruFound = summon
                akamaruName = getCreatureName(summon)
            end
        end
    end

    if akamaruFound then
        local pos = getThingPos(akamaruFound)
        local hpRatio = getHealthRatio(akamaruFound)

        setPlayerStorageValue(cid, STORAGE_AKAMARU_ORIGINAL_NAME, akamaruName)
        doRemoveCreature(akamaruFound)
        doSendMagicEffect(pos, TRANSFORM_EFFECT)

        local newBunshin = createBunshin(akamaruName, pos, cid)
        if newBunshin and isCreature(newBunshin) then
            doCreatureSetStorage(newBunshin, STORAGE_AKAMARU_IDENTIFIER, 1)
            doConvinceCreature(cid, newBunshin)
            applyHealthRatio(newBunshin, hpRatio)
            doSendMagicEffect(getThingPos(newBunshin), TRANSFORM_EFFECT)
            return true
        end

        doSendMagicEffect(casterPos, FAIL_EFFECT)
        return false
    end

    if bunshinFound then
        local pos = getThingPos(bunshinFound)
        local originalName = getPlayerStorageValue(cid, STORAGE_AKAMARU_ORIGINAL_NAME)
        local hpRatio = getHealthRatio(bunshinFound)

        if originalName == -1 or originalName == "" then
            originalName = DEFAULT_COMPANION_NAME
        end

        doRemoveCreature(bunshinFound)
        doSendMagicEffect(pos, TRANSFORM_EFFECT)

        local akamaru = doSummonCreature(originalName, pos)
        if akamaru and isCreature(akamaru) then
            doCreatureSetStorage(akamaru, STORAGE_AKAMARU_IDENTIFIER, 1)
            doConvinceCreature(cid, akamaru)

            local baseOutfit = getAkamaruOutfit(cid)
            if baseOutfit and baseOutfit > 0 then
                doSetCreatureOutfit(akamaru, {lookType = baseOutfit}, -1)
            end

            applyHealthRatio(akamaru, hpRatio)
            doSendMagicEffect(getThingPos(akamaru), TRANSFORM_EFFECT)
            return true
        end

        doSendMagicEffect(casterPos, FAIL_EFFECT)
        return false
    end

    doPlayerSendCancel(cid, "You need Akamaru to use this jutsu.")
    doSendMagicEffect(casterPos, FAIL_EFFECT)
    return false
end