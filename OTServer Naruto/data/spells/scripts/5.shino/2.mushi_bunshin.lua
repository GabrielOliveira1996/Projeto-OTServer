-- Condição de invisibilidade no topo
local invisible = createConditionObject(CONDITION_INVISIBLE)
setConditionParam(invisible, CONDITION_PARAM_TICKS, 2000)

local function removeInvisibility(cid)
    if isCreature(cid) then
        doCreatureSetHideHealth(cid, false)
    end
end

local function getHealthRatio(creature)
    local currentHealth = getCreatureHealth(creature)
    local maxHealth = getCreatureMaxHealth(creature)
    if not maxHealth or maxHealth <= 0 then
        return 1
    end

    return math.max(0, math.min(1, currentHealth / maxHealth))
end

local function applyHealthRatio(creature, ratio)
    local maxHealth = getCreatureMaxHealth(creature)
    if maxHealth and maxHealth > 0 then
        local targetHealth = math.max(1, math.floor(maxHealth * ratio))
        if targetHealth < maxHealth then
            doCreatureAddHealth(creature, -(maxHealth - targetHealth))
        end
    end
end

local function registerKikaichuEvents(creature, tier)
    registerCreatureEvent(creature, "KikaichuSpeed")
    if tier >= 21 then
        registerCreatureEvent(creature, "summon1")
    end
end

local function restoreKikaichu(cid, bunshin, tier)
    local position = getThingPos(bunshin)
    local healthRatio = getHealthRatio(bunshin)
    local kikaichu = doCreateMonster("Kikaichu[" .. tier .. "]", position)

    if not kikaichu or not isCreature(kikaichu) then
        doPlayerSendCancel(cid, "Unable to restore the Kikaichu.")
        return false
    end

    doConvinceCreature(cid, kikaichu)
    if getCreatureMaster(kikaichu) ~= cid then
        doRemoveCreature(kikaichu)
        doPlayerSendCancel(cid, "Unable to restore the Kikaichu.")
        return false
    end

    registerKikaichuEvents(kikaichu, tier)
    doChangeSpeed(kikaichu, getCreatureSpeed(cid) - getCreatureSpeed(kikaichu))
    applyHealthRatio(kikaichu, healthRatio)
    doRemoveCreature(bunshin)
    doSendMagicEffect(position, 191)
    return true
end

local function transformKikaichu(cid, kikaichu, tier)
    local position = getThingPos(kikaichu)
    local healthRatio = getHealthRatio(kikaichu)
    local bunshin = createBunshin(getCreatureName(kikaichu), position, cid)

    if not bunshin or not isCreature(bunshin) then
        doPlayerSendCancel(cid, "Unable to transform the Kikaichu.")
        return false
    end

    doConvinceCreature(cid, bunshin)
    if getCreatureMaster(bunshin) ~= cid then
        doRemoveCreature(bunshin)
        doPlayerSendCancel(cid, "Unable to transform the Kikaichu.")
        return false
    end

    doCreatureSetStorage(bunshin, STORAGE_SHINO_MUSHI_BUNSHIN_TIER, tier)
    registerKikaichuEvents(bunshin, tier)
    registerCreatureEvent(bunshin, "MushiExplosion")
    applyHealthRatio(bunshin, healthRatio)
    doRemoveCreature(kikaichu)
    doSendMagicEffect(position, 191)
    return true, bunshin
end

local function redirectEnemiesToClone(cid, clone)
    local spectators = getSpectators(getThingPos(clone), 7, 7, false)
    for _, enemy in ipairs(spectators or {}) do
        if isMonster(enemy) and getCreatureMaster(enemy) == enemy then
            doMonsterSetTarget(enemy, clone)
        end
    end
end

function onCastSpell(cid, var)
    local summons = getCreatureSummons(cid) or {}

    for _, summon in ipairs(summons) do
        if isCreature(summon) then
            local transformedTier = getCreatureStorage(summon, STORAGE_SHINO_MUSHI_BUNSHIN_TIER)
            if transformedTier and transformedTier > 0 then
                return restoreKikaichu(cid, summon, transformedTier)
            end
        end
    end

    for _, summon in ipairs(summons) do
        if isCreature(summon) then
            local tier = tonumber(string.match(getCreatureName(summon):lower(), "^kikaichu%[(%d+)%]$"))
            if tier then
                local transformed, clone = transformKikaichu(cid, summon, tier)
                if not transformed then
                    return false
                end

                doRemoveCondition(cid, CONDITION_PARALYZE)
                redirectEnemiesToClone(cid, clone)
                doAddCondition(cid, invisible)
                doCreatureSetHideHealth(cid, true)
                addEvent(removeInvisibility, 2000, cid)
                doCreatureSay(cid, "Mushi Bunshin no Jutsu!", TALKTYPE_MONSTER)
                return true
            end
        end
    end

    doPlayerSendCancel(cid, "You need at least one Kikaichu to use Mushi Bunshin.")
    return false
end